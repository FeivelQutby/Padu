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

    private let service: any TransactionService
    private var userId: String?
    private var pair: Pair?
    private var listenTask: Task<Void, Never>?

    init(service: any TransactionService) {
        self.service = service
    }

    /// Dipakai di Preview: isi contoh supaya desain tetap kelihatan
    convenience init() {
        self.init(service: FirestoreTransactionService())
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            records = TransactionRecord.samples
        }
        #endif
    }

    // MARK: - Mulai dan berhenti

    /// Dipanggil setiap login atau pasangan berubah (lihat RootView).
    /// Cuma jalan kalau pasangannya sudah lengkap berdua.
    func start(userId: String?, pair: Pair?) {
        listenTask?.cancel()
        listenTask = nil
        records = []
        self.userId = userId
        self.pair = pair

        guard let userId, let pair, pair.isComplete else { return }

        uploadSharedPayments()

        let stream = service.transactionUpdates(userId: userId, pairId: pair.id)
        listenTask = Task { [weak self] in
            do {
                for try await records in stream {
                    self?.records = records
                }
            } catch {}
        }
    }

    // MARK: - Mencatat

    func add(_ record: TransactionRecord) {
        guard let userId, let pair, pair.isComplete else { return }
        var record = record
        record.isUploading = false
        // Simpan juga di HP, karena fotonya cuma ada di sini
        PaymentStore.save(record)
        service.add(record, pair: pair, authorId: userId)
        // Langsung tampil, nanti diganti data dari server
        if !records.contains(where: { $0.id == record.id }) {
            withAnimation { records.insert(record, at: 0) }
        }
    }

    func update(_ record: TransactionRecord) {
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = record
        }
        if PaymentStore.contains(record.id) {
            PaymentStore.save(record)
        }
        service.update(record)
    }

    /// Pembayaran yang disimpan lewat Share Extension ditandai `isUploading`.
    /// Di sini dikirim ke server, lalu tandanya dilepas.
    func uploadSharedPayments() {
        guard let userId, let pair, pair.isComplete else { return }
        for record in PaymentStore.load() where record.isUploading {
            var uploaded = record
            uploaded.isUploading = false
            service.add(uploaded, pair: pair, authorId: userId)
            PaymentStore.save(uploaded)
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
