//
//  ShareUploader.swift
//  PaduShare
//

import FirebaseAuth
import FirebaseCore
@preconcurrency import FirebaseFirestore
import UIKit

// Mengirim pembayaran dari Share Extension langsung ke server, tanpa menunggu app Padu dibuka.
// Kalau gagal (offline, belum login di keychain bersama), catatan tetap tersimpan di HP
// dan app Padu yang mengirimnya nanti, seperti sebelumnya.
@MainActor
enum ShareUploader {
    private static var isConfigured = false

    /// Batas tunggu, supaya sheet nggak menggantung kalau koneksi lambat
    static let timeout: Duration = .seconds(10)

    private static func configure() {
        guard !isConfigured else { return }
        isConfigured = true

        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        // Extension bisa ditutup kapan saja, jadi jangan menyimpan antrean di cache sendiri
        let settings = Firestore.firestore().settings
        settings.cacheSettings = MemoryCacheSettings()
        Firestore.firestore().settings = settings

        // Login yang sama dengan app Padu
        if let group = SharedKeychain.accessGroup {
            try? Auth.auth().useUserAccessGroup(group)
        }
    }

    /// true kalau catatan (dan fotonya) sudah sampai di server
    static func upload(_ record: TransactionRecord, photo: UIImage?, context: PaymentContext) async -> Bool {
        configure()

        guard let userId = context.userId,
              Auth.auth().currentUser?.uid == userId,
              let pairId = context.pairId,
              let memberIds = context.memberIds,
              memberIds.count == Pair.maxMembers else { return false }

        let pair = Pair(id: pairId, memberIds: memberIds, inviteCode: "", createdBy: "")
        var record = record
        record.isUploading = false
        record.authorId = userId
        record.hasPhoto = photo != nil

        return await withTimeout {
            let service = FirestoreTransactionService()
            try await service.addAndWait(record, pair: pair, authorId: userId)
            if let photo, let jpeg = ReceiptImageCompressor.jpegData(for: photo) {
                try await service.uploadPhoto(jpeg, recordId: record.id, pair: pair, authorId: userId)
            }
        }
    }

    // Selesai duluan antara pekerjaannya atau batas waktu. Firestore nggak bisa dibatalkan,
    // jadi hasil yang datang belakangan diabaikan.
    private static func withTimeout(_ work: @escaping @MainActor () async throws -> Void) async -> Bool {
        await withCheckedContinuation { continuation in
            let gate = ResumeGate()
            Task { @MainActor in
                let succeeded = (try? await work()) != nil
                if gate.claim() { continuation.resume(returning: succeeded) }
            }
            Task { @MainActor in
                try? await Task.sleep(for: timeout)
                if gate.claim() { continuation.resume(returning: false) }
            }
        }
    }
}

/// Memastikan continuation cuma dilanjutkan sekali
@MainActor
private final class ResumeGate {
    private var isClaimed = false

    func claim() -> Bool {
        guard !isClaimed else { return false }
        isClaimed = true
        return true
    }
}
