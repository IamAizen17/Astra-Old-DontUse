import Foundation

final class EngineBridge {
    static let shared = EngineBridge()
    private var handle: OpaquePointer?

    private init() {
        handle = luma_engine_create()
    }

    func verifyABI() {
        let version = luma_engine_abi_version()
        assert(version == 1, "Unexpected Luma engine ABI version: \(version)")
        assert(handle != nil, "Failed to create the Luma engine handle")
    }

    deinit {
        if let handle {
            luma_engine_destroy(handle)
        }
    }
}
