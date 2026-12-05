import Foundation

/// The contract for profiles and partner pairing.
///
/// `FirestorePairingService` implements it today. Your own backend can implement
/// the same protocol later without touching any View or `PairingStore`.
/// Methods throw `PairingError`.
@MainActor
protocol PairingService: AnyObject {
    func loadProfile(userId: String) async throws -> UserProfile?

    /// Creates or updates name, role and income. Never changes `pairId`.
    /// `inviteCode` is passed when the user owns an invite, so the name shown
    /// to the invited partner stays up to date.
    func saveProfile(_ profile: UserProfile, inviteCode: String?) async throws

    /// Live updates of a profile. `nil` means the profile does not exist yet.
    func profileUpdates(userId: String) -> AsyncThrowingStream<UserProfile?, any Error>

    /// Live updates of a pair. `nil` means the pair was deleted.
    func pairUpdates(pairId: String) -> AsyncThrowingStream<Pair?, any Error>

    /// Creates the user's own pair with a fresh invite code. Does nothing if they already have one.
    func createInvite(for profile: UserProfile) async throws

    /// Remembers that the invite was sent, for the "Waiting for partner" state.
    func markInviteShared(pairId: String) async throws

    /// Checks a code without joining. Throws `codeNotFound`, `ownInvite`, `inviteFull`, `alreadyPaired`.
    func lookUpInvite(code: String, userId: String) async throws -> InviteLookup

    /// Joins the pair behind `code`. Leaves the user's own empty pair if they had one.
    func redeemInvite(code: String, userId: String) async throws

    /// Leaves the pair. The partner keeps the pair and its invite code.
    func leavePair(pairId: String, userId: String) async throws

    /// Proposes a new recap date. It takes effect when the partner agrees,
    /// or after `Pair.recapReplyWindow` with no reply.
    func proposeRecapDate(_ date: Date, pairId: String, userId: String) async throws

    /// Agrees to (`accept: true`) or declines the pending recap date proposal.
    func resolveRecapProposal(pairId: String, accept: Bool) async throws

    /// Removes everything stored for this user. Call before deleting the account.
    func deleteUserData(userId: String, pairId: String?) async throws
}
