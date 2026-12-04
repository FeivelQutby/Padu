//
//  ReceiptDraft.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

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

    // Dummy: nanti diganti hasil OCR dan machine learning
    func read() async {
        guard isReading else { return }

        do {
            try await Task.sleep(for: .seconds(2.5))
        } catch {
            return
        }

        // Yang sudah diisi user selama menunggu nggak ditimpa
        withAnimation {
            amount = amount ?? 85_000
            payee = payee ?? "Warung Contoh"
            date = date ?? Calendar.current.date(
                from: DateComponents(year: 2026, month: 11, day: 28, hour: 12, minute: 15)
            )
            if note.isEmpty { note = "Lunch together" }
            isReading = false
        }
    }

    func makeRecord(person: String, role: PartnerRole) -> TransactionRecord? {
        guard let amount, let payee, let date else { return nil }
        return TransactionRecord(title: payee, amount: -amount, date: date, person: person, role: role,
                                 category: category, note: note, isUploading: true)
    }
}
