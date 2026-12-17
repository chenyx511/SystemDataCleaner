import Foundation

public struct Scanner: Sendable {
    private let home: URL
    private let tmpDir: URL

    public init(
        home: URL = FileManager.default.homeDirectoryForCurrentUser,
        tmpDir: URL = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    ) {
        self.home = home
        self.tmpDir = tmpDir
    }

    public func scan() -> ScanReport {
        var items: [CleanupItem] = []
        var warnings: [String] = []

        items += scanUserCaches(warnings: &warnings)
        items += scanDotCaches()
        items += scanSystemCaches(warnings: &warnings)
        items += scanPackageTools()
        items += scanAIModels()
        items += scanVirtualization()
        items += scanContainerCaches(warnings: &warnings)
        items += scanLargeContainers()
        items += scanAppSupport()
        items += scanLogsAndTemp(warnings: &warnings)
        items += scanDeveloper(warnings: &warnings)
        items += scanApplications()
        items += scanLeftovers()
        items += scanBackups(warnings: &warnings)
        items += scanTrash()
        items += scanReferences(warnings: &warnings)

        items = items
            .filter { $0.bytes > 0 || $0.kind == .localSnapshots || $0.kind == .unavailableSimulators }
            .sorted { $0.bytes > $1.bytes }

        let cleanable = items.filter(\.isCleanable).reduce(Int64(0)) { $0 + $1.bytes }
        let gapNote = L10n.t("scan.gap_note", ByteFormat.string(cleanable))

        return ScanReport(
            items: items,
            disk: DiskInfo.summary(),
            warnings: warnings,
            gapNote: gapNote
        )
    }

    // MARK: - Caches

    private func scanUserCaches(warnings: inout [String]) -> [CleanupItem] {
        let root = home.appendingPathComponent("Library/Caches", isDirectory: true)
        return expandDirectory(
            root: root,
            section: .caches,
            risk: .safe,
            kind: .directoryContents,
            summary: L10n.t("scan.user_cache"),
            detail: "位置：~/Library/Caches",
            defaultSelected: true,
            warnings: &warnings
        )
    }

    private func scanDotCaches() -> [CleanupItem] {
        var items: [CleanupItem] = []
        let root = home.appendingPathComponent(".cache", isDirectory: true)
        guard FileOps.exists(root) else { return [] }

        let listing = Du.listing(of: root, depth: 1)
        for entry in Du.children(of: root, in: listing) where entry.bytes > 0 {
            let url = URL(fileURLWithPath: entry.path)
            let name = url.lastPathComponent
            let safe = ["huggingface", "uv", "pip", "torch", "puppeteer", "prisma", "yarn", "composer", "mesa_shader_cache"].contains(name)
            items.append(
                CleanupItem(
                    id: "dotcache-\(name)",
                    name: "~/.cache/\(name)",
                    summary: safe ? L10n.t("scan.tool_cache_safe") : L10n.t("scan.dot_cache"),
                    detail: url.path.replacingOccurrences(of: home.path, with: "~"),
                    section: .caches,
                    risk: safe ? .safe : .caution,
                    kind: .directoryContents,
                    urls: [url],
                    bytes: entry.bytes,
                    defaultSelected: safe && entry.bytes >= ScanTuning.bundleThreshold
                )
            )
        }
        return items
    }

    private func scanSystemCaches(warnings: inout [String]) -> [CleanupItem] {
        let root = URL(fileURLWithPath: "/Library/Caches", isDirectory: true)
        guard FileOps.exists(root) else { return [] }
        guard let bytes = Du.size(of: root), bytes > ScanTuning.bundleThreshold else { return [] }
        let listing = Du.listing(of: root, depth: 1)
        if listing.permissionDenied() {
            warnings.append(L10n.t("scan.warn_system_caches"))
        }
        return [
            CleanupItem(
                id: "system-caches",
                name: "系统级缓存 /Library/Caches",
                summary: L10n.t("scan.system_caches"),
                detail: "/Library/Caches",
                section: .caches,
                risk: .caution,
                kind: .directoryContents,
                urls: [root],
                bytes: bytes,
                defaultSelected: false
            )
        ]
    }

