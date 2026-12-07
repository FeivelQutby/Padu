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
    private let appleSignIn: AppleSignInClient
    private let googleSignIn: GoogleSignInClient

    init(authService: any AuthService, appleSignIn: AppleSignInClient, googleSignIn: GoogleSignInClient) {
        self.authService = authService
        self.appleSignIn = appleSignIn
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

    /// Langkah 1 hapus akun: user konfirmasi lewat Apple atau Google (muncul sheet login),
    /// lalu loginnya dicek ke server. Dipanggil sebelum data apa pun dihapus, jadi kalau user
    /// batal, salah akun, atau sesinya bermasalah, nggak ada yang hilang.
    func confirmIdentityForDeletion() async throws -> AccountConfirmation {
        let confirmation: AccountConfirmation = switch await authService.currentProvider() {
        case .apple: .apple(try await appleSignIn.signIn())
        case .google: .google(try await googleSignIn.signIn())
        case .other, nil: .none
        }
        try await authService.reauthenticate(confirmedWith: confirmation)
        return confirmation
    }

    /// Langkah terakhir hapus akun
    func deleteAccount(confirmedWith confirmation: AccountConfirmation) async throws {
        try await authService.deleteAccount(confirmedWith: confirmation)
        googleSignIn.signOut()
        state = .signedOut
    }
}
