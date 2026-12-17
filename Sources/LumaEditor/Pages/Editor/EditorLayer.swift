import SwiftUI

enum LayerKind: String, CaseIterable, Identifiable {
    case video = "Video"
    case audio = "Audio"
    case text = "Text"
    case shape = "Shape"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .video: return "film"
        case .audio: return "waveform"
        case .text: return "textformat"
        case .shape: return "square.on.circle"
        }
    }
    var tint: Color {
        switch self {
        case .video: return Color(red: 0.16, green: 0.52, blue: 0.43)
        case .audio: return Color(red: 0.25, green: 0.46, blue: 0.63)
        case .text: return Color(red: 0.52, green: 0.39, blue: 0.72)
        case .shape: return Color(red: 0.68, green: 0.46, blue: 0.24)
        }
    }
}

struct EditorLayer: Identifiable {
    let id = UUID()
    let kind: LayerKind
    var name: String
}
