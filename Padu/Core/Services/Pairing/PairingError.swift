import Foundation

/// App-level pairing errors. Every `PairingService` translates its own errors into these.
enum PairingError: Int, Error, Equatable {
    case codeNotFound = 1
    case inviteFull
    case ownInvite
    case alreadyPaired
    case notSignedIn
    case network
    case unknown
}

extension PairingError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .codeNotFound: "Code not found."
        case .inviteFull: "This invite is full."
        case .ownInvite: "This is your own invite code."
        case .alreadyPaired: "You're already paired."
        case .notSignedIn: "You're not signed in."
        case .network: "No internet connection."
        case .unknown: "Something went wrong. Please try again."
        }
    }
}
