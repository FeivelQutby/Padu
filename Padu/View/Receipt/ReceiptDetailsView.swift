//
//  ReceiptDetailsView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Konfirmasi struk di dalam app Padu
struct ReceiptDetailsView: View {
    let pairing: PairingStore
    // Screenshot bukti bayar yang dipilih user
    var image: UIImage?
    var onSave: (TransactionRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft = ReceiptDraft()

    var body: some View {
        @Bindable var draft = draft

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ReceiptPhotoCard(
                    message: draft.isReading
                        ? "Reading the amount and payee from this receipt…"
                        : "Shared from your payment app. The photo is saved and your partner can view it.",
                    image: image
                )
                .padding(.horizontal, 16)

                PaymentFields(amount: $draft.amount, payee: $draft.payee, date: $draft.date,
                              isReading: draft.isReading)
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 14) {
                    FormSectionTitle(title: "Category")
                        .padding(.horizontal, 16)
                    CategoryChips(selection: $draft.category, inset: 16, height: 56)
                }

                NoteSection(note: $draft.note)
                    .padding(.horizontal, 16)

                SaveFooter(partnerName: pairing.partnerName, partnerRole: pairing.partnerRole, action: save)
                    .disabled(draft.isReading || !draft.isComplete)
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
            }
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.backgroundScreen))
        .navigationTitle("Receipt Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Receipt Details")
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(Color(.brandPrimary))
        .task { await draft.read(from: image) }
    }

    private func save() {
        guard let record = draft.makeRecord(person: pairing.userName, role: pairing.userRole) else { return }
        onSave(record)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        ReceiptDetailsView(pairing: PairingStore(), image: nil, onSave: { _ in })
    }
}
