//
//  AddPaymentView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Isi sheet yang muncul di atas app pembayaran waktu struk di-share ke Padu
struct AddPaymentView: View {
    let context: PaymentContext
    var photo: UIImage?
    // false kalau gagal disimpan
    var onSave: (TransactionRecord) -> Bool
    var onClose: () -> Void
    var onHeightChange: (CGFloat) -> Void = { _ in }

    @State private var draft = ReceiptDraft()
    @State private var isSaved = false
    @State private var saveFailed = false
    // Tinggi isi form, diukur dari layar supaya sheet-nya pas
    @State private var formHeight: CGFloat = 450

    private var height: CGFloat {
        isSaved ? 310 : formHeight
    }

    var body: some View {
        Group {
            if isSaved {
                saved
            } else {
                form
            }
        }
        .background(Color(.backgroundScreen))
        .onChange(of: height, initial: true) {
            onHeightChange(height)
        }
        .task { await draft.read(from: photo) }
    }

    private var form: some View {
        @Bindable var draft = draft

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                sheetHeader
                    .padding(.horizontal, 16)

                PaymentFields(amount: $draft.amount, payee: $draft.payee, date: $draft.date,
                              isReading: draft.isReading)
                    .padding(.horizontal, 16)

                if draft.isReading {
                    Text("This takes a few seconds. You can still change everything.")
                        .font(.plusJakarta(13))
                        .foregroundStyle(Color(.textSecondary))
                        .padding(.horizontal, 16)
                } else {
                    VStack(alignment: .leading, spacing: 14) {
                        FormSectionTitle(title: "Category")
                            .padding(.horizontal, 16)
                        CategoryChips(selection: $draft.category, inset: 16, height: 56)
                    }

                    NoteSection(note: $draft.note)
                        .padding(.horizontal, 16)

                    if saveFailed {
                        Text("Couldn't save. Open Padu once, then try again.")
                            .font(.plusJakarta(13, .medium))
                            .foregroundStyle(Color(.statusError))
                            .padding(.horizontal, 16)
                    }

                    SaveFooter(partnerName: context.partnerName, partnerRole: context.partnerRole, action: save)
                        .disabled(!draft.isComplete)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.top, 28)
            .padding(.bottom, 8)
            // Kalau isinya lebih tinggi dari layar, sheet mentok dan sisanya bisa di-scroll
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                formHeight = newHeight
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }

    private var sheetHeader: some View {
        HStack(spacing: 12) {
            ReceiptThumbnail(image: photo, iconSize: 16)
                .frame(width: 36, height: 44)
                .clipShape(.rect(cornerRadius: 4))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Add payment")
                    .font(.plusJakarta(22, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
                Text(summary)
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.textSecondary))
                    .lineLimit(1)
            }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
                    .frame(width: 36, height: 36)
                    .background(Color(.backgroundField), in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
    }

    private var summary: String {
        guard !draft.isReading, let payee = draft.payee, let amount = draft.amount else {
            return "Reading your receipt…"
        }
        return "\(payee) · \(TransactionRecord.rupiah(amount))"
    }

    private var saved: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color(.textOnBrand))
                .frame(width: 56, height: 56)
                .background(Color(.brandAccentSoft).mix(with: Color(.brandPrimary), by: 0.2), in: .circle)
                .accessibilityHidden(true)

            Text("Saved")
                .font(.plusJakarta(22, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .padding(.top, 16)

            Text("\(context.partnerName) is notified. Your photo uploads in the background.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)
                .padding(.top, 10)

            Spacer(minLength: 16)

            PrimaryButton(title: "Done", action: onClose)
                .padding(.horizontal, 16)
        }
        .padding(.top, 36)
        .padding(.bottom, 8)
    }

    private func save() {
        guard let record = draft.makeRecord(person: context.userName, role: context.userRole) else { return }
        guard onSave(record) else {
            saveFailed = true
            return
        }
        withAnimation { isSaved = true }
    }
}
