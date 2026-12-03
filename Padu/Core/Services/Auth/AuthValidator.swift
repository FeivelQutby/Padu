import Foundation

/// Client-side checks run before anything is sent to the server.
/// The server still validates too: this only gives faster feedback.
enum AuthValidator {
    /// Firebase requires at least 6. Raise it if your backend requires more.
    static let minimumPasswordLength = 6

    static func isValidEmail(_ email: String) -> Bool {
        email.wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]+/) != nil
    }

    static func isValidPassword(_ password: String) -> Bool {
        password.count >= minimumPasswordLength
    }
}
