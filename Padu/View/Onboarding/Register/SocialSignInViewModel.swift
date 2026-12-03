//
//  SocialSignInViewModel.swift
//  Padu
//

import Foundation
import Observation

/// Handles "Continue with Apple" and "Continue with Google".
/// Used by the register flow and by the sign-in screen for returning users.
@MainActor
@Observable
final class SocialSignInViewModel {
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let authService: any AuthService
    private let session: SessionStore
    private let appleSignIn: AppleSignInClient
    private let googleSignIn: GoogleSignInClient

    init(
        authService: any AuthService,
        session: SessionStore,
        appleSignIn: AppleSignInClient,
        googleSignIn: GoogleSignInClient
    ) {
        self.authService = authService
        self.session = session
        self.appleSignIn = appleSignIn
        self.googleSignIn = googleSignIn
    }

    /// Returns the signed-in user, or nil if it failed or the user cancelled.
    @discardableResult
    func signInWithApple() async -> AppUser? {
        await perform {
            let credential = try await appleSignIn.signIn()
            return try await authService.signInWithApple(
                idToken: credential.idToken,
                rawNonce: credential.rawNonce,
                fullName: credential.fullName
            )
        }
    }

    /// Returns the signed-in user, or nil if it failed or the user cancelled.
    @discardableResult
    func signInWithGoogle() async -> AppUser? {
        await perform {
            let credential = try await googleSignIn.signIn()
            return try await authService.signInWithGoogle(
                idToken: credential.idToken,
                accessToken: credential.accessToken
            )
        }
    }

    private func perform(_ operation: () async throws -> AppUser) async -> AppUser? {
        guard !isLoading else { return nil }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let user = try await operation()
            session.didSignIn(user)
            return user
        } catch AuthError.cancelled {
            // The user closed the sheet on purpose. Nothing to show.
            return nil
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            return nil
        } catch {
            errorMessage = AuthError.unknown.localizedDescription
            return nil
        }
    }
}
