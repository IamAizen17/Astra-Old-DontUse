import Foundation
import CoreFoundation
import Darwin
import Metal
import UIKit
import os

enum StorageCategory: String, CaseIterable, Identifiable {
    case documents
    case applicationSupport
    case caches
    case temporary
    case projectMetadata
    case deviceStorage
    case availableDeviceStorage
    case totalDeviceStorage

    var id: String { rawValue }
    var isClearable: Bool { self == .caches || self == .temporary }
}

struct StorageEntry: Identifiable {
    let category: StorageCategory
    let title: String
    let detail: String
    let bytes: Int64
    let canClear: Bool

    var id: StorageCategory { category }
    var formattedSize: String { ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file) }
}

struct DeviceInfoRow: Identifiable {
    let title: String
    let value: String
    var id: String { title }
}

struct DeviceInfoSection: Identifiable {
    let title: String
    let rows: [DeviceInfoRow]
    var id: String { title }
}

struct StressTestResult {
    let cpuMilliseconds: Double
    let gpuMilliseconds: Double?
    let totalMilliseconds: Double

    var gpuAvailable: Bool { gpuMilliseconds != nil }
}

enum DeviceDiagnostics {
    static func storageEntries() -> [StorageEntry] {
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask).first
        let support = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        let caches = manager.urls(for: .cachesDirectory, in: .userDomainMask).first
        let temporary = manager.temporaryDirectory
        let projectData = UserDefaults.standard.data(forKey: "luma.projects.v2") ?? Data()

        var result = [
            StorageEntry(category: .documents, title: "Documents", detail: "Project files and user documents. Protected from cleanup.", bytes: documents.map(directorySize) ?? 0, canClear: false),
            StorageEntry(category: .applicationSupport, title: "Application Support", detail: "Persistent app data and support files. Protected from cleanup.", bytes: support.map(directorySize) ?? 0, canClear: false),
            StorageEntry(category: .caches, title: "Regenerable Cache", detail: "Preview and temporary cache files. Safe to regenerate.", bytes: caches.map(directorySize) ?? 0, canClear: true),
            StorageEntry(category: .temporary, title: "Temporary Files", detail: "Short-lived files created during app operations.", bytes: directorySize(at: temporary), canClear: true),
            StorageEntry(category: .projectMetadata, title: "Project Metadata", detail: "Project metadata is stored in app preferences and is never removed by cleanup.", bytes: Int64(projectData.count), canClear: false)
        ]

