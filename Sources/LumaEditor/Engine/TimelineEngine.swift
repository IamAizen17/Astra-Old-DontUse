import Foundation

public struct RationalTime: Codable, Equatable, Hashable {
    public let value: Int64
    public let timescale: Int32

    public init(value: Int64, timescale: Int32) throws {
        guard timescale > 0 else { throw TimelineError.invalidTimeScale }
        self.value = value; self.timescale = timescale
    }

    public var seconds: Double { Double(value) / Double(timescale) }
}

public enum TimelineError: Error, Equatable {
    case invalidTimeScale
    case arithmeticOverflow
    case invalidFrameRate
    case invalidRange
    case trimExceedsSource
    case invalidViewport
}

public enum FrameRounding { case down, up, nearest }

public enum FrameTimebase {
    public static func time(forFrame frame: Int64, at rate: RationalFrameRate) throws -> RationalTime {
        let product = frame.multipliedReportingOverflow(by: Int64(rate.denominator))
        guard !product.overflow else { throw TimelineError.arithmeticOverflow }
        return try RationalTime(value: product.partialValue, timescale: rate.numerator)
    }

    public static func frame(for time: RationalTime, at rate: RationalFrameRate, rounding: FrameRounding = .nearest) throws -> Int64 {
        guard time.timescale > 0 else { throw TimelineError.invalidTimeScale }
        let numerator = Double(time.value) * Double(rate.numerator)
        let denominator = Double(time.timescale) * Double(rate.denominator)
        let raw = numerator / denominator
        guard raw.isFinite, raw >= Double(Int64.min), raw <= Double(Int64.max) else { throw TimelineError.arithmeticOverflow }
        switch rounding {
        case .down: return Int64(floor(raw))
        case .up: return Int64(ceil(raw))
        case .nearest: return Int64(raw.rounded(.toNearestOrAwayFromZero))
        }
    }

    public static func duration(ofFrames frames: Int64, at rate: RationalFrameRate) throws -> RationalTime {
        try time(forFrame: frames, at: rate)
    }
}

public struct FrameRange: Codable, Equatable, Hashable {
    public var start: Int64
    public var end: Int64

    public init(start: Int64, end: Int64) throws {
        guard start >= 0, end >= start else { throw TimelineError.invalidRange }
        self.start = start; self.end = end
    }

    public var duration: Int64 { end - start }
    public func intersects(_ other: FrameRange) -> Bool { start < other.end && other.start < end }
    public func intersection(_ other: FrameRange) -> FrameRange? {
        let lower = max(start, other.start)
        let upper = min(end, other.end)
        return upper > lower ? try? FrameRange(start: lower, end: upper) : nil
    }
}

public struct TimelineTrack: Codable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var order: Int64
    public var layerIDs: [UUID]
    public var isAudio: Bool

    public init(id: UUID = UUID(), name: String, order: Int64, layerIDs: [UUID] = [], isAudio: Bool = false) {
        self.id = id; self.name = name; self.order = order; self.layerIDs = layerIDs; self.isAudio = isAudio
    }
}

public struct TimelineViewport: Codable, Equatable {
    public var originFrame: Double
    public var pointsPerFrame: Double
    public var width: Double

    public init(originFrame: Double = 0, pointsPerFrame: Double = 1, width: Double) throws {
        guard originFrame.isFinite, pointsPerFrame.isFinite, pointsPerFrame > 0, width.isFinite, width >= 0 else {
            throw TimelineError.invalidViewport
        }
        self.originFrame = originFrame; self.pointsPerFrame = pointsPerFrame; self.width = width
    }

    public var visibleStartFrame: Double { originFrame }
    public var visibleEndFrame: Double { originFrame + width / pointsPerFrame }

    public func x(forFrame frame: Double) -> Double { (frame - originFrame) * pointsPerFrame }
    public func frame(forX x: Double) -> Double { originFrame + x / pointsPerFrame }

    public func zoomed(by scale: Double, anchoredAtX x: Double) throws -> TimelineViewport {
        guard scale.isFinite, scale > 0, x.isFinite else { throw TimelineError.invalidViewport }
        let anchorFrame = frame(forX: x)
        let nextScale = min(max(pointsPerFrame * scale, 0.0001), 100_000)
        let nextOrigin = anchorFrame - x / nextScale
        return try TimelineViewport(originFrame: max(0, nextOrigin), pointsPerFrame: nextScale, width: width)
    }

    public func panned(by points: Double) throws -> TimelineViewport {
        guard points.isFinite else { throw TimelineError.invalidViewport }
        return try TimelineViewport(originFrame: max(0, originFrame - points / pointsPerFrame), pointsPerFrame: pointsPerFrame, width: width)
    }
}

public enum TimelineEditing {
    public static func trimStart(_ layer: TimelineLayer, toTimelineFrame frame: Int64) throws -> TimelineLayer {
        let delta = frame - layer.startFrame
        let nextIn = layer.sourceInFrame + delta
        guard frame >= 0, nextIn >= 0, nextIn < layer.sourceOutFrame,
              layer.sourceDurationFrames.map({ nextIn <= $0 }) ?? true else { throw TimelineError.trimExceedsSource }
        var result = layer
        result.startFrame = frame
        result.sourceInFrame = nextIn
        return result
    }

    public static func trimEnd(_ layer: TimelineLayer, toTimelineFrame frame: Int64) throws -> TimelineLayer {
        let nextOut = layer.sourceInFrame + (frame - layer.startFrame)
        guard nextOut > layer.sourceInFrame,
              layer.sourceDurationFrames.map({ nextOut <= $0 }) ?? true else { throw TimelineError.trimExceedsSource }
        var result = layer
        result.sourceOutFrame = nextOut
        return result
    }

    public static func split(_ layer: TimelineLayer, atTimelineFrame frame: Int64) throws -> (TimelineLayer, TimelineLayer) {
        guard frame > layer.startFrame, frame < layer.endFrame else { throw TimelineError.invalidRange }
        let sourceSplit = layer.sourceInFrame + frame - layer.startFrame
        var left = layer
        left.sourceOutFrame = sourceSplit
        var right = layer
        right.id = UUID()
        right.startFrame = frame
        right.sourceInFrame = sourceSplit
        right.order = layer.order + 1
        return (left, right)
    }
}
