import Foundation

/// How a user signed in.
enum SignInProvider: Sendable {
    case apple
    case google
    case other
}

/// A fresh sign-in that proves it is really the owner deleting the account.
enum AccountConfirmation: Sendable {
    case apple(AppleCredential)
    case google(GoogleCredential)
    /// Email and password accounts: nothing extra to confirm.
    case none
}