        let fileSystem = (try? manager.attributesOfFileSystem(forPath: NSHomeDirectory())) ?? [:]
        let availableFromVolume = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(
            forKeys: [.volumeAvailableCapacityForImportantUsageKey, .volumeAvailableCapacityKey]
        )
        let available = availableFromVolume?.volumeAvailableCapacityForImportantUsage
            ?? availableFromVolume?.volumeAvailableCapacity.map(Int64.init)
            ?? (fileSystem[.systemFreeSize] as? NSNumber)?.int64Value
            ?? 0
        result.append(StorageEntry(
            category: .availableDeviceStorage,
            title: "Available Device Storage",
            detail: "Free storage capacity currently available on this device.",
            bytes: max(0, available),
            canClear: false
        ))
        return result
    }

    static func clear(_ category: StorageCategory) throws -> Int64 {
        guard category.isClearable else {
            throw StorageCleanupError.protectedLocation
        }
        let url: URL
        switch category {
        case .caches:
            guard let value = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return 0 }
            url = value
        case .temporary:
            url = FileManager.default.temporaryDirectory
        default:
            throw StorageCleanupError.protectedLocation
        }

        let before = directorySize(at: url)
        let contents = try FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.isSymbolicLinkKey],
            options: [.skipsHiddenFiles]
        )
        for item in contents {
            let values = try? item.resourceValues(forKeys: [.isSymbolicLinkKey])
            guard values?.isSymbolicLink != true else { continue }
            try FileManager.default.removeItem(at: item)
        }
        return before
    }

    static func deviceSections() -> [DeviceInfoSection] {
        let device = UIDevice.current
        let process = ProcessInfo.processInfo
        device.isBatteryMonitoringEnabled = true

        let machine = hardwareIdentifier()
        let memoryGB = Double(process.physicalMemory) / 1_073_741_824
        let availableMemory = Double(os_proc_available_memory()) / 1_073_741_824
        let screen = UIScreen.main
        let screenPixels = "\(Int(screen.nativeBounds.width)) × \(Int(screen.nativeBounds.height))"
        let battery = device.batteryLevel >= 0 ? "\(Int(device.batteryLevel * 100))%" : "Unavailable"
        let batteryState: String
        switch device.batteryState {
        case .charging: batteryState = "Charging"
        case .full: batteryState = "Full"
        case .unplugged: batteryState = "Not charging"
        case .unknown: batteryState = "Unknown"
        @unknown default: batteryState = "Unknown"
        }
        let thermal: String
        switch process.thermalState {
        case .nominal: thermal = "Nominal"
        case .fair: thermal = "Fair"
        case .serious: thermal = "Serious"
        case .critical: thermal = "Critical"
        @unknown default: thermal = "Unknown"
        }
        let gpu = MTLCreateSystemDefaultDevice()
        let filesystem = (try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())) ?? [:]
        let totalDisk = (filesystem[.systemSize] as? NSNumber)?.int64Value ?? 0
        let freeDisk = (filesystem[.systemFreeSize] as? NSNumber)?.int64Value ?? 0
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
        let appBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
        let osBuild = process.operatingSystemVersionString

        return [
            DeviceInfoSection(title: "Device", rows: [
                DeviceInfoRow(title: "Model", value: device.model),
                DeviceInfoRow(title: "Hardware Identifier", value: machine),
                DeviceInfoRow(title: "Operating System", value: "iOS \(device.systemVersion)"),
                DeviceInfoRow(title: "OS Build", value: osBuild),
                DeviceInfoRow(title: "Screen Resolution", value: screenPixels),
                DeviceInfoRow(title: "Display Scale", value: "\(screen.scale)x"),
                DeviceInfoRow(title: "Maximum Refresh Rate", value: "\(screen.maximumFramesPerSecond) Hz")
            ]),
            DeviceInfoSection(title: "Performance", rows: [
                DeviceInfoRow(title: "Logical CPU Cores", value: "\(process.processorCount)"),
                DeviceInfoRow(title: "Physical Memory", value: String(format: "%.2f GB", memoryGB)),
                DeviceInfoRow(title: "Available Memory", value: String(format: "%.2f GB", availableMemory)),
                DeviceInfoRow(title: "Thermal State", value: thermal),
                DeviceInfoRow(title: "Low Power Mode", value: process.isLowPowerModeEnabled ? "On" : "Off"),
                DeviceInfoRow(title: "Metal GPU", value: gpu?.name ?? "Unavailable"),
                DeviceInfoRow(title: "GPU Working Set", value: gpu.map { ByteCountFormatter.string(fromByteCount: Int64($0.recommendedMaxWorkingSetSize), countStyle: .memory) } ?? "Unavailable")
            ]),
            DeviceInfoSection(title: "Battery", rows: [
                DeviceInfoRow(title: "Battery Level", value: battery),
                DeviceInfoRow(title: "Battery State", value: batteryState)
            ]),
            DeviceInfoSection(title: "Storage", rows: [
                DeviceInfoRow(title: "Total Device Capacity", value: ByteCountFormatter.string(fromByteCount: totalDisk, countStyle: .file)),
                DeviceInfoRow(title: "Available Device Capacity", value: ByteCountFormatter.string(fromByteCount: freeDisk, countStyle: .file))
            ]),
            DeviceInfoSection(title: "Luma", rows: [
                DeviceInfoRow(title: "App Version", value: appVersion),
                DeviceInfoRow(title: "Build Number", value: appBuild),
                DeviceInfoRow(title: "Bundle Identifier", value: Bundle.main.bundleIdentifier ?? "Unavailable"),
                DeviceInfoRow(title: "Preferred Language", value: Locale.current.identifier)
            ])
        ]
    }

    static func runStressTest() -> StressTestResult {
        let totalStart = CFAbsoluteTimeGetCurrent()
        let cpuStart = CFAbsoluteTimeGetCurrent()
        var accumulator = 0.125
        for index in 1...240_000 {
            let value = Double(index) * 0.000013 + accumulator
            accumulator = sin(value) * cos(value * 0.7) + sqrt(abs(value) + 1)
        }
        withExtendedLifetime(accumulator) {}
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
            encoder.dispatchThreadgroups(
                MTLSize(width: 16, height: 1, depth: 1),
                threadsPerThreadgroup: MTLSize(width: 256, height: 1, depth: 1)
            )
            encoder.endEncoding()
            command.commit()
            command.waitUntilCompleted()
            gpuMilliseconds = command.status == .completed ? (CFAbsoluteTimeGetCurrent() - gpuStart) * 1_000 : nil
        } else {
            gpuMilliseconds = nil
        }

        return StressTestResult(
            cpuMilliseconds: cpuMilliseconds,
            gpuMilliseconds: gpuMilliseconds,
            totalMilliseconds: (CFAbsoluteTimeGetCurrent() - totalStart) * 1_000
        )
    }

    private static func hardwareIdentifier() -> String {
        var size = 0
        guard sysctlbyname("hw.machine", nil, &size, nil, 0) == 0, size > 0 else { return "Unavailable" }
        var machine = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.machine", &machine, &size, nil, 0) == 0 else { return "Unavailable" }
        return String(cString: machine)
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

enum StorageCleanupError: Error {
    case protectedLocation
}
