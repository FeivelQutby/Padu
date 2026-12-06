//
//  ReceiptDraft.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI
import os

// Isi struk adalah data keuangan user, jadi teksnya cuma di-log di build Debug (lihat logForDebugging)
private let ocrLog = Logger(subsystem: "com.padu.dua", category: "OCR")

// Hasil baca struk yang masih bisa dikoreksi user sebelum disimpan
@Observable
final class ReceiptDraft {
    var amount: Int?
    var payee: String?
    var date: Date?
    var category = ExpenseCategory.essential
    var note = ""
    private(set) var isReading = true

    var isComplete: Bool {
        amount != nil && payee != nil && date != nil
    }

    // Baca foto bukti bayar: OCR (ReceiptTextReader) lalu cari artinya (ReceiptParser)
    func read(from photo: UIImage?) async {
        guard isReading else { return }

        var lines: [ReceiptLine] = []
        if let photo {
            do {
                lines = try await ReceiptTextReader.lines(in: photo)
            } catch {
                ocrLog.error("OCR gagal: \(error.localizedDescription, privacy: .public)")
            }

            // Eksperimen sementara, cuma jalan di build Debug. Hapus bareng filenya
            #if DEBUG
            await ReceiptDocumentExperiment.run(on: photo)
            #endif
        }

        // Sheet sudah ditutup selama OCR berjalan
        guard !Task.isCancelled else { return }

        let foundAmount = ReceiptParser.amount(in: lines)
        let foundPayee = ReceiptParser.payee(in: lines)
        let foundDate = ReceiptParser.date(in: lines)
        let foundMessage = ReceiptParser.message(in: lines)

        // Build Release cuma mencatat mana yang ketemu, tanpa isinya
        let summary = "\(lines.count) baris, nominal \(foundAmount != nil), "
            + "penerima \(foundPayee != nil), tanggal \(foundDate != nil), berita \(foundMessage != nil)"
        ocrLog.notice("OCR selesai: \(summary, privacy: .public)")
        logForDebugging(lines, amount: foundAmount, payee: foundPayee, date: foundDate, message: foundMessage)

        // Yang sudah diisi user selama menunggu nggak ditimpa.
        // Nominal dan penerima yang nggak ketemu dibiarkan kosong supaya user isi sendiri.
        // Tanggal yang nggak ketemu diisi sekarang, karena biasanya user share tepat setelah bayar
        withAnimation {
            amount = amount ?? foundAmount
            payee = payee ?? foundPayee
            date = date ?? foundDate ?? .now
            // Berita transfer langsung jadi catatan
            if note.isEmpty, let foundMessage { note = foundMessage }
            // Kategori ditebak dari penerima dan berita transfer,
            // kecuali user sudah memilih kategori lain selama menunggu
            if category == .essential,
               let guessed = CategoryGuesser.guess(payee: payee, message: foundMessage,
                                                   history: PaymentStore.load()) {
                category = guessed
            }
            isReading = false
        }
    }

    // Isi lengkap hasil OCR buat debugging. Nggak ikut ke build Release (TestFlight dan App Store)
    private func logForDebugging(_ lines: [ReceiptLine], amount: Int?, payee: String?, date: Date?,
                                 message: String?) {
        #if DEBUG
        for (index, line) in lines.enumerated() {
            let position = String(format: "y=%.2f h=%.3f", line.box.midY, line.box.height)
            ocrLog.debug("OCR \(index, privacy: .public) \(position, privacy: .public): \(line.text, privacy: .public)")
        }
        ocrLog.debug("Nominal: \(amount.map(String.init) ?? "-", privacy: .public)")
        ocrLog.debug("Penerima: \(payee ?? "-", privacy: .public)")
        ocrLog.debug("Tanggal: \(date?.formatted() ?? "-", privacy: .public)")
        ocrLog.debug("Berita: \(message ?? "-", privacy: .public)")
        #endif
    }

    func makeRecord(person: String, role: PartnerRole) -> TransactionRecord? {
        guard let amount, let payee, let date else { return nil }
        return TransactionRecord(title: payee, amount: -amount, date: date, person: person, role: role,
                                 category: category, note: note, isUploading: true)
    }
}
