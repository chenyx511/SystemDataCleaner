import Foundation

public enum L10n {
    private static let lock = NSLock()
    private static var _language: AppLanguage = {
        if let raw = UserDefaults.standard.string(forKey: storageKey),
           let value = AppLanguage(rawValue: raw) {
            return value
        }
        return .system
    }()

    private static let storageKey = "SystemDataCleaner.language"

    public static var language: AppLanguage {
        get {
            lock.lock(); defer { lock.unlock() }
            return _language
        }
        set {
            lock.lock()
            _language = newValue
            lock.unlock()
            UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
        }
    }

    public static var resolved: ResolvedLanguage {
        ResolvedLanguage.resolve(from: language)
    }

    public static func t(_ key: String, _ args: CVarArg...) -> String {
        let template = L10nCatalog.string(key, language: resolved)
        guard !args.isEmpty else { return template }
        return String(format: template, locale: Locale(identifier: resolved.rawValue), arguments: args)
    }
}
