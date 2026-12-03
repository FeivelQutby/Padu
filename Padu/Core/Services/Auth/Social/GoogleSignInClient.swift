@preconcurrency import GoogleSignIn
import UIKit

/// Talks to Google only. Produces a `GoogleCredential` that any `AuthService` can use.
///
/// The Google client ID is read automatically from the `GIDClientID` key in Info.plist.
@MainActor
final class GoogleSignInClient {
    func signIn() async throws -> GoogleCredential {
        guard let presenter = Self.topViewController() else { throw AuthError.unknown }

        let result: GIDSignInResult
        do {
            result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
        } catch let error as GIDSignInError where error.code == .canceled {
            throw AuthError.cancelled
        } catch {
            throw AuthError.unknown
        }

        guard let idToken = result.user.idToken?.tokenString else { throw AuthError.unknown }
        return GoogleCredential(idToken: idToken, accessToken: result.user.accessToken.tokenString)
    }

    func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }

    /// Passes the redirect URL from Google back to the SDK. Called from `RootView.onOpenURL`.
    func handle(_ url: URL) -> Bool {
        GIDSignIn.sharedInstance.handle(url)
    }

    /// Google's SDK needs a UIKit view controller to present its sign-in sheet from.
    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        var top = scene?.keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }
}
