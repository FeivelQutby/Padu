import Foundation

/// The app's own user model.
///
/// Views and ViewModels only ever see this type, never `FirebaseAuth.User`.
/// When the app moves to its own backend, this type stays the same.
struct AppUser: Identifiable, Equatable, Sendable {
    /// Firebase UID today. Keep using it as the user ID in your own backend later
    /// so existing data stays linked to the same person.
    let id: String
    let email: String?
    let displayName: String?
    /// Foto dari akun Google. Apple nggak memberikan foto profil.
    var photoURL: URL? = nil
}
