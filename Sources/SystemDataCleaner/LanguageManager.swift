import CleanerCore
import Foundation
import SwiftUI

@MainActor
final class LanguageManager: ObservableObject {
    @Published var language: AppLanguage {
        didSet {
            L10n.language = language
        }
    }

    init() {
        self.language = L10n.language
        L10n.language = self.language
    }

    func setLanguage(_ language: AppLanguage) {
        guard self.language != language else { return }
        self.language = language
    }
}
