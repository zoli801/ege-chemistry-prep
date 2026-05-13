import CryptoKit
import Foundation
import Security

enum SecureStoreError: LocalizedError {
    case randomFailure(OSStatus)
    case corruptStore

    var errorDescription: String? {
        switch self {
        case .randomFailure(let status):
            return "Не удалось создать локальный ключ: \(status)"
        case .corruptStore:
            return "Не удалось расшифровать локальное хранилище."
        }
    }
}

final class SecureStore {
    static let shared = SecureStore()

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private var supportDirectory: URL {
        let root = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ChemEGETrainer", isDirectory: true)

        if !FileManager.default.fileExists(atPath: root.path) {
            try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        }
        try? FileManager.default.setAttributes(
            [.posixPermissions: 0o700],
            ofItemAtPath: root.path
        )

        return root
    }

    private var storeURL: URL {
        supportDirectory.appendingPathComponent("local-store-v2.bin")
    }

    private var keyURL: URL {
        supportDirectory.appendingPathComponent("local-data.key")
    }

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func load() throws -> AppData {
        let url = storeURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            return .empty
        }

        let encrypted = try Data(contentsOf: url)
        let sealedBox = try AES.GCM.SealedBox(combined: encrypted)
        let decrypted = try AES.GCM.open(sealedBox, using: key())
        return try decoder.decode(AppData.self, from: decrypted)
    }

    func save(_ data: AppData) throws {
        let plain = try encoder.encode(data)
        let sealed = try AES.GCM.seal(plain, using: key())
        guard let combined = sealed.combined else {
            throw SecureStoreError.corruptStore
        }
        try combined.write(to: storeURL, options: [.atomic, .completeFileProtection])
        try? FileManager.default.setAttributes(
            [.posixPermissions: 0o600],
            ofItemAtPath: storeURL.path
        )
    }

    private func key() throws -> SymmetricKey {
        if FileManager.default.fileExists(atPath: keyURL.path) {
            let existing = try Data(contentsOf: keyURL)
            return SymmetricKey(data: existing)
        }

        var bytes = Data(count: 32)
        let status = bytes.withUnsafeMutableBytes { buffer in
            SecRandomCopyBytes(kSecRandomDefault, 32, buffer.baseAddress!)
        }
        guard status == errSecSuccess else {
            throw SecureStoreError.randomFailure(status)
        }

        try bytes.write(to: keyURL, options: [.atomic, .completeFileProtection])
        try? FileManager.default.setAttributes(
            [.posixPermissions: 0o600],
            ofItemAtPath: keyURL.path
        )
        return SymmetricKey(data: bytes)
    }
}

enum PasswordHasher {
    static let iterations = 60_000

    static func randomSalt() -> Data {
        var salt = Data(count: 16)
        _ = salt.withUnsafeMutableBytes { buffer in
            SecRandomCopyBytes(kSecRandomDefault, 16, buffer.baseAddress!)
        }
        return salt
    }

    static func hash(password: String, salt: Data) -> Data {
        let key = SymmetricKey(data: Data(password.utf8))
        var block = Data(salt)
        block.append(contentsOf: [0, 0, 0, 1] as [UInt8])

        var u = Data(HMAC<SHA256>.authenticationCode(for: block, using: key))
        var output = u

        for _ in 1..<iterations {
            u = Data(HMAC<SHA256>.authenticationCode(for: u, using: key))
            for index in output.indices {
                output[index] ^= u[index]
            }
        }

        return output
    }

    static func verify(password: String, salt: Data, expectedHash: Data) -> Bool {
        constantTimeEqual(hash(password: password, salt: salt), expectedHash)
    }

    static func validateStrength(_ password: String) -> String? {
        if password.count < 8 { return "Минимум 8 символов." }
        if password.range(of: "[A-ZА-Я]", options: .regularExpression) == nil {
            return "Добавь заглавную букву."
        }
        if password.range(of: "[a-zа-я]", options: .regularExpression) == nil {
            return "Добавь строчную букву."
        }
        if password.range(of: "[0-9]", options: .regularExpression) == nil {
            return "Добавь цифру."
        }
        if password.range(of: #"[^A-Za-zА-Яа-я0-9]"#, options: .regularExpression) == nil {
            return "Добавь спецсимвол."
        }
        return nil
    }

    private static func constantTimeEqual(_ lhs: Data, _ rhs: Data) -> Bool {
        guard lhs.count == rhs.count else { return false }
        var diff: UInt8 = 0
        for (a, b) in zip(lhs, rhs) {
            diff |= a ^ b
        }
        return diff == 0
    }
}
