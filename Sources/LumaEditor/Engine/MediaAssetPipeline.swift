import AVFoundation
import Accelerate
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

/// AVAssetReader delegates compressed-media decoding to the platform's hardware codecs when available.
/// Returned pixel buffers are suitable for direct CVMetalTextureCache wrapping.
public final class VideoFrameDecoder {
    public init() {}

    public func decodeFrame(from url: URL, at time: CMTime) async throws -> CVPixelBuffer {
        try await Task.detached(priority: .userInitiated) {
            let asset = AVURLAsset(url: url)
            let tracks = try await asset.loadTracks(withMediaType: .video)
            guard let track = tracks.first else {
                throw MediaPipelineError.missingVideoTrack
            }
            let reader = try AVAssetReader(asset: asset)
            let output = AVAssetReaderTrackOutput(
                track: track,
                outputSettings: [
                    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                    kCVPixelBufferMetalCompatibilityKey as String: true
                ]
            )
            output.alwaysCopiesSampleData = false
            let frameDuration = CMTime(value: 1, timescale: max(time.timescale, 1))
            reader.timeRange = CMTimeRange(start: CMTimeMaximum(time, .zero), duration: frameDuration)
            guard reader.canAdd(output) else { throw MediaPipelineError.readerCreationFailed }
            reader.add(output)
            guard reader.startReading() else { throw reader.error ?? MediaPipelineError.readerCreationFailed }

            while reader.status == .reading {
                guard let sample = output.copyNextSampleBuffer() else { break }
                let presentationTime = CMSampleBufferGetPresentationTimeStamp(sample)
                if CMTimeCompare(presentationTime, time) >= 0 {
                    guard let pixelBuffer = CMSampleBufferGetImageBuffer(sample) else {
                        throw MediaPipelineError.frameDecodeFailed
                    }
                    return pixelBuffer
                }
            }
            throw reader.error ?? MediaPipelineError.frameDecodeFailed
        }.value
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

/// Produces a compact RMS envelope for the Metal waveform renderer.
/// Decode and downsampling are bounded; waveform drawing itself belongs on the GPU.
public enum AudioWaveformAnalyzer {
    public static func envelope(
        from url: URL,
        bucketCount: Int = 2_048
    ) throws -> [Float] {
        guard bucketCount > 0, bucketCount <= 65_536 else {
            throw MediaPipelineError.invalidWaveformConfiguration
        }
        let file = try AVAudioFile(forReading: url)
        let format = file.processingFormat
        let frameCount = AVAudioFrameCount(min(file.length, AVAudioFramePosition(16_000_000)))
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            throw MediaPipelineError.audioDecodeFailed
        }
        try file.read(into: buffer, frameCount: frameCount)
        guard let channels = buffer.floatChannelData, buffer.frameLength > 0 else {
            throw MediaPipelineError.audioDecodeFailed
        }

        let sampleCount = Int(buffer.frameLength)
        let bucketSize = max(1, Int(ceil(Double(sampleCount) / Double(bucketCount))))
        let channelCount = Int(format.channelCount)
        var result = [Float](repeating: 0, count: min(bucketCount, Int(ceil(Double(sampleCount) / Double(bucketSize)))))
        for bucket in result.indices {
            let start = bucket * bucketSize
            let count = min(bucketSize, sampleCount - start)
            guard count > 0 else { continue }
            var sum: Float = 0
            for channel in 0..<channelCount {
                var rms: Float = 0
                vDSP_rmsqv(channels[channel] + start, 1, &rms, vDSP_Length(count))
                sum += rms
            }
            result[bucket] = min(1, sum / Float(channelCount))
        }
        return result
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
            guard let assetID = layer.assetID, let url = assetURLs[assetID],
                  let player = players[layer.id] else { continue }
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
        let activeLayers = composition.layers.filter {
            $0.type == .audio && $0.isVisible && !$0.isMuted && frame >= $0.startFrame && frame < $0.endFrame
        }
        let nextIDs = Set(activeLayers.map(\.id))
        for id in activeLayerIDs.subtracting(nextIDs) {
            players[id]?.pause()
        }
        for layer in activeLayers {
            guard let assetID = layer.assetID, let url = assetURLs[assetID] else { continue }
            let player: AVPlayer
            if let existing = players[layer.id] {
                player = existing
            } else {
                player = AVPlayer(url: url)
                players[layer.id] = player
                let sourceFrame = layer.sourceInFrame + max(0, frame - layer.startFrame)
                let rate = composition.settings.frameRate
                let scaled = sourceFrame.multipliedReportingOverflow(by: Int64(rate.denominator))
                if !scaled.overflow {
                    player.seek(to: CMTime(value: scaled.partialValue, timescale: rate.numerator), toleranceBefore: .zero, toleranceAfter: .zero)
                }
            }
            if shouldPlay && !activeLayerIDs.contains(layer.id) { player.play() }
            if !shouldPlay { player.pause() }
        }
        activeLayerIDs = nextIDs
    }
}
