import Foundation
import CoreFoundation
import Metal
import UIKit

enum DeviceDiagnostics {
    static var storageSummary: String {
        let roots = [
            FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first,
            FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
            FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        ].compactMap { $0 }
        var total: Int64 = 0
        var documents: Int64 = 0
        var caches: Int64 = 0
        for root in roots {
            let bytes = directorySize(at: root)
            total += bytes
            if root.lastPathComponent == "Caches" { caches += bytes }
            else { documents += bytes }
        }
        return String(format: "App container usage: %.1f MB\nProject and support files: %.1f MB\nRegenerable cache: %.1f MB", Double(total) / 1_048_576, Double(documents) / 1_048_576, Double(caches) / 1_048_576)
    }

    static var deviceSummary: String {
        let process = ProcessInfo.processInfo
        let memoryGB = Double(process.physicalMemory) / 1_073_741_824
        let thermal: String
        switch process.thermalState {
        case .nominal: thermal = "Nominal"
        case .fair: thermal = "Fair"
        case .serious: thermal = "Serious"
        case .critical: thermal = "Critical"
        @unknown default: thermal = "Unknown"
        }
        return "\(UIDevice.current.model) · iOS \(UIDevice.current.systemVersion)\n\(process.processorCount) logical CPUs · \(String(format: "%.1f", memoryGB)) GB physical memory\nThermal state: \(thermal)\nLow Power Mode: \(process.isLowPowerModeEnabled ? "On" : "Off")"
    }

    static func runStressTest() -> String {
        let cpuStart = CFAbsoluteTimeGetCurrent()
        var accumulator = 0.125
        for index in 1...240_000 {
            let value = Double(index) * 0.000013 + accumulator
            accumulator = sin(value) * cos(value * 0.7) + sqrt(abs(value) + 1)
        }
        let cpuMilliseconds = (CFAbsoluteTimeGetCurrent() - cpuStart) * 1_000

        let gpuMilliseconds: Double?
        if let device = MTLCreateSystemDefaultDevice(),
           let library = try? device.makeLibrary(source: metalSource, options: nil),
           let function = library.makeFunction(name: "lumaBoundedStress"),
           let pipeline = try? device.makeComputePipelineState(function: function),
           let buffer = device.makeBuffer(length: 4096 * MemoryLayout<Float>.stride, options: .storageModeShared),
           let queue = device.makeCommandQueue(),
           let command = queue.makeCommandBuffer(),
           let encoder = command.makeComputeCommandEncoder() {
            let gpuStart = CFAbsoluteTimeGetCurrent()
            encoder.setComputePipelineState(pipeline)
            encoder.setBuffer(buffer, offset: 0, index: 0)
            let threads = MTLSize(width: 256, height: 1, depth: 1)
            encoder.dispatchThreadgroups(MTLSize(width: 16, height: 1, depth: 1), threadsPerThreadgroup: threads)
            encoder.endEncoding()
            command.commit()
            command.waitUntilCompleted()
            gpuMilliseconds = command.status == .completed ? (CFAbsoluteTimeGetCurrent() - gpuStart) * 1_000 : nil
        } else {
            gpuMilliseconds = nil
        }

        let gpuText = gpuMilliseconds.map { String(format: "%.2f ms", $0) } ?? "Unavailable on this device"
        return String(format: "CPU benchmark: %.2f ms\nGPU compute benchmark: %@\n\nThis is a short capability check, not a sustained thermal stress test.", cpuMilliseconds, gpuText)
    }

    private static func directorySize(at root: URL) -> Int64 {
        guard let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles],
            errorHandler: { _, _ in true }
        ) else { return 0 }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey, .isSymbolicLinkKey]),
                  values.isRegularFile == true, values.isSymbolicLink != true else { continue }
            total += Int64(values.fileSize ?? 0)
        }
        return total
    }

    private static let metalSource = """
    #include <metal_stdlib>
    using namespace metal;
    kernel void lumaBoundedStress(device float *values [[buffer(0)]], uint index [[thread_position_in_grid]]) {
        if (index >= 4096) return;
        float value = float(index) * 0.0001f + 0.5f;
        for (uint iteration = 0; iteration < 96; ++iteration) {
            value = sin(value) * cos(value * 0.71f) + sqrt(abs(value) + 1.0f);
        }
        values[index] = value;
    }
    """
}
