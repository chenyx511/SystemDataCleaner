import Foundation

public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system
    case zhHans
    case english
    case japanese
    case german
    case french
    case korean
    case spanish

    public var id: String { rawValue }

    public var localeIdentifier: String? {
        switch self {
        case .system: return nil
        case .zhHans: return "zh-Hans"
        case .english: return "en"
        case .japanese: return "ja"
        case .german: return "de"
        case .french: return "fr"
        case .korean: return "ko"
        case .spanish: return "es"
        }
    }

    public var menuTitle: String {
        switch self {
        case .system: return L10n.t("language.system")
        case .zhHans: return "简体中文"
        case .english: return "English"
        case .japanese: return "日本語"
        case .german: return "Deutsch"
        case .french: return "Français"
        case .korean: return "한국어"
        case .spanish: return "Español"
        }
    }
}

public enum ResolvedLanguage: String, CaseIterable, Sendable {
    case zhHans = "zh-Hans"
    case english = "en"
    case japanese = "ja"
    case german = "de"
    case french = "fr"
    case korean = "ko"
    case spanish = "es"

    public static func resolve(from language: AppLanguage, systemCode: String = Locale.preferredLanguages.first ?? "en") -> ResolvedLanguage {
        if let id = language.localeIdentifier {
            return ResolvedLanguage(rawValue: id) ?? .english
        }
        let code = systemCode.lowercased()
        if code.hasPrefix("zh") { return .zhHans }
        if code.hasPrefix("ja") { return .japanese }
        if code.hasPrefix("de") { return .german }
        if code.hasPrefix("fr") { return .french }
        if code.hasPrefix("ko") { return .korean }
        if code.hasPrefix("es") { return .spanish }
        if code.hasPrefix("en") { return .english }
        return .english
    }
}
