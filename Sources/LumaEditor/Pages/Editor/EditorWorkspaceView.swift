import SwiftUI

struct EditorWorkspaceView: View {
    @State private var projectName: String
    @State private var isPlaying = false
    @State private var isAddSheetPresented = false
    @State private var isSettingsPresented = false
    @State private var isExportPresented = false
    @State private var selectedLayerID: UUID?
    @StateObject private var session: EditorSession
    private var layers: [TimelineLayer] { session.layers }
    @State private var currentFrame = 0
    @State private var previewIsFit = false
    @State private var markers: [Int] = []
    @State private var isAddBarExpanded = false
    @State private var selectedAddCategory: EditorAddCategory = .shapes
    @State private var aspectRatio: String
    @State private var resolution: String
    @State private var frameRate: Int
    @State private var settingsError: String?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let onClose: () -> Void
    private let onRename: (String) -> Void
    private let onCompositionChange: (String, String, Int) -> Void

    init(
        projectID: UUID = UUID(),
        projectName: String = "New Project",
        aspectRatio: String = "16:9",
        resolution: String = "1080p",
        frameRate: Int = 30,
        onCompositionChange: @escaping (String, String, Int) -> Void = { _, _, _ in },
        onClose: @escaping () -> Void = {},
        onRename: @escaping (String) -> Void = { _ in }
    ) {
        _projectName = State(initialValue: projectName)
        _session = StateObject(wrappedValue: EditorSession(projectID: projectID, name: projectName, aspectRatio: aspectRatio, resolution: resolution, frameRate: frameRate))
        _aspectRatio = State(initialValue: aspectRatio)
        _resolution = State(initialValue: resolution)
        _frameRate = State(initialValue: min(max(frameRate, 1), 240))
        self.onCompositionChange = onCompositionChange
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

    var body: some View {
        GeometryReader { geometry in
            let twoPane = geometry.size.width >= 700 || geometry.size.width > geometry.size.height
            VStack(spacing: 0) {
                header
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
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isSettingsPresented) {
            compositionSettingsSheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isExportPresented) {
            informationalSheet(title: "Export", message: "Export becomes available after the VideoToolbox and Metal render pipeline is implemented.")
                .presentationDetents([.medium])
        }
        .onDisappear { try? session.flush() }
        .onChange(of: projectName) { value in
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { onRename(trimmed) }
        }
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            headerRow
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.headline.weight(.semibold))
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Back")
                    TextField("Project name", text: $projectName)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(EditorPalette.foreground)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                   settingsButton
                    exportButton
                }
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(EditorPalette.foreground)
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private var headerRow: some View {
        HStack(spacing: 7) {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Back")
            TextField("Project name", text: $projectName)
                .font(.body.weight(.semibold))
                .foregroundStyle(EditorPalette.foreground)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
             settingsButton
            exportButton
        }
    }

    private var settingsButton: some View {
        Button {
            isSettingsPresented = true
        } label: {
            Image(systemName: "gearshape")
                .font(.headline.weight(.medium))
                .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel("Project settings")
    }

    private var exportButton: some View {
        Button {
            isExportPresented = true
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.body.weight(.bold))
                .foregroundStyle(Color.black)
                .frame(minWidth: 44, minHeight: 44)
                .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .accessibilityLabel("Export")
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
                        .font(.subheadline)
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
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(minWidth: 44, minHeight: 44)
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
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 4) {
                undoRedoControls
                Spacer(minLength: 2)
                playbackControls
                Spacer(minLength: 2)
                markerControls
            }
            VStack(spacing: 4) {
                HStack {
                    undoRedoControls
                    Spacer()
                    markerControls
                }
                playbackControls
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(EditorPalette.foreground)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(EditorPalette.background)
        .overlay(alignment: .top) { EditorPalette.line.frame(height: 1) }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var undoRedoControls: some View {
        HStack(spacing: 3) {
            transportButton("Undo", symbol: "arrow.uturn.backward", disabled: !session.canUndo) { try? session.undo() }
            transportButton("Redo", symbol: "arrow.uturn.forward", disabled: !session.canRedo) { try? session.redo() }
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 3) {
            transportButton("Previous frame", symbol: "backward.frame") {
                currentFrame = max(0, currentFrame - 1)
            }
            Button {
                isPlaying.toggle()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.black)
                    .frame(width: 44, height: 44)
                    .background(EditorPalette.accent, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "Pause" : "Play")
            transportButton("Next frame", symbol: "forward.frame") {
                currentFrame += 1
            }
        }
    }

    private var markerControls: some View {
        HStack(spacing: 3) {
            Button {
                markers.append(currentFrame)
            } label: {
                Image(systemName: "bookmark.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(markers.contains(currentFrame) ? EditorPalette.accent : EditorPalette.foreground)
                    .frame(width: 44, height: 44)
                    .background(EditorPalette.surface, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add marker at current frame")
            Menu {
                Button("Timeline options coming soon") {}.disabled(true)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 40, height: 40)
                    .background(EditorPalette.surface, in: Circle())
            }
            .accessibilityLabel("More timeline options")
        }
    }

    private func transportButton(_ label: String, symbol: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(disabled ? EditorPalette.muted.opacity(0.45) : EditorPalette.foreground)
                .frame(width: 40, height: 40)
                .background(EditorPalette.surface, in: Circle())
                .contentShape(Circle())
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
                                ForEach(layers) { layer in layerRow(layer) }
                            }
                            .padding(.bottom, 64)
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
                    HStack(spacing: 8) {
                        if isAddBarExpanded {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 7) {
                                    ForEach(EditorAddCategory.allCases) { category in
                                        Button {
                                            selectedAddCategory = category
                                            isAddSheetPresented = true
                                        } label: {
                                            HStack(spacing: 6) {
                                                Image(systemName: category.symbol)
                                                    .font(.subheadline.weight(.semibold))
                                                Text(category.title)
                                                    .font(.caption.weight(.semibold))
                                                    .fixedSize()
                                            }
                                            .foregroundStyle(selectedAddCategory == category ? Color.black : EditorPalette.foreground)
                                            .padding(.horizontal, 12)
                                            .frame(minHeight: 44)
                                            .background(selectedAddCategory == category ? EditorPalette.accent : EditorPalette.surface, in: Capsule())
                                            .overlay(Capsule().stroke(EditorPalette.line, lineWidth: 1))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                    isAddBarExpanded = false
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(EditorPalette.foreground)
                                    .frame(width: 44, height: 44)
                                    .background(EditorPalette.surface, in: Circle())
                            }
                            .accessibilityLabel("Close add categories")
                        } else {
                            Spacer()
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                    isAddBarExpanded = true
                                }
                            } label: {
                                Image(systemName: "plus")
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(Color.black)
                                    .frame(width: 48, height: 48)
                                    .background(EditorPalette.accent, in: Circle())
                                    .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
                            }
                            .accessibilityLabel("Show add categories")
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 10)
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
            ViewThatFits(in: .horizontal) {
                HStack {
                    timelineTitle
                    Spacer()
                    if !markers.isEmpty {
                        Text("\(markers.count) MARKERS")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(EditorPalette.accent)
                    }
                    timecodeLabel
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        timelineTitle
                        Spacer()
                        timecodeLabel
                    }
                    if !markers.isEmpty {
                        Text("\(markers.count) MARKERS")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(EditorPalette.accent)
                    }
                }
            }
            timelineRuler
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 5)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
    }

    private var timelineTitle: some View {
        Text("TIMELINE")
            .font(.caption.weight(.bold))
            .tracking(1.2)
            .foregroundStyle(EditorPalette.muted)
    }

    private var timecodeLabel: some View {
        Text(timecode)
            .font(.caption.weight(.bold).monospacedDigit())
            .foregroundStyle(EditorPalette.foreground)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 5))
    }

