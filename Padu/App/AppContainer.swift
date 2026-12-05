import Foundation

/// Builds the app's dependencies in ONE place.
///
/// Switching from Firebase to your own backend later means changing
/// `live()` here, and nothing else.
@MainActor
final class AppContainer {
    let authService: any AuthService
    let appleSignIn: AppleSignInClient
    let googleSignIn: GoogleSignInClient
    let pairingService: any PairingService
    let session: SessionStore

    init(authService: any AuthService, pairingService: any PairingService) {
        self.authService = authService
        self.pairingService = pairingService
        self.appleSignIn = AppleSignInClient()
        self.googleSignIn = GoogleSignInClient()
        self.session = SessionStore(authService: authService, googleSignIn: googleSignIn)
    }

    static func live() -> AppContainer {
        AppContainer(authService: FirebaseAuthService(), pairingService: FirestorePairingService())
        // Later, with your own backend:
        // AppContainer(authService: APIAuthService(...), pairingService: APIPairingService(...))
    }

    func makePairingStore() -> PairingStore {
        PairingStore(service: pairingService)
    }

    func makeSocialSignInViewModel() -> SocialSignInViewModel {
        SocialSignInViewModel(
            authService: authService,
            session: session,
            appleSignIn: appleSignIn,
            googleSignIn: googleSignIn
        )
    }
}
