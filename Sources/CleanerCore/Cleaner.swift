import AppKit
import Foundation

public struct Cleaner: Sendable {
    public init() {}

    public func clean(items: [CleanupItem], progress: ((String) -> Void)? = nil) -> CleanResult {
        var result = CleanResult()

        for item in items where item.isCleanable {
            progress?(item.name)
            let before = measuredBytes(for: item)

            do {
                let leftoverBefore = item.kind == .uninstallApp ? leftoverBytes(for: item) : 0
                try cleanOne(item, result: &result)
                switch item.kind {
                case .uninstallApp:
                    result.freedBytes += leftoverBefore
                    result.notes.append(L10n.t("clean.uninstalled", item.name))
                    result.notes.append(L10n.t("clean.trash_pending"))
                case .localSnapshots, .unavailableSimulators:
                    result.notes.append(L10n.t("clean.deferred", item.name))
                default:
                    let after = measuredBytes(for: item)
                    let freed = max(0, before - after)
                    if freed > 0 {
                        result.freedBytes += freed
                    } else if before > 0 {
                        result.freedBytes += before
                    }
                }
                result.cleanedCount += 1
            } catch {
                result.failures.append(
                    CleanFailure(title: item.name, message: error.localizedDescription)
                )
            }
        }

        return result
    }

    private func cleanOne(_ item: CleanupItem, result: inout CleanResult) throws {
        switch item.kind {
        case .directoryContents:
            if item.id == "trash" {
                try FileOps.emptyTrash()
                return
            }
            for url in item.urls {
                try removeDirectoryContents(url)
            }

        case .removeItems, .looseFiles:
            for url in item.urls where FileOps.exists(url) {
                try removeItemOrAdmin(url)
            }

        case .uninstallApp:
            guard let appURL = item.urls.first else {
                throw CleanError.message(L10n.t("clean.no_app_path"))
            }
            try moveAppToTrash(appURL)
            for leftover in item.urls.dropFirst() where FileOps.exists(leftover) {
                try FileOps.removeItem(at: leftover)
            }

        case .localSnapshots:
            let outcome = SnapshotService.deleteAllLocal()
            if !outcome.ok {
                throw CleanError.message(outcome.message)
            }
            if !outcome.message.isEmpty {
                result.notes.append(outcome.message)
            }

        case .unavailableSimulators:
            let outcome = SimulatorService.deleteUnavailable()
            if !outcome.ok {
                throw CleanError.message(outcome.message)
            }
            if !outcome.message.isEmpty {
                result.notes.append(outcome.message)
            }

        case .infoOnly:
            break
        }
    }

    private func removeDirectoryContents(_ url: URL) throws {
        if FileOps.isDirectory(url) {
            do {
                _ = try FileOps.removeContents(of: url)
            } catch {
                if needsAdmin(url) {
                    try AdminRemove.removeContents(of: url)
                } else {
                    throw error
                }
            }
        } else if FileOps.exists(url) {
            try removeItemOrAdmin(url)
        }
    }

    private func removeItemOrAdmin(_ url: URL) throws {
        do {
            try FileOps.removeItem(at: url)
        } catch {
            if needsAdmin(url) {
                try AdminRemove.removeItem(at: url)
            } else {
                throw error
            }
        }
    }

    private func needsAdmin(_ url: URL) -> Bool {
        let path = url.path
        return path.hasPrefix("/Library/") && !FileManager.default.isWritableFile(atPath: path)
    }

    private func leftoverBytes(for item: CleanupItem) -> Int64 {
        let leftovers = Array(item.urls.dropFirst())
        guard !leftovers.isEmpty else { return 0 }
        return Du.sizes(of: leftovers).entries.reduce(0) { $0 + $1.bytes }
    }

    private func moveAppToTrash(_ url: URL) throws {
        var resulting: NSURL?
        try FileManager.default.trashItem(at: url, resultingItemURL: &resulting)
    }

    private func measuredBytes(for item: CleanupItem) -> Int64 {
        if item.kind == .localSnapshots { return 0 }
        if item.urls.isEmpty { return item.bytes }
        let listing = Du.sizes(of: item.urls)
        return listing.entries.reduce(0) { $0 + $1.bytes }
    }
}

enum AdminRemove {
    static func removeContents(of directory: URL) throws {
        try runAdmin("/usr/bin/find \(shellEscape(directory.path)) -mindepth 1 -maxdepth 1 -exec /bin/rm -rf {} +")
    }

    static func removeItem(at url: URL) throws {
        try runAdmin("rm -rf \(shellEscape(url.path))")
    }

    private static func runAdmin(_ command: String) throws {
        let script = "do shell script \"\(command.replacingOccurrences(of: "\"", with: "\\\""))\" with administrator privileges"
        let output = ProcessRunner.run("/usr/bin/osascript", ["-e", script])
        if output.status != 0 {
            let message = output.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
            throw CleanError.message(message.isEmpty ? L10n.t("clean.admin_failed") : message)
        }
    }

    private static func shellEscape(_ path: String) -> String {
        "'" + path.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}

enum CleanError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
