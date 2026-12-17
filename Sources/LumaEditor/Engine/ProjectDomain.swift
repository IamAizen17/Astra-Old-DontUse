import Foundation

public enum ProjectValidationError: Error, Equatable {
    case emptyName
    case invalidFrameRate
    case invalidResolution
    case invalidDuration
    case duplicateCompositionID
    case duplicateLayerID
    case duplicateAssetID
    case invalidLayerTiming(UUID)
    case invalidLayerOrder
    case missingComposition(UUID)
    case missingPrecomposition(UUID)
    case compositionCycle
    case parentLayerCycle
    case unsupportedSchema(Int)
    case invalidAssetPath(String)
    case invalidLayerContent(UUID)
}

public struct RationalFrameRate: Codable, Equatable, Hashable {
    public let numerator: Int32
    public let denominator: Int32

    public init(_ numerator: Int32, _ denominator: Int32 = 1) throws {
        guard numerator > 0, denominator > 0 else { throw ProjectValidationError.invalidFrameRate }
        let divisor = Self.gcd(numerator, denominator)
        self.numerator = numerator / divisor
        self.denominator = denominator / divisor
    }

    public var framesPerSecond: Double { Double(numerator) / Double(denominator) }

    private enum CodingKeys: String, CodingKey { case numerator, denominator }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(values.decode(Int32.self, forKey: .numerator), values.decode(Int32.self, forKey: .denominator))
    }

    private init(normalizedNumerator: Int32, denominator: Int32) {
        self.numerator = normalizedNumerator
        self.denominator = denominator
    }

    public static let fps30 = RationalFrameRate(normalizedNumerator: 30, denominator: 1)

    private static func gcd(_ lhs: Int32, _ rhs: Int32) -> Int32 {
        var a = lhs
        var b = rhs
        while b != 0 { (a, b) = (b, a % b) }
        return max(a, 1)
    }
}

public struct RGBAColor: Codable, Equatable, Hashable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double = 0, green: Double = 0, blue: Double = 0, alpha: Double = 1) {
        self.red = red; self.green = green; self.blue = blue; self.alpha = alpha
    }

    public static let black = RGBAColor()
}

public struct CompositionSettings: Codable, Equatable {
    public var width: Int
    public var height: Int
    public var frameRate: RationalFrameRate
    public var durationFrames: Int64
    public var background: RGBAColor

    public init(width: Int = 1080, height: Int = 1920, frameRate: RationalFrameRate = .fps30, durationFrames: Int64 = 900, background: RGBAColor = .black) {
        self.width = width; self.height = height; self.frameRate = frameRate
        self.durationFrames = durationFrames; self.background = background
    }
}

public enum LayerType: String, Codable, CaseIterable {
    case video, audio, image, text, shape, null, adjustment, precomposition
}

public enum ShapeKind: String, Codable, CaseIterable {
    case rectangle
    case roundedRectangle
    case ellipse
    case line
    case triangle
    case polygon
    case star
}

public enum TextAlignment: String, Codable, CaseIterable {
    case leading
    case center
    case trailing
}

public struct TextLayerContent: Codable, Equatable {
    public var text: String
    public var fontName: String
    public var fontSize: Double
    public var color: RGBAColor
    public var alignment: TextAlignment

    public init(text: String = "Text", fontName: String = "Helvetica Neue", fontSize: Double = 72,
                color: RGBAColor = RGBAColor(red: 1, green: 1, blue: 1), alignment: TextAlignment = .center) {
        self.text = text
        self.fontName = fontName
        self.fontSize = fontSize
        self.color = color
        self.alignment = alignment
    }
}

public struct ShapeLayerContent: Codable, Equatable {
    public var kind: ShapeKind
    public var fill: RGBAColor
    public var stroke: RGBAColor
    public var strokeWidth: Double
    public var cornerRadius: Double
    public var polygonSides: Int

