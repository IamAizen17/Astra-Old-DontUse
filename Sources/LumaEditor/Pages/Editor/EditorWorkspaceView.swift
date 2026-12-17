import SwiftUI

struct EditorWorkspaceView: View {
    @State private var projectName: String
    @State private var isPlaying = false
    @State private var isAddSheetPresented = false
    @State private var isSettingsPresented = false
    @State private var isExportPresented = false
    @State private var isProjectSettingsExpanded = false
    @State private var selectedLayerID: UUID?
    @State private var layers: [EditorLayer] = []
    @State private var currentFrame = 0
    @State private var previewIsFit = false
    @State private var markers: [Int] = []

    private let frameRate = 30
    private let onClose: () -> Void
    private let onRename: (String) -> Void

    init(
        projectName: String = "New Project",
        onClose: @escaping () -> Void = {},
        onRename: @escaping (String) -> Void = { _ in }
    ) {
        _projectName = State(initialValue: projectName)
        self.onClose = onClose
        self.onRename = onRename
    }

    private var timecode: String {
        let totalSeconds = currentFrame / frameRate
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        let frames = currentFrame % frameRate
        return String(format: "%02d:%02d:%02d:%02d", hours, minutes, seconds, frames)
    }

    private var usesTwoPaneLayout: Bool {
        // Evaluated from the current geometry in body.
        false
    }

    var body: some View {
        GeometryReader { geometry in
            let twoPane = geometry.size.width >= 700 || geometry.size.width > geometry.size.height
            VStack(spacing: 0) {
                header
                projectSettingsMiniTab
                if twoPane {
                    HStack(spacing: 0) {
                        previewWorkspace
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .frame(width: geometry.size.width * (geometry.size.width >= 700 ? 0.52 : 0.49))
                        timeline
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    VStack(spacing: 0) {
                        previewWorkspace
                            .frame(height: portraitPreviewHeight(in: geometry.size))
                        timeline
                            .frame(maxHeight: .infinity)
                    }
                }
            }
            .background(EditorPalette.background.ignoresSafeArea())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $isAddSheetPresented) {
            addLayerSheet
                .presentationDetents([.height(220)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isSettingsPresented) {
            informationalSheet(title: "Project Settings", message: "Composition, preview, and project settings will be added here.")
                .presentationDetents([.height(280), .medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isExportPresented) {
            informationalSheet(title: "Export", message: "Export becomes available after the VideoToolbox and Metal render pipeline is implemented.")
                .presentationDetents([.medium])
        }
        .onChange(of: projectName) { value in
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { onRename(trimmed) }
        }
    }

    private var header: some View {
        HStack(spacing: 7) {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 34, height: 38)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Back")

            TextField("Project name", text: $projectName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .lineLimit(1)
                .frame(maxWidth: .infinity)

            Button {} label: {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(EditorPalette.muted)
                    .frame(width: 34, height: 38)
            }
            .disabled(true)
            .accessibilityLabel("AI features unavailable")

            Button {
                isSettingsPresented = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 34, height: 38)
            }
            .accessibilityLabel("Project settings")

            Button {
                isExportPresented = true
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.black)
                    .frame(width: 36, height: 34)
                    .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            .accessibilityLabel("Export")
        }
        .buttonStyle(.plain)
        .foregroundStyle(EditorPalette.foreground)
        .padding(.horizontal, 9)
        .frame(height: 46)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private var projectSettingsMiniTab: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    isProjectSettingsExpanded.toggle()
                }
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(EditorPalette.accent)
                    Text("PROJECT SETTINGS")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1.1)
                        .foregroundStyle(EditorPalette.muted)
                    Spacer()
                    Text("More controls coming later")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(EditorPalette.muted.opacity(0.75))
                    Image(systemName: isProjectSettingsExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(EditorPalette.muted)
                }
                .padding(.horizontal, 13)
                .frame(height: 30)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isProjectSettingsExpanded {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        settingsChip("Composition", icon: "aspectratio")
                        settingsChip("Preview", icon: "rectangle.inset.filled")
                        settingsChip("Grid", icon: "grid")
                        settingsChip("Snapping", icon: "dot.scope")
                        settingsChip("Guides", icon: "ruler")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .frame(height: 38)
            }
        }
        .background(EditorPalette.surface.opacity(0.42))
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private func settingsChip(_ title: String, icon: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
            Text(LocalizedStringKey(title))
        }
        .font(.system(size: 10, weight: .semibold))
        .foregroundStyle(EditorPalette.muted)
        .padding(.horizontal, 10)
        .frame(height: 26)
        .background(EditorPalette.background, in: Capsule())
        .overlay(Capsule().stroke(EditorPalette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private var previewWorkspace: some View {
        VStack(spacing: 0) {
            preview
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            transport
        }
        .background(EditorPalette.background)
    }

    private var preview: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                if let selected = layers.first(where: { $0.id == selectedLayerID }) {
                    Text(selected.name)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .overlay(alignment: .topTrailing) {
                Button {
                    previewIsFit.toggle()
                } label: {
                    Image(systemName: previewIsFit ? "arrow.up.left.and.arrow.down.right" : "arrow.down.right.and.arrow.up.left")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(EditorPalette.surface.opacity(0.82), in: RoundedRectangle(cornerRadius: 7))
                }
                .padding(8)
                .accessibilityLabel("Toggle preview sizing")
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7).stroke(EditorPalette.line, lineWidth: 1))
    }

    private var transport: some View {
        GeometryReader { geometry in
            ZStack {
                HStack(spacing: 0) {
                    HStack(spacing: 2) {
                        transportButton("Undo", symbol: "arrow.uturn.backward", disabled: true) {}
                        transportButton("Redo", symbol: "arrow.uturn.forward", disabled: true) {}
                        transportButton("Previous frame", symbol: "backward.frame") {
                            currentFrame = max(0, currentFrame - 1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 48)

                    HStack(spacing: 2) {
                        transportButton("Next frame", symbol: "forward.frame") {
                            currentFrame += 1
                        }
                        Button {
                            markers.append(currentFrame)
                        } label: {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(markers.contains(currentFrame) ? EditorPalette.accent : EditorPalette.foreground)
                                .frame(width: 30, height: 34)
                        }
                        .accessibilityLabel("Add marker at current frame")
                        Menu {
                            Button("Timeline options coming soon") {}.disabled(true)
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .font(.system(size: 14, weight: .semibold))
                                .frame(width: 30, height: 34)
                        }
                        .accessibilityLabel("More timeline options")
                        Menu {
                            Button("Playback options coming soon") {}.disabled(true)
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 13, weight: .semibold))
                                .frame(width: 30, height: 34)
                        }
                        .accessibilityLabel("Playback options")
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }

                Button {
                    isPlaying.toggle()
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.black)
                        .frame(width: 38, height: 34)
                        .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPlaying ? "Pause" : "Play")
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(height: 42)
        .padding(.horizontal, 6)
        .background(EditorPalette.background)
        .overlay(alignment: .top) { EditorPalette.line.frame(height: 1) }
    }

    private func transportButton(_ label: String, symbol: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(disabled ? EditorPalette.muted.opacity(0.45) : EditorPalette.foreground)
                .frame(width: 30, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(label)
    }

    private var timeline: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    timelineHeader
                    if !layers.isEmpty {
                        ScrollView(.vertical) {
                            VStack(spacing: 0) {
                                ForEach(layers) { layer in
                                    layerRow(layer)
                                }
                            }
                            .padding(.bottom, 58)
                        }
                    } else {
                        Spacer(minLength: 0)
                    }
                }

                Rectangle()
                    .fill(.white.opacity(0.9))
                    .frame(width: 1)
                    .frame(maxHeight: .infinity)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            isAddSheetPresented = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Color.black)
                                .frame(width: 42, height: 42)
                                .background(EditorPalette.accent, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
                        .accessibilityLabel("Add media or layer")
                    }
                    .padding(12)
                }
            }
            .background(EditorPalette.background)
            .clipped()
        }
        .background(EditorPalette.background)
        .overlay(alignment: .leading) { EditorPalette.line.frame(width: 1) }
    }

