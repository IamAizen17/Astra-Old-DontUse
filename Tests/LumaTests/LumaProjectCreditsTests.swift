import XCTest
@testable import LumaEditor

final class LumaProjectCreditsTests: XCTestCase {
    func testCreditsSurviveProjectJSONRoundTrip() throws {
        let credits = ProjectCredits(
            watermarkEnabled: true,
            creatorName: "Toxxic",
            socialLink: "https://example.com/toxxic"
        )
        let project = LumaProject(
            name: "Credited",
            aspectRatio: "16:9",
            resolution: "1080p",
            frameRate: 30,
            credits: credits
        )

        let data = try JSONEncoder.pretty.encode([project])
        let decoded = try JSONDecoder.pretty.decode([LumaProject].self, from: data)

        XCTAssertEqual(decoded.first?.credits, credits)
    }

    func testLegacyProjectWithoutCreditsDecodesWithDefaults() throws {
        let json = """
        [{
          "id": "00000000-0000-0000-0000-000000000001",
          "name": "Legacy",
          "aspectRatio": "16:9",
          "resolution": "1080p",
          "frameRate": 30,
          "updatedAt": "2026-12-17T00:00:00Z",
          "isPinned": false,
          "isFavourite": false,
          "tags": []
        }]
        """
        let decoded = try JSONDecoder.pretty.decode([LumaProject].self, from: Data(json.utf8))
        XCTAssertEqual(decoded.first?.credits, ProjectCredits())
    }

    @MainActor
    func testDuplicateRetainsCreatorCredits() {
        let defaults = UserDefaults(suiteName: "LumaProjectCreditsTests")!
        defaults.removePersistentDomain(forName: "LumaProjectCreditsTests")
        let store = ProjectStore()
        let credits = ProjectCredits(watermarkEnabled: true, creatorName: "Creator", socialLink: "https://social.example")
        let original = store.create(name: "Original", aspectRatio: "16:9", resolution: "1080p", frameRate: 30, credits: credits)

        let duplicate = store.duplicate(original)

        XCTAssertEqual(duplicate.credits, credits)
        defaults.removePersistentDomain(forName: "LumaProjectCreditsTests")
    }
}