    public init(kind: ShapeKind = .rectangle,
                fill: RGBAColor = RGBAColor(red: 0.15, green: 0.55, blue: 1),
                stroke: RGBAColor = RGBAColor(red: 1, green: 1, blue: 1, alpha: 0),
                strokeWidth: Double = 0, cornerRadius: Double = 24, polygonSides: Int = 6) {
        self.kind = kind
        self.fill = fill
        self.stroke = stroke
        self.strokeWidth = strokeWidth
        self.cornerRadius = cornerRadius
        self.polygonSides = polygonSides
    }
}

public struct LayerContent: Codable, Equatable {
    public var text: TextLayerContent?
    public var shape: ShapeLayerContent?

    public init(text: TextLayerContent? = nil, shape: ShapeLayerContent? = nil) {
        self.text = text
        self.shape = shape
    }
}

public struct Keyframe: Codable, Equatable, Identifiable {
    public var id: UUID
    public var frame: Int64
    public var value: Double
    public var interpolation: Interpolation

    public init(id: UUID = UUID(), frame: Int64, value: Double, interpolation: Interpolation = .linear) {
        self.id = id; self.frame = frame; self.value = value; self.interpolation = interpolation
    }

    public enum Interpolation: String, Codable { case hold, linear }
}

public struct LayerProperty: Codable, Equatable {
    public var opacity: Double
    public var positionX: Double
    public var positionY: Double
    public var scaleX: Double
    public var scaleY: Double
    public var rotationDegrees: Double
    public var anchorPointX: Double
    public var anchorPointY: Double
    public var keyframes: [String: [Keyframe]]

    public init(opacity: Double = 1, positionX: Double = 0, positionY: Double = 0,
                scaleX: Double = 1, scaleY: Double = 1, rotationDegrees: Double = 0,
                anchorPointX: Double = 0.5, anchorPointY: Double = 0.5,
                keyframes: [String: [Keyframe]] = [:]) {
        self.opacity = opacity; self.positionX = positionX; self.positionY = positionY
        self.scaleX = scaleX; self.scaleY = scaleY; self.rotationDegrees = rotationDegrees
        self.anchorPointX = anchorPointX; self.anchorPointY = anchorPointY
        self.keyframes = keyframes
    }

    private enum CodingKeys: String, CodingKey { case opacity, positionX, positionY, scaleX, scaleY, rotationDegrees, anchorPointX, anchorPointY, keyframes }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        opacity = try values.decodeIfPresent(Double.self, forKey: .opacity) ?? 1
        positionX = try values.decodeIfPresent(Double.self, forKey: .positionX) ?? 0
        positionY = try values.decodeIfPresent(Double.self, forKey: .positionY) ?? 0
        scaleX = try values.decodeIfPresent(Double.self, forKey: .scaleX) ?? 1
        scaleY = try values.decodeIfPresent(Double.self, forKey: .scaleY) ?? 1
        rotationDegrees = try values.decodeIfPresent(Double.self, forKey: .rotationDegrees) ?? 0
        anchorPointX = try values.decodeIfPresent(Double.self, forKey: .anchorPointX) ?? 0.5
        anchorPointY = try values.decodeIfPresent(Double.self, forKey: .anchorPointY) ?? 0.5
        keyframes = try values.decodeIfPresent([String: [Keyframe]].self, forKey: .keyframes) ?? [:]
    }
}

