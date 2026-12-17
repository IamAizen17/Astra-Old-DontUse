import XCTest
@testable import Luma

final class LocalizationTests: XCTestCase {
    func testEnglishPreferenceUsesEnglishLocale() {
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "en"), "en")
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "English"), "en")
    }

    func testSpanishPreferenceUsesSpanishLocale() {
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "es"), "es")
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "Español"), "es")
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "Spanish"), "es")
    }

    func testUnknownLanguageFallsBackToEnglish() {
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "fr"), "en")
    }
}
