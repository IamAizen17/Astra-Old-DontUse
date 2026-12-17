import XCTest
@testable import Luma

@MainActor
final class LumaToastTests: XCTestCase {
    func testDismissIsSafeWhenNoToastIsVisible() {
        let center = LumaToastCenter()
        center.dismiss()
        center.dismiss(UUID())
        XCTAssertNil(center.toast)
    }

    func testStaleToastCannotDismissReplacement() {
        let center = LumaToastCenter()
        center.show("First")
        let firstID = center.toast?.id

        center.show("Second")
        let secondID = center.toast?.id
        XCTAssertNotEqual(firstID, secondID)

        center.dismiss(firstID)
        XCTAssertEqual(center.toast?.id, secondID)
        XCTAssertEqual(center.toast?.message, "Second")
    }


    func testMismatchedDismissalLeavesCurrentToastAndTimerActive() async throws {
        let center = LumaToastCenter()
        center.show("Current", duration: 1.5)

        center.dismiss(UUID())
        try await Task.sleep(nanoseconds: 700_000_000)

        XCTAssertEqual(center.toast?.message, "Current")
    }

    func testRepeatedDismissalIsIdempotent() {
        let center = LumaToastCenter()
        center.show("Dismiss me")
        let id = center.toast?.id

        center.dismiss(id)
        center.dismiss(id)
        center.dismiss()

        XCTAssertNil(center.toast)
    }

    func testReplacementToastSurvivesCancelledPreviousTimer() async throws {
        let center = LumaToastCenter()
        center.show("Short lived", duration: 0.5)
        center.show("Replacement", duration: 2)

        try await Task.sleep(nanoseconds: 700_000_000)

        XCTAssertEqual(center.toast?.message, "Replacement")
    }
}
