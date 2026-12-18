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

        items += scanPackageTools()
        items += scanAIModels()
        items += scanEditorCaches()
        items += scanUserCaches(warnings: &warnings)
        items += scanDotCaches()
        items += scanSystemCaches(warnings: &warnings)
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

        items = deduplicated(items)
            .filter { $0.bytes > 0 || $0.kind == .localSnapshots || $0.kind == .unavailableSimulators }
            .sorted { $0.bytes > $1.bytes }

        let cleanable = items.filter(\.isCleanable).reduce(Int64(0)) { $0 + $1.bytes }
        let gapNote = L10n.t("scan.gap_note", ByteFormat.string(cleanable))
        let systemDataNote = L10n.t("scan.system_data_note")

        return ScanReport(
            items: items,
            disk: DiskInfo.summary(),
            warnings: warnings,
            gapNote: gapNote,
            systemDataNote: systemDataNote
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
            detail: L10n.t("detail.user_caches"),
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
            if ["huggingface", "modelscope"].contains(name) { continue }
            let safe = ["uv", "pip", "torch", "puppeteer", "prisma", "yarn", "composer", "mesa_shader_cache"].contains(name)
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
                name: L10n.t("item.system_caches"),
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
                        name: L10n.t("item.named_cache", name),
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
                    name: L10n.t("item.small_sandbox_caches"),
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
            ("npm-cache", ".npm", L10n.t("item.npm"), .safe, true),
            ("pnpm-store", ".pnpm-store", L10n.t("item.pnpm"), .safe, true),
            ("yarn-cache", ".yarn/cache", L10n.t("item.yarn"), .safe, true),
            ("gradle-cache", ".gradle/caches", L10n.t("item.gradle"), .safe, true),
            ("cargo-registry", ".cargo/registry/cache", L10n.t("item.cargo"), .safe, true),
            ("pub-cache", ".pub-cache", L10n.t("item.pub"), .caution, false),
            ("brew-cache", "Library/Caches/Homebrew", L10n.t("item.brew"), .safe, true),
            ("cocoapods-cache", "Library/Caches/CocoaPods", L10n.t("item.cocoapods"), .safe, true),
            ("swiftpm-cache", "Library/Caches/org.swift.swiftpm", L10n.t("item.swiftpm"), .safe, true),
            ("pip-cache", "Library/Caches/pip", L10n.t("item.pip"), .safe, true)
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
            ("ollama-models", ".ollama", L10n.t("item.ollama"), .caution),
            ("lmstudio-models", ".lmstudio/models", L10n.t("item.lmstudio"), .caution),
            ("huggingface-hub", ".cache/huggingface", L10n.t("item.huggingface"), .safe),
            ("modelscope", ".cache/modelscope", L10n.t("item.modelscope"), .safe)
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
            ("colima", ".colima", L10n.t("item.colima")),
            ("docker-home", ".docker", L10n.t("item.docker_home")),
            ("orbstack", ".orbstack", L10n.t("item.orbstack"))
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
                    name: L10n.t("item.docker_raw"),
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
                    name: L10n.t("item.sandbox_data", name),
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
        let splitEditors: Set<String> = ["Cursor", "Code"]
        for entry in Du.children(of: root, in: listing) where entry.bytes >= ScanTuning.largeAppDataThreshold {
            let url = URL(fileURLWithPath: entry.path)
            let folder = url.lastPathComponent
            if skipPrefixes.contains(where: { folder.hasPrefix($0) || folder == $0 }) { continue }
            if splitEditors.contains(folder) { continue }
            items.append(
                CleanupItem(
                    id: "appsupport-\(folder)",
                    name: L10n.t("item.app_data", folder),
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
            detail: L10n.t("detail.user_logs"),
            defaultSelected: true,
            warnings: &warnings,
            idPrefix: "logs"
        )

        if FileOps.exists(tmpDir), let bytes = Du.size(of: tmpDir), bytes > 0 {
            items.append(
                CleanupItem(
                    id: "tmpdir",
                    name: L10n.t("item.temp"),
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
                    name: L10n.t("item.var_folders"),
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
                        name: L10n.t("item.sim_cache"),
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
                        name: L10n.t("item.sim_unavailable"),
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
                    name: L10n.t("item.android_sdk"),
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
                    name: L10n.t("item.android_home"),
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
                    name: L10n.t("item.rustup"),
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

        let systemSimCaches = URL(fileURLWithPath: "/Library/Developer/CoreSimulator/Caches", isDirectory: true)
        if FileOps.exists(systemSimCaches), let bytes = Du.size(of: systemSimCaches), bytes > ScanTuning.bundleThreshold {
            items.append(
                CleanupItem(
                    id: "system-simulator-dyld-cache",
                    name: L10n.t("item.sim_dyld"),
                    summary: L10n.t("scan.sim_dyld"),
                    detail: "/Library/Developer/CoreSimulator/Caches",
                    section: .developer,
                    risk: .caution,
                    kind: .directoryContents,
                    urls: [systemSimCaches],
                    bytes: bytes,
                    defaultSelected: false,
                    symbolOverride: "internaldrive"
                )
            )
        }

        _ = warnings
        return items
    }

    // MARK: - Editor caches / bloated databases

    private func scanEditorCaches() -> [CleanupItem] {
        var items: [CleanupItem] = []
        let editors: [(String, String)] = [
            ("Cursor", "Library/Application Support/Cursor"),
            ("Code", "Library/Application Support/Code")
        ]
        let cacheFolders = [
            "Cache", "Code Cache", "GPUCache", "CachedData", "CachedExtensionVSIXs",
            "CachedProfilesData", "DawnGraphiteCache", "DawnWebGPUCache", "logs"
        ]

        for (appName, relative) in editors {
            let root = home.appendingPathComponent(relative, isDirectory: true)
            guard FileOps.exists(root) else { continue }

            var cacheURLs: [URL] = []
            var cacheBytes: Int64 = 0
            var breakdown: [BreakdownLine] = []
            for folder in cacheFolders {
                let url = root.appendingPathComponent(folder, isDirectory: true)
                guard FileOps.exists(url), let bytes = Du.size(of: url), bytes > 0 else { continue }
                cacheURLs.append(url)
                cacheBytes += bytes
                breakdown.append(BreakdownLine(id: url.path, name: folder, bytes: bytes))
            }
            if cacheBytes > 0 {
                items.append(
                    CleanupItem(
                        id: "editor-cache-\(appName)",
                        name: L10n.t("item.editor_cache", appName),
                        summary: L10n.t("scan.editor_cache"),
                        detail: "~/\(relative)",
                        section: .caches,
                        risk: .safe,
                        kind: .directoryContents,
                        urls: cacheURLs,
                        bytes: cacheBytes,
                        defaultSelected: cacheBytes >= 20 * 1024 * 1024,
                        breakdown: breakdown.sorted { $0.bytes > $1.bytes }
                    )
                )
            }

            let db = root.appendingPathComponent("User/globalStorage/state.vscdb")
            if FileOps.exists(db), let bytes = Du.size(of: db), bytes >= 1024 * 1024 * 1024 {
                items.append(
                    CleanupItem(
                        id: "editor-db-\(appName)",
                        name: L10n.t("item.editor_db", appName),
                        summary: L10n.t("scan.editor_db"),
                        detail: db.path.replacingOccurrences(of: home.path, with: "~"),
                        section: .appData,
                        risk: .caution,
                        kind: .removeItems,
                        urls: [db],
                        bytes: bytes,
                        defaultSelected: false
                    )
                )
            }

            let backup = root.appendingPathComponent("User/globalStorage/state.vscdb.backup")
            if FileOps.exists(backup), let bytes = Du.size(of: backup), bytes > 20 * 1024 * 1024 {
                items.append(
                    CleanupItem(
                        id: "editor-db-backup-\(appName)",
                        name: L10n.t("item.editor_db_backup", appName),
                        summary: L10n.t("scan.editor_db_backup"),
                        detail: backup.path.replacingOccurrences(of: home.path, with: "~"),
                        section: .appData,
                        risk: .caution,
                        kind: .removeItems,
                        urls: [backup],
                        bytes: bytes,
                        defaultSelected: false
                    )
                )
            }
        }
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
                id: "app-\(standardized(app.url))",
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
                name: L10n.t("item.leftover", orphan.name),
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
                    name: L10n.t("item.snapshots"),
                    summary: L10n.t("scan.snapshots"),
                    detail: L10n.t("detail.snapshots"),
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
                    name: L10n.t("item.ios_backup"),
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
                name: L10n.t("item.trash"),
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
                        name: L10n.t("item.shared", url.lastPathComponent),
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
                    name: L10n.t("item.vm"),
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
                    name: L10n.t("item.purgeable"),
                    summary: L10n.t("scan.purgeable"),
                    detail: L10n.t("detail.purgeable"),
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
                            name: L10n.t("item.other_user", name),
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

    private func deduplicated(_ items: [CleanupItem]) -> [CleanupItem] {
        var claimed = Set<String>()
        var result: [CleanupItem] = []

        for item in items {
            if item.urls.isEmpty {
                result.append(item)
                continue
            }

            let paths = item.urls.map { standardized($0) }
            if paths.contains(where: { path in
                claimed.contains(path) || claimed.contains(where: { path.hasPrefix($0 + "/") || $0.hasPrefix(path + "/") })
            }) {
                let remaining = item.urls.filter { url in
                    let path = standardized(url)
                    return !claimed.contains(path) && !claimed.contains(where: { path.hasPrefix($0 + "/") || $0.hasPrefix(path + "/") })
                }
                guard !remaining.isEmpty else { continue }
                var trimmed = item
                trimmed.urls = remaining
                trimmed.bytes = Du.sizes(of: remaining).entries.reduce(0) { $0 + $1.bytes }
                guard trimmed.bytes > 0 else { continue }
                remaining.forEach { claimed.insert(standardized($0)) }
                result.append(trimmed)
                continue
            }

            paths.forEach { claimed.insert($0) }
            result.append(item)
        }
        return result
    }
}
