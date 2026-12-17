import Foundation

enum LumaLanguage {
    static func normalizedCode(for preference: String) -> String {
        switch preference.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "es", "español", "spanish":
            return "es"
        default:
            return "en"
        }
    }

    static func localeIdentifier(for preference: String) -> String {
        normalizedCode(for: preference)
    }
}