    private func scanContainerCaches(warnings: inout [String]) -> [CleanupItem] {
        let root = home.appendingPathComponent("Library/Containers", isDirectory: true)
        guard FileOps.exists(root) else { return [] }

        var results: [CleanupItem] = []
        var small: [BreakdownLine] = []
        var smallURLs: [URL] = []
        var smallBytes: Int64 = 0

        for container in FileOps.children(of: root) {
            let cache = container.appendingPathComponent("Data/Library/Caches", isDirectory: true)
            guard FileOps.exists(cache) else { continue }
            guard let bytes = Du.size(of: cache), bytes > 0 else { continue }
            let folder = container.lastPathComponent
            let name = AppNameResolver.displayName(forFolderName: folder)

            if bytes >= ScanTuning.bundleThreshold {
                results.append(
                    CleanupItem(
                        id: "container-cache-\(folder)",
                        name: "\(name) 缓存",
                        summary: L10n.t("scan.container_cache"),
                        detail: cache.path.replacingOccurrences(of: home.path, with: "~"),
                        section: .caches,
                        risk: .safe,
                        kind: .directoryContents,
                        urls: [cache],
                        bytes: bytes,
                        defaultSelected: true,
                        nameSource: .appData(folder)
                    )
                )
            } else {
                small.append(BreakdownLine(id: folder, name: name, bytes: bytes))
                smallURLs.append(cache)
                smallBytes += bytes
            }
        }

        if smallBytes > 0 {
            results.append(
                CleanupItem(
                    id: "container-cache-bundle",
                    name: "较小的沙盒缓存",
                    summary: L10n.t("scan.small_container_caches", ByteFormat.string(ScanTuning.bundleThreshold)),
                    detail: L10n.t("scan.bundle_count", small.count),
                    section: .caches,
                    risk: .safe,
                    kind: .directoryContents,
                    urls: smallURLs,
                    bytes: smallBytes,
                    defaultSelected: true,
                    breakdown: small.sorted { $0.bytes > $1.bytes },
                    isBundle: true
                )
            )
        }
        _ = warnings
        return results
    }

    // MARK: - Package tools

    private func scanPackageTools() -> [CleanupItem] {
        let specs: [(String, String, String, Risk, Bool)] = [
            ("npm-cache", ".npm", "npm 包缓存", .safe, true),
            ("pnpm-store", ".pnpm-store", "pnpm store", .safe, true),
            ("yarn-cache", ".yarn/cache", "Yarn 缓存", .safe, true),
            ("gradle-cache", ".gradle/caches", "Gradle 缓存", .safe, true),
            ("cargo-registry", ".cargo/registry/cache", "Cargo registry 缓存", .safe, true),
            ("pub-cache", ".pub-cache", "Dart/Flutter pub 缓存", .caution, false),
            ("brew-cache", "Library/Caches/Homebrew", "Homebrew 缓存", .safe, true),
            ("cocoapods-cache", "Library/Caches/CocoaPods", "CocoaPods 缓存", .safe, true),
            ("swiftpm-cache", "Library/Caches/org.swift.swiftpm", "SwiftPM 缓存", .safe, true),
            ("pip-cache", "Library/Caches/pip", "pip 缓存", .safe, true)
        ]

        var items: [CleanupItem] = []
        for (id, relative, title, risk, selected) in specs {
            let url = home.appendingPathComponent(relative, isDirectory: true)
            guard FileOps.exists(url), let bytes = Du.size(of: url), bytes > 0 else { continue }
            items.append(
                CleanupItem(
                    id: id,
                    name: title,
                    summary: L10n.t("scan.package_cache"),
                    detail: "~/\(relative)",
                    section: .packageTools,
                    risk: risk,
                    kind: .directoryContents,
                    urls: [url],
                    bytes: bytes,
                    defaultSelected: selected && bytes >= 20 * 1024 * 1024
                )
            )
        }
        return items
    }

    // MARK: - AI models

