import Foundation

/// Builds and reads partner invite links.
///
/// - `https://padu-9ad8e.web.app/join/K7M2QX`: Universal Link. Opens Padu if installed,
///   otherwise a web page with the code and a download link (hosted on Firebase Hosting).
/// - `padu://join/K7M2QX`: custom scheme, used by the "Open Padu" button on that web page.
enum InviteLink {
    /// Firebase Hosting domain of the Firebase project. Must match the Associated Domains
    /// entitlement in project.yml (`applinks:padu-9ad8e.web.app`).
    static let host = "padu-9ad8e.web.app"
    static let appScheme = "padu"
    static let codeLength = 6

    /// Shown in the app, without "https://"
    static func displayText(for code: String) -> String {
        "\(host)/join/\(code)"
    }

    /// Sent to the partner
    static func shareText(for code: String) -> String {
        "https://\(displayText(for: code))"
    }

    /// Reads the invite code from either link format. nil if the URL is not an invite link.
    static func code(from url: URL) -> String? {
        let parts = url.pathComponents.filter { $0 != "/" }
        let rawCode: String?

        if url.scheme == "https", url.host() == host, parts.first == "join" {
            rawCode = parts.dropFirst().first
        } else if url.scheme == appScheme, url.host() == "join" {
            rawCode = parts.first
        } else {
            rawCode = nil
        }

        guard let rawCode else { return nil }
        let code = String(rawCode.uppercased().filter { $0.isLetter || $0.isNumber })
        return code.count == codeLength ? code : nil
    }
}
