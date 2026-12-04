import Foundation

/// What Sign in with Apple gives back, in plain values any backend can verify.
struct AppleCredential: Sendable {
    let idToken: String
    let rawNonce: String
    /// Apple only sends the name on the very first sign-in.
    let fullName: PersonNameComponents?
    /// Short-lived code used to revoke the Apple token when the account is deleted.
    let authorizationCode: String?
}
