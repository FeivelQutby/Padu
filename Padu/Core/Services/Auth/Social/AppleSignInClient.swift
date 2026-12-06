import AuthenticationServices
import UIKit

/// Talks to Apple only. Produces an `AppleCredential` that any `AuthService` can use.
///
/// Runs the Sign in with Apple sheet from code, so the team's own button design
/// can trigger it (no `SignInWithAppleButton` needed).
@MainActor
final class AppleSignInClient {
    func signIn() async throws -> AppleCredential {
        let rawNonce = Nonce.random()
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = Nonce.sha256(rawNonce)

        let controller = ASAuthorizationController(authorizationRequests: [request])
        let delegate = AppleAuthorizationDelegate()
        controller.delegate = delegate
        controller.presentationContextProvider = delegate

        let authorization: ASAuthorization
        do {
            authorization = try await withCheckedThrowingContinuation { continuation in
                delegate.continuation = continuation
                controller.performRequests()
            }
        } catch let error as ASAuthorizationError where error.code == .canceled || error.code == .unknown {
            // .unknown muncul waktu user menutup dialog "Sign in to your Apple Account"
            // (belum login Apple Account di Settings). Itu bukan error yang perlu ditampilkan.
            throw AuthError.cancelled
        } catch {
            throw AuthError.unknown
        }
        // The controller only keeps a weak reference to its delegate.
        withExtendedLifetime((controller, delegate)) {}

        guard let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = appleCredential.identityToken,
              let idToken = String(data: tokenData, encoding: .utf8) else {
            throw AuthError.unknown
        }
        return AppleCredential(
            idToken: idToken,
            rawNonce: rawNonce,
            fullName: appleCredential.fullName,
            authorizationCode: appleCredential.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
        )
    }
}

/// Bridges the delegate callbacks of `ASAuthorizationController` to async/await.
@MainActor
private final class AppleAuthorizationDelegate: NSObject {
    var continuation: CheckedContinuation<ASAuthorization, any Error>?

    func finish(_ result: Result<ASAuthorization, any Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }
}

extension AppleAuthorizationDelegate: ASAuthorizationControllerDelegate {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        finish(.success(authorization))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: any Error) {
        finish(.failure(error))
    }
}

extension AppleAuthorizationDelegate: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        if let window = activeScene?.keyWindow ?? activeScene?.windows.first {
            return window
        }
        // Nggak ada scene sama sekali: seharusnya mustahil waktu user menekan tombol login
        guard let activeScene else { preconditionFailure("No window scene to present Sign in with Apple") }
        return UIWindow(windowScene: activeScene)
    }
}