    private var timelineHeader: some View {
        VStack(spacing: 5) {
            HStack {
                Text("TIMELINE")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(EditorPalette.muted)
                Spacer()
                if !markers.isEmpty {
                    Text("\(markers.count) MARKERS")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(EditorPalette.accent)
                }
                Text(timecode)
                    .font(.system(size: 11, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(EditorPalette.foreground)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 5))
            }
            timelineRuler
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 5)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private var timelineRuler: some View {
        HStack(spacing: 0) {
            ForEach(0..<9, id: \.self) { index in
                VStack(spacing: 2) {
                    Rectangle()
                        .fill(index.isMultiple(of: 2) ? Color.white.opacity(0.65) : EditorPalette.muted)
                        .frame(width: 1, height: index.isMultiple(of: 2) ? 7 : 4)
                    Text(index == 0 ? "00:00" : String(format: "00:%02d", index * 5))
                        .font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(EditorPalette.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 22)
    }

    private func layerRow(_ layer: EditorLayer) -> some View {
        Button {
            selectedLayerID = layer.id
        } label: {
            HStack(spacing: 7) {
                Circle()
                    .fill(layer.kind.tint)
                    .frame(width: 6, height: 6)
                Text(layer.name)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(EditorPalette.foreground.opacity(0.9))
                    .lineLimit(1)
                    .frame(width: 82, alignment: .leading)
                RoundedRectangle(cornerRadius: 4)
                    .fill(layer.kind.tint.opacity(0.16))
                    .overlay {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(layer.kind.tint.opacity(0.9), lineWidth: 1)
                    }
                    .overlay(alignment: .leading) {
                        Text(LocalizedStringKey(layer.kind.rawValue))
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(.horizontal, 7)
                    }
                    .frame(height: 29)
            }
            .padding(.horizontal, 9)
            .frame(height: 40)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selectedLayerID == layer.id ? EditorPalette.accent.opacity(0.09) : .clear)
            .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(layer.name)")
    }

    private var addLayerSheet: some View {
        VStack(spacing: 15) {
            Text("Add to Project")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(EditorPalette.foreground)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 9) {
                ForEach(LayerKind.allCases) { kind in
                    Button {
                        let layer = EditorLayer(kind: kind, name: "\(kind.rawValue) Layer")
                        layers.insert(layer, at: 0)
                        selectedLayerID = layer.id
                        isAddSheetPresented = false
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: kind.symbol)
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundStyle(EditorPalette.accent)
                            Text(LocalizedStringKey(kind.rawValue))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(EditorPalette.foreground)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 82)
                        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(18)
    }

    private func informationalSheet(title: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey(title))
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(EditorPalette.foreground)
            Text(LocalizedStringKey(message))
                .font(.system(size: 13))
                .foregroundStyle(EditorPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(EditorPalette.background.ignoresSafeArea())
    }

    private func portraitPreviewHeight(in size: CGSize) -> CGFloat {
        min(max(size.height * 0.36, 150), min(size.width * 0.72, 360))
    }
}
