//
//  ExpenseDetailView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct ExpenseDetailView: View {
    let pairing: PairingStore
    let transactions: TransactionStore
    var onSave: (TransactionRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    // Salinan yang diedit, baru ditulis balik ke daftar waktu Save
    @State private var record: TransactionRecord
    @State private var photo: UIImage?
    @State private var showsFullPhoto = false

    init(
        record: TransactionRecord,
        pairing: PairingStore,
        transactions: TransactionStore,
        onSave: @escaping (TransactionRecord) -> Void
    ) {
        self.pairing = pairing
        self.transactions = transactions
        self.onSave = onSave
        _record = State(initialValue: record)
    }

    // Catatan partner cuma bisa dilihat (desain 07)
    private var isReadOnly: Bool {
        !transactions.isMine(record)
    }

    private var screenTitle: String {
        record.isIncome ? "Income" : "Expense"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                // Pemasukan nggak punya struk dan kategori
                if !record.isIncome {
                    ReceiptCard(record: record, image: photo) {
                        showsFullPhoto = true
                    }
                    .padding(.horizontal, 16)
                }

                Group {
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
                }
                .disabled(isReadOnly)

                if !isReadOnly {
                    SaveFooter(partnerName: pairing.partnerName, partnerRole: pairing.partnerRole,
                               title: record.isIncome ? "Save income" : "Save expense") {
                        onSave(record)
                        dismiss()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.backgroundScreen))
        .navigationTitle(screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(screenTitle)
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(Color(.brandPrimary))
        .task(id: record.hasPhoto) {
            photo = await transactions.photo(for: record)
        }
        .fullScreenCover(isPresented: $showsFullPhoto) {
            if let photo {
                FullScreenPhotoView(image: photo)
            }
        }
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
        ExpenseDetailView(record: TransactionRecord.samples[0], pairing: PairingStore(),
                          transactions: TransactionStore(), onSave: { _ in })
    }
}

#Preview("Photo removed") {
    NavigationStack {
        ExpenseDetailView(record: TransactionRecord.samples[2], pairing: PairingStore(),
                          transactions: TransactionStore(), onSave: { _ in })
    }
}
