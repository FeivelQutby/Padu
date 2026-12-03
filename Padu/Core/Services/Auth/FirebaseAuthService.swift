@preconcurrency import FirebaseAuth
import FirebaseCore
import Foundation

/// Firebase implementation of `AuthService`.
///
/// This is the ONLY file in the app that imports FirebaseAuth.
/// Moving to your own backend means writing a sibling of this file,
/// not touching the rest of the app.
@MainActor
final class FirebaseAuthService: AuthService {
    /// Firebase is only configured when the real app launches (see MyApp).
    /// In SwiftUI previews it is not, so we must not touch `Auth.auth()` there.
    private var isConfigured: Bool {
        FirebaseApp.app() != nil
    }

    private func auth() throws -> Auth {
        guard isConfigured else { throw AuthError.unknown }
        return Auth.auth()
    }

    func currentUser() async -> AppUser? {
        guard isConfigured else { return nil }
        return Auth.auth().currentUser.map(AppUser.init(firebaseUser:))
    }

    func signIn(email: String, password: String) async throws -> AppUser {
        do {
            let result = try await auth().signIn(withEmail: email, password: password)
            return AppUser(firebaseUser: result.user)
        } catch {
            throw AuthError(firebaseError: error)
        }
    }

    func signUp(email: String, password: String) async throws -> AppUser {
        do {
            let result = try await auth().createUser(withEmail: email, password: password)
            return AppUser(firebaseUser: result.user)
        } catch {
            throw AuthError(firebaseError: error)
        }
    }

    func signInWithApple(idToken: String, rawNonce: String, fullName: PersonNameComponents?) async throws -> AppUser {
        let credential = OAuthProvider.appleCredential(
            withIDToken: idToken,
            rawNonce: rawNonce,
            fullName: fullName
        )
        return try await signIn(with: credential)
    }

    func signInWithGoogle(idToken: String, accessToken: String) async throws -> AppUser {
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        return try await signIn(with: credential)
    }

    func signOut() async throws {
        do {
            try auth().signOut()
        } catch {
            throw AuthError(firebaseError: error)
        }
    }

    func deleteAccount() async throws {
        guard let user = try auth().currentUser else { throw AuthError.notSignedIn }
        do {
            try await user.delete()
        } catch {
            throw AuthError(firebaseError: error)
        }
    }

    private func signIn(with credential: AuthCredential) async throws -> AppUser {
        do {
            let result = try await auth().signIn(with: credential)
            return AppUser(firebaseUser: result.user)
        } catch {
            throw AuthError(firebaseError: error)
        }
    }
}

// MARK: - Translation from Firebase types to app types

private extension AppUser {
    init(firebaseUser: FirebaseAuth.User) {
        self.init(id: firebaseUser.uid, email: firebaseUser.email, displayName: firebaseUser.displayName)
    }
}

private extension AuthError {
    init(firebaseError error: Error) {
        if let authError = error as? AuthError {
            self = authError
            return
        }

        let nsError = error as NSError
        guard nsError.domain == AuthErrorDomain,
              let code = AuthErrorCode(rawValue: nsError.code) else {
            self = .unknown
            return
        }

        switch code {
        case .invalidEmail:
            self = .invalidEmail
        case .emailAlreadyInUse:
            self = .emailAlreadyInUse
        case .weakPassword:
            self = .weakPassword
        // Newer Firebase projects return invalidCredential for both a wrong
        // password and an unknown email, so attackers cannot tell which emails exist.
        case .wrongPassword, .userNotFound, .invalidCredential:
            self = .invalidCredentials
        case .accountExistsWithDifferentCredential, .credentialAlreadyInUse:
            self = .accountExistsWithDifferentProvider
        case .requiresRecentLogin:
            self = .requiresRecentLogin
        case .tooManyRequests:
            self = .tooManyRequests
        case .networkError:
            self = .network
        default:
            self = .unknown
        }
    }
}
