import XCTest
@testable import Luma

final class EngineABITests: XCTestCase {
    func testABIVersionIsSupported() {
        XCTAssertEqual(luma_engine_abi_version(), 1)
    }

    func testEngineHandleLifecycle() {
        let handle = luma_engine_create()
        XCTAssertNotNil(handle)
        if let handle { luma_engine_destroy(handle) }
    }

    func testOpenRejectsInvalidArguments() {
        let handle = luma_engine_create()
        XCTAssertNotNil(handle)
        guard let handle else { return }
        XCTAssertEqual(luma_engine_open(handle, nil), LUMA_ENGINE_INVALID_ARGUMENT)
        luma_engine_destroy(handle)
    }
}
