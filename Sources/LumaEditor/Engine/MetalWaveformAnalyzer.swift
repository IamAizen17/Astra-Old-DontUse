import AVFoundation
import Metal

public enum MetalWaveformError: Error {
    case deviceUnavailable
    case commandQueueUnavailable
    case computePipelineUnavailable
    case bufferAllocationFailed
    case commandExecutionFailed
    case unsupportedAudioFormat
    case invalidWaveformConfiguration
}

private struct LumaWaveformParameters {
    var chunkFrameCount: UInt32
    var channelCount: UInt32
    var bucketCount: UInt32
    var totalFrameCount: UInt32
    var globalStartFrame: UInt32
}

public final class MetalWaveformAnalyzer {
    private let device: MTLDevice
    private let queue: MTLCommandQueue
    private let pipeline: MTLComputePipelineState

    public init(device: MTLDevice? = MTLCreateSystemDefaultDevice()) throws {
        guard let device else { throw MetalWaveformError.deviceUnavailable }
        guard let queue = device.makeCommandQueue() else { throw MetalWaveformError.commandQueueUnavailable }
        guard let function = device.makeDefaultLibrary()?.makeFunction(name: "luma_waveform") else {
            throw MetalWaveformError.computePipelineUnavailable
        }
        do {
            pipeline = try device.makeComputePipelineState(function: function)
        } catch {
            throw MetalWaveformError.computePipelineUnavailable
        }
        self.device = device
        self.queue = queue
    }

    fileprivate func analyzeChunk(
        samples: [Float],
        frameCount: Int,
        channelCount: Int,
        totalFrameCount: Int,
        globalStartFrame: Int,
        bucketCount: Int
    ) throws -> (sums: [Float], counts: [UInt64]) {
        guard frameCount > 0, channelCount > 0, bucketCount > 0,
              totalFrameCount > 0, globalStartFrame >= 0,
              totalFrameCount <= Int(UInt32.max),
              globalStartFrame <= Int(UInt32.max),
              frameCount <= Int(UInt32.max),
              bucketCount <= Int(UInt32.max),
              samples.count >= frameCount * channelCount else {
            throw MetalWaveformError.invalidWaveformConfiguration
        }

        let sampleBytes = samples.count * MemoryLayout<Float>.stride
        let outputBytes = bucketCount * MemoryLayout<Float>.stride
        let countBytes = bucketCount * MemoryLayout<UInt64>.stride
        guard let inputBuffer = device.makeBuffer(bytes: samples, length: sampleBytes, options: .storageModeShared),
              let sumBuffer = device.makeBuffer(length: outputBytes, options: .storageModeShared),
              let countBuffer = device.makeBuffer(length: countBytes, options: .storageModeShared) else {
            throw MetalWaveformError.bufferAllocationFailed
        }
        var parameters = LumaWaveformParameters(
            chunkFrameCount: UInt32(frameCount),
            channelCount: UInt32(channelCount),
            bucketCount: UInt32(bucketCount),
            totalFrameCount: UInt32(totalFrameCount),
            globalStartFrame: UInt32(globalStartFrame)
        )
        guard let parameterBuffer = device.makeBuffer(
            bytes: &parameters,
            length: MemoryLayout<LumaWaveformParameters>.stride,
            options: .storageModeShared
        ), let commandBuffer = queue.makeCommandBuffer(),
           let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalWaveformError.bufferAllocationFailed
        }

        encoder.setComputePipelineState(pipeline)
        encoder.setBuffer(inputBuffer, offset: 0, index: 0)
        encoder.setBuffer(sumBuffer, offset: 0, index: 1)
        encoder.setBuffer(countBuffer, offset: 0, index: 2)
        encoder.setBuffer(parameterBuffer, offset: 0, index: 3)
        let groupWidth = max(1, min(pipeline.maxTotalThreadsPerThreadgroup, 64))
        encoder.dispatchThreads(
            MTLSize(width: bucketCount, height: 1, depth: 1),
            threadsPerThreadgroup: MTLSize(width: groupWidth, height: 1, depth: 1)
        )
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else { throw MetalWaveformError.commandExecutionFailed }

        let sums = sumBuffer.contents().bindMemory(to: Float.self, capacity: bucketCount)
        let counts = countBuffer.contents().bindMemory(to: UInt64.self, capacity: bucketCount)
        return (
            Array(UnsafeBufferPointer(start: sums, count: bucketCount)),
            Array(UnsafeBufferPointer(start: counts, count: bucketCount))
        )
    }
}

public enum AudioWaveformAnalyzer {
    public static func envelope(
        from url: URL,
        bucketCount: Int = 2_048,
        chunkFrameLimit: Int = 262_144
    ) throws -> [Float] {
        guard bucketCount > 0, bucketCount <= 65_536,
              chunkFrameLimit > 0, chunkFrameLimit <= 1_048_576 else {
            throw MetalWaveformError.invalidWaveformConfiguration
        }
        let file = try AVAudioFile(forReading: url)
        guard file.processingFormat.commonFormat == .pcmFormatFloat32,
              let totalFrames = Int(exactly: min(file.length, Int64(UInt32.max))),
              totalFrames > 0 else {
            throw MetalWaveformError.unsupportedAudioFormat
        }
        let channelCount = Int(file.processingFormat.channelCount)
        guard (1...8).contains(channelCount) else { throw MetalWaveformError.unsupportedAudioFormat }
        let outputCount = min(bucketCount, totalFrames)
        let analyzer = try MetalWaveformAnalyzer()
        var accumulatedSums = [Double](repeating: 0, count: outputCount)
        var accumulatedCounts = [UInt64](repeating: 0, count: outputCount)
        var globalOffset = 0

        while globalOffset < totalFrames {
            let requestedFrames = min(chunkFrameLimit, totalFrames - globalOffset)
            guard let buffer = AVAudioPCMBuffer(
                pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(requestedFrames)
            ) else {
                throw MetalWaveformError.bufferAllocationFailed
            }
            try file.read(into: buffer, frameCount: AVAudioFrameCount(requestedFrames))
            let framesRead = Int(buffer.frameLength)
            guard framesRead > 0, let channels = buffer.floatChannelData else { break }
            var planarSamples = [Float](repeating: 0, count: framesRead * channelCount)
            planarSamples.withUnsafeMutableBufferPointer { destination in
                guard let baseAddress = destination.baseAddress else { return }
                for channel in 0..<channelCount {
                    baseAddress.advanced(by: channel * framesRead).update(
                        from: channels[channel],
                        count: framesRead
                    )
                }
            }
            let partial = try analyzer.analyzeChunk(
                samples: planarSamples,
                frameCount: framesRead,
                channelCount: channelCount,
                totalFrameCount: totalFrames,
                globalStartFrame: globalOffset,
                bucketCount: outputCount
            )
            for index in 0..<outputCount {
                accumulatedSums[index] += Double(partial.sums[index])
                accumulatedCounts[index] += partial.counts[index]
            }
            globalOffset += framesRead
        }

        return accumulatedSums.indices.map { index in
            guard accumulatedCounts[index] > 0 else { return 0 }
            return Float(min(1, sqrt(accumulatedSums[index] / Double(accumulatedCounts[index]))))
        }
    }
}
