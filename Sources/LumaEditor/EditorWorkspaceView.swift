import SwiftUI

private enum EditorPalette {
    static let background = Color(red: 0.055, green: 0.055, blue: 0.063)
    static let surface = Color(red: 0.105, green: 0.105, blue: 0.12)
    static let line = Color.white.opacity(0.10)
    static let muted = Color(red: 0.48, green: 0.48, blue: 0.52)
    static let accent = Color(red: 0.0, green: 0.88, blue: 0.61)
}

private enum LayerKind: String, CaseIterable, Identifiable {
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

private struct EditorLayer: Identifiable {
    let id = UUID()
    let kind: LayerKind
    var name: String
}

struct EditorWorkspaceView: View {
    @State private var projectName = "New Project"
    @State private var isLocked = false
    @State private var isPlaying = false
    @State private var isAddSheetPresented = false
    @State private var isSettingsPresented = false
    @State private var isExportPresented = false
    @State private var selectedLayerID: UUID?
    @State private var layers: [EditorLayer] = []
    @State private var currentFrame = 0
    @State private var previewIsFit = false

    private let frameRate = 30

    private var timecode: String {
        let totalSeconds = currentFrame / frameRate
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        let frames = currentFrame % frameRate
        return String(format: "%02d:%02d:%02d:%02d", hours, minutes, seconds, frames)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                header
                preview
                    .frame(height: previewHeight(in: geometry.size))
                transport
                timeline
                    .frame(maxHeight: .infinity)
            }
            .background(EditorPalette.background.ignoresSafeArea())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $isAddSheetPresented) {
            addLayerSheet
                .presentationDetents([.height(230)])
                .presentationDragIndicator(.visible)
                .presentationBackground(EditorPalette.surface)
        }
        .sheet(isPresented: $isSettingsPresented) {
            informationalSheet(title: "Editor Settings", message: "Workspace preferences will be added after the editor state and engine interfaces are established.")
                .presentationDetents([.medium])
                .presentationBackground(EditorPalette.surface)
        }
        .sheet(isPresented: $isExportPresented) {
            informationalSheet(title: "Export", message: "Export becomes available after the VideoToolbox and Metal render pipeline is implemented.")
                .presentationDetents([.medium])
                .presentationBackground(EditorPalette.surface)
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Button {} label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 25, weight: .regular))
                    .frame(width: 34, height: 46)
            }
            .accessibilityLabel("Back")

            VStack(alignment: .leading, spacing: 5) {
                TextField("Project name", text: $projectName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                    .textInputAutocapitalization(.words)
                Rectangle()
                    .fill(EditorPalette.line)
                    .frame(height: 1)
            }

            Button {
                isLocked.toggle()
            } label: {
                Image(systemName: isLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(EditorPalette.accent)
                    .frame(width: 38, height: 46)
            }
            .accessibilityLabel(isLocked ? "Unlock project" : "Lock project")

            Button {
                isSettingsPresented = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 25, weight: .medium))
                    .frame(width: 38, height: 46)
            }
            .accessibilityLabel("Editor settings")

            Button {
                isExportPresented = true
            } label: {
                Image(systemName: "arrow.up.right.square")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.black)
                    .frame(width: 46, height: 46)
                    .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 11))
            }
            .accessibilityLabel("Export")
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .padding(.horizontal, 9)
        .frame(height: 60)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private var preview: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                if let selected = layers.first(where: { $0.id == selectedLayerID }) {
                    Text(selected.name)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .overlay(alignment: .topTrailing) {
                Button {
                    previewIsFit.toggle()
                } label: {
                    Text(previewIsFit ? "Fit" : "Full")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(EditorPalette.surface.opacity(0.8), in: RoundedRectangle(cornerRadius: 5))
                }
                .padding(10)
                .accessibilityLabel("Toggle preview sizing")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }

    private var transport: some View {
        HStack(spacing: 0) {
            transportButton("Undo", symbol: "arrow.uturn.backward", disabled: true) {}
            transportButton("Redo", symbol: "arrow.uturn.forward", disabled: true) {}
            transportButton("Previous frame", symbol: "backward.end") {
                currentFrame = max(0, currentFrame - 1)
            }
            transportButton(isPlaying ? "Pause" : "Play", symbol: isPlaying ? "pause.fill" : "play.fill") {
                isPlaying.toggle()
            }
            transportButton("Next frame", symbol: "forward.end") {
                currentFrame += 1
            }
            transportButton("Go to start", symbol: "arrow.uturn.backward.circle") {
                currentFrame = 0
            }
            transportButton("Add layer", symbol: "square.stack.3d.up.badge.plus") {
                isAddSheetPresented = true
            }
            transportButton("Fullscreen preview", symbol: "arrow.up.left.and.arrow.down.right") {
                previewIsFit.toggle()
            }
        }
        .frame(height: 62)
        .background(EditorPalette.background)
        .overlay(alignment: .top) { EditorPalette.line.frame(height: 1) }
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private func transportButton(_ label: String, symbol: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(disabled ? EditorPalette.muted.opacity(0.45) : .white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(label)
    }

    private var timeline: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                if !layers.isEmpty {
                    VStack(spacing: 0) {
                        timelineRuler
                            .padding(.top, 80)
                        ScrollView(.vertical) {
                            VStack(spacing: 0) {
                                ForEach(layers) { layer in
                                    layerRow(layer)
                                }
                            }
                            .padding(.bottom, 110)
                        }
                    }
                }

                Rectangle()
                    .fill(.white)
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)

                Text(timecode)
                    .font(.system(size: 18, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color(red: 0.16, green: 0.16, blue: 0.18), in: RoundedRectangle(cornerRadius: 5))
                    .position(x: geometry.size.width / 2, y: 46)

                Button {
                    isAddSheetPresented = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(Color.black)
                        .frame(width: 88, height: 88)
                        .background(EditorPalette.accent, in: Circle())
                }
                .buttonStyle(.plain)
                .shadow(color: .black.opacity(0.35), radius: 8, y: 3)
                .accessibilityLabel("Add media or layer")
                .position(x: geometry.size.width - 58, y: geometry.size.height - 58)
            }
            .background(EditorPalette.background)
            .clipped()
        }
    }

    private var timelineRuler: some View {
        HStack(spacing: 0) {
            ForEach(0..<9, id: \.self) { index in
                VStack(spacing: 3) {
                    Rectangle()
                        .fill(index.isMultiple(of: 2) ? Color.white.opacity(0.65) : EditorPalette.muted)
                        .frame(width: 1, height: index.isMultiple(of: 2) ? 9 : 5)
                    Text(index == 0 ? "00:00" : String(format: "00:%02d", index * 5))
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(EditorPalette.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 30)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private func layerRow(_ layer: EditorLayer) -> some View {
        Button {
            selectedLayerID = layer.id
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(layer.kind.tint)
                    .frame(width: 7, height: 7)
                Text(layer.name)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.white.opacity(0.8))
                    .lineLimit(1)
                    .frame(width: 95, alignment: .leading)
                RoundedRectangle(cornerRadius: 5)
                    .fill(layer.kind.tint.opacity(0.18))
                    .overlay {
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(layer.kind.tint, lineWidth: 1)
                    }
                    .overlay(alignment: .leading) {
                        Text(layer.kind.rawValue)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(.horizontal, 9)
                    }
                    .frame(height: 34)
            }
            .padding(.horizontal, 12)
            .frame(height: 54)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selectedLayerID == layer.id ? EditorPalette.accent.opacity(0.09) : .clear)
            .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(layer.name)")
    }

    private var addLayerSheet: some View {
        VStack(spacing: 18) {
            Text("Add to Project")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 12) {
                ForEach(LayerKind.allCases) { kind in
                    Button {
                        let layer = EditorLayer(kind: kind, name: "\(kind.rawValue) Layer")
                        layers.insert(layer, at: 0)
                        selectedLayerID = layer.id
                        isAddSheetPresented = false
                    } label: {
                        VStack(spacing: 10) {
                            Image(systemName: kind.symbol)
                                .font(.system(size: 25, weight: .semibold))
                                .foregroundStyle(EditorPalette.accent)
                            Text(kind.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 92)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(22)
    }

    private func informationalSheet(title: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(message)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(24)
    }

    private func previewHeight(in size: CGSize) -> CGFloat {
        min(max(size.height * 0.43, 220), min(size.width * 0.98, 560))
    }
}
