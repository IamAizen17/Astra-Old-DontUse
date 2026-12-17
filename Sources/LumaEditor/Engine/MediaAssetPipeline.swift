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

