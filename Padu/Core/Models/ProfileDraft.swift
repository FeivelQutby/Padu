import Foundation

/// What the register flow collects before the profile is saved.
struct ProfileDraft: Equatable, Sendable {
    /// Batas nama di UI, sengaja lebih ketat dari firestore.rules (60)
    static let maxNameLength = 30

    var name: String
    var role: PartnerRole
    var incomeIdr: Int
    var banks: [String]
    /// Pengeluaran rutin yang dipilih waktu register. Belum disimpan ke Firestore (lihat PairingStore)
    var expenses: [String] = []
}
