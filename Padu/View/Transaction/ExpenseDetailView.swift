//
//  ExpenseDetailView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct ExpenseDetailView: View {
    let pairing: PairingStore
    var onSave: (TransactionRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    // Salinan yang diedit, baru ditulis balik ke daftar waktu Save
    @State private var record: TransactionRecord

    init(record: TransactionRecord, pairing: PairingStore, onSave: @escaping (TransactionRecord) -> Void) {
        self.pairing = pairing
        self.onSave = onSave
        _record = State(initialValue: record)
    }

    private var screenTitle: String {
        record.isIncome ? "Income" : "Expense"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                // Pemasukan nggak punya struk dan kategori
                if !record.isIncome {
                    ReceiptCard(record: record)
                        .padding(.horizontal, 16)
                }

                PaymentFields(amount: amount, payee: payee, date: date,
                              payeeLabel: record.isIncome ? "Source" : "Paid to")
                    .padding(.horizontal, 16)

                if !record.isIncome {
                    VStack(alignment: .leading, spacing: 14) {
                        FormSectionTitle(title: "Category")
                            .padding(.horizontal, 16)
                        CategoryChips(selection: $record.category, inset: 16, height: 56)
                    }
                }

                NoteSection(note: $record.note)
                    .padding(.horizontal, 16)

                SaveFooter(partnerName: pairing.partnerName, partnerRole: pairing.partnerRole,
                           title: record.isIncome ? "Save income" : "Save expense") {
                    onSave(record)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
            }
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.background))
        .navigationTitle(screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(screenTitle)
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(ColorResource.label))
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(Color(.brand))
    }

    private var amount: Binding<Int?> {
        Binding(
            get: { abs(record.amount) },
            set: { if let value = $0 { record.amount = record.isIncome ? value : -value } }
        )
    }

    private var payee: Binding<String?> {
        Binding(
            get: { record.title },
            set: { if let value = $0 { record.title = value } }
        )
    }

    private var date: Binding<Date?> {
        Binding(
            get: { record.date },
            set: { if let value = $0 { record.date = value } }
        )
    }
}

#Preview("Expense") {
    NavigationStack {
        ExpenseDetailView(record: TransactionRecord.samples[0], pairing: PairingStore(), onSave: { _ in })
    }
}

#Preview("Photo removed") {
    NavigationStack {
        ExpenseDetailView(record: TransactionRecord.samples[2], pairing: PairingStore(), onSave: { _ in })
    }
}
