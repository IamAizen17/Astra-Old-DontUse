import AVFoundation
import CoreVideo
import Combine
import Foundation

public struct MediaAssetMetadata: Equatable {
    public let duration: CMTime
    public let videoSize: CGSize?
    public let frameRate: Float?
    public let hasAudio: Bool
    public let hasVideo: Bool
}

public enum MediaPipelineError: Error {
    case unreadableAsset
    case missingVideoTrack
    case readerCreationFailed
    case frameDecodeFailed
    case audioDecodeFailed
    case invalidWaveformConfiguration
}

public enum MediaAssetInspector {
    public static func inspect(_ url: URL) async throws -> MediaAssetMetadata {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let videoTracks = try await asset.loadTracks(withMediaType: .video)
        let audioTracks = try await asset.loadTracks(withMediaType: .audio)
        let videoTrack = videoTracks.first
        let size: CGSize?
        let rate: Float?
        if let videoTrack {
            let naturalSize = try await videoTrack.load(.naturalSize)
            let transform = try await videoTrack.load(.preferredTransform)
            size = CGRect(origin: .zero, size: naturalSize).applying(transform).standardized.size
            rate = try await videoTrack.load(.nominalFrameRate)
        } else {
            size = nil
            rate = nil
        }
        return MediaAssetMetadata(
            duration: duration,
            videoSize: size,
            frameRate: rate,
            hasAudio: !audioTracks.isEmpty,
            hasVideo: videoTrack != nil
        )
    }
}

/// Stateful AVAssetReader decoder. Sequential requests reuse the reader instead of decoding
/// the entire file from its first frame on every preview refresh.
public actor VideoFrameDecoder {
    private struct ReaderState {
        let reader: AVAssetReader
        let output: AVAssetReaderTrackOutput
        var lastTime: CMTime
        var lastBuffer: CVPixelBuffer
    }

    private var readers: [URL: ReaderState] = [:]\n    private var accessOrder: [URL] = []\n    private let maximumCachedReaders = 3

    public init() {}

    public func decodeFrame(from url: URL, at requestedTime: CMTime) async throws -> CVPixelBuffer {
        let time = CMTimeMaximum(requestedTime, .zero)
        if var state = readers[url], CMTimeCompare(time, state.lastTime) >= 0,
           state.reader.status == .reading {
            touch(url)
            if CMTimeCompare(time, state.lastTime) == 0 { return state.lastBuffer }
            if let buffer = try nextFrame(from: &state, atOrAfter: time) {
                readers[url] = state
                touch(url)
                return buffer
            }
        }

        removeReader(for: url)
        evictForNewReader()
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        guard CMTimeCompare(time, duration) < 0 else { throw MediaPipelineError.frameDecodeFailed }
        let tracks = try await asset.loadTracks(withMediaType: .video)
        guard let track = tracks.first else { throw MediaPipelineError.missingVideoTrack }
        let reader = try AVAssetReader(asset: asset)
        let output = AVAssetReaderTrackOutput(
            track: track,
            outputSettings: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferMetalCompatibilityKey as String: true
            ]
        )
        output.alwaysCopiesSampleData = false
        reader.timeRange = CMTimeRange(start: time, duration: CMTimeSubtract(duration, time))
        guard reader.canAdd(output) else { throw MediaPipelineError.readerCreationFailed }
        reader.add(output)
        guard reader.startReading() else { throw reader.error ?? MediaPipelineError.readerCreationFailed }

        var state: ReaderState?
        while reader.status == .reading {
            if Task.isCancelled {
                reader.cancelReading()
                throw CancellationError()
            }
            guard let sample = output.copyNextSampleBuffer() else { break }
            let presentationTime = CMSampleBufferGetPresentationTimeStamp(sample)
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sample) else {
                throw MediaPipelineError.frameDecodeFailed
            }
            state = ReaderState(
                reader: reader,
                output: output,
                lastTime: presentationTime,
                lastBuffer: pixelBuffer
            )
            if CMTimeCompare(presentationTime, time) >= 0 {
                readers[url] = state
                touch(url)
                return pixelBuffer
            }
        }
        throw reader.error ?? MediaPipelineError.frameDecodeFailed
    }

    public func retainOnly(_ urls: Set<URL>) {
        for url in Array(readers.keys) where !urls.contains(url) {
            removeReader(for: url)
        }
        while readers.count > maximumCachedReaders {
            guard let oldest = accessOrder.first else { break }
            removeReader(for: oldest)
        }
    }

    public func clear() {
        for url in Array(readers.keys) { removeReader(for: url) }
    }

    private func touch(_ url: URL) {
        accessOrder.removeAll { $0 == url }
        accessOrder.append(url)
    }

    private func evictForNewReader() {
        while readers.count >= maximumCachedReaders {
            guard let oldest = accessOrder.first else { break }
            removeReader(for: oldest)
        }
    }

    private func removeReader(for url: URL) {
        readers[url]?.reader.cancelReading()
        readers.removeValue(forKey: url)
        accessOrder.removeAll { $0 == url }
    }

    private func nextFrame(from state: inout ReaderState, atOrAfter time: CMTime) throws -> CVPixelBuffer? {
        while state.reader.status == .reading {
            if Task.isCancelled {
                state.reader.cancelReading()
                throw CancellationError()
            }
            guard let sample = state.output.copyNextSampleBuffer() else { break }
            let presentationTime = CMSampleBufferGetPresentationTimeStamp(sample)
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sample) else {
                throw MediaPipelineError.frameDecodeFailed
            }
            state.lastTime = presentationTime
            state.lastBuffer = pixelBuffer
            if CMTimeCompare(presentationTime, time) >= 0 { return pixelBuffer }
        }
        return nil
    }
}

