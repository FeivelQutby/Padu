import Foundation

/// A person's profile, shared with their partner once paired.
/// Stored in Firestore at `profiles/{id}`.
struct UserProfile: Identifiable, Equatable, Sendable {
    /// Same as the auth user ID.
    let id: String
    var name: String
    var role: PartnerRole
    var incomeIdr: Int
    /// The pair this person belongs to. Every user gets their own pair (with an invite code)
    /// until a partner joins it, or until they join someone else's pair.
    var pairId: String?
    /// Banks and e-wallets picked during register, e.g. ["BCA", "GoPay"].
    /// Used later to match shared receipts.
    var banks: [String] = []
    /// "Partner payments" in Manage. Read by push notifications once they exist.
    var notifyPartnerPayments = true
}
