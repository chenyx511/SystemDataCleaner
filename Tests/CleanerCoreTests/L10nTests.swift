import XCTest
@testable import CleanerCore

final class L10nTests: XCTestCase {
    func testSystemResolvesKnownLanguages() {
        XCTAssertEqual(ResolvedLanguage.resolve(from: .system, systemCode: "zh-Hans-CN"), .zhHans)
        XCTAssertEqual(ResolvedLanguage.resolve(from: .system, systemCode: "ja-JP"), .japanese)
        XCTAssertEqual(ResolvedLanguage.resolve(from: .system, systemCode: "de-DE"), .german)
        XCTAssertEqual(ResolvedLanguage.resolve(from: .english, systemCode: "zh-Hans"), .english)
    }

    func testCatalogHasCoreKeys() {
        let previous = L10n.language
        defer { L10n.language = previous }

        for language in [AppLanguage.english, .zhHans, .japanese, .german, .french, .korean, .spanish] {
            L10n.language = language
            XCTAssertFalse(L10n.t("app.name").isEmpty)
            XCTAssertFalse(L10n.t("section.caches").isEmpty)
            XCTAssertFalse(L10n.t("action.clean").isEmpty)
        }
    }
}
