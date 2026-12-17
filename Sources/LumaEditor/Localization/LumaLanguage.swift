import Foundation

enum LumaLanguage {
    static let supportedLanguageCodes = ["en", "es", "ig", "yo", "ha", "hi", "pt", "fr", "ja", "zh-Hans", "ar"]

    static func normalizedCode(for preference: String) -> String {
        switch preference.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "es", "español", "spanish": return "es"
        case "ig", "igbo": return "ig"
        case "yo", "yoruba", "yorùbá": return "yo"
        case "ha", "hausa": return "ha"
        case "hi", "hindi": return "hi"
        case "pt", "português", "portuguese": return "pt"
        case "fr", "français", "french": return "fr"
        case "ja", "日本語", "japanese": return "ja"
        case "zh", "zh-hans", "中文", "chinese": return "zh-Hans"
        case "ar", "العربية", "arabic": return "ar"
        default: return "en"
        }
    }

    static func localeIdentifier(for preference: String) -> String {
        normalizedCode(for: preference)
    }

    static func isRightToLeft(_ preference: String) -> Bool {
        normalizedCode(for: preference) == "ar"
    }
}
