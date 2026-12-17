import Foundation
import CryptoKit
import CommonCrypto

enum ProjectBackupCodecError: LocalizedError {
    case weakPassword
    case invalidFormat
    case unsupportedVersion
    case payloadTooLarge
    case keyDerivationFailed

    var errorDescription: String? {
        switch self {
        case .weakPassword:
            return "Use a backup password with at least 12 characters."
        case .invalidFormat:
            return "This file is not a valid Luma encrypted backup or its contents were modified."
        case .unsupportedVersion:
            return "This backup was created with an unsupported format version."
        case .payloadTooLarge:
            return "The backup is larger than the supported size limit."
        case .keyDerivationFailed:
            return "Luma could not securely derive the backup key."
        }
    }
}

enum ProjectBackupCodec {
    private static let magic = Data("LUMABAK1".utf8)
    private static let saltLength = 16
    private static let headerLength = 28
    private static let keyLength = 32
    private static let iterations: UInt32 = 210_000
    private static let maximumPayloadSize = 64 * 1024 * 1024

    static func isEncrypted(_ data: Data) -> Bool {
        data.count >= magic.count && data.prefix(magic.count) == magic
    }

    static func encode(_ payload: Data, password: String) throws -> Data {
        let normalizedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedPassword.count >= 12 else {
            throw ProjectBackupCodecError.weakPassword
        }
        guard payload.count <= maximumPayloadSize else {
            throw ProjectBackupCodecError.payloadTooLarge
        }

        var generator = SystemRandomNumberGenerator()
        let salt = Data((0..<saltLength).map { _ in UInt8.random(in: 0...255, using: &generator) })
        var header = magic
        header.append(salt)
        appendBigEndian(iterations, to: &header)

        let key = try deriveKey(password: normalizedPassword, salt: salt, rounds: iterations)
        let sealed = try AES.GCM.seal(payload, using: key, authenticating: header)
        guard let combined = sealed.combined else {
            throw ProjectBackupCodecError.invalidFormat
        }

        var output = header
        output.append(combined)
        return output
    }

    static func decode(_ data: Data, password: String) throws -> Data {
        let normalizedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedPassword.count >= 12 else {
            throw ProjectBackupCodecError.weakPassword
        }
        guard data.count >= headerLength + 28, isEncrypted(data) else {
            throw ProjectBackupCodecError.invalidFormat
        }
        guard data.count <= maximumPayloadSize + headerLength + 64 else {
            throw ProjectBackupCodecError.payloadTooLarge
        }

        let salt = Data(data[8..<24])
        let rounds = readBigEndianUInt32(data[24..<28])
        guard rounds == iterations else {
            throw ProjectBackupCodecError.unsupportedVersion
        }

        let header = Data(data.prefix(headerLength))
        let combined = Data(data.dropFirst(headerLength))
        let key = try deriveKey(password: normalizedPassword, salt: salt, rounds: rounds)

        do {
            let sealed = try AES.GCM.SealedBox(combined: combined)
            let plaintext = try AES.GCM.open(sealed, using: key, authenticating: header)
            guard plaintext.count <= maximumPayloadSize else {
                throw ProjectBackupCodecError.payloadTooLarge
            }
            return plaintext
        } catch let error as ProjectBackupCodecError {
            throw error
        } catch {
            throw ProjectBackupCodecError.invalidFormat
        }
    }

    private static func deriveKey(password: String, salt: Data, rounds: UInt32) throws -> SymmetricKey {
        var derived = [UInt8](repeating: 0, count: keyLength)
        let status = password.withCString { passwordPointer in
            salt.withUnsafeBytes { saltBytes -> Int32 in
                guard let saltPointer = saltBytes.bindMemory(to: UInt8.self).baseAddress else {
                    return Int32(kCCParamError)
                }
                return CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    passwordPointer,
                    password.utf8.count,
                    saltPointer,
                    salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                    rounds,
                    &derived,
                    derived.count
                )
            }
        }
        guard status == kCCSuccess else {
            throw ProjectBackupCodecError.keyDerivationFailed
        }
        return SymmetricKey(data: Data(derived))
    }

    private static func appendBigEndian(_ value: UInt32, to data: inout Data) {
        data.append(UInt8((value >> 24) & 0xFF))
        data.append(UInt8((value >> 16) & 0xFF))
        data.append(UInt8((value >> 8) & 0xFF))
        data.append(UInt8(value & 0xFF))
    }

    private static func readBigEndianUInt32(_ data: Data.SubSequence) -> UInt32 {
        guard data.count == 4 else { return 0 }
        return data.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
    }
}
