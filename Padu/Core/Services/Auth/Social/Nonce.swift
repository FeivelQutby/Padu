import CryptoKit
import Foundation

/// Random one-time value sent with Sign in with Apple to block replay attacks.
/// Apple receives the SHA-256 hash; the server receives the raw value and checks they match.
enum Nonce {
    private static let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._")

    static func random(length: Int = 32) -> String {
        // Int.random uses SystemRandomNumberGenerator, which is cryptographically secure on Apple platforms.
        String((0..<length).map { _ in charset[Int.random(in: 0..<charset.count)] })
    }

    static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8))
            .map { byte in
                let hex = String(byte, radix: 16)
                return byte < 16 ? "0" + hex : hex
            }
            .joined()
    }
} 
