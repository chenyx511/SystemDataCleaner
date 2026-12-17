import AppKit
import Foundation

enum AppNameResolver {
    static func displayName(forFolderName name: String) -> String {
        if let bundleID = bundleID(from: name),
           let appName = applicationName(forBundleID: bundleID) {
            return appName
        }
        if name.hasPrefix("com.") || name.hasPrefix("org.") || name.hasPrefix("net.") {
            return prettyBundleID(name)
        }
        return name
    }

    static func bundleID(from folderName: String) -> String? {
        let base = folderName
            .replacingOccurrences(of: ".SavedState", with: "")
            .replacingOccurrences(of: ".group", with: "")
        if base.contains(".") { return base }
        return nil
    }

    static func applicationName(forBundleID bundleID: String) -> String? {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID),
           let name = Bundle(url: url)?.object(forInfoDictionaryKey: "CFBundleName") as? String,
           !name.isEmpty {
            return name
        }
        return prettyBundleID(bundleID)
    }

    private static func prettyBundleID(_ id: String) -> String {
        let parts = id.split(separator: ".")
        guard let last = parts.last else { return id }
        let text = String(last)
        if text.count <= 2 { return id }
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}