    private func scanAIModels() -> [CleanupItem] {
        let specs: [(String, String, String, Risk)] = [
            ("ollama-models", ".ollama", "Ollama 模型与数据", .caution),
            ("lmstudio-models", ".lmstudio/models", "LM Studio 模型", .caution),
            ("huggingface-hub", ".cache/huggingface", "Hugging Face 模型缓存", .safe),
            ("modelscope", ".cache/modelscope", "ModelScope 缓存", .safe)
        ]
        var items: [CleanupItem] = []
        for (id, relative, title, risk) in specs {
            let url = home.appendingPathComponent(relative, isDirectory: true)
            guard FileOps.exists(url), let bytes = Du.size(of: url), bytes > 0 else { continue }
            items.append(
                CleanupItem(
                    id: id,
                    name: title,
                    summary: risk == .safe ? L10n.t("scan.ai_safe") : L10n.t("scan.ai_caution"),
                    detail: "~/\(relative)",
                    section: .aiModels,
                    risk: risk,
                    kind: (id == "huggingface-hub" || id == "modelscope") ? .directoryContents : .removeItems,
                    urls: [url],
                    bytes: bytes,
                    defaultSelected: risk == .safe && bytes >= ScanTuning.bundleThreshold,
                    symbolOverride: "brain.head.profile"
                )
            )
        }
        return items
    }

    // MARK: - Virtualization

    private func scanVirtualization() -> [CleanupItem] {
        var items: [CleanupItem] = []
        let specs: [(String, String, String)] = [
            ("colima", ".colima", "Colima 虚拟机数据"),
            ("docker-home", ".docker", "Docker 配置与数据"),
            ("orbstack", ".orbstack", "OrbStack 数据")
        ]
        for (id, relative, title) in specs {
            let url = home.appendingPathComponent(relative, isDirectory: true)
            guard FileOps.exists(url), let bytes = Du.size(of: url), bytes > ScanTuning.bundleThreshold else { continue }
            items.append(
                CleanupItem(
                    id: id,
                    name: title,
                    summary: L10n.t("scan.vm_caution"),
                    detail: "~/\(relative)",
                    section: .virtualization,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [url],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        let dockerRaw = home.appendingPathComponent(
            "Library/Containers/com.docker.docker/Data/vms/0/data/Docker.raw"
        )
        if FileOps.exists(dockerRaw), let bytes = Du.size(of: dockerRaw), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "docker-raw",
                    name: "Docker Desktop 磁盘镜像",
                    summary: L10n.t("scan.docker_raw"),
                    detail: dockerRaw.path.replacingOccurrences(of: home.path, with: "~"),
                    section: .virtualization,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [dockerRaw],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }
        return items
    }

    // MARK: - Large containers / app support

    private func scanLargeContainers() -> [CleanupItem] {
        let root = home.appendingPathComponent("Library/Containers", isDirectory: true)
        guard FileOps.exists(root) else { return [] }
        let listing = Du.listing(of: root, depth: 1)
        var items: [CleanupItem] = []
        for entry in Du.children(of: root, in: listing) where entry.bytes >= ScanTuning.largeAppDataThreshold {
            let url = URL(fileURLWithPath: entry.path)
            let folder = url.lastPathComponent
            if folder.hasPrefix("com.apple.") { continue }
            let name = AppNameResolver.displayName(forFolderName: folder)
            items.append(
                CleanupItem(
                    id: "container-data-\(folder)",
                    name: "\(name) 沙盒数据",
                    summary: L10n.t("scan.container_data"),
                    detail: url.path.replacingOccurrences(of: home.path, with: "~"),
                    section: .containers,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [url],
                    bytes: entry.bytes,
                    defaultSelected: false,
                    bundleIdentifier: folder
                )
            )
        }
        return items
    }

    private func scanAppSupport() -> [CleanupItem] {
        let root = home.appendingPathComponent("Library/Application Support", isDirectory: true)
        guard FileOps.exists(root) else { return [] }
        let listing = Du.listing(of: root, depth: 1)
        var items: [CleanupItem] = []
        let skipPrefixes = ["com.apple.", "Apple", "iCloud", "CallHistory", "Knowledge", "CloudDocs"]
        for entry in Du.children(of: root, in: listing) where entry.bytes >= ScanTuning.largeAppDataThreshold {
            let url = URL(fileURLWithPath: entry.path)
            let folder = url.lastPathComponent
            if skipPrefixes.contains(where: { folder.hasPrefix($0) || folder == $0 }) { continue }
            items.append(
                CleanupItem(
                    id: "appsupport-\(folder)",
                    name: "\(folder) 应用数据",
                    summary: L10n.t("scan.app_support"),
                    detail: url.path.replacingOccurrences(of: home.path, with: "~"),
                    section: .appData,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [url],
                    bytes: entry.bytes,
                    defaultSelected: false
                )
            )
        }
        return items
    }

    // MARK: - Logs & Temp

    private func scanLogsAndTemp(warnings: inout [String]) -> [CleanupItem] {
        var items: [CleanupItem] = []
        let logs = home.appendingPathComponent("Library/Logs", isDirectory: true)
        items += expandDirectory(
            root: logs,
            section: .logsAndTemp,
            risk: .safe,
            kind: .directoryContents,
            summary: L10n.t("scan.user_logs"),
            detail: "位置：~/Library/Logs",
            defaultSelected: true,
            warnings: &warnings,
            idPrefix: "logs"
        )

        if FileOps.exists(tmpDir), let bytes = Du.size(of: tmpDir), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "tmpdir",
                    name: "临时文件",
                    summary: L10n.t("scan.temp"),
                    detail: tmpDir.path,
                    section: .logsAndTemp,
                    risk: .caution,
                    kind: .directoryContents,
                    urls: [tmpDir],
                    bytes: bytes,
                    defaultSelected: false,
                    symbolOverride: "clock"
                )
            )
        }

