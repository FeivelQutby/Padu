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
    /// Provider tidak dikenal: nggak ada yang perlu dikonfirmasi.
    case none
}
