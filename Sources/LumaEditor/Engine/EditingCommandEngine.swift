import Foundation

public enum LayerPropertyKey {
    case opacity, positionX, positionY, scaleX, scaleY, rotationDegrees, anchorPointX, anchorPointY
}

public enum EditingCommand {
    case renameProject(name: String)
    case addAsset(asset: MediaAsset)
    case addLayer(compositionID: UUID, layer: TimelineLayer)
    case removeLayer(compositionID: UUID, layerID: UUID)
    case duplicateLayer(compositionID: UUID, layerID: UUID)
    case reorderLayer(compositionID: UUID, layerID: UUID, destinationIndex: Int)
    case moveLayer(compositionID: UUID, layerID: UUID, startFrame: Int64)
    case splitLayer(compositionID: UUID, layerID: UUID, atFrame: Int64)
    case trimStart(compositionID: UUID, layerID: UUID, toFrame: Int64)
    case trimEnd(compositionID: UUID, layerID: UUID, toFrame: Int64)
    case renameLayer(compositionID: UUID, layerID: UUID, name: String)
    case setProperty(compositionID: UUID, layerID: UUID, key: LayerPropertyKey, value: Double)
    case setLayerContent(compositionID: UUID, layerID: UUID, content: LayerContent)
    case setCompositionSettings(compositionID: UUID, settings: CompositionSettings)
}

public enum EditingError: Error, Equatable {
    case compositionNotFound(UUID)
    case layerNotFound(UUID)
    case invalidDestination
    case invalidValue
    case lockedLayer(UUID)
    case emptyTransaction
}

public struct EditingHistoryEntry: Equatable {
    public let label: String
    public let committedAt: Date
}

public final class EditingCommandEngine {
    public private(set) var document: LumaProjectModel
    public private(set) var revision: UInt64 = 0
    public private(set) var history: [EditingHistoryEntry] = []
    private var undoDocuments: [LumaProjectModel] = []
    private var redoDocuments: [LumaProjectModel] = []
    private let historyLimit: Int
    private let didCommit: ((LumaProjectModel) -> Void)?

    public init(document: LumaProjectModel, historyLimit: Int = 100,
                didCommit: ((LumaProjectModel) -> Void)? = nil) throws {
        try ProjectValidator.validate(document)
        self.document = document
        self.historyLimit = max(1, historyLimit)
        self.didCommit = didCommit
    }

    public var canUndo: Bool { !undoDocuments.isEmpty }
    public var canRedo: Bool { !redoDocuments.isEmpty }

    public func perform(_ command: EditingCommand, label: String = "Edit") throws {
        try performTransaction([command], label: label)
    }

    public func performTransaction(_ commands: [EditingCommand], label: String = "Edit") throws {
        guard !commands.isEmpty else { throw EditingError.emptyTransaction }
        var candidate = document
        for command in commands { try Self.apply(command, to: &candidate) }
        candidate.touch()
        try ProjectValidator.validate(candidate)
        undoDocuments.append(document)
        if undoDocuments.count > historyLimit { undoDocuments.removeFirst(undoDocuments.count - historyLimit) }
        redoDocuments.removeAll()
        document = candidate
        revision &+= 1
        history.append(EditingHistoryEntry(label: label, committedAt: .now))
        if history.count > historyLimit { history.removeFirst(history.count - historyLimit) }
        didCommit?(candidate)
    }

    public func undo() throws {
        guard let previous = undoDocuments.popLast() else { return }
        redoDocuments.append(document)
        document = previous
        revision &+= 1
        didCommit?(document)
    }

    public func redo() throws {
        guard let next = redoDocuments.popLast() else { return }
        undoDocuments.append(document)
        document = next
        revision &+= 1
        didCommit?(document)
    }

