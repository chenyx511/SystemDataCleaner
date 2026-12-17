import AppKit
import Foundation

public struct InstalledApp: Identifiable, Sendable, Equatable {
    public var id: String { url.path }
    public var name: String
    public var bundleIdentifier: String?
    public var url: URL
    public var bytes: Int64
    public var isProtected: Bool

    public init(name: String, bundleIdentifier: String?, url: URL, bytes: Int64, isProtected: Bool) {
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.url = url
        self.bytes = bytes
        self.isProtected = isProtected
    }
}

public enum AppInventory {
    private static let protectedBundleIDs: Set<String> = [
        "com.apple.finder",
        "com.apple.systempreferences",
        "com.apple.Safari",
        "com.apple.Terminal"
    ]

    private static let alwaysProtectedNames: Set<String> = [
        "Finder.app", "System Settings.app", "系统设置.app", "Safari.app"
    ]

    public static func installedApps() -> [InstalledApp] {
        let roots = [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true)
        ]

        var apps: [InstalledApp] = []
        for root in roots where FileOps.exists(root) {
            for url in FileOps.children(of: root) where url.pathExtension == "app" {
                let bundle = Bundle(url: url)
                let name = (bundle?.object(forInfoDictionaryKey: "CFBundleName") as? String)
                    ?? url.deletingPathExtension().lastPathComponent
                let bid = bundle?.bundleIdentifier
                let bytes = Du.size(of: url) ?? 0
                let protected = isProtected(name: url.lastPathComponent, bundleID: bid, url: url)
                apps.append(
                    InstalledApp(
                        name: name,
                        bundleIdentifier: bid,
                        url: url,
                        bytes: bytes,
                        isProtected: protected
                    )
                )
            }
        }
        return apps.sorted { $0.bytes > $1.bytes }
    }

    public static func installedBundleIDs() -> Set<String> {
        var ids = Set<String>()
        let searchRoots = [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            URL(fileURLWithPath: "/System/Applications", isDirectory: true),
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true)
        ]
        for root in searchRoots where FileOps.exists(root) {
            collectBundleIDs(in: root, into: &ids, depth: 0)
        }
        return ids
    }

    public static func installedAppNames() -> Set<String> {
        Set(installedApps().map { $0.name.lowercased() })
            .union(Set(installedApps().map { $0.url.deletingPathExtension().lastPathComponent.lowercased() }))
    }

    public static func leftovers(for bundleID: String?, appName: String, home: URL) -> [URL] {
        var urls: [URL] = []
        let fm = FileManager.default

        if let bundleID, !bundleID.isEmpty {
            let candidates = [
                home.appendingPathComponent("Library/Caches/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Containers/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Group Containers/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Application Support/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Logs/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Saved Application State/\(bundleID).savedState", isDirectory: true),
                home.appendingPathComponent("Library/WebKit/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/HTTPStorages/\(bundleID)", isDirectory: true),
                home.appendingPathComponent("Library/Preferences/\(bundleID).plist"),
                home.appendingPathComponent("Library/Preferences/\(bundleID).plist.lockfile")
            ]
            urls.append(contentsOf: candidates.filter { fm.fileExists(atPath: $0.path) })

            // Group containers often use group.<bundle>
            let groups = home.appendingPathComponent("Library/Group Containers", isDirectory: true)
            if FileOps.exists(groups) {
                for child in FileOps.children(of: groups) {
                    let name = child.lastPathComponent
                    if name == bundleID || name.hasSuffix(".\(bundleID)") || name.contains(bundleID) {
                        urls.append(child)
                    }
                }
            }
        }

        let supportName = home.appendingPathComponent("Library/Application Support/\(appName)", isDirectory: true)
        if fm.fileExists(atPath: supportName.path) {
            urls.append(supportName)
        }

        // Deduplicate
        var seen = Set<String>()
        return urls.filter { seen.insert(standardized($0)).inserted }
    }

    public static func orphanLeftovers(home: URL) -> [(name: String, bundleID: String?, urls: [URL], bytes: Int64)] {
        let installed = installedBundleIDs()
        let installedNames = installedAppNames()
        var groups: [String: (name: String, bundleID: String?, urls: [URL])] = [:]

        func add(key: String, name: String, bundleID: String?, url: URL) {
            var entry = groups[key] ?? (name: name, bundleID: bundleID, urls: [])
            if !entry.urls.contains(where: { standardized($0) == standardized(url) }) {
                entry.urls.append(url)
            }
            if entry.bundleID == nil { entry.bundleID = bundleID }
            groups[key] = entry
        }

        let containerRoots = [
            ("Caches", home.appendingPathComponent("Library/Caches", isDirectory: true)),
            ("Containers", home.appendingPathComponent("Library/Containers", isDirectory: true)),
            ("Application Support", home.appendingPathComponent("Library/Application Support", isDirectory: true)),
            ("Logs", home.appendingPathComponent("Library/Logs", isDirectory: true)),
            ("Saved Application State", home.appendingPathComponent("Library/Saved Application State", isDirectory: true)),
            ("HTTPStorages", home.appendingPathComponent("Library/HTTPStorages", isDirectory: true)),
            ("WebKit", home.appendingPathComponent("Library/WebKit", isDirectory: true))
        ]

        for (_, root) in containerRoots where FileOps.exists(root) {
            for child in FileOps.children(of: root) {
                let folder = child.lastPathComponent
                    .replacingOccurrences(of: ".savedState", with: "")
                if folder.hasPrefix("."), folder != ".Trash" { continue }
                if isAppleSystemFolder(folder) { continue }

                if looksLikeBundleID(folder) {
                    if installed.contains(folder) { continue }
                    // group containers
                    if folder.hasPrefix("group."), installed.contains(String(folder.dropFirst(6))) { continue }
                    let name = AppNameResolver.displayName(forFolderName: folder)
                    add(key: folder, name: name, bundleID: folder, url: child)
                } else {
                    // Application Support named folders
                    if root.lastPathComponent == "Application Support" {
                        if installedNames.contains(folder.lowercased()) { continue }
                        if appleSupportAllowlist.contains(folder) { continue }
                        add(key: "as-\(folder)", name: folder, bundleID: nil, url: child)
                    }
                }
            }
        }

        // Preferences plists
        let prefs = home.appendingPathComponent("Library/Preferences", isDirectory: true)
        if FileOps.exists(prefs) {
            let plists = (try? FileManager.default.contentsOfDirectory(at: prefs, includingPropertiesForKeys: nil)) ?? []
            for plist in plists where plist.pathExtension == "plist" {
                let bid = plist.deletingPathExtension().lastPathComponent
                guard looksLikeBundleID(bid), !installed.contains(bid), !isAppleSystemFolder(bid) else { continue }
                add(key: bid, name: AppNameResolver.displayName(forFolderName: bid), bundleID: bid, url: plist)
            }
        }

        var result: [(name: String, bundleID: String?, urls: [URL], bytes: Int64)] = []
        for (_, entry) in groups {
            let listing = Du.sizes(of: entry.urls)
            let bytes = listing.entries.reduce(Int64(0)) { $0 + $1.bytes }
            guard bytes >= 5 * 1024 * 1024 else { continue }
            result.append((entry.name, entry.bundleID, entry.urls, bytes))
        }
        return result.sorted { $0.bytes > $1.bytes }
    }

    private static func collectBundleIDs(in directory: URL, into set: inout Set<String>, depth: Int) {
        guard depth < 3 else { return }
        for url in FileOps.children(of: directory) {
            if url.pathExtension == "app" {
                if let bid = Bundle(url: url)?.bundleIdentifier {
                    set.insert(bid)
                }
            } else if FileOps.isDirectory(url) {
                // e.g. /Applications/Utilities
                collectBundleIDs(in: url, into: &set, depth: depth + 1)
            }
        }
    }

    private static func isProtected(name: String, bundleID: String?, url: URL) -> Bool {
        if alwaysProtectedNames.contains(name) { return true }
        if url.path.hasPrefix("/System/") { return true }
        if let bundleID, protectedBundleIDs.contains(bundleID) { return true }
        return false
    }

    private static func looksLikeBundleID(_ value: String) -> Bool {
        value.contains(".") && !value.hasSuffix(".app")
    }

    private static func isAppleSystemFolder(_ name: String) -> Bool {
        name.hasPrefix("com.apple.") || name.hasPrefix("group.com.apple.")
    }

    private static let appleSupportAllowlist: Set<String> = [
        "AddressBook", "iCloud", "CallHistoryDB", "CallHistoryTransactions",
        "Knowledge", "com.apple.sharedfilelist", "CloudDocs", "FileProvider",
        "Network", "SyncServices", "CrashReporter"
    ]
}
