import Foundation

/// What we know about an invite code before accepting it.
struct InviteLookup: Equatable, Sendable {
    let code: String
    let pairId: String
    let inviterId: String
    let inviterName: String
}