/// Audio playback remains on AVPlayer so supported formats use the system's optimized decode and output path.
@MainActor
public final class AudioPlaybackService: ObservableObject {
    @Published public private(set) var isPlaying = false
    @Published public private(set) var currentTime: CMTime = .zero
    private var player: AVPlayer?
    private var timeObserver: Any?

    public init() {}

    public func load(_ url: URL) {
        stop()
        player = AVPlayer(url: url)
        timeObserver = player?.addPeriodicTimeObserver(
            forInterval: CMTime(value: 1, timescale: 20),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in self?.currentTime = time }
        }
    }

    public func play() {
        player?.play()
        isPlaying = player != nil
    }

    public func pause() {
        player?.pause()
        isPlaying = false
    }

    public func seek(to time: CMTime) {
        player?.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    public func stop() {
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        player?.pause()
        player = nil
        currentTime = .zero
        isPlaying = false
    }

    deinit {
        if let timeObserver, let player { player.removeTimeObserver(timeObserver) }
    }
}


@MainActor
public final class AudioTimelinePlayback {
    private var players: [UUID: AVPlayer] = [:]
    private var activeLayerIDs = Set<UUID>()
    private var shouldPlay = false

    public init() {}

    public func play(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        shouldPlay = true
        activeLayerIDs.removeAll()
        synchronize(project: project, assetURLs: assetURLs, frame: frame)
    }

    public func pause() {
        shouldPlay = false
        players.values.forEach { $0.pause() }
    }

    public func stop() {
        shouldPlay = false
        players.values.forEach { $0.pause() }
        players.removeAll()
        activeLayerIDs.removeAll()
    }

    public func seek(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        guard let composition = project.compositions.first(where: { $0.id == project.defaultCompositionID }) ?? project.compositions.first else { return }
        for layer in composition.layers where layer.type == .audio {
            guard let player = players[layer.id] else { continue }
            let sourceFrame = max(0, layer.sourceInFrame + max(0, frame - layer.startFrame))
            let rate = composition.settings.frameRate
            let scaled = sourceFrame.multipliedReportingOverflow(by: Int64(rate.denominator))
            guard !scaled.overflow else { continue }
            player.seek(to: CMTime(value: scaled.partialValue, timescale: rate.numerator), toleranceBefore: .zero, toleranceAfter: .zero)
            if shouldPlay { player.play() }
        }
        synchronize(project: project, assetURLs: assetURLs, frame: frame)
    }

    public func update(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        synchronize(project: project, assetURLs: assetURLs, frame: frame)
    }

    private func synchronize(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        guard let composition = project.compositions.first(where: { $0.id == project.defaultCompositionID }) ?? project.compositions.first else { return }
        let audioLayers = composition.layers.filter { $0.type == .audio }
        let soloIDs = Set(audioLayers.filter(\.isSolo).map(\.id))
        let hasSolo = !soloIDs.isEmpty
        let activeLayers = audioLayers.filter {
            $0.isVisible && !$0.isMuted && (!hasSolo || soloIDs.contains($0.id)) &&
            frame >= $0.startFrame && frame < $0.endFrame
        }
        let validIDs = Set(audioLayers.map(\.id))
        for id in Array(players.keys) where !validIDs.contains(id) {
            players[id]?.pause()
            players.removeValue(forKey: id)
        }
        let nextIDs = Set(activeLayers.map(\.id))
        for id in activeLayerIDs.subtracting(nextIDs) {
            players[id]?.pause()
        }
        for layer in activeLayers {
            guard let assetID = layer.assetID, let url = assetURLs[assetID] else { continue }
            let wasActive = activeLayerIDs.contains(layer.id)
            let player: AVPlayer
            if let existing = players[layer.id] {
                player = existing
            } else {
                player = AVPlayer(url: url)
                players[layer.id] = player
            }
            if !wasActive {
                let sourceFrame = layer.sourceInFrame + max(0, frame - layer.startFrame)
                let rate = composition.settings.frameRate
                let scaled = sourceFrame.multipliedReportingOverflow(by: Int64(rate.denominator))
                if !scaled.overflow {
                    player.seek(to: CMTime(value: scaled.partialValue, timescale: rate.numerator), toleranceBefore: .zero, toleranceAfter: .zero)
                }
            }
            if shouldPlay && !wasActive { player.play() }
            if !shouldPlay { player.pause() }
        }
        activeLayerIDs.formIntersection(validIDs)
        activeLayerIDs = nextIDs
    }
}
