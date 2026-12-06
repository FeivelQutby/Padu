import Foundation

/// The contract for everything related to signing in.
///
/// Today `FirebaseAuthService` implements it. Later an `APIAuthService` that
/// talks to your own backend can implement the same protocol, and no View or
/// ViewModel has to change.
///
/// Apple and Google sign-in take the raw ID tokens from Apple and Google, not
/// Firebase types. Your own backend can verify these same tokens later.
@MainActor
protocol AuthService: AnyObject {
    /// Returns the user who is already signed in on this device, if any.
    func currentUser() async -> AppUser?

    /// Signs in with the identity token returned by Sign in with Apple.
    /// Creates the account on first use.
    func signInWithApple(idToken: String, rawNonce: String, fullName: PersonNameComponents?) async throws -> AppUser

    /// Signs in with the tokens returned by Google Sign-In.
    /// Creates the account on first use.
    func signInWithGoogle(idToken: String, accessToken: String) async throws -> AppUser

    /// Signs the current user out of this device.
    func signOut() async throws

    /// How the current user signed in. nil when nobody is signed in.
    func currentProvider() async -> SignInProvider?

    /// Proves the owner is deleting the account, using a fresh Apple or Google sign-in.
    /// Call this BEFORE deleting any data: it is the step that can fail on a wrong account
    /// or an expired session, and nothing has been lost yet.
    func reauthenticate(confirmedWith confirmation: AccountConfirmation) async throws

    /// Permanently deletes the current account. Required by App Store Review
    /// for any app that lets people create an account.
    ///
    /// Call `reauthenticate` first, so this never fails with "requires recent login".
    /// For Apple it also revokes the Apple token, which App Store Review requires
    /// for Sign in with Apple.
    func deleteAccount(confirmedWith confirmation: AccountConfirmation) async throws
}
