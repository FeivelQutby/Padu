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
    let transactionService: any TransactionService
    let session: SessionStore
    let notifier = LocalNotifier()
    let network = NetworkMonitor()

    init(
        authService: any AuthService,
        pairingService: any PairingService,
        transactionService: any TransactionService
    ) {
        self.authService = authService
        self.pairingService = pairingService
        self.transactionService = transactionService
        self.appleSignIn = AppleSignInClient()
        self.googleSignIn = GoogleSignInClient()
        self.session = SessionStore(authService: authService, appleSignIn: appleSignIn, googleSignIn: googleSignIn)
    }

    static func live() -> AppContainer {
        AppContainer(
            authService: FirebaseAuthService(),
            pairingService: FirestorePairingService(),
            transactionService: FirestoreTransactionService()
        )
        // Later, with your own backend:
        // AppContainer(authService: APIAuthService(...), pairingService: APIPairingService(...))
    }

    func makePairingStore() -> PairingStore {
        PairingStore(service: pairingService)
    }

    func makeTransactionStore() -> TransactionStore {
        TransactionStore(service: transactionService, notifier: notifier)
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