public struct TimelineLayer: Codable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var type: LayerType
    public var order: Int64
    public var startFrame: Int64
    public var sourceInFrame: Int64
    public var sourceOutFrame: Int64
    public var sourceDurationFrames: Int64?
    public var assetID: UUID?
    public var precompositionID: UUID?
    public var parentLayerID: UUID?
    public var isVisible: Bool
    public var isLocked: Bool
    public var isMuted: Bool
    public var isSolo: Bool
    public var properties: LayerProperty
    public var content: LayerContent?

    public init(id: UUID = UUID(), name: String, type: LayerType, order: Int64,
                startFrame: Int64 = 0, sourceInFrame: Int64 = 0, sourceOutFrame: Int64 = 300,
                sourceDurationFrames: Int64? = nil, assetID: UUID? = nil,
                precompositionID: UUID? = nil, parentLayerID: UUID? = nil,
                isVisible: Bool = true, isLocked: Bool = false, isMuted: Bool = false,
                isSolo: Bool = false, properties: LayerProperty = LayerProperty(), content: LayerContent? = nil) {
        self.id = id; self.name = name; self.type = type; self.order = order
        self.startFrame = startFrame; self.sourceInFrame = sourceInFrame
        self.sourceOutFrame = sourceOutFrame; self.sourceDurationFrames = sourceDurationFrames
        self.assetID = assetID; self.precompositionID = precompositionID
        self.parentLayerID = parentLayerID; self.isVisible = isVisible
        self.isLocked = isLocked; self.isMuted = isMuted; self.isSolo = isSolo
        self.properties = properties; self.content = content
    }

    public var durationFrames: Int64 { sourceOutFrame - sourceInFrame }
    public var endFrame: Int64 {
        let result = startFrame.addingReportingOverflow(durationFrames)
        return result.overflow ? Int64.max : result.partialValue
    }
}

public struct Composition: Codable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var settings: CompositionSettings
    public var layers: [TimelineLayer]
    public var tracks: [TimelineTrack]

    public init(id: UUID = UUID(), name: String, settings: CompositionSettings = CompositionSettings(),
                layers: [TimelineLayer] = [], tracks: [TimelineTrack] = []) {
        self.id = id
        self.name = name
        self.settings = settings
        self.layers = layers
        self.tracks = tracks
    }

    private enum CodingKeys: String, CodingKey { case id, name, settings, layers, tracks }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(UUID.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        settings = try values.decode(CompositionSettings.self, forKey: .settings)
        layers = try values.decodeIfPresent([TimelineLayer].self, forKey: .layers) ?? []
        tracks = try values.decodeIfPresent([TimelineTrack].self, forKey: .tracks) ?? []
    }

    public var orderedLayers: [TimelineLayer] {
        layers.sorted {
            $0.order == $1.order ? $0.id.uuidString < $1.id.uuidString : $0.order < $1.order
        }
    }
}

public struct MediaAsset: Codable, Equatable, Identifiable {
    public var id: UUID
    public var relativePath: String
    public var mediaType: LayerType
    public var byteCount: Int64?
    public var checksum: String?

    public init(id: UUID = UUID(), relativePath: String, mediaType: LayerType, byteCount: Int64? = nil, checksum: String? = nil) {
        self.id = id; self.relativePath = relativePath; self.mediaType = mediaType
        self.byteCount = byteCount; self.checksum = checksum
    }
}

public struct LumaProjectModel: Codable, Equatable, Identifiable {
    public static let currentSchemaVersion = 1
    public var id: UUID
    public var schemaVersion: Int
    public var name: String
    public var createdAt: Date
    public var modifiedAt: Date
    public var compositions: [Composition]
    public var assets: [MediaAsset]
    public var defaultCompositionID: UUID?

    public init(id: UUID = UUID(), name: String, createdAt: Date = .now, modifiedAt: Date = .now,
                compositions: [Composition] = [], assets: [MediaAsset] = [], defaultCompositionID: UUID? = nil) {
        self.id = id; self.schemaVersion = Self.currentSchemaVersion; self.name = name
        self.createdAt = createdAt; self.modifiedAt = modifiedAt
        self.compositions = compositions; self.assets = assets
        self.defaultCompositionID = defaultCompositionID ?? compositions.first?.id
    }

    public mutating func touch(_ date: Date = .now) { modifiedAt = date }
}

public enum LumaProjectFactory {
    public static func create(name: String, compositionName: String = "Main Composition",
                              settings: CompositionSettings = CompositionSettings()) throws -> LumaProjectModel {
        let projectName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let nameForComposition = compositionName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !projectName.isEmpty, !nameForComposition.isEmpty else { throw ProjectValidationError.emptyName }
        let composition = Composition(name: nameForComposition, settings: settings)
        let project = LumaProjectModel(name: projectName, compositions: [composition])
        try ProjectValidator.validate(project)
        return project
    }
}

