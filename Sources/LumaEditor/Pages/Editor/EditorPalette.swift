import SwiftUI

enum EditorPalette {
    private static var theme: String { UserDefaults.standard.string(forKey: "luma.theme") ?? "Luma Default" }

    static var background: Color {
        switch theme {
        case "Light": return Color(red: 0.94, green: 0.95, blue: 0.96)
        case "AMOLED": return .black
        case "Eye Protection": return Color(red: 0.13, green: 0.15, blue: 0.12)
        default: return Color(red: 0.035, green: 0.045, blue: 0.065)
        }
    }

    static var surface: Color {
        switch theme {
        case "Light": return Color(red: 1, green: 1, blue: 1)
        case "AMOLED": return Color(red: 0.045, green: 0.045, blue: 0.05)
        case "Eye Protection": return Color(red: 0.17, green: 0.19, blue: 0.15)
        default: return Color(red: 0.075, green: 0.095, blue: 0.13)
        }
    }

    static var surfaceStyle: AnyShapeStyle {
        let styleOverride = UserDefaults.standard.string(forKey: "luma.uiStyleOverride") ?? "System"
        let useLegacy = UserDefaults.standard.bool(forKey: "luma.disableLiquidGlass") || styleOverride == "iOS 16"
        if useLegacy { return AnyShapeStyle(surface) }
        if #available(iOS 18.0, *) { return AnyShapeStyle(.ultraThinMaterial) }
        return AnyShapeStyle(surface)
    }

    static var line: Color { theme == "Light" ? Color.black.opacity(0.10) : Color.white.opacity(0.10) }
    static var muted: Color {
        theme == "Light" ? Color(red: 0.32, green: 0.35, blue: 0.40) : Color(red: 0.61, green: 0.66, blue: 0.74)
    }
    static var accent: Color {
        switch theme {
        case "Eye Protection": return Color(red: 0.78, green: 0.78, blue: 0.49)
        case "Custom": return Color(hex: UserDefaults.standard.string(forKey: "luma.customAccentHex") ?? "#00E09C")
        default: return Color(red: 0.20, green: 0.78, blue: 1.0)
        }
    }

    static var foreground: Color { theme == "Light" ? Color(red: 0.08, green: 0.09, blue: 0.11) : Color(red: 0.94, green: 0.97, blue: 1.0) }
}
