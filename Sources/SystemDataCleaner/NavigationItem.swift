import CleanerCore
import Foundation

enum NavigationItem: Hashable, Identifiable {
    case overview
    case section(CleanupSection)

    var id: String {
        switch self {
        case .overview: return "overview"
        case .section(let section): return section.rawValue
        }
    }

    var title: String {
        switch self {
        case .overview: return L10n.t("nav.overview")
        case .section(let section): return section.title
        }
    }

    var symbol: String {
        switch self {
        case .overview: return "chart.bar"
        case .section(let section): return section.symbol
        }
    }
}
