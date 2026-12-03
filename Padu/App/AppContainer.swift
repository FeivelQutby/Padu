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
    let session: SessionStore

    init(authService: any AuthService) {
        self.authService = authService
        self.appleSignIn = AppleSignInClient()
        self.googleSignIn = GoogleSignInClient()
        self.session = SessionStore(authService: authService, googleSignIn: googleSignIn)
    }

    static func live() -> AppContainer {
        AppContainer(authService: FirebaseAuthService())
        // Later, with your own backend:
        // AppContainer(authService: APIAuthService(baseURL: ...))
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
