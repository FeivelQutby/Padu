import Foundation

/// What Google Sign-In gives back, in plain values any backend can verify.
struct GoogleCredential: Sendable {
    let idToken: String
    let accessToken: String
}
