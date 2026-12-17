import XCTest
@testable import Luma

final class ProjectBackupCodecTests: XCTestCase {
    func testEncryptedBackupRoundTripsWithPassword() throws {
        let payload = Data("[{\"name\":\"Luma Project\"}]".utf8)
        let password = "correct-horse-battery"

        let encrypted = try ProjectBackupCodec.encode(payload, password: password)

        XCTAssertTrue(ProjectBackupCodec.isEncrypted(encrypted))
        XCTAssertNotEqual(encrypted, payload)
        XCTAssertEqual(try ProjectBackupCodec.decode(encrypted, password: password), payload)
    }

    func testEncryptedBackupRejectsWrongPasswordAndCorruption() throws {
        let payload = Data("project metadata".utf8)
        let encrypted = try ProjectBackupCodec.encode(payload, password: "correct-horse-battery")

        XCTAssertThrowsError(try ProjectBackupCodec.decode(encrypted, password: "incorrect-horse-battery"))

        var corrupted = encrypted
        corrupted[corrupted.count - 1] ^= 0xFF
        XCTAssertThrowsError(try ProjectBackupCodec.decode(corrupted, password: "correct-horse-battery"))
    }

    func testEncryptedBackupRequiresStrongPassword() {
        XCTAssertThrowsError(try ProjectBackupCodec.encode(Data("data".utf8), password: "short"))
    }
}