    private static func apply(_ command: EditingCommand, to project: inout LumaProjectModel) throws {
        switch command {
        case let .renameProject(name):
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { throw ProjectValidationError.emptyName }
            project.name = trimmed
        case let .addAsset(asset):
            guard !project.assets.contains(where: { $0.id == asset.id }) else { throw ProjectValidationError.duplicateAssetID }
            project.assets.append(asset)
        case let .addLayer(compositionID, layer):
            try updateComposition(compositionID, in: &project) { composition in
                guard !composition.layers.contains(where: { $0.id == layer.id }) else { throw ProjectValidationError.duplicateLayerID }
                var inserted = layer
                let maximumOrder = composition.layers.map(\.order).max() ?? -1
                let nextOrder = maximumOrder.addingReportingOverflow(1)
                guard !nextOrder.overflow else { throw EditingError.invalidValue }
                inserted.order = nextOrder.partialValue
                composition.layers.append(inserted)
            }
        case let .removeLayer(compositionID, layerID):
            try updateComposition(compositionID, in: &project) { composition in
                guard let index = composition.layers.firstIndex(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
                guard !composition.layers[index].isLocked else { throw EditingError.lockedLayer(layerID) }
                composition.layers.remove(at: index)
                for trackIndex in composition.tracks.indices {
                    composition.tracks[trackIndex].layerIDs.removeAll { $0 == layerID }
                }
                let ordered = composition.orderedLayers
                composition.layers = ordered.enumerated().map { entry in
                    var layer = entry.element
                    layer.order = Int64(entry.offset)
                    return layer
                }
            }
        case let .duplicateLayer(compositionID, layerID):
            try updateComposition(compositionID, in: &project) { composition in
                guard let source = composition.layers.first(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
                guard !source.isLocked else { throw EditingError.lockedLayer(layerID) }
                var copy = source
                copy.id = UUID()
                copy.name += " Copy"
                let maximumOrder = composition.layers.map(\.order).max() ?? -1
                let nextOrder = maximumOrder.addingReportingOverflow(1)
                guard !nextOrder.overflow else { throw EditingError.invalidValue }
                copy.order = nextOrder.partialValue
                composition.layers.append(copy)
                for trackIndex in composition.tracks.indices {
                    if composition.tracks[trackIndex].layerIDs.contains(layerID) {
                        composition.tracks[trackIndex].layerIDs.append(copy.id)
                    }
                }
            }
        case let .reorderLayer(compositionID, layerID, destinationIndex):
            try updateComposition(compositionID, in: &project) { composition in
                var ordered = composition.orderedLayers
                guard let sourceIndex = ordered.firstIndex(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
                guard destinationIndex >= 0, destinationIndex < ordered.count else { throw EditingError.invalidDestination }
                let item = ordered.remove(at: sourceIndex)
                ordered.insert(item, at: destinationIndex)
                composition.layers = ordered.enumerated().map { entry in
                    var layer = entry.element
                    layer.order = Int64(entry.offset)
                    return layer
                }
                let positions = Dictionary(uniqueKeysWithValues: ordered.enumerated().map { ($0.element.id, $0.offset) })
                for trackIndex in composition.tracks.indices {
                    composition.tracks[trackIndex].layerIDs.sort { (positions[$0] ?? Int.max) < (positions[$1] ?? Int.max) }
                }
            }
        case let .moveLayer(compositionID, layerID, startFrame):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, compositionDuration in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                guard startFrame >= 0 else { throw EditingError.invalidValue }
                layer.startFrame = startFrame
                guard layer.endFrame <= compositionDuration else { throw EditingError.invalidValue }
            }
        case let .splitLayer(compositionID, layerID, atFrame):
            try updateComposition(compositionID, in: &project) { composition in
                guard let index = composition.layers.firstIndex(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
                let source = composition.layers[index]
                guard !source.isLocked else { throw EditingError.lockedLayer(layerID) }
                let (left, right) = try TimelineEditing.split(source, atTimelineFrame: atFrame)
                var ordered = composition.orderedLayers
                guard let orderedIndex = ordered.firstIndex(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
                ordered[orderedIndex] = left
                ordered.insert(right, at: orderedIndex + 1)
                for trackIndex in composition.tracks.indices {
                    if let memberIndex = composition.tracks[trackIndex].layerIDs.firstIndex(of: layerID) {
                        composition.tracks[trackIndex].layerIDs.insert(right.id, at: memberIndex + 1)
                    }
                }
                composition.layers = ordered.enumerated().map { entry in
                    var layer = entry.element
                    layer.order = Int64(entry.offset)
                    return layer
                }
            }
        case let .trimStart(compositionID, layerID, toFrame):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, _ in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                layer = try TimelineEditing.trimStart(layer, toTimelineFrame: toFrame)
            }
        case let .trimEnd(compositionID, layerID, toFrame):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, _ in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                layer = try TimelineEditing.trimEnd(layer, toTimelineFrame: toFrame)
            }
        case let .renameLayer(compositionID, layerID, name):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, _ in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                let value = name.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !value.isEmpty else { throw EditingError.invalidValue }
                layer.name = value
            }
        case let .setLayerContent(compositionID, layerID, content):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, _ in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                layer.content = content
            }
        case let .setCompositionSettings(compositionID, settings):
            try updateComposition(compositionID, in: &project) { composition in
                composition.settings = settings
            }
        case let .setProperty(compositionID, layerID, key, value):
            try updateLayer(compositionID, layerID: layerID, in: &project) { layer, _ in
                guard !layer.isLocked else { throw EditingError.lockedLayer(layerID) }
                guard value.isFinite else { throw EditingError.invalidValue }
                switch key {
                case .opacity:
                    guard (0...1).contains(value) else { throw EditingError.invalidValue }
                    layer.properties.opacity = value
                case .positionX: layer.properties.positionX = value
                case .positionY: layer.properties.positionY = value
                case .scaleX: layer.properties.scaleX = value
                case .scaleY: layer.properties.scaleY = value
                case .rotationDegrees: layer.properties.rotationDegrees = value
                case .anchorPointX: layer.properties.anchorPointX = value
                case .anchorPointY: layer.properties.anchorPointY = value
                }
            }
        }
    }

    private static func updateComposition(_ id: UUID, in project: inout LumaProjectModel,
                                          body: (inout Composition) throws -> Void) throws {
        guard let index = project.compositions.firstIndex(where: { $0.id == id }) else { throw EditingError.compositionNotFound(id) }
        try body(&project.compositions[index])
    }

    private static func updateLayer(_ compositionID: UUID, layerID: UUID, in project: inout LumaProjectModel,
                                    body: (inout TimelineLayer, Int64) throws -> Void) throws {
        try updateComposition(compositionID, in: &project) { composition in
            guard let index = composition.layers.firstIndex(where: { $0.id == layerID }) else { throw EditingError.layerNotFound(layerID) }
            let duration = composition.settings.durationFrames
            try body(&composition.layers[index], duration)
        }
    }
}
