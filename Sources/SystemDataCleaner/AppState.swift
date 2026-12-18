import CleanerCore
import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    enum Phase: Equatable {
        case idle
        case scanning
        case ready
        case cleaning
        case finished
    }

    @Published var phase: Phase = .idle
    @Published var items: [CleanupItem] = []
    @Published var selection = Set<String>()
    @Published var navigation: NavigationItem = .overview
    @Published var disk = DiskSummary(totalBytes: 0, availableBytes: 0, importantAvailableBytes: 0)
    @Published var warnings: [String] = []
    @Published var gapNote: String?
    @Published var systemDataNote: String?
    @Published var statusText = L10n.t("status.ready")
    @Published var lastResult: CleanResult?
    @Published var showConfirm = false
    @Published var errorMessage: String?
    @Published var localizationTick = 0

    var cleanableItems: [CleanupItem] {
        items.filter(\.isCleanable)
    }

    var selectedItems: [CleanupItem] {
        cleanableItems.filter { selection.contains($0.id) }
    }

    var selectedBytes: Int64 {
        selectedItems.reduce(0) { $0 + $1.bytes }
    }

    var sectionTotals: [CleanupSection: Int64] {
        Dictionary(grouping: items, by: \.section).mapValues { group in
            group.reduce(0) { $0 + $1.bytes }
        }
    }

    func items(in section: CleanupSection) -> [CleanupItem] {
        items.filter { $0.section == section }
    }

    func refreshLocalization() {
        localizationTick += 1
        if phase == .ready || phase == .finished {
            statusText = L10n.t("status.found", ByteFormat.string(
                items.filter(\.isCleanable).reduce(Int64(0)) { $0 + $1.bytes }
            ))
            scan()
        } else if phase == .idle {
            statusText = L10n.t("status.ready")
        }
    }

    func scan() {
        guard phase != .scanning, phase != .cleaning else { return }
        phase = .scanning
        statusText = L10n.t("status.scanning")
        lastResult = nil
        errorMessage = nil

        Task.detached(priority: .userInitiated) {
            let report = Scanner().scan()
            await MainActor.run {
                self.items = report.items
                self.disk = report.disk
                self.warnings = report.warnings
                self.gapNote = report.gapNote
                self.systemDataNote = report.systemDataNote
                self.selection = Set(report.items.filter(\.defaultSelected).map(\.id))
                self.phase = .ready
                let total = report.items.filter(\.isCleanable).reduce(Int64(0)) { $0 + $1.bytes }
                self.statusText = L10n.t("status.found", ByteFormat.string(total))
            }
        }
    }

    func selectAll(in section: CleanupSection? = nil) {
        let target = items.filter { item in
            item.isCleanable && (section == nil || item.section == section)
        }
        selection.formUnion(target.map(\.id))
    }

    func selectSafeDefaults() {
        selection = Set(items.filter { $0.defaultSelected && $0.isCleanable }.map(\.id))
    }

    func deselectAll(in section: CleanupSection? = nil) {
        if let section {
            let ids = items.filter { $0.section == section }.map(\.id)
            selection.subtract(ids)
        } else {
            selection.removeAll()
        }
    }

    func toggle(_ item: CleanupItem) {
        guard item.isCleanable else { return }
        if selection.contains(item.id) {
            selection.remove(item.id)
        } else {
            selection.insert(item.id)
        }
    }

    func requestClean() {
        guard !selectedItems.isEmpty else { return }
        showConfirm = true
    }

    func performClean() {
        let targets = selectedItems
        guard !targets.isEmpty else { return }
        showConfirm = false
        phase = .cleaning
        statusText = L10n.t("status.cleaning")
        errorMessage = nil

        Task.detached(priority: .userInitiated) {
            let result = Cleaner().clean(items: targets) { name in
                Task { @MainActor in
                    self.statusText = L10n.t("status.cleaning_name", name)
                }
            }
            let report = Scanner().scan()
            await MainActor.run {
                self.lastResult = result
                self.items = report.items
                self.disk = report.disk
                self.warnings = report.warnings
                self.gapNote = report.gapNote
                self.systemDataNote = report.systemDataNote
                self.selection = Set(report.items.filter(\.defaultSelected).map(\.id))
                self.phase = .finished
                self.statusText = L10n.t("status.freed", ByteFormat.string(result.freedBytes))
            }
        }
    }
}
