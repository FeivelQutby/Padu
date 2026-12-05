import Foundation

/// A couple. Created with one member (the inviter) and an invite code;
/// becomes complete when a second member joins with that code.
/// Stored in Firestore at `pairs/{id}`.
struct Pair: Identifiable, Equatable, Sendable {
    static let maxMembers = 2

    let id: String
    var memberIds: [String]
    var inviteCode: String
    var createdBy: String
    var pairedAt: Date?
    /// Set when the inviter actually sent the invite, so "Waiting for partner" survives app restarts.
    var inviteSharedAt: Date?

    var isComplete: Bool {
        memberIds.count >= Self.maxMembers
    }

    func partnerId(of userId: String) -> String? {
        memberIds.first { $0 != userId }
    }
}
