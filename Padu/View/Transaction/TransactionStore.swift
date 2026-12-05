//
//  TransactionStore.swift
//  Padu
//

import SwiftUI

// Daftar pengeluaran bersama. Disimpan di server, jadi pasangan saling lihat secara langsung.
@MainActor
@Observable
final class TransactionStore {
    private(set) var records: [TransactionRecord] = []
    /// Foto yang gagal dikirim. Diisi supaya layar bisa menampilkan toast "Try again" (desain 08).
    private(set) var failedPhotoIds: Set<UUID> = []

    /// Dibaca setiap ada catatan baru dari partner (toggle "Partner payments" di Manage)
    var shouldNotifyPartnerPayments: () -> Bool = { true }

    private let service: any TransactionService
    private let notifier: LocalNotifier?
    private var userId: String?
    private var pair: Pair?
    private var listenTask: Task<Void, Never>?
    private var knownRecordIds: Set<UUID>?
    private var photoCache: [UUID: UIImage] = [:]
    private var cleanupDone = false

    init(service: any TransactionService, notifier: LocalNotifier?) {
        self.service = service
        self.notifier = notifier
    }

    /// Dipakai di Preview: isi contoh supaya desain tetap kelihatan
    convenience init() {
        self.init(service: FirestoreTransactionService(), notifier: nil)
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            records = TransactionRecord.samples
        }
        #endif
    }

    var currentUserId: String? {
        userId
    }

    /// Catatan buatan user sendiri boleh diubah, catatan partner cuma bisa dilihat (desain 07)
    func isMine(_ record: TransactionRecord) -> Bool {
        record.authorId == nil || record.authorId == userId
    }

    // MARK: - Mulai dan berhenti

    /// Dipanggil setiap login atau pasangan berubah (lihat RootView).
    /// Cuma jalan kalau pasangannya sudah lengkap berdua.
    func start(userId: String?, pair: Pair?) {
        listenTask?.cancel()
        listenTask = nil
        records = []
        knownRecordIds = nil
        cleanupDone = false
        self.userId = userId
        self.pair = pair

        guard let userId, let pair, pair.isComplete else { return }

        uploadSharedPayments()

        let stream = service.transactionUpdates(userId: userId, pairId: pair.id)
        listenTask = Task { [weak self] in
            do {
                for try await records in stream {
                    self?.receive(records)
                }
            } catch {}
        }
    }

    private func receive(_ newRecords: [TransactionRecord]) {
        notifyAboutPartnerRecords(in: newRecords)
        records = newRecords
        if !cleanupDone {
            cleanupDone = true
            Task { await removeOldPhotos() }
        }
    }

    // MARK: - Mencatat

    /// Simpan pengeluaran baru. Fotonya dikirim terpisah, jadi teksnya tetap tersimpan
    /// walaupun foto gagal terkirim (catatan Epic 3).
    func add(_ record: TransactionRecord, photo: UIImage? = nil) {
        guard let userId, let pair, pair.isComplete else { return }
        var record = record
        record.isUploading = false
        record.authorId = userId
        record.hasPhoto = photo != nil
        // Simpan juga di HP: foto jadi cepat dibuka dan bisa dikirim ulang kalau gagal
        PaymentStore.save(record, photo: photo)
        service.add(record, pair: pair, authorId: userId)
        if let photo {
            photoCache[record.id] = photo
            upload(photo, for: record.id)
        }
        // Langsung tampil, nanti diganti data dari server
        if !records.contains(where: { $0.id == record.id }) {
            withAnimation { records.insert(record, at: 0) }
        }
    }

    func update(_ record: TransactionRecord) {
        guard isMine(record) else { return }
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = record
        }
        if PaymentStore.contains(record.id) {
            PaymentStore.save(record)
        }
        service.update(record)
    }

    /// Pembayaran yang disimpan lewat Share Extension ditandai `isUploading`.
    /// Di sini dikirim ke server bersama fotonya, lalu tandanya dilepas.
    func uploadSharedPayments() {
        guard let userId, let pair, pair.isComplete else { return }
        for record in PaymentStore.load() where record.isUploading {
            var uploaded = record
            uploaded.isUploading = false
            uploaded.authorId = userId
            let photo = PaymentStore.photo(for: record.id)
            uploaded.hasPhoto = photo != nil
            service.add(uploaded, pair: pair, authorId: userId)
            PaymentStore.save(uploaded)
            if let photo {
                upload(photo, for: record.id)
            }
        }
    }

    // MARK: - Foto struk

    /// Foto untuk layar detail: dari HP dulu, kalau nggak ada diambil dari server
    func photo(for record: TransactionRecord) async -> UIImage? {
        guard record.hasPhoto else { return nil }
        if let cached = photoCache[record.id] { return cached }
        if let local = PaymentStore.photo(for: record.id) {
            photoCache[record.id] = local
            return local
        }
        guard let data = try? await service.photo(recordId: record.id),
              let image = UIImage(data: data) else { return nil }
        photoCache[record.id] = image
        return image
    }

    /// Tombol "Try again" di toast foto gagal (desain 08)
    func retryFailedPhotos() {
        for id in failedPhotoIds {
            guard let photo = photoCache[id] ?? PaymentStore.photo(for: id) else { continue }
            upload(photo, for: id)
        }
    }

    private func upload(_ photo: UIImage, for recordId: UUID) {
        guard let userId, let pair else { return }
        failedPhotoIds.remove(recordId)
        Task {
            guard let jpeg = ReceiptImageCompressor.jpegData(for: photo) else {
                failedPhotoIds.insert(recordId)
                return
            }
            do {
                try await service.uploadPhoto(jpeg, recordId: recordId, pair: pair, authorId: userId)
            } catch {
                failedPhotoIds.insert(recordId)
            }
        }
    }

    /// "Photos are removed after the next month's recap" (Manage dan desain 09).
    /// Foto pengeluaran bulan November dihapus mulai 1 Januari.
    private func removeOldPhotos() async {
        let calendar = Calendar.current
        let thisMonth = calendar.startOfMonth(for: .now)
        guard let cutoff = calendar.date(byAdding: .month, value: -1, to: thisMonth) else { return }

        // Cuma pemilik catatan yang menghapus, supaya nggak dikerjakan dua HP sekaligus
        for record in records where record.hasPhoto && isMine(record) && record.date < cutoff {
            do {
                try await service.removePhoto(recordId: record.id)
                photoCache[record.id] = nil
                PaymentStore.deletePhoto(for: record.id)
            } catch {}
        }
    }

    // MARK: - Notifikasi partner

    /// Catatan baru dari partner memunculkan notifikasi (desain 06),
    /// contoh: "Dimas paid Rp85.000 at Warung Contoh. Essential"
    private func notifyAboutPartnerRecords(in newRecords: [TransactionRecord]) {
        let ids = Set(newRecords.map(\.id))
        let lastSeenKey = userId.map { "lastSeenPartnerRecord.\($0)" }
        let lastSeen = lastSeenKey.flatMap { UserDefaults.standard.object(forKey: $0) as? Date }
        defer {
            knownRecordIds = ids
            if let lastSeenKey, let newest = newRecords.filter({ !isMine($0) }).map(\.createdAt).max() {
                UserDefaults.standard.set(max(newest, lastSeen ?? newest), forKey: lastSeenKey)
            }
        }

        guard let notifier, shouldNotifyPartnerPayments() else { return }

        let partnerRecords = newRecords.filter { !isMine($0) && !$0.isIncome }
        let fresh: [TransactionRecord]
        if let known = knownRecordIds {
            // App lagi jalan: yang belum pernah terlihat
            fresh = partnerRecords.filter { !known.contains($0.id) }
        } else if let lastSeen {
            // Baru dibuka: yang dicatat partner selama app tertutup
            fresh = partnerRecords.filter { $0.createdAt > lastSeen }
        } else {
            // Pertama kali dibuka di HP ini: jangan banjiri notifikasi lama
            fresh = []
        }

        if fresh.count > 3, let first = fresh.first {
            notifier.notify(
                title: "Padu",
                body: "\(first.person) recorded \(fresh.count) payments while you were away.",
                id: "summary-\(first.id.uuidString)"
            )
            return
        }
        for record in fresh {
            let amount = TransactionRecord.rupiah(abs(record.amount))
            notifier.notify(
                title: "Padu",
                body: "\(record.person) paid \(amount) at \(record.title). \(record.category.rawValue)",
                id: record.id.uuidString
            )
        }
    }

    /// Hapus semua catatan buatan user ini. Dipanggil sebelum akun dihapus.
    func deleteMyRecords() async throws {
        guard let userId else { return }
        listenTask?.cancel()
        try await service.deleteRecords(authoredBy: userId)
        records = []
    }

    // MARK: - Ringkasan

    /// Total pengeluaran berdua di bulan ini
    var spentThisMonth: Int {
        let month = Calendar.current.dateInterval(of: .month, for: .now)
        return records
            .filter { !$0.isIncome && (month?.contains($0.date) ?? false) }
            .reduce(0) { $0 + abs($1.amount) }
    }

    /// Porsi pengeluaran bulan ini dari income gabungan, dalam persen
    func percentOfIncome(combinedIncome: Int) -> Int? {
        guard combinedIncome > 0 else { return nil }
        return Int((Double(spentThisMonth) / Double(combinedIncome) * 100).rounded())
    }
}
