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
        await useSharedKeychain()
        return Auth.auth().currentUser.map(AppUser.init(firebaseUser:))
    }

    /// Simpan login di keychain bersama, supaya Share Extension bisa langsung kirim ke server.
    /// User yang sudah login sebelum update ini dipindahkan sekali, jadi nggak perlu login ulang.
    private func useSharedKeychain() async {
        guard let group = SharedKeychain.accessGroup else { return }
        let auth = Auth.auth()
        let migratedKey = "sharedKeychainMigrated"
        let existingUser = UserDefaults.standard.bool(forKey: migratedKey) ? nil : auth.currentUser

        do {
            try auth.useUserAccessGroup(group)
        } catch {
            return
        }
        if auth.currentUser == nil, let existingUser {
            try? await auth.updateCurrentUser(existingUser)
        }
        UserDefaults.standard.set(true, forKey: migratedKey)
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

    func currentProvider() async -> SignInProvider? {
        guard isConfigured, let user = Auth.auth().currentUser else { return nil }
        let providers = user.providerData.map(\.providerID)
        if providers.contains("apple.com") { return .apple }
        if providers.contains("google.com") { return .google }
        return .other
    }

    func deleteAccount(confirmedWith confirmation: AccountConfirmation) async throws {
        guard let user = try auth().currentUser else { throw AuthError.notSignedIn }
        do {
            switch confirmation {
            case .apple(let apple):
                let credential = OAuthProvider.appleCredential(
                    withIDToken: apple.idToken,
                    rawNonce: apple.rawNonce,
                    fullName: apple.fullName
                )
                try await user.reauthenticate(with: credential)
                // App Store rule: deleting an account must also revoke Sign in with Apple
                if let code = apple.authorizationCode {
                    try await auth().revokeToken(withAuthorizationCode: code)
                }
            case .google(let google):
                let credential = GoogleAuthProvider.credential(
                    withIDToken: google.idToken,
                    accessToken: google.accessToken
                )
                try await user.reauthenticate(with: credential)
            case .none:
                break
            }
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
        self.init(
            id: firebaseUser.uid,
            email: firebaseUser.email,
            displayName: firebaseUser.displayName,
            photoURL: firebaseUser.photoURL
        )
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
        case .userMismatch:
            self = .differentAccount
        case .tooManyRequests:
            self = .tooManyRequests
        case .networkError:
            self = .network
        default:
            self = .unknown
        }
    }
}
