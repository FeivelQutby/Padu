import Foundation
import Observation

/// Single source of truth for "is someone signed in?".
///
/// `RootView` watches `state` to decide between onboarding, sign-in, and the main tabs.
@MainActor
@Observable
final class SessionStore {
    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(AppUser)
    }

    private(set) var state: State = .loading

    private let authService: any AuthService
    private let googleSignIn: GoogleSignInClient

    init(authService: any AuthService, googleSignIn: GoogleSignInClient) {
        self.authService = authService
        self.googleSignIn = googleSignIn
    }

    var currentUser: AppUser? {
        if case .signedIn(let user) = state {
            return user
        }
        return nil
    }

    /// Call once at launch to restore a session saved on the device.
    func restore() async {
        if let user = await authService.currentUser() {
            state = .signedIn(user)
        } else {
            state = .signedOut
        }
    }

    /// Called after a successful sign-in.
    func didSignIn(_ user: AppUser) {
        state = .signedIn(user)
    }

    func signOut() async throws {
        try await authService.signOut()
        googleSignIn.signOut()
        state = .signedOut
    }

    func deleteAccount() async throws {
        try await authService.deleteAccount()
        googleSignIn.signOut()
        state = .signedOut
    }
}
