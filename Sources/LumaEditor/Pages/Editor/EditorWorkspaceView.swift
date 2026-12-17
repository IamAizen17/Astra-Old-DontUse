import SwiftUI
import UIKit

private enum TimelineInteraction: Equatable {
    case idle
    case scrubbing
    case panning
    case zooming
    case moving(UUID)
    case trimmingStart(UUID)
    case trimmingEnd(UUID)
}

struct EditorWorkspaceView: View {
    @State private var projectName: String
    @State private var isPlaying = false
    @State private var playbackTask: Task<Void, Never>?
    @State private var isRecoveryPromptPresented = false
    @State private var isAddSheetPresented = false
    @State private var isMediaImporterPresented = false
    @State private var isTransformPresented = false
    @State private var isContentEditorPresented = false
    @State private var contentLayerID: UUID?
    @State private var transformLayerID: UUID?
    @State private var transformX = 0.0
    @State private var transformY = 0.0
    @State private var transformScaleX = 1.0
    @State private var transformScaleY = 1.0
    @State private var transformRotation = 0.0
    @State private var transformAnchorX = 0.5
    @State private var transformAnchorY = 0.5
    @State private var renameLayerID: UUID?
    @State private var renameText = ""
    @State private var isRenamePresented = false
    @State private var mediaImportError: String?
    @State private var saveError: String?
    @State private var isSettingsPresented = false
    @State private var isExportPresented = false
    @State private var selectedLayerID: UUID?
    @StateObject private var session: EditorSession
    @StateObject private var previewRenderer = EditorPreviewRenderer()
    private var layers: [TimelineLayer] { session.layers }
    @State private var currentFrame = 0
    @State private var timelineZoom: CGFloat = 0.35
    @State private var pinchStartZoom: CGFloat?
    @State private var timelinePanStartOrigin: Double?
    @State private var timelineInteraction: TimelineInteraction = .idle
    @State private var timelineOriginFrame: Double = 0
    @State private var previewIsFit = false
    @State private var markers: [Int] = []
    @State private var isAddBarExpanded = false
    @State private var selectedAddCategory: EditorAddCategory = .shapes
    @State private var aspectRatio: String
    @State private var resolution: String
    @State private var frameRate: Int
    @State private var customWidthText = "1920"
    @State private var customHeightText = "1080"
    @State private var customFrameRateText = ""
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
        let ratioParts = aspectRatio.split(separator: ":").compactMap { Int($0) }
        _customWidthText = State(initialValue: ratioParts.count == 2 ? String(ratioParts[0]) : "1920")
        _customHeightText = State(initialValue: ratioParts.count == 2 ? String(ratioParts[1]) : "1080")
        self.onCompositionChange = onCompositionChange
        self.onClose = onClose
        self.onRename = onRename
    }

    private static func resolutionLabel(for height: Int) -> String {
        switch height {
        case 0..<600: return "480p"
        case 600..<900: return "720p"
        case 900..<1300: return "1080p"
        case 1300..<1900: return "2K"
        default: return "4K"
        }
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
        .fileImporter(isPresented: $isMediaImporterPresented, allowedContentTypes: selectedAddCategory == .audio ? [.audio] : [.movie, .image], allowsMultipleSelection: true) { result in
            Task { @MainActor in
                do {
                    for url in try result.get() {
                        let id = try await session.importMedia(from: url)
                        selectedLayerID = id
                    }
                    isAddSheetPresented = false
                    isAddBarExpanded = false
                } catch {
                    mediaImportError = error.localizedDescription
                }
            }
        }
        .alert("Editor Error", isPresented: Binding(
            get: { mediaImportError != nil || saveError != nil },
            set: { if !$0 { mediaImportError = nil; saveError = nil } }
        )) {
            Button("OK", role: .cancel) { mediaImportError = nil; saveError = nil }
        } message: {
            Text(saveError ?? mediaImportError ?? "The requested editor operation failed.")
        }
        .sheet(isPresented: $isTransformPresented) {
            transformSheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isContentEditorPresented) {
            if let id = contentLayerID, let layer = layers.first(where: { $0.id == id }) {
                LayerContentEditorSheet(layer: layer) { content in
                    do {
                        if let text = content.text {
                            try session.updateText(id, text: text.text, fontName: text.fontName,
                                                    fontSize: text.fontSize, color: text.color, alignment: text.alignment)
                        } else if let shape = content.shape {
                            try session.updateShape(id, kind: shape.kind, fill: shape.fill, stroke: shape.stroke,
                                                    strokeWidth: shape.strokeWidth, cornerRadius: shape.cornerRadius,
                                                    polygonSides: shape.polygonSides)
                        }
                    } catch {
                        saveError = error.localizedDescription
                    }
                    contentLayerID = nil
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
        .alert("Rename Layer", isPresented: $isRenamePresented) {
            TextField("Layer name", text: $renameText)
            Button("Cancel", role: .cancel) { renameLayerID = nil }
            Button("Save") {
                if let id = renameLayerID { try? session.rename(id, to: renameText) }
                renameLayerID = nil
            }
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
        .onAppear {
            projectName = session.document.name
            if let settings = session.composition?.settings {
                frameRate = Int(settings.frameRate.framesPerSecond.rounded())
                aspectRatio = "\(settings.width):\(settings.height)"
                resolution = Self.resolutionLabel(for: settings.height)
                customWidthText = String(settings.width)
                customHeightText = String(settings.height)
                onCompositionChange(aspectRatio, resolution, frameRate)
            }
            refreshPreview()
            isRecoveryPromptPresented = session.recoveryCandidate != nil
        }
        .onDisappear {
            commitProjectName()
            playbackTask?.cancel()
            previewRenderer.pauseAudio()
            previewRenderer.cancel()
            let session = session
            Task { @MainActor in try? await session.flush() }
        }
        .onChange(of: currentFrame) { _ in
            refreshPreview()
            if isPlaying {
                previewRenderer.updateAudio(project: session.document, assetURLs: session.resolvedAssetURLs(), frame: Int64(currentFrame))
            }
        }
        .onChange(of: session.document) { _ in refreshPreview() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)) { _ in
            playbackTask?.cancel()
            playbackTask = nil
            isPlaying = false
            previewRenderer.releaseTransientResources()
        }
        .overlay {
            if session.isSaving {
                ZStack {
                    Color.black.opacity(0.42).ignoresSafeArea()
                    VStack(spacing: 10) {
                        ProgressView().tint(.white)
                        Text("Saving project package…")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .padding(18)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .confirmationDialog("Recover Unsaved Changes?", isPresented: $isRecoveryPromptPresented, titleVisibility: .visible) {
            Button("Recover") {
                do {
                    try session.recoverChanges()
                    projectName = session.document.name
                    if let settings = session.composition?.settings {
                        aspectRatio = "\(settings.width):\(settings.height)"
                        resolution = Self.resolutionLabel(for: settings.height)
                        frameRate = Int(settings.frameRate.framesPerSecond.rounded())
                        onCompositionChange(aspectRatio, resolution, frameRate)
                    }
                    refreshPreview()
                } catch {
                    saveError = error.localizedDescription
                }
            }
            Button("Start Fresh", role: .destructive) {
                Task { @MainActor in
                    do { try await session.discardRecovery() }
                    catch { saveError = error.localizedDescription }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("An autosaved version of this project was found. Recover it or discard it and start with the saved project.")
        }
        .onChange(of: session.selectedLayerIDs) { ids in
            selectedLayerID = ids.sorted { $0.uuidString < $1.uuidString }.first
        }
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
                        .onSubmit(perform: commitProjectName)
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
                .onSubmit(perform: commitProjectName)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
             settingsButton
            exportButton
        }
    }

    private var saveButton: some View {
        Button {
            commitProjectName()
            Task { @MainActor in
                do { _ = try await session.saveProject() }
                catch { saveError = error.localizedDescription }
            }
        } label: {
            VStack(spacing: 1) {
                if session.isSaving {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: session.isDirty ? "square.and.arrow.down" : "checkmark.circle.fill")
                        .font(.headline.weight(.medium))
                        .foregroundStyle(session.isDirty ? EditorPalette.foreground : EditorPalette.accent)
                }
                Text(session.isSaving ? "Saving" : (session.isDirty ? "Save" : "Saved"))
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(EditorPalette.muted)
            }
            .frame(minWidth: 42, minHeight: 44)
        }
        .disabled(session.isSaving)
        .accessibilityLabel(session.isSaving ? "Saving project" : (session.isDirty ? "Save project" : "Project saved"))
    }

    @ViewBuilder
    private var saveAsButton: some View {
        if let url = session.savedPackageURL {
            ShareLink(item: url) {
                Image(systemName: "square.and.arrow.up")
                    .font(.headline.weight(.medium))
                    .frame(minWidth: 40, minHeight: 44)
            }
            .disabled(session.isSaving)
            .accessibilityLabel("Save a copy to Files or share project")
        } else {
            Button {
                saveError = "Save the project once before creating a copy."
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.headline.weight(.medium))
                    .foregroundStyle(EditorPalette.muted)
                    .frame(minWidth: 40, minHeight: 44)
            }
            .accessibilityLabel("Save a copy")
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
            let settings = session.composition?.settings ?? CompositionSettings()
            let previewScale = min(
                proxy.size.width / CGFloat(max(settings.width, 1)),
                proxy.size.height / CGFloat(max(settings.height, 1))
            )
            ZStack {
                Color.black
                if let renderer = previewRenderer.metalRenderer {
                    MetalPreviewSurface(renderer: renderer)
                        .aspectRatio(CGFloat(settings.width) / CGFloat(settings.height), contentMode: .fit)
                        .frame(maxWidth: proxy.size.width, maxHeight: proxy.size.height)
                        .scaleEffect(previewIsFit ? 1 : 0.96)
                } else {
                    Text(previewRenderer.errorMessage ?? "Metal preview unavailable")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                if let message = previewRenderer.errorMessage, previewRenderer.metalRenderer != nil {
                    Text(message)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 8))
                        .padding(8)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .overlay {
                if let selectedID = selectedLayerID,
                   let selected = layers.first(where: { $0.id == selectedID }),
                   selected.type != .audio,
                   let layerSize = previewRenderer.layerSizes[selectedID] {
                    let fitScale: CGFloat = previewIsFit ? 1 : 0.96
                    let displayScale = previewScale * fitScale
                    let rawWidth = layerSize.width * abs(CGFloat(selected.properties.scaleX))
                    let rawHeight = layerSize.height * abs(CGFloat(selected.properties.scaleY))
                    let radians = CGFloat(selected.properties.rotationDegrees) * .pi / 180
                    let boundsWidth = abs(rawWidth * cos(radians)) + abs(rawHeight * sin(radians))
                    let boundsHeight = abs(rawWidth * sin(radians)) + abs(rawHeight * cos(radians))
                    let compositionOriginX = (proxy.size.width - CGFloat(settings.width) * displayScale) / 2
                    let compositionOriginY = (proxy.size.height - CGFloat(settings.height) * displayScale) / 2
                    let centerX = compositionOriginX + (CGFloat(settings.width) / 2 + CGFloat(selected.properties.positionX)) * displayScale
                    let centerY = compositionOriginY + (CGFloat(settings.height) / 2 + CGFloat(selected.properties.positionY)) * displayScale
                    Rectangle()
                        .stroke(EditorPalette.accent, style: StrokeStyle(lineWidth: 1, dash: [5, 3]))
                        .frame(width: max(32, boundsWidth * displayScale + 18), height: max(32, boundsHeight * displayScale + 18))
                        .contentShape(Rectangle())
                        .position(x: centerX, y: centerY)
                        .gesture(
                            DragGesture(minimumDistance: 2)
                                .onChanged { value in
                                    previewRenderer.setInteractiveTransformOverride(
                                        selectedID,
                                        deltaX: Double(value.translation.width / max(displayScale, 0.0001)),
                                        deltaY: Double(value.translation.height / max(displayScale, 0.0001))
                                    )
                                }
                                .onEnded { value in
                                    let deltaX = Double(value.translation.width / max(displayScale, 0.0001))
                                    let deltaY = Double(value.translation.height / max(displayScale, 0.0001))
                                    try? session.moveLayerPreview(selectedID, deltaX: deltaX, deltaY: deltaY)
                                    previewRenderer.clearInteractiveTransformOverride(selectedID)
                                    refreshPreview()
                                }
                        )
                }
            }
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

    private func refreshPreview() {
        previewRenderer.render(
            project: session.document,
            assetURLs: session.resolvedAssetURLs(),
            frame: Int64(max(0, currentFrame))
        )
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
                session.playheadFrame = Int64(currentFrame)
            }
            Button {
                togglePlayback()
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
                session.playheadFrame = Int64(currentFrame)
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
            .simultaneousGesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { value in
                        guard timelineInteraction == .idle || timelineInteraction == .panning,
                              abs(value.translation.width) > abs(value.translation.height),
                              value.startLocation.y >= 36,
                              value.startLocation.y <= geometry.size.height - 64 else { return }
                        if timelinePanStartOrigin == nil {
                            timelinePanStartOrigin = timelineOriginFrame
                            timelineInteraction = .panning
                        }
                        let origin = timelinePanStartOrigin ?? timelineOriginFrame
                        timelineOriginFrame = max(0, origin - Double(value.translation.width) / Double(timelineZoom))
                    }
                    .onEnded { _ in
                        timelinePanStartOrigin = nil
                        if timelineInteraction == .panning { timelineInteraction = .idle }
                    }
            )
            .simultaneousGesture(
                MagnificationGesture()
                    .onChanged { scale in
                        if timelineInteraction != .zooming {
                            timelineInteraction = .zooming
                            pinchStartZoom = timelineZoom
                        }
                        let initialZoom = pinchStartZoom ?? timelineZoom
                        let centerFrame = timelineOriginFrame + (Double(geometry.size.width) / 2) / Double(initialZoom)
                        let nextZoom = min(max(initialZoom * scale, 0.04), 8)
                        timelineOriginFrame = max(0, centerFrame - (Double(geometry.size.width) / 2) / Double(nextZoom))
                        timelineZoom = nextZoom
                    }
                    .onEnded { _ in
                        pinchStartZoom = nil
                        if timelineInteraction == .zooming { timelineInteraction = .idle }
                    }
            )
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
        HStack(spacing: 5) {
            Text("TIMELINE")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(EditorPalette.muted)
            Button { timelineOriginFrame = max(0, timelineOriginFrame - 150) } label: {
                Image(systemName: "chevron.left").font(.caption2.weight(.bold)).frame(width: 24, height: 24)
            }.accessibilityLabel("Pan timeline earlier")
            Button { timelineOriginFrame += 150 } label: {
                Image(systemName: "chevron.right").font(.caption2.weight(.bold)).frame(width: 24, height: 24)
            }.accessibilityLabel("Pan timeline later")
        }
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
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    ForEach(0..<9, id: \.self) { index in
                        let frame = Int64(max(0, timelineOriginFrame + Double(index) * (Double(geometry.size.width) / Double(timelineZoom) / 8)))
                        VStack(spacing: 2) {
                            Rectangle()
                                .fill(index == 4 ? EditorPalette.accent : (index.isMultiple(of: 2) ? Color.white.opacity(0.65) : EditorPalette.muted))
                                .frame(width: index == 4 ? 2 : 1, height: index.isMultiple(of: 2) ? 7 : 4)
                            Text(String(format: "%02d:%02d", Int(frame) / (frameRate * 60), (Int(frame) / frameRate) % 60))
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(index == 4 ? EditorPalette.accent : EditorPalette.muted)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                Rectangle()
                    .fill(EditorPalette.accent)
                    .frame(width: 2, height: 20)
                    .position(x: geometry.size.width / 2, y: 10)
            }
            .contentShape(Rectangle())
            .highPriorityGesture(DragGesture(minimumDistance: 0).onChanged { value in
                guard timelineInteraction == .idle || timelineInteraction == .scrubbing else { return }
                timelineInteraction = .scrubbing
                let normalized = min(max(value.location.x / max(geometry.size.width, 1), 0), 1)
                let visibleFrames = Double(geometry.size.width) / Double(timelineZoom)
                let frame = Int64(max(0, timelineOriginFrame + normalized * visibleFrames))
                currentFrame = Int(frame)
                session.playheadFrame = frame
            }.onEnded { _ in
                if timelineInteraction == .scrubbing { timelineInteraction = .idle }
            })
        }
        .frame(height: 28)
        .accessibilityLabel("Timeline ruler. Drag to scrub and pinch to zoom.")
    }

    private func layerRow(_ layer: TimelineLayer) -> some View {
        HStack(spacing: 7) {
            Button {
                selectedLayerID = layer.id
                session.select(layer.id)
            } label: {
                HStack(spacing: 6) {
                    Circle()
                        .fill(layer.type == .audio ? Color.blue : (layer.type == .text ? Color.purple : (layer.type == .shape ? Color.orange : Color.green)))
                        .frame(width: 6, height: 6)
                    Text(layer.name)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(EditorPalette.foreground.opacity(0.9))
                        .lineLimit(1)
                }
                .frame(width: 96, height: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
            GeometryReader { geometry in
                let startX = CGFloat(Double(layer.startFrame) - timelineOriginFrame) * timelineZoom
                let clipWidth = max(24, CGFloat(layer.durationFrames) * timelineZoom)
                ZStack(alignment: .leading) {
                    Rectangle().fill(EditorPalette.line.opacity(0.35)).frame(height: 1)
                    RoundedRectangle(cornerRadius: 5)
                        .fill(layer.type == .audio ? Color.blue.opacity(0.22) : (layer.type == .text ? Color.purple.opacity(0.22) : (layer.type == .shape ? Color.orange.opacity(0.22) : Color.green.opacity(0.22))))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(selectedLayerID == layer.id ? EditorPalette.accent : EditorPalette.line, lineWidth: selectedLayerID == layer.id ? 1.5 : 1))
                        .overlay(alignment: .leading) {
                            Text(layer.type.rawValue.capitalized)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(EditorPalette.foreground)
                                .lineLimit(1)
                                .padding(.leading, 9)
                        }
                        .frame(width: clipWidth, height: 30)
                        .offset(x: startX)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedLayerID = layer.id
                            session.select(layer.id)
                        }
                        .highPriorityGesture(DragGesture(minimumDistance: 4).onChanged { _ in
                            if timelineInteraction == .idle || timelineInteraction == .moving(layer.id) {
                                timelineInteraction = .moving(layer.id)
                            }
                        }.onEnded { value in
                            defer { timelineInteraction = .idle }
                            guard timelineInteraction == .moving(layer.id) else { return }
                            let delta = Int64((value.translation.width / timelineZoom).rounded())
                            let proposed = max(0, layer.startFrame + delta)
                            let snapCandidates = [session.playheadFrame] + layers.filter { $0.id != layer.id }.flatMap { [$0.startFrame, $0.endFrame] }
                            let threshold = Int64(max(1, (8 / timelineZoom).rounded()))
                            let snapped = TimelineSnapping.snappedFrame(proposed, candidates: snapCandidates, thresholdFrames: threshold)
                            try? session.move(layer.id, to: snapped)
                        })
                    if layer.type == .audio, let samples = previewRenderer.waveforms[layer.id], !samples.isEmpty {
                        Canvas { context, size in
                            var waveformPath = Path()
                            let middle = size.height / 2
                            for index in samples.indices {
                                let x = CGFloat(index) / CGFloat(max(samples.count - 1, 1)) * size.width
                                let amplitude = CGFloat(samples[index]) * size.height * 0.44
                                waveformPath.move(to: CGPoint(x: x, y: middle - amplitude))
                                waveformPath.addLine(to: CGPoint(x: x, y: middle + amplitude))
                            }
                            context.stroke(waveformPath, with: .color(.blue.opacity(0.9)), lineWidth: 1)
                        }
                        .frame(width: clipWidth, height: 26)
                        .offset(x: startX)
                        .allowsHitTesting(false)
                    }
                    HStack(spacing: 0) {
                        Capsule().fill(EditorPalette.accent).frame(width: 4, height: 20)
                            .highPriorityGesture(DragGesture(minimumDistance: 3).onChanged { _ in
                                timelineInteraction = .trimmingStart(layer.id)
                            }.onEnded { value in
                                defer { timelineInteraction = .idle }
                                guard timelineInteraction == .trimmingStart(layer.id) else { return }
                                let delta = Int64((value.translation.width / timelineZoom).rounded())
                                let proposed = max(0, layer.startFrame + delta)
                                let candidates = [session.playheadFrame] + layers.filter { $0.id != layer.id }.flatMap { [$0.startFrame, $0.endFrame] }
                                let snapped = TimelineSnapping.snappedFrame(proposed, candidates: candidates, thresholdFrames: Int64(max(1, (8 / timelineZoom).rounded())))
                                try? session.trimStart(layer.id, to: snapped)
                            })
                        Spacer(minLength: 0)
                        Capsule().fill(EditorPalette.accent).frame(width: 4, height: 20)
                            .highPriorityGesture(DragGesture(minimumDistance: 3).onChanged { _ in
                                timelineInteraction = .trimmingEnd(layer.id)
                            }.onEnded { value in
                                defer { timelineInteraction = .idle }
                                guard timelineInteraction == .trimmingEnd(layer.id) else { return }
                                let delta = Int64((value.translation.width / timelineZoom).rounded())
                                let proposed = max(layer.startFrame + 1, layer.endFrame + delta)
                                let candidates = [session.playheadFrame] + layers.filter { $0.id != layer.id }.flatMap { [$0.startFrame, $0.endFrame] }
                                let snapped = TimelineSnapping.snappedFrame(proposed, candidates: candidates, thresholdFrames: Int64(max(1, (8 / timelineZoom).rounded())))
                                try? session.trimEnd(layer.id, to: snapped)
                            })
                    }
                    .frame(width: clipWidth, height: 30)
                    .offset(x: startX)
                    .allowsHitTesting(selectedLayerID == layer.id)
                }
                .frame(width: geometry.size.width, height: 44, alignment: .leading)
                .clipped()
            }
            .frame(height: 44)
        }
        .frame(height: 44)
        .background(session.selectedLayerIDs.contains(layer.id) ? EditorPalette.accent.opacity(0.07) : .clear)
        .onLongPressGesture { session.select(layer.id, extending: true) }
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
        .contextMenu {
            if layer.type == .text || layer.type == .shape {
                Button {
                    contentLayerID = layer.id
                    isContentEditorPresented = true
                } label: { Label("Edit Content", systemImage: "slider.horizontal.3") }
            }
            Button { openTransform(for: layer) } label: { Label("Transform", systemImage: "move.3d") }
            Button {
                renameLayerID = layer.id
                renameText = layer.name
                isRenamePresented = true
            } label: { Label("Rename", systemImage: "pencil") }
            Button {
                session.select(layer.id)
                try? session.duplicateSelected()
            } label: { Label("Duplicate", systemImage: "plus.square.on.square") }
            Button(role: .destructive) {
                session.select(layer.id)
                try? session.deleteSelected()
            } label: { Label("Delete", systemImage: "trash") }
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
            } else if selectedAddCategory == .media || selectedAddCategory == .audio {
                Button {
                    isMediaImporterPresented = true
                } label: {
                    Label(selectedAddCategory == .audio ? "Import Audio File" : "Import Image or Video", systemImage: "square.and.arrow.down")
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
                        ForEach(["16:9", "9:16", "1:1", "4:5", "4:3", "3:2", "Custom"] + (["16:9", "9:16", "1:1", "4:5", "4:3", "3:2", "Custom"].contains(aspectRatio) ? [] : [aspectRatio]), id: \.self) { ratio in
                            Text(ratio).tag(ratio)
                        }
                    }
                    Picker("Resolution", selection: $resolution) {
                        ForEach(["480p", "720p", "1080p", "2K", "4K", "Custom"] + (["480p", "720p", "1080p", "2K", "4K", "Custom"].contains(resolution) ? [] : [resolution]), id: \.self) { value in
                            Text(value).tag(value)
                        }
                    }
                    Picker("Frame rate", selection: $frameRate) {
                        ForEach([24, 25, 30, 50, 60, 120] + ([24, 25, 30, 50, 60, 120].contains(frameRate) ? [] : [frameRate]), id: \.self) { fps in
                            Text("\(fps) FPS").tag(fps)
                        }
                    }
                    TextField("Custom FPS (optional)", text: $customFrameRateText)
                        .keyboardType(.numberPad)
                    if aspectRatio == "Custom" || resolution == "Custom" {
                        HStack {
                            TextField("Width", text: $customWidthText).keyboardType(.numberPad)
                            Text("×")
                            TextField("Height", text: $customHeightText).keyboardType(.numberPad)
                        }
                    }
                }
                Section {
                    Text("Settings are checked against the current Metal device before they are applied. Final export is not available yet.")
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
                        do {
                            let fps = Int(customFrameRateText) ?? frameRate
                            guard (1...240).contains(fps) else { throw EditingError.invalidValue }
                            let dimensions: (width: Int, height: Int)
                            let savedRatio: String
                            if aspectRatio == "Custom" || resolution == "Custom" {
                                guard let width = Int(customWidthText), let height = Int(customHeightText),
                                      (1...16384).contains(width), (1...16384).contains(height) else {
                                    throw EditingError.invalidValue
                                }
                                dimensions = (width, height)
                                savedRatio = "\(width):\(height)"
                            } else {
                                dimensions = Self.compositionDimensions(resolution: resolution, ratio: aspectRatio)
                                savedRatio = aspectRatio
                            }
                            let currentSettings = session.composition?.settings ?? CompositionSettings()
                            let candidateSettings = CompositionSettings(
                                width: dimensions.width,
                                height: dimensions.height,
                                frameRate: try RationalFrameRate(fps),
                                durationFrames: currentSettings.durationFrames,
                                background: currentSettings.background
                            )
                            try previewRenderer.validate(candidateSettings)
                            try session.updateCompositionSettings(width: dimensions.width, height: dimensions.height, frameRate: fps)
                            frameRate = fps
                            customFrameRateText = ""
                            onCompositionChange(savedRatio, resolution, fps)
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


    private func commitProjectName() {
        let trimmed = projectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if session.document.name != trimmed {
            try? session.renameProject(trimmed)
        }
        onRename(trimmed)
    }

    private func togglePlayback() {
        guard let composition = session.composition else { return }
        if isPlaying {
            isPlaying = false
            playbackTask?.cancel()
            playbackTask = nil
            previewRenderer.pauseAudio()
            return
        }
        let settings = composition.settings
        let frameDuration = max(1, Int64(1_000_000_000 * Double(settings.frameRate.denominator) / Double(settings.frameRate.numerator)))
        let assets = session.resolvedAssetURLs()
        previewRenderer.playAudio(project: session.document, assetURLs: assets, frame: Int64(currentFrame))
        isPlaying = true
        playbackTask?.cancel()
        playbackTask = Task { @MainActor in
            while !Task.isCancelled && isPlaying {
                do { try await Task.sleep(nanoseconds: UInt64(frameDuration)) }
                catch { break }
                let nextFrame = currentFrame + 1
                if Int64(nextFrame) >= settings.durationFrames {
                    currentFrame = 0
                    session.playheadFrame = 0
                    previewRenderer.seekAudio(project: session.document, assetURLs: assets, frame: 0)
                    continue
                }
                currentFrame = nextFrame
                session.playheadFrame = Int64(nextFrame)
            }
        }
    }

    private func openTransform(for layer: TimelineLayer) {
        transformLayerID = layer.id
        transformX = layer.properties.positionX
        transformY = layer.properties.positionY
        transformScaleX = layer.properties.scaleX
        transformScaleY = layer.properties.scaleY
        transformRotation = layer.properties.rotationDegrees
        transformAnchorX = layer.properties.anchorPointX
        transformAnchorY = layer.properties.anchorPointY
        isTransformPresented = true
    }

    private var transformSheet: some View {
        NavigationStack {
            Form {
                Section("Position") {
                    propertySlider("X", value: $transformX, range: -4000...4000, key: .positionX)
                    propertySlider("Y", value: $transformY, range: -4000...4000, key: .positionY)
                }
                Section("Scale") {
                    propertySlider("Width", value: $transformScaleX, range: 0.01...10, key: .scaleX)
                    propertySlider("Height", value: $transformScaleY, range: 0.01...10, key: .scaleY)
                }
                Section("Rotation") {
                    propertySlider("Degrees", value: $transformRotation, range: -360...360, key: .rotationDegrees)
                }
                Section("Anchor Point") {
                    propertySlider("Anchor X", value: $transformAnchorX, range: -1...2, key: .anchorPointX)
                    propertySlider("Anchor Y", value: $transformAnchorY, range: -1...2, key: .anchorPointY)
                }
            }
            .scrollContentBackground(.hidden)
            .background(EditorPalette.background)
            .navigationTitle("Transform")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { isTransformPresented = false }
                }
            }
        }
        .tint(EditorPalette.accent)
    }

    private func propertySlider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, key: LayerPropertyKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(value.wrappedValue.formatted(.number.precision(.fractionLength(2))))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range, onEditingChanged: { editing in
                guard !editing, let id = transformLayerID else { return }
                try? session.setProperty(id, key: key, value: value.wrappedValue)
            })
        }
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
        case .shapes, .text: return true
        case .media, .audio, .elements, .presets, .threeD, .drawing, .vectorDrawing: return false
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

private struct LayerContentEditorSheet: View {
    let layer: TimelineLayer
    let onSave: (LayerContent) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var fontName: String
    @State private var fontSize: Double
    @State private var textColor: Color
    @State private var textAlignment: TextAlignment
    @State private var shapeKind: ShapeKind
    @State private var fillColor: Color
    @State private var strokeColor: Color
    @State private var strokeWidth: Double
    @State private var cornerRadius: Double
    @State private var polygonSides: Int

    init(layer: TimelineLayer, onSave: @escaping (LayerContent) -> Void) {
        self.layer = layer
        self.onSave = onSave
        let textContent = layer.content?.text ?? TextLayerContent(text: layer.name)
        let shapeContent = layer.content?.shape ?? ShapeLayerContent()
        _text = State(initialValue: textContent.text)
        _fontName = State(initialValue: textContent.fontName)
        _fontSize = State(initialValue: textContent.fontSize)
        _textColor = State(initialValue: Self.color(textContent.color))
        _textAlignment = State(initialValue: textContent.alignment)
        _shapeKind = State(initialValue: shapeContent.kind)
        _fillColor = State(initialValue: Self.color(shapeContent.fill))
        _strokeColor = State(initialValue: Self.color(shapeContent.stroke))
        _strokeWidth = State(initialValue: shapeContent.strokeWidth)
        _cornerRadius = State(initialValue: shapeContent.cornerRadius)
        _polygonSides = State(initialValue: shapeContent.polygonSides)
    }

    var body: some View {
        NavigationStack {
            Form {
                if layer.type == .text {
                    Section("Text Content") {
                        TextEditor(text: $text).frame(minHeight: 110)
                        TextField("Font name", text: $fontName)
                        HStack {
                            Text("Font size")
                            Spacer()
                            Text(fontSize.formatted(.number.precision(.fractionLength(0)))).monospacedDigit()
                        }
                        Slider(value: $fontSize, in: 1...512, step: 1)
                        ColorPicker("Text color", selection: $textColor, supportsOpacity: true)
                        Picker("Alignment", selection: $textAlignment) {
                            Text("Left").tag(TextAlignment.leading)
                            Text("Center").tag(TextAlignment.center)
                            Text("Right").tag(TextAlignment.trailing)
                        }
                    }
                } else if layer.type == .shape {
                    Section("Shape") {
                        Picker("Type", selection: $shapeKind) {
                            ForEach(ShapeKind.allCases, id: .self) { kind in
                                Text(kind.rawValue.capitalized).tag(kind)
                            }
                        }
                        ColorPicker("Fill", selection: $fillColor, supportsOpacity: true)
                        ColorPicker("Stroke", selection: $strokeColor, supportsOpacity: true)
                        HStack {
                            Text("Stroke width")
                            Spacer()
                            Text(strokeWidth.formatted(.number.precision(.fractionLength(1)))).monospacedDigit()
                        }
                        Slider(value: $strokeWidth, in: 0...64, step: 0.5)
                        if shapeKind == .roundedRectangle {
                            HStack {
                                Text("Corner radius")
                                Spacer()
                                Text(cornerRadius.formatted(.number.precision(.fractionLength(0)))).monospacedDigit()
                            }
                            Slider(value: $cornerRadius, in: 0...248, step: 1)
                        }
                        if shapeKind == .polygon || shapeKind == .star {
                            Stepper("Sides: (polygonSides)", value: $polygonSides, in: 3...64)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(EditorPalette.background)
            .navigationTitle(layer.type == .text ? "Edit Text" : "Edit Shape")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if layer.type == .text {
                            onSave(LayerContent(text: TextLayerContent(
                                text: text, fontName: fontName, fontSize: fontSize,
                                color: Self.rgba(textColor), alignment: textAlignment
                            )))
                        } else {
                            onSave(LayerContent(shape: ShapeLayerContent(
                                kind: shapeKind, fill: Self.rgba(fillColor), stroke: Self.rgba(strokeColor),
                                strokeWidth: strokeWidth, cornerRadius: cornerRadius, polygonSides: polygonSides
                            )))
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(EditorPalette.accent)
    }

    private static func color(_ value: RGBAColor) -> Color {
        Color(.sRGB, red: value.red, green: value.green, blue: value.blue, opacity: value.alpha)
    }

    private static func rgba(_ value: Color) -> RGBAColor {
        let color = UIColor(value)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return RGBAColor(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
    }
}

