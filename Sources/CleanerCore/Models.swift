import Foundation

public enum CleanupSection: String, CaseIterable, Sendable, Equatable, Identifiable, Hashable {
    case caches
    case containers
    case appData
    case packageTools
    case aiModels
    case virtualization
    case logsAndTemp
    case developer
    case applications
    case leftovers
    case backups
    case trash
    case reference

    public var id: String { rawValue }

    public static let sidebarOrder: [CleanupSection] = [
        .caches, .packageTools, .aiModels, .developer, .virtualization,
        .containers, .appData, .applications, .leftovers,
        .logsAndTemp, .backups, .trash, .reference
    ]

    public var title: String {
        L10n.t("section.\(rawValue)")
    }

    public var symbol: String {
        switch self {
        case .caches: return "internaldrive"
        case .containers: return "shippingbox"
        case .appData: return "folder"
        case .packageTools: return "shippingbox.and.arrow.backward"
        case .aiModels: return "brain"
        case .virtualization: return "server.rack"
        case .logsAndTemp: return "doc.text"
        case .developer: return "hammer"
        case .applications: return "app.badge.checkmark"
        case .leftovers: return "puzzlepiece"
        case .backups: return "clock.arrow.circlepath"
        case .trash: return "trash"
        case .reference: return "eye"
        }
    }

    public var bundleTitle: String {
        switch self {
        case .caches: return L10n.t("section.bundle.caches")
        case .containers: return L10n.t("section.bundle.containers")
        case .appData: return L10n.t("section.bundle.appData")
        case .packageTools: return L10n.t("section.bundle.packageTools")
        case .aiModels: return L10n.t("section.bundle.aiModels")
        case .virtualization: return L10n.t("section.bundle.virtualization")
        case .logsAndTemp: return L10n.t("section.bundle.logsAndTemp")
        case .developer: return L10n.t("section.bundle.developer")
        case .applications: return L10n.t("section.bundle.applications")
        case .leftovers: return L10n.t("section.bundle.leftovers")
        case .backups, .trash, .reference: return L10n.t("section.bundle.generic")
        }
    }
}

public enum Risk: String, Sendable, Equatable {
    case safe
    case caution
    case info

    public var title: String {
        switch self {
        case .safe: return L10n.t("risk.safe")
        case .caution: return L10n.t("risk.caution")
        case .info: return L10n.t("risk.info")
        }
    }
}

public enum ItemKind: String, Sendable, Equatable {
    case directoryContents
    case removeItems
    case looseFiles
    case localSnapshots
    case unavailableSimulators
    case uninstallApp
    case infoOnly
}

public enum NameSource: Sendable, Equatable {
    case fixed
    case cacheFolder(String)
    case logFolder(String)
    case appData(String)
}

public struct BreakdownLine: Identifiable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var bytes: Int64

    public init(id: String, name: String, bytes: Int64) {
        self.id = id
        self.name = name
        self.bytes = bytes
    }
}

public struct CleanupItem: Identifiable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var summary: String
    public var detail: String
    public var section: CleanupSection
    public var risk: Risk
    public var kind: ItemKind
    public var urls: [URL]
    public var bytes: Int64
    public var defaultSelected: Bool
    public var breakdown: [BreakdownLine]
    public var countText: String?
    public var snapshotDates: [String]
    public var symbolOverride: String?
    public var nameSource: NameSource
    public var isBundle: Bool
    public var bundleIdentifier: String?

    public init(
        id: String,
        name: String,
        summary: String,
        detail: String,
        section: CleanupSection,
        risk: Risk,
        kind: ItemKind,
        urls: [URL],
        bytes: Int64,
        defaultSelected: Bool,
        breakdown: [BreakdownLine] = [],
        countText: String? = nil,
        snapshotDates: [String] = [],
        symbolOverride: String? = nil,
        nameSource: NameSource = .fixed,
        isBundle: Bool = false,
        bundleIdentifier: String? = nil
    ) {
        self.id = id
        self.name = name
        self.summary = summary
        self.detail = detail
        self.section = section
        self.risk = risk
        self.kind = kind
        self.urls = urls
        self.bytes = bytes
        self.defaultSelected = defaultSelected
        self.breakdown = breakdown
        self.countText = countText
        self.snapshotDates = snapshotDates
        self.symbolOverride = symbolOverride
        self.nameSource = nameSource
        self.isBundle = isBundle
        self.bundleIdentifier = bundleIdentifier
    }

    public var symbol: String { symbolOverride ?? section.symbol }

    public var isCleanable: Bool { kind != .infoOnly }
}

public struct DiskSummary: Sendable, Equatable {
    public var totalBytes: Int64
    public var availableBytes: Int64
    public var importantAvailableBytes: Int64

    public init(totalBytes: Int64, availableBytes: Int64, importantAvailableBytes: Int64) {
        self.totalBytes = totalBytes
        self.availableBytes = availableBytes
        self.importantAvailableBytes = importantAvailableBytes
    }

    public var purgeableBytes: Int64 {
        max(0, importantAvailableBytes - availableBytes)
    }

    public var usedBytes: Int64 {
        max(0, totalBytes - availableBytes)
    }
}

public struct ScanReport: Sendable {
    public var items: [CleanupItem]
    public var disk: DiskSummary
    public var warnings: [String]
    public var gapNote: String?
    public var systemDataNote: String?

    public init(
        items: [CleanupItem],
        disk: DiskSummary,
        warnings: [String],
        gapNote: String? = nil,
        systemDataNote: String? = nil
    ) {
        self.items = items
        self.disk = disk
        self.warnings = warnings
        self.gapNote = gapNote
        self.systemDataNote = systemDataNote
    }
}

public struct CleanFailure: Identifiable, Sendable {
    public var id = UUID()
    public var title: String
    public var message: String

    public init(id: UUID = UUID(), title: String, message: String) {
        self.id = id
        self.title = title
        self.message = message
    }
}

public struct CleanResult: Sendable {
    public var freedBytes: Int64 = 0
    public var cleanedCount: Int = 0
    public var failures: [CleanFailure] = []
    public var notes: [String] = []

    public init(
        freedBytes: Int64 = 0,
        cleanedCount: Int = 0,
        failures: [CleanFailure] = [],
        notes: [String] = []
    ) {
        self.freedBytes = freedBytes
        self.cleanedCount = cleanedCount
        self.failures = failures
        self.notes = notes
    }
}

public enum ScanTuning {
    public static let bundleThreshold: Int64 = 30 * 1024 * 1024
    public static let infoRemainderThreshold: Int64 = 800 * 1024 * 1024
    public static let referenceThreshold: Int64 = 500 * 1024 * 1024
    public static let largeAppDataThreshold: Int64 = 200 * 1024 * 1024
}