        let varFolders = URL(fileURLWithPath: "/private/var/folders", isDirectory: true)
        if FileOps.exists(varFolders), let bytes = Du.size(of: varFolders), bytes > ScanTuning.referenceThreshold {
            items.append(
                CleanupItem(
                    id: "var-folders",
                    name: "系统临时目录 /var/folders",
                    summary: L10n.t("scan.var_folders"),
                    detail: "/private/var/folders",
                    section: .logsAndTemp,
                    risk: .caution,
                    kind: .infoOnly,
                    urls: [varFolders],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }
        return items
    }

    // MARK: - Developer

    private func scanDeveloper(warnings: inout [String]) -> [CleanupItem] {
        var items: [CleanupItem] = []
        let xcode = home.appendingPathComponent("Library/Developer/Xcode", isDirectory: true)

        let derived = xcode.appendingPathComponent("DerivedData", isDirectory: true)
        if FileOps.exists(derived), let bytes = Du.size(of: derived), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "xcode-deriveddata",
                    name: "Xcode DerivedData",
                    summary: L10n.t("scan.derived"),
                    detail: "~/Library/Developer/Xcode/DerivedData",
                    section: .developer,
                    risk: .safe,
                    kind: .directoryContents,
                    urls: [derived],
                    bytes: bytes,
                    defaultSelected: true,
                    symbolOverride: "hammer.fill"
                )
            )
        }

        let archives = xcode.appendingPathComponent("Archives", isDirectory: true)
        if FileOps.exists(archives), let bytes = Du.size(of: archives), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "xcode-archives",
                    name: "Xcode Archives",
                    summary: L10n.t("scan.archives"),
                    detail: "~/Library/Developer/Xcode/Archives",
                    section: .developer,
                    risk: .caution,
                    kind: .directoryContents,
                    urls: [archives],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        for name in ["iOS DeviceSupport", "watchOS DeviceSupport", "tvOS DeviceSupport"] {
            let url = xcode.appendingPathComponent(name, isDirectory: true)
            if FileOps.exists(url), let bytes = Du.size(of: url), bytes > 0 {
                items.append(
                    CleanupItem(
                        id: "xcode-\(name)",
                        name: name,
                        summary: L10n.t("scan.device_support"),
                        detail: "~/Library/Developer/Xcode/\(name)",
                        section: .developer,
                        risk: .safe,
                        kind: .directoryContents,
                        urls: [url],
                        bytes: bytes,
                        defaultSelected: false
                    )
                )
            }
        }

        let coreSim = home.appendingPathComponent("Library/Developer/CoreSimulator", isDirectory: true)
        if FileOps.exists(coreSim) {
            let caches = coreSim.appendingPathComponent("Caches", isDirectory: true)
            if FileOps.exists(caches), let bytes = Du.size(of: caches), bytes > 0 {
                items.append(
                    CleanupItem(
                        id: "simulator-caches",
                        name: "模拟器缓存",
                        summary: L10n.t("scan.sim_cache"),
                        detail: "~/Library/Developer/CoreSimulator/Caches",
                        section: .developer,
                        risk: .safe,
                        kind: .directoryContents,
                        urls: [caches],
                        bytes: bytes,
                        defaultSelected: true
                    )
                )
            }
            let devices = coreSim.appendingPathComponent("Devices", isDirectory: true)
            if FileOps.exists(devices), let bytes = Du.size(of: devices), bytes > ScanTuning.bundleThreshold {
                items.append(
                    CleanupItem(
                        id: "simulator-unavailable",
                        name: "不可用模拟器数据",
                        summary: L10n.t("scan.sim_unavailable"),
                        detail: "~/Library/Developer/CoreSimulator/Devices",
                        section: .developer,
                        risk: .caution,
                        kind: .unavailableSimulators,
                        urls: [devices],
                        bytes: bytes,
                        defaultSelected: false,
                        countText: L10n.t("scan.sim_unavailable_count")
                    )
                )
            }
        }

        let androidSDK = home.appendingPathComponent("Library/Android/sdk", isDirectory: true)
        if FileOps.exists(androidSDK), let bytes = Du.size(of: androidSDK), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "android-sdk",
                    name: "Android SDK",
                    summary: L10n.t("scan.android_sdk"),
                    detail: "~/Library/Android/sdk",
                    section: .developer,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [androidSDK],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        let androidHome = home.appendingPathComponent(".android", isDirectory: true)
        if FileOps.exists(androidHome), let bytes = Du.size(of: androidHome), bytes > ScanTuning.bundleThreshold {
            items.append(
                CleanupItem(
                    id: "android-home",
                    name: "Android 用户数据 (.android)",
                    summary: L10n.t("scan.android_home"),
                    detail: "~/.android",
                    section: .developer,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [androidHome],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        let rustup = home.appendingPathComponent(".rustup", isDirectory: true)
        if FileOps.exists(rustup), let bytes = Du.size(of: rustup), bytes > ScanTuning.bundleThreshold {
            items.append(
                CleanupItem(
                    id: "rustup",
                    name: "Rustup 工具链",
                    summary: L10n.t("scan.rustup"),
                    detail: "~/.rustup",
                    section: .developer,
                    risk: .caution,
                    kind: .removeItems,
                    urls: [rustup],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        _ = warnings
        return items
    }

    // MARK: - Applications & leftovers

    private func scanApplications() -> [CleanupItem] {
        AppInventory.installedApps().compactMap { app in
            guard app.bytes > 0 else { return nil }
            let leftovers = AppInventory.leftovers(
                for: app.bundleIdentifier,
                appName: app.url.deletingPathExtension().lastPathComponent,
                home: home
            )
            let sizeMap = Dictionary(
                uniqueKeysWithValues: Du.sizes(of: leftovers).entries.map {
                    (standardized(URL(fileURLWithPath: $0.path)), $0.bytes)
                }
            )
            let leftoverBytes = sizeMap.values.reduce(Int64(0), +)
            let breakdown = leftovers.compactMap { url -> BreakdownLine? in
                let bytes = sizeMap[standardized(url)] ?? 0
                guard bytes > 0 else { return nil }
                return BreakdownLine(
                    id: url.path,
                    name: url.path.replacingOccurrences(of: home.path, with: "~"),
                    bytes: bytes
                )
            }.sorted { $0.bytes > $1.bytes }

            let summary: String
            if app.isProtected {
                summary = L10n.t("scan.app_protected")
            } else if leftoverBytes > 0 {
                summary = L10n.t("scan.app_with_leftovers", ByteFormat.string(leftoverBytes))
            } else {
                summary = L10n.t("scan.app_uninstall")
            }
            return CleanupItem(
                id: "app-\(app.url.lastPathComponent)",
                name: app.name,
                summary: summary,
                detail: app.url.path,
                section: .applications,
                risk: app.isProtected ? .info : .caution,
                kind: app.isProtected ? .infoOnly : .uninstallApp,
                urls: [app.url] + leftovers,
                bytes: app.bytes + leftoverBytes,
                defaultSelected: false,
                breakdown: breakdown,
                countText: leftovers.isEmpty ? nil : L10n.t("scan.leftover_count", leftovers.count),
                bundleIdentifier: app.bundleIdentifier
            )
        }
    }

    private func scanLeftovers() -> [CleanupItem] {
        AppInventory.orphanLeftovers(home: home).map { orphan in
            let sizeMap = Dictionary(
                uniqueKeysWithValues: Du.sizes(of: orphan.urls).entries.map {
                    (standardized(URL(fileURLWithPath: $0.path)), $0.bytes)
                }
            )
            let breakdown = orphan.urls.compactMap { url -> BreakdownLine? in
                let bytes = sizeMap[standardized(url)] ?? 0
                guard bytes > 0 else { return nil }
                return BreakdownLine(
                    id: url.path,
                    name: url.path.replacingOccurrences(of: home.path, with: "~"),
                    bytes: bytes
                )
            }.sorted { $0.bytes > $1.bytes }

            return CleanupItem(
                id: "leftover-\(orphan.bundleID ?? orphan.name)",
                name: "\(orphan.name) 残余",
                summary: L10n.t("scan.leftover"),
                detail: orphan.urls.map { $0.path.replacingOccurrences(of: home.path, with: "~") }.joined(separator: "\n"),
                section: .leftovers,
                risk: .caution,
                kind: .removeItems,
                urls: orphan.urls,
                bytes: orphan.bytes,
                defaultSelected: false,
                breakdown: breakdown,
                bundleIdentifier: orphan.bundleID
            )
        }
    }

    // MARK: - Backups / Trash / Reference

    private func scanBackups(warnings: inout [String]) -> [CleanupItem] {
        var items: [CleanupItem] = []
        let dates = SnapshotService.listLocalDates()
        if !dates.isEmpty {
            items.append(
                CleanupItem(
                    id: "local-snapshots",
                    name: "本地 Time Machine 快照",
                    summary: L10n.t("scan.snapshots"),
                    detail: "使用 tmutil deletelocalsnapshots /",
                    section: .backups,
                    risk: .caution,
                    kind: .localSnapshots,
                    urls: [],
                    bytes: 0,
                    defaultSelected: false,
                    countText: L10n.t("scan.snapshot_count", dates.count),
                    snapshotDates: dates
                )
            )
        }

        let mobileBackups = home.appendingPathComponent(
            "Library/Application Support/MobileSync/Backup",
            isDirectory: true
        )
        if FileOps.exists(mobileBackups), let bytes = Du.size(of: mobileBackups), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "ios-backups",
                    name: "iOS 本地备份",
                    summary: L10n.t("scan.ios_backup"),
                    detail: "~/Library/Application Support/MobileSync/Backup",
                    section: .backups,
                    risk: .caution,
                    kind: .directoryContents,
                    urls: [mobileBackups],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }
        _ = warnings
        return items
    }

    private func scanTrash() -> [CleanupItem] {
        let trash = home.appendingPathComponent(".Trash", isDirectory: true)
        guard FileOps.exists(trash), let bytes = Du.size(of: trash), bytes > 0 else { return [] }
        return [
            CleanupItem(
                id: "trash",
                name: "废纸篓",
                summary: L10n.t("scan.trash"),
                detail: "~/.Trash",
                section: .trash,
                risk: .caution,
                kind: .directoryContents,
                urls: [trash],
                bytes: bytes,
                defaultSelected: false
            )
        ]
    }

    private func scanReferences(warnings: inout [String]) -> [CleanupItem] {
        var items: [CleanupItem] = []

        let shared = URL(fileURLWithPath: "/Users/Shared", isDirectory: true)
        if FileOps.exists(shared) {
            let listing = Du.listing(of: shared, depth: 1)
            for entry in Du.children(of: shared, in: listing) where entry.bytes >= ScanTuning.referenceThreshold {
                let url = URL(fileURLWithPath: entry.path)
                items.append(
                    CleanupItem(
                        id: "shared-\(url.lastPathComponent)",
                        name: "Shared · \(url.lastPathComponent)",
                        summary: L10n.t("scan.shared"),
                        detail: url.path,
                        section: .reference,
                        risk: .caution,
                        kind: .removeItems,
                        urls: [url],
                        bytes: entry.bytes,
                        defaultSelected: false
                    )
                )
            }
        }

        let vm = URL(fileURLWithPath: "/private/var/vm", isDirectory: true)
        if FileOps.exists(vm), let bytes = Du.size(of: vm), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "ref-vm",
                    name: "虚拟内存 / 休眠文件",
                    summary: L10n.t("scan.vm_files"),
                    detail: "/private/var/vm",
                    section: .reference,
                    risk: .info,
                    kind: .infoOnly,
                    urls: [vm],
                    bytes: bytes,
                    defaultSelected: false
                )
            )
        }

        let disk = DiskInfo.summary()
        if disk.purgeableBytes > ScanTuning.infoRemainderThreshold {
            items.append(
                CleanupItem(
                    id: "ref-purgeable",
                    name: "系统可清除空间（估算）",
                    summary: L10n.t("scan.purgeable"),
                    detail: "来自卷容量 API",
                    section: .reference,
                    risk: .info,
                    kind: .infoOnly,
                    urls: [],
                    bytes: disk.purgeableBytes,
                    defaultSelected: false
                )
            )
        }

        // Other users estimate from Storage category can't be measured precisely;
        // show home siblings if accessible.
        let users = URL(fileURLWithPath: "/Users", isDirectory: true)
        if let children = try? FileManager.default.contentsOfDirectory(at: users, includingPropertiesForKeys: nil) {
            for userDir in children {
                let name = userDir.lastPathComponent
                guard name != home.lastPathComponent, name != "Shared", name != "Guest", !name.hasPrefix(".") else {
                    continue
                }
                if let bytes = Du.size(of: userDir), bytes > ScanTuning.referenceThreshold {
                    items.append(
                        CleanupItem(
                            id: "ref-user-\(name)",
                            name: "其他用户：\(name)",
                            summary: L10n.t("scan.other_user"),
                            detail: userDir.path,
                            section: .reference,
                            risk: .info,
                            kind: .infoOnly,
                            urls: [userDir],
                            bytes: bytes,
                            defaultSelected: false
                        )
                    )
                }
            }
        }

        _ = warnings
        return items
    }

    // MARK: - Helpers

    private func expandDirectory(
        root: URL,
        section: CleanupSection,
        risk: Risk,
        kind: ItemKind,
        summary: String,
        detail: String,
        defaultSelected: Bool,
        warnings: inout [String],
        idPrefix: String? = nil
    ) -> [CleanupItem] {
        guard FileOps.exists(root) else { return [] }
        let listing = Du.listing(of: root, depth: 1)
        if listing.permissionDenied() {
            warnings.append(L10n.t("scan.warn_permission", root.path))
        }

        let children = Du.children(of: root, in: listing)
        var results: [CleanupItem] = []
        var small: [BreakdownLine] = []
        var smallURLs: [URL] = []
        var smallBytes: Int64 = 0
        let prefix = idPrefix ?? section.rawValue

        for entry in children where entry.bytes > 0 {
            let url = URL(fileURLWithPath: entry.path)
            let folder = url.lastPathComponent
            let name = AppNameResolver.displayName(forFolderName: folder)

            if entry.bytes >= ScanTuning.bundleThreshold {
                results.append(
                    CleanupItem(
                        id: "\(prefix)-\(folder)",
                        name: name,
                        summary: summary,
                        detail: url.path.replacingOccurrences(of: home.path, with: "~"),
                        section: section,
                        risk: risk,
                        kind: kind,
                        urls: [url],
                        bytes: entry.bytes,
                        defaultSelected: defaultSelected,
                        nameSource: .cacheFolder(folder)
                    )
                )
            } else {
                small.append(BreakdownLine(id: folder, name: name, bytes: entry.bytes))
                smallURLs.append(url)
                smallBytes += entry.bytes
            }
        }

        if smallBytes > 0 {
            results.append(
                CleanupItem(
                    id: "\(prefix)-bundle",
                    name: section.bundleTitle,
                    summary: L10n.t("scan.small_merge", ByteFormat.string(ScanTuning.bundleThreshold)),
                    detail: detail,
                    section: section,
                    risk: risk,
                    kind: kind,
                    urls: smallURLs,
                    bytes: smallBytes,
                    defaultSelected: defaultSelected,
                    breakdown: small.sorted { $0.bytes > $1.bytes },
                    isBundle: true
                )
            )
        }

        return results
    }
}
