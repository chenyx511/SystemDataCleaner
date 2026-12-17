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
                try cleanOne(item, result: &result)
                let after = measuredBytes(for: item)
                let freed = max(0, before - after)
                if freed > 0 {
                    result.freedBytes += freed
                } else if item.kind == .localSnapshots || item.kind == .unavailableSimulators {
                    result.notes.append(L10n.t("clean.deferred", item.name))
                } else if before > 0 {
                    result.freedBytes += before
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
                if FileOps.isDirectory(url) {
                    _ = try FileOps.removeContents(of: url)
                } else if FileOps.exists(url) {
                    try FileOps.removeItem(at: url)
                }
            }

        case .removeItems, .looseFiles:
            for url in item.urls where FileOps.exists(url) {
                try FileOps.removeItem(at: url)
            }

        case .uninstallApp:
            guard let appURL = item.urls.first else {
                throw CleanError.message(L10n.t("clean.no_app_path"))
            }
            try moveAppToTrash(appURL)
            for leftover in item.urls.dropFirst() where FileOps.exists(leftover) {
                try FileOps.removeItem(at: leftover)
            }
            result.notes.append(L10n.t("clean.uninstalled", item.name))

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

enum CleanError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
