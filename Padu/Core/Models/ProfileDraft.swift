import Foundation

/// What the register flow collects before the profile is saved.
struct ProfileDraft: Equatable, Sendable {
    var name: String
    var role: PartnerRole
    var incomeIdr: Int
    var banks: [String]
}
