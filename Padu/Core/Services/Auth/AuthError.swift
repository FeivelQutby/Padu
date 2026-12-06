import Foundation

/// App-level auth errors.
///
/// Every service (Firebase today, your own backend later) translates its own
/// errors into these cases, so the UI never depends on a specific provider.
enum AuthError: Error, Equatable {
    case accountExistsWithDifferentProvider
    case notSignedIn
    case requiresRecentLogin
    case differentAccount
    case tooManyRequests
    case network
    /// The user closed the Apple or Google sheet. Not shown as an error.
    case cancelled
    case unknown
}

extension AuthError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .accountExistsWithDifferentProvider:
            "This email is already linked to another sign-in method. Please use that method."
        case .notSignedIn:
            "You're not signed in."
        case .requiresRecentLogin:
            "For your security, please sign out and sign in again before deleting your account."
        case .differentAccount:
            "Please confirm with the same account you signed in to Padu with."
        case .tooManyRequests:
            "Too many attempts. Please try again later."
        case .network:
            "No internet connection."
        case .cancelled:
            nil
        case .unknown:
            "Something went wrong. Please try again."
        }
    }
}
