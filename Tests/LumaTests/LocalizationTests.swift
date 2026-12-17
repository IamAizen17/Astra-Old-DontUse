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

    func testEverySupportedLanguageHasStableLocaleIdentifier() {
        XCTAssertEqual(LumaLanguage.supportedLanguageCodes.count, 11)
        for code in LumaLanguage.supportedLanguageCodes {
            XCTAssertEqual(LumaLanguage.localeIdentifier(for: code), code)
        }
        XCTAssertTrue(LumaLanguage.isRightToLeft("ar"))
        XCTAssertFalse(LumaLanguage.isRightToLeft("en"))
    }

    func testStorageCleanupOnlyAllowsRegenerableLocations() {
        XCTAssertTrue(StorageCategory.caches.isClearable)
        XCTAssertTrue(StorageCategory.temporary.isClearable)
        XCTAssertFalse(StorageCategory.documents.isClearable)
        XCTAssertFalse(StorageCategory.applicationSupport.isClearable)
        XCTAssertFalse(StorageCategory.projectMetadata.isClearable)
        XCTAssertFalse(StorageCategory.deviceStorage.isClearable)
        XCTAssertFalse(StorageCategory.availableDeviceStorage.isClearable)
    }

    func testUnknownLanguageFallsBackToEnglish() {
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "unknown"), "en")
        XCTAssertEqual(LumaLanguage.localeIdentifier(for: "fr"), "fr")
    }

    func testAdditionalLanguageCodesNormalizeToStableIdentifiers() {
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Igbo"), "ig")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Yorùbá"), "yo")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Hausa"), "ha")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Hindi"), "hi")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Português"), "pt")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "Français"), "fr")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "日本語"), "ja")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "中文"), "zh-Hans")
        XCTAssertEqual(LumaLanguage.normalizedCode(for: "العربية"), "ar")
    }
}
