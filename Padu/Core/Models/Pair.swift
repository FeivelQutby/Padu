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

    // Tanggal recap yang disepakati berdua. nil artinya belum pernah diubah.
    var recapDate: Date?
    /// Usulan tanggal recap yang menunggu jawaban partner
    var proposedRecapDate: Date?
    var recapProposedBy: String?
    var recapProposedAt: Date?

    /// Usulan berlaku sendiri kalau partner nggak menjawab selama ini (sesuai teks di Manage)
    static let recapReplyWindow: TimeInterval = 3 * 24 * 60 * 60

    var isRecapProposalExpired: Bool {
        guard proposedRecapDate != nil, let recapProposedAt else { return false }
        return Date.now.timeIntervalSince(recapProposedAt) > Self.recapReplyWindow
    }

    var isComplete: Bool {
        memberIds.count >= Self.maxMembers
    }

    func partnerId(of userId: String) -> String? {
        memberIds.first { $0 != userId }
    }
}