    private var timelineRuler: some View {
        HStack(spacing: 0) {
            ForEach(0..<9, id: \.self) { index in
                VStack(spacing: 2) {
                    Rectangle()
                        .fill(index == 4 ? EditorPalette.accent : (index.isMultiple(of: 2) ? Color.white.opacity(0.65) : EditorPalette.muted))
                        .frame(width: index == 4 ? 2 : 1, height: index.isMultiple(of: 2) ? 7 : 4)
                    if index >= 4 {
                        Text(String(format: "00:%02d", (index - 4) * 5))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(index == 4 ? EditorPalette.accent : EditorPalette.muted)
                    } else {
                        Text(" ")
                            .font(.caption2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 24)
        .accessibilityLabel("Timeline ruler starts at zero under the centered playhead")
    }

    private func layerRow(_ layer: TimelineLayer) -> some View {
        Button {
            selectedLayerID = layer.id
            session.select(layer.id)
        } label: {
            HStack(spacing: 7) {
                Circle()
                    .fill(layer.type == .audio ? Color.blue : (layer.type == .text ? Color.purple : (layer.type == .shape ? Color.orange : Color.green)))
                    .frame(width: 6, height: 6)
                Text(layer.name)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(EditorPalette.foreground.opacity(0.9))
                    .lineLimit(1)
                    .frame(minWidth: 82, maxWidth: 150, alignment: .leading)
                RoundedRectangle(cornerRadius: 4)
                    .fill((layer.type == .audio ? Color.blue : (layer.type == .text ? Color.purple : (layer.type == .shape ? Color.orange : Color.green))).opacity(0.16))
                    .overlay {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(layer.type == .audio ? Color.blue.opacity(0.9) : (layer.type == .text ? Color.purple.opacity(0.9) : (layer.type == .shape ? Color.orange.opacity(0.9) : Color.green.opacity(0.9))), lineWidth: 1)
                    }
                    .overlay(alignment: .leading) {
                        Text(layer.type.rawValue.capitalized)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(.horizontal, 7)
                    }
                    .frame(minHeight: 32)
            }
            .padding(.horizontal, 9)
            .frame(minHeight: 44)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selectedLayerID == layer.id ? EditorPalette.accent.opacity(0.09) : .clear)
            .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select \(layer.name)")
        .contextMenu {
            Button("Duplicate", systemImage: "plus.square.on.square") { session.select(layer.id); try? session.duplicateSelected() }
            Button("Delete", systemImage: "trash", role: .destructive) { session.select(layer.id); try? session.deleteSelected() }
        }
    }

    private var addLayerSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add \(selectedAddCategory.title)")
                .font(.title3.weight(.bold))
                .foregroundStyle(EditorPalette.foreground)
            Text(selectedAddCategory.subtitle)
                .font(.subheadline)
                .foregroundStyle(EditorPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if selectedAddCategory.supportsQuickAdd {
                Button {
                    let type: LayerType
                    switch selectedAddCategory.layerKind {
                    case .video: type = .video
                    case .audio: type = .audio
                    case .text: type = .text
                    case .shape: type = .shape
                    }
                    if let id = try? session.addLayer(type: type, name: selectedAddCategory.defaultLayerName) {
                        selectedLayerID = id
                    }
                    isAddSheetPresented = false
                    isAddBarExpanded = false
                } label: {
                    Label(selectedAddCategory.primaryAction, systemImage: selectedAddCategory.symbol)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 13))
                }
                .buttonStyle(.plain)
            } else {
                Label("This category is reserved for its dedicated tool.", systemImage: "clock")
                    .font(.subheadline)
                    .foregroundStyle(EditorPalette.muted)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 12))
            }
            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(EditorPalette.background.ignoresSafeArea())
    }

