import Foundation

/// Public web pages hosted on Firebase Hosting (see the web/ folder next to project.yml).
enum AppLinks {
    private static let base = "https://\(InviteLink.host)"

    static let privacyPolicy = URL(string: "\(base)/privacy")!
    static let terms = URL(string: "\(base)/terms")!
}
