import AVFoundation
import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class EditorSession: ObservableObject {
    @Published private(set) var document: LumaProjectModel
    @Published private(set) var selectedLayerIDs = Set<UUID>()
    @Published var playheadFrame: Int64 = 0
    @Published private(set) var recoveryCandidate: LumaProjectModel?
    @Published private(set) var isDirty = true
    @Published private(set) var savedPackageURL: URL?
    @Published private(set) var isSaving = false

    private let packageStore: LumaProjectPackageStore
    private let autosave: ProjectAutosaveController
    private var commands: EditingCommandEngine?
    private var mediaFiles: [UUID: URL] = [:]
    private var hasChangesSinceOpen = false

    init(projectID: UUID, name: String, aspectRatio: String, resolution: String, frameRate: Int) {
        packageStore = LumaProjectPackageStore()
        autosave = ProjectAutosaveController(store: packageStore)
        let saved = try? packageStore.loadSavedProject(for: projectID)
        let recovered = (try? packageStore.recoverableProjects())?.first(where: { $0.id == projectID })
        let initial = saved?.project ?? Self.makeProject(
            id: projectID, name: name, aspectRatio: aspectRatio, resolution: resolution, frameRate: frameRate
        )
        let hasNewerRecovery = recovered.map { saved == nil || $0.modifiedAt > saved!.project.modifiedAt } ?? false
        document = initial
        recoveryCandidate = hasNewerRecovery ? recovered : nil
        commands = try? EditingCommandEngine(document: initial)
        if let saved {
            savedPackageURL = saved.url
            mediaFiles = Dictionary(uniqueKeysWithValues: saved.project.assets.map {
                ($0.id, saved.url.appendingPathComponent($0.relativePath))
            })
            isDirty = hasNewerRecovery
        } else {
            isDirty = true
        }
        if recovered != nil && !hasNewerRecovery {
            try? packageStore.deleteAutosave(for: projectID)
        }
    }

    var composition: Composition? {
        guard let id = document.defaultCompositionID else { return document.compositions.first }
        return document.compositions.first(where: { $0.id == id })
    }

    var layers: [TimelineLayer] { composition?.orderedLayers ?? [] }

    func resolvedAssetURLs() -> [UUID: URL] {
        var result = mediaFiles
        guard let packageURL = try? packageStore.autosavePackageURL(for: document.id) else { return result }
        for asset in document.assets where result[asset.id] == nil {
            let candidate = packageURL.appendingPathComponent(asset.relativePath).standardizedFileURL
            if candidate.path.hasPrefix(packageURL.standardizedFileURL.path + "/"), FileManager.default.fileExists(atPath: candidate.path) {
                result[asset.id] = candidate
            }
        }
        return result
    }
    var compositionID: UUID? { composition?.id }
    var canUndo: Bool { commands?.canUndo ?? false }
    var canRedo: Bool { commands?.canRedo ?? false }
    func select(_ id: UUID, extending: Bool = false) {
        if extending {
            if selectedLayerIDs.contains(id) { selectedLayerIDs.remove(id) }
            else { selectedLayerIDs.insert(id) }
        } else {
            selectedLayerIDs = [id]
        }
    }

    func importMedia(from sourceURL: URL) async throws -> UUID {
        guard let composition else { throw EditingError.compositionNotFound(UUID()) }
        let hasScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if hasScope { sourceURL.stopAccessingSecurityScopedResource() } }
        guard FileManager.default.fileExists(atPath: sourceURL.path) else { throw ProjectPackageError.assetSourceUnavailable(UUID()) }
        let ext = sourceURL.pathExtension.isEmpty ? "bin" : sourceURL.pathExtension.lowercased()
        let contentType = UTType(filenameExtension: ext)
        let layerType: LayerType = contentType?.conforms(to: .audio) == true ? .audio : (contentType?.conforms(to: .image) == true ? .image : .video)
        let base = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let mediaDirectory = base.appendingPathComponent("Luma/Media/\(document.id.uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: mediaDirectory, withIntermediateDirectories: true)
        let assetID = UUID()
        let destination = mediaDirectory.appendingPathComponent("\(assetID.uuidString).\(ext)")
        try await Task.detached(priority: .userInitiated) {
            try FileManager.default.copyItem(at: sourceURL, to: destination)
        }.value
        do {
        let attributes = try? FileManager.default.attributesOfItem(atPath: destination.path)
        let asset = MediaAsset(id: assetID, relativePath: "Assets/\(assetID.uuidString).\(ext)", mediaType: layerType, byteCount: (attributes?[.size] as? NSNumber)?.int64Value)
        let metadata: MediaAssetMetadata?
        if layerType == .image {
            metadata = nil
        } else {
            let inspected = try await MediaAssetInspector.inspect(destination)
            if layerType == .audio && !inspected.hasAudio { throw MediaPipelineError.unreadableAsset }
            if layerType == .video && !inspected.hasVideo { throw MediaPipelineError.unreadableAsset }
            metadata = inspected
        }
        let sourceDurationFrames: Int64
        if let metadata, metadata.duration.isNumeric {
            let seconds = CMTimeGetSeconds(metadata.duration)
            let frames = seconds * composition.settings.frameRate.framesPerSecond
            guard seconds.isFinite, frames.isFinite, frames > 0, frames < Double(Int64.max) else {
                throw MediaPipelineError.unreadableAsset
            }
            sourceDurationFrames = max(1, Int64(ceil(frames)))
        } else {
            sourceDurationFrames = composition.settings.durationFrames
        }
        let duration = min(sourceDurationFrames, composition.settings.durationFrames)
        let layer = TimelineLayer(
            name: sourceURL.deletingPathExtension().lastPathComponent,
            type: layerType, order: Int64(composition.layers.count),
            startFrame: 0, sourceInFrame: 0, sourceOutFrame: duration,
            sourceDurationFrames: sourceDurationFrames, assetID: assetID
        )
            guard let commands else { throw EditingError.invalidValue }
            try commands.performTransaction([.addAsset(asset: asset), .addLayer(compositionID: composition.id, layer: layer)], label: "Import Media")
            mediaFiles[assetID] = destination
            synchronizeDocument()
            selectedLayerIDs = [layer.id]
            return layer.id
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
    }

    func addLayer(type: LayerType, name: String, at frame: Int64? = nil) throws -> UUID {
        guard let composition else { throw EditingError.compositionNotFound(UUID()) }
        let start = max(0, min(frame ?? playheadFrame, composition.settings.durationFrames - 1))
        let duration = min(Int64(300), composition.settings.durationFrames - start)
        guard duration > 0 else { throw EditingError.invalidValue }
        let content: LayerContent?
        switch type {
        case .text: content = LayerContent(text: TextLayerContent())
        case .shape: content = LayerContent(shape: ShapeLayerContent())
        default: content = nil
        }
        let layer = TimelineLayer(
            name: name, type: type, order: Int64(composition.layers.count),
            startFrame: start, sourceInFrame: 0, sourceOutFrame: duration, content: content
        )
        try perform(.addLayer(compositionID: composition.id, layer: layer), label: "Add \(name)")
        selectedLayerIDs = [layer.id]
        return layer.id
    }

    func duplicateSelected() throws {
        guard let compositionID else { return }
        let sourceIDs = selectedLayerIDs.sorted { $0.uuidString < $1.uuidString }
        guard !sourceIDs.isEmpty else { return }
        let oldIDs = Set(layers.map(\.id))
        try performTransaction(sourceIDs.map { .duplicateLayer(compositionID: compositionID, layerID: $0) }, label: "Duplicate Layers")
        selectedLayerIDs = Set(layers.filter { !oldIDs.contains($0.id) }.map(\.id))
    }

    func deleteSelected() throws {
        guard let compositionID else { return }
        let ids = layers.filter { selectedLayerIDs.contains($0.id) }.sorted { $0.order > $1.order }.map(\.id)
        guard !ids.isEmpty else { return }
        try performTransaction(ids.map { .removeLayer(compositionID: compositionID, layerID: $0) }, label: "Delete Layers")
        selectedLayerIDs.removeAll()
    }

    func renameProject(_ name: String) throws {
        try perform(.renameProject(name: name), label: "Rename Project")
    }

    func rename(_ id: UUID, to name: String) throws {
        guard let compositionID else { return }
        try perform(.renameLayer(compositionID: compositionID, layerID: id, name: name), label: "Rename Layer")
    }

    func move(_ id: UUID, to frame: Int64) throws {
        guard let compositionID else { return }
        try perform(.moveLayer(compositionID: compositionID, layerID: id, startFrame: frame), label: "Move Layer")
    }

    func trimStart(_ id: UUID, to frame: Int64) throws {
        guard let compositionID else { return }
        try perform(.trimStart(compositionID: compositionID, layerID: id, toFrame: frame), label: "Trim Layer Start")
    }

    func trimEnd(_ id: UUID, to frame: Int64) throws {
        guard let compositionID else { return }
        try perform(.trimEnd(compositionID: compositionID, layerID: id, toFrame: frame), label: "Trim Layer End")
    }

    func updateText(_ id: UUID, text: String, fontName: String = "Helvetica Neue",
                    fontSize: Double = 72, color: RGBAColor = RGBAColor(red: 1, green: 1, blue: 1),
                    alignment: TextAlignment = .center) throws {
        guard let compositionID, let layer = layers.first(where: { $0.id == id }), layer.type == .text else {
            throw EditingError.layerNotFound(id)
        }
        try perform(.setLayerContent(
            compositionID: compositionID,
            layerID: id,
            content: LayerContent(text: TextLayerContent(
                text: text, fontName: fontName, fontSize: fontSize, color: color, alignment: alignment
            ), shape: layer.content?.shape)
        ), label: "Edit Text")
    }

    func updateShape(_ id: UUID, kind: ShapeKind, fill: RGBAColor, stroke: RGBAColor,
                     strokeWidth: Double, cornerRadius: Double = 24, polygonSides: Int = 6) throws {
        guard let compositionID, let layer = layers.first(where: { $0.id == id }), layer.type == .shape else {
            throw EditingError.layerNotFound(id)
        }
        try perform(.setLayerContent(
            compositionID: compositionID,
            layerID: id,
            content: LayerContent(text: layer.content?.text, shape: ShapeLayerContent(
                kind: kind, fill: fill, stroke: stroke, strokeWidth: strokeWidth,
                cornerRadius: cornerRadius, polygonSides: polygonSides
            ))
        ), label: "Edit Shape")
    }

    func updateCompositionSettings(width: Int, height: Int, frameRate: Int) throws {
        guard let composition else { return }
        guard (1...16384).contains(width), (1...16384).contains(height), (1...240).contains(frameRate) else { throw EditingError.invalidValue }
        let settings = CompositionSettings(
            width: width, height: height,
            frameRate: try RationalFrameRate(Int32(frameRate)),
            durationFrames: composition.settings.durationFrames,
            background: composition.settings.background
        )
        try perform(.setCompositionSettings(compositionID: composition.id, settings: settings), label: "Composition Settings")
    }

    func setProperty(_ id: UUID, key: LayerPropertyKey, value: Double) throws {
        guard let compositionID else { return }
        try perform(.setProperty(compositionID: compositionID, layerID: id, key: key, value: value), label: "Transform Layer")
    }

    func moveLayerPreview(_ id: UUID, deltaX: Double, deltaY: Double) throws {
        guard let compositionID, let layer = layers.first(where: { $0.id == id }) else { return }
        try performTransaction([
            .setProperty(compositionID: compositionID, layerID: id, key: .positionX, value: layer.properties.positionX + deltaX),
            .setProperty(compositionID: compositionID, layerID: id, key: .positionY, value: layer.properties.positionY + deltaY)
        ], label: "Move Layer")
    }

    func undo() throws {
        try commands?.undo()
        synchronizeDocument()
    }

    func redo() throws {
        try commands?.redo()
        synchronizeDocument()
    }

    func flush() async throws {
        guard recoveryCandidate == nil, hasChangesSinceOpen, !isSaving else { return }
        try await autosave.flush(document, mediaFiles: resolvedAssetURLs())
    }

    func recoverChanges() throws {
        guard let recovered = recoveryCandidate else { return }
        try ProjectValidator.validate(recovered)
        document = recovered
        commands = try EditingCommandEngine(document: recovered)
        mediaFiles.removeAll()
        recoveryCandidate = nil
        isDirty = true
        hasChangesSinceOpen = true
        synchronizeDocument()
    }

    func discardRecovery() async throws {
        guard recoveryCandidate != nil else { return }
        let hadLocalChanges = hasChangesSinceOpen
        await autosave.cancelPendingAndWait()
        try await Task.detached(priority: .utility) { try packageStore.deleteAutosave(for: document.id) }.value
        recoveryCandidate = nil
        hasChangesSinceOpen = hadLocalChanges
        isDirty = savedPackageURL == nil || hadLocalChanges
        if hadLocalChanges { synchronizeDocument() }
    }

    @discardableResult
    func saveProject(copy: Bool = false) async throws -> URL {
        guard recoveryCandidate == nil, !isSaving else { throw EditingError.invalidValue }
        let documents = try FileManager.default.url(
            for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        let folder = documents.appendingPathComponent(copy ? "Luma Project Copies" : "Luma Projects", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let baseName = Self.safeFileName(document.name)
        var destination = folder.appendingPathComponent(baseName).appendingPathExtension("lumapjf")
        if FileManager.default.fileExists(atPath: destination.path) {
            let existing = try? packageStore.open(from: destination)
            if existing?.id != document.id {
                destination = folder.appendingPathComponent("\(baseName)-\(UUID().uuidString.prefix(8))").appendingPathExtension("lumapjf")
            }
        }
        isSaving = true
        defer { isSaving = false }
        await autosave.cancelPendingAndWait()
        let projectSnapshot = document
        let assetURLs = resolvedAssetURLs()
        let projectID = document.id
        let saved = try await Task.detached(priority: .userInitiated) {
            let saved = try packageStore.save(projectSnapshot, mediaFiles: assetURLs, to: destination)
            try packageStore.deleteAutosave(for: projectID)
            return saved
        }.value
        document = saved
        commands = try EditingCommandEngine(document: saved)
        mediaFiles = Dictionary(uniqueKeysWithValues: saved.assets.map {
            ($0.id, destination.appendingPathComponent($0.relativePath))
        })
        savedPackageURL = destination
        isDirty = false
        hasChangesSinceOpen = false
        return destination
    }

    private static func safeFileName(_ value: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:?%*|\"<>")
        let normalized = value.components(separatedBy: forbidden)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".")))
        return String((normalized.isEmpty ? "Luma_Project" : normalized).prefix(100))
    }

    private func perform(_ command: EditingCommand, label: String) throws {
        try performTransaction([command], label: label)
    }

    private func performTransaction(_ operations: [EditingCommand], label: String) throws {
        guard let commands else { throw EditingError.invalidValue }
        try commands.performTransaction(operations, label: label)
        synchronizeDocument()
    }

    private func synchronizeDocument() {
        guard let commands else { return }
        document = commands.document
        isDirty = true
        hasChangesSinceOpen = true
        selectedLayerIDs = Set(selectedLayerIDs.filter { id in document.compositions.contains { $0.layers.contains(where: { $0.id == id }) } })
        if recoveryCandidate == nil {
            autosave.schedule(document, mediaFiles: resolvedAssetURLs())
        }
    }

    private static func makeProject(id: UUID, name: String, aspectRatio: String, resolution: String, frameRate: Int) -> LumaProjectModel {
        let dimensions = dimensions(for: resolution, aspectRatio: aspectRatio)
        let settings = (try? CompositionSettings(
            width: dimensions.width, height: dimensions.height,
            frameRate: RationalFrameRate(Int32(min(max(frameRate, 1), 240))),
            durationFrames: Int64(min(max(frameRate, 1), 240) * 30)
        )) ?? CompositionSettings()
        return (try? LumaProjectFactory.create(name: name, settings: settings)).map { project in
            var identified = project
            identified.id = id
            return identified
        } ?? LumaProjectModel(id: id, name: name, compositions: [Composition(name: "Main Composition")])
    }

    private static func dimensions(for resolution: String, aspectRatio: String) -> (width: Int, height: Int) {
        let height: Int
        switch resolution {
        case "480p": height = 480
        case "720p": height = 720
        case "2K": height = 1440
        case "4K": height = 2160
        default: height = 1080
        }
        let parts = aspectRatio.split(separator: ":").compactMap { Int($0) }
        let ratio = parts.count == 2 && parts.allSatisfy({ $0 > 0 }) ? Double(parts[0]) / Double(parts[1]) : 16.0 / 9.0
        let width = Int((Double(height) * ratio).rounded())
        return (min(max(width, 1), 16384), min(max(height, 1), 16384))
    }
}