    private var compositionSettingsSheet: some View {
        NavigationStack {
            Form {
                Section("Composition Settings") {
                    Picker("Aspect ratio", selection: $aspectRatio) {
                        ForEach(["16:9", "9:16", "1:1", "4:5", "4:3", "3:2"] + (["16:9", "9:16", "1:1", "4:5", "4:3", "3:2"].contains(aspectRatio) ? [] : [aspectRatio]), id: \.self) { ratio in
                            Text(ratio).tag(ratio)
                        }
                    }
                    Picker("Resolution", selection: $resolution) {
                        ForEach(["480p", "720p", "1080p", "2K", "4K"], id: \.self) { value in
                            Text(value).tag(value)
                        }
                    }
                    Picker("Frame rate", selection: $frameRate) {
                        ForEach([24, 25, 30, 50, 60, 120] + ([24, 25, 30, 50, 60, 120].contains(frameRate) ? [] : [frameRate]), id: \.self) { fps in
                            Text("\(fps) FPS").tag(fps)
                        }
                    }
                }
                Section {
                    Text("These values update the canonical composition document. Render support and export validation remain pending.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .alert("Invalid Composition Settings", isPresented: Binding(get: { settingsError != nil }, set: { if !$0 { settingsError = nil } })) {
                Button("OK", role: .cancel) { settingsError = nil }
            } message: { Text(settingsError ?? "The settings are invalid.") }
            .scrollContentBackground(.hidden)
            .background(EditorPalette.background)
            .navigationTitle("Project Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isSettingsPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let dimensions = Self.compositionDimensions(resolution: resolution, ratio: aspectRatio)
                        do {
                            try session.updateCompositionSettings(width: dimensions.width, height: dimensions.height, frameRate: frameRate)
                            onCompositionChange(aspectRatio, resolution, frameRate)
                            isSettingsPresented = false
                        } catch {
                            settingsError = error.localizedDescription
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(EditorPalette.accent)
    }


    private func informationalSheet(title: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey(title))
                .font(.title3.weight(.bold))
                .foregroundStyle(EditorPalette.foreground)
            Text(LocalizedStringKey(message))
                .font(.body)
                .foregroundStyle(EditorPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(EditorPalette.background.ignoresSafeArea())
    }

    private static func compositionDimensions(resolution: String, ratio: String) -> (width: Int, height: Int) {
        let height: Int
        switch resolution { case "480p": height = 480; case "720p": height = 720; case "2K": height = 1440; case "4K": height = 2160; default: height = 1080 }
        let parts = ratio.split(separator: ":").compactMap { Int($0) }
        let value = parts.count == 2 && parts.allSatisfy({ $0 > 0 }) ? Double(parts[0]) / Double(parts[1]) : 16.0 / 9.0
        return (min(max(Int((Double(height) * value).rounded()), 1), 16384), height)
    }

    private func portraitPreviewHeight(in size: CGSize) -> CGFloat {
        let proportion: CGFloat = dynamicTypeSize.isAccessibilitySize ? 0.24 : 0.30
        let maximum: CGFloat = dynamicTypeSize.isAccessibilitySize ? 190 : 280
        return min(max(size.height * proportion, 112), min(size.width * 0.66, maximum))
    }
}

private enum EditorAddCategory: String, CaseIterable, Identifiable {
    case shapes = "Shapes"
    case media = "Media"
    case audio = "Audio"
    case text = "Text"
    case elements = "Elements"
    case presets = "Presets"
    case threeD = "3D"
    case drawing = "Drawing"
    case vectorDrawing = "Vector Drawing"

    var id: String { rawValue }
    var title: String { rawValue }
    var symbol: String {
        switch self {
        case .shapes: return "shapes"
        case .media: return "photo.on.rectangle"
        case .audio: return "waveform"
        case .text: return "textformat"
        case .elements: return "square.grid.2x2"
        case .presets: return "sparkles"
        case .threeD: return "cube"
        case .drawing: return "pencil.tip.crop.circle"
        case .vectorDrawing: return "point.topleft.down.to.point.bottomright.curvepath"
        }
    }
    var subtitle: String {
        switch self {
        case .shapes: return "Add a basic shape layer to the composition."
        case .media: return "Bring video and image media into the composition."
        case .audio: return "Add an audio track to the composition."
        case .text: return "Add a text layer to the composition."
        case .elements: return "Reusable composition elements will live here."
        case .presets: return "Browse reusable animation and style presets."
        case .threeD: return "Create and manage 3D scene elements."
        case .drawing: return "Draw directly onto the composition."
        case .vectorDrawing: return "Create editable vector paths and shapes."
        }
    }
    var supportsQuickAdd: Bool {
        switch self {
        case .shapes, .audio, .text: return true
        case .media, .elements, .presets, .threeD, .drawing, .vectorDrawing: return false
        }
    }
    var layerKind: LayerKind {
        switch self {
        case .media: return .video
        case .audio: return .audio
        case .text: return .text
        default: return .shape
        }
    }
    var defaultLayerName: String {
        switch self {
        case .shapes: return "Shape Layer"
        case .media: return "Media Layer"
        case .audio: return "Audio Layer"
        case .text: return "Text Layer"
        case .elements: return "Element Layer"
        case .presets: return "Preset"
        case .threeD: return "3D Layer"
        case .drawing: return "Drawing Layer"
        case .vectorDrawing: return "Vector Shape Layer"
        }
    }
    var primaryAction: String {
        switch self {
        case .shapes: return "Add Shape Layer"
        case .media: return "Add Media Layer"
        case .audio: return "Add Audio Layer"
        case .text: return "Add Text Layer"
        case .elements: return "Add Element Layer"
        case .presets: return "Browse Presets"
        case .threeD: return "Add 3D Layer"
        case .drawing: return "Start Drawing Layer"
        case .vectorDrawing: return "Add Vector Layer"
        }
    }
}