public enum ProjectValidator {
    public static func validate(_ project: LumaProjectModel) throws {
        guard !project.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw ProjectValidationError.emptyName }
        guard project.schemaVersion == LumaProjectModel.currentSchemaVersion else { throw ProjectValidationError.unsupportedSchema(project.schemaVersion) }
        guard Set(project.compositions.map(\.id)).count == project.compositions.count else { throw ProjectValidationError.duplicateCompositionID }
        guard Set(project.assets.map(\.id)).count == project.assets.count else { throw ProjectValidationError.duplicateAssetID }
        let compositionIDs = Set(project.compositions.map(\.id))
        if let defaultID = project.defaultCompositionID, !compositionIDs.contains(defaultID) {
            throw ProjectValidationError.missingComposition(defaultID)
        }
        let allLayerIDs = project.compositions.flatMap { $0.layers.map(\.id) }
        guard Set(allLayerIDs).count == allLayerIDs.count else { throw ProjectValidationError.duplicateLayerID }
        let assetPaths = project.assets.map(\.relativePath)
        guard Set(assetPaths).count == assetPaths.count else { throw ProjectValidationError.invalidAssetPath("duplicate asset path") }
        let assetIDs = Set(project.assets.map(\.id))
        for asset in project.assets {
            let path = asset.relativePath
            guard !path.isEmpty, !path.hasPrefix("/"), !path.split(separator: "/").contains(".."), !path.contains("\\") else {
                throw ProjectValidationError.invalidAssetPath(path)
            }
        }
        for composition in project.compositions {
            guard !composition.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw ProjectValidationError.emptyName }
            let settings = composition.settings
            guard (1...16_384).contains(settings.width), (1...16_384).contains(settings.height) else { throw ProjectValidationError.invalidResolution }
            guard settings.frameRate.numerator > 0, settings.frameRate.denominator > 0, settings.frameRate.framesPerSecond.isFinite, settings.frameRate.framesPerSecond <= 240 else { throw ProjectValidationError.invalidFrameRate }
            let color = settings.background
            guard [color.red, color.green, color.blue, color.alpha].allSatisfy({ $0.isFinite && (0...1).contains($0) }) else { throw ProjectValidationError.invalidResolution }
            guard (1...20_736_000).contains(settings.durationFrames) else { throw ProjectValidationError.invalidDuration }
            guard Set(composition.layers.map(\.id)).count == composition.layers.count else { throw ProjectValidationError.duplicateLayerID }
            let layerIDs = Set(composition.layers.map(\.id))
            guard Set(composition.tracks.map(\.id)).count == composition.tracks.count,
                  Set(composition.tracks.map(\.order)).count == composition.tracks.count else { throw ProjectValidationError.invalidLayerOrder }
            var assignedLayerIDs = Set<UUID>()
            for track in composition.tracks {
                for layerID in track.layerIDs {
                    guard layerIDs.contains(layerID), assignedLayerIDs.insert(layerID).inserted else { throw ProjectValidationError.invalidLayerOrder }
                }
            }
            guard Set(composition.layers.map(\.order)).count == composition.layers.count else { throw ProjectValidationError.invalidLayerOrder }
            let layersByID = Dictionary(uniqueKeysWithValues: composition.layers.map { ($0.id, $0) })
            var parentVisiting = Set<UUID>()
            var parentVisited = Set<UUID>()
            func visitParent(_ id: UUID) throws {
                if parentVisiting.contains(id) { throw ProjectValidationError.parentLayerCycle }
                if parentVisited.contains(id) { return }
                parentVisiting.insert(id)
                if let parentID = layersByID[id]?.parentLayerID { try visitParent(parentID) }
                parentVisiting.remove(id)
                parentVisited.insert(id)
            }
            for layer in composition.layers { try visitParent(layer.id) }
            for layer in composition.layers {
                guard layer.startFrame >= 0, layer.sourceInFrame >= 0, layer.sourceOutFrame > layer.sourceInFrame,
                      layer.sourceDurationFrames.map({ layer.sourceOutFrame <= $0 }) ?? true,
                      layer.endFrame <= settings.durationFrames else { throw ProjectValidationError.invalidLayerTiming(layer.id) }
                if let assetID = layer.assetID, !assetIDs.contains(assetID) { throw ProjectValidationError.invalidAssetPath("missing asset \(assetID)") }
                if let content = layer.content {
                    if let text = content.text {
                        guard layer.type == .text, !text.fontName.isEmpty, text.fontName.count <= 256,
                              text.fontSize.isFinite, (1...2048).contains(text.fontSize),
                              text.text.count <= 100_000,
                              [text.color.red, text.color.green, text.color.blue, text.color.alpha].allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
                            throw ProjectValidationError.invalidLayerContent(layer.id)
                        }
                    }
                    if content.text != nil && content.shape != nil {
                        throw ProjectValidationError.invalidLayerContent(layer.id)
                    }
                    if let shape = content.shape {
                        guard layer.type == .shape, shape.strokeWidth.isFinite, (0...4096).contains(shape.strokeWidth),
                              shape.cornerRadius.isFinite, (0...16384).contains(shape.cornerRadius),
                              (3...64).contains(shape.polygonSides),
                              [shape.fill.red, shape.fill.green, shape.fill.blue, shape.fill.alpha,
                               shape.stroke.red, shape.stroke.green, shape.stroke.blue, shape.stroke.alpha]
                                .allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
                            throw ProjectValidationError.invalidLayerContent(layer.id)
                        }
                    }
                }
                let propertyValues = [layer.properties.opacity, layer.properties.positionX, layer.properties.positionY,
                                      layer.properties.scaleX, layer.properties.scaleY, layer.properties.rotationDegrees,
                                      layer.properties.anchorPointX, layer.properties.anchorPointY]
                guard propertyValues.allSatisfy({ $0.isFinite }),
                      (0...1).contains(layer.properties.opacity),
                      abs(layer.properties.positionX) <= 10_000_000,
                      abs(layer.properties.positionY) <= 10_000_000,
                      abs(layer.properties.scaleX) <= 1_000,
                      abs(layer.properties.scaleY) <= 1_000,
                      abs(layer.properties.rotationDegrees) <= 1_000_000,
                      (-10...10).contains(layer.properties.anchorPointX),
                      (-10...10).contains(layer.properties.anchorPointY) else {
                    throw ProjectValidationError.invalidLayerTiming(layer.id)
                }
                if let parentID = layer.parentLayerID, !layerIDs.contains(parentID) {
                    throw ProjectValidationError.invalidLayerTiming(layer.id)
                }
                for keyframes in layer.properties.keyframes.values {
                    guard Set(keyframes.map(\.id)).count == keyframes.count,
                          Set(keyframes.map(\.frame)).count == keyframes.count,
                          keyframes.allSatisfy({ $0.frame >= 0 && $0.value.isFinite }) else {
                        throw ProjectValidationError.invalidLayerTiming(layer.id)
                    }
                }
                if layer.type == .precomposition {
                    guard let child = layer.precompositionID else { throw ProjectValidationError.missingPrecomposition(layer.id) }
                    guard compositionIDs.contains(child) else { throw ProjectValidationError.missingPrecomposition(child) }
                }
            }
        }
        var visiting = Set<UUID>()
        var visited = Set<UUID>()
        func visit(_ id: UUID) throws {
            if visiting.contains(id) { throw ProjectValidationError.compositionCycle }
            if visited.contains(id) { return }
            visiting.insert(id)
            if let composition = project.compositions.first(where: { $0.id == id }) {
                for child in composition.layers.compactMap(\.precompositionID) { try visit(child) }
            }
            visiting.remove(id); visited.insert(id)
        }
        for composition in project.compositions { try visit(composition.id) }
    }
}
