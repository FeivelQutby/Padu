//
//  PaymentFields.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Bagian-bagian form pembayaran, dipakai di detail Expense, Receipt Details, dan sheet Add payment
struct FormSectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.plusJakarta(22, .bold))
            .foregroundStyle(Color(ColorResource.textPrimary))
            .accessibilityAddTraits(.isHeader)
    }
}

// Amount, Paid to, dan Date yang bisa ditap buat diedit
struct PaymentFields: View {
    @Binding var amount: Int?
    @Binding var payee: String?
    @Binding var date: Date?
    var payeeLabel = "Paid to"
    var isReading = false

    private enum TextEdit {
        case amount, payee
    }

    @State private var editing: TextEdit?
    @State private var draft = ""
    @State private var isPickingDate = false
    @State private var pickedDate = Date.now

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            FormSectionTitle(title: "What we got")
                .padding(.bottom, 6)

            field("Amount", value: amount.map(TransactionRecord.rupiah)) {
                startEditing(.amount, current: amount.map(String.init) ?? "")
            }

            field(payeeLabel, value: payee) {
                startEditing(.payee, current: payee ?? "")
            }

            field("Date", value: date.map(fullDate)) {
                pickedDate = date ?? .now
                isPickingDate = true
            }
        }
        .alert(editing == .amount ? "Amount" : payeeLabel, isPresented: isEditing) {
            TextField(editing == .amount ? "Amount" : "Name", text: $draft)
                .keyboardType(editing == .amount ? .numberPad : .default)
            Button("Cancel", role: .cancel) {}
            Button("Done", action: applyDraft)
        }
        .sheet(isPresented: $isPickingDate) {
            datePicker
        }
    }

    private func field(_ label: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(label)
                        .font(.plusJakarta(14))
                        .foregroundStyle(Color(.textSecondary))
                    Text(value ?? (isReading ? "Reading…" : "Not found"))
                        .font(.plusJakarta(17, .bold))
                        .foregroundStyle(Color(ColorResource.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .contentTransition(.opacity)
                }

                Spacer()

                Image(systemName: "pencil")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(.textSecondary))
            }
            .padding(.leading, 20)
            .padding(.trailing, 24)
            .frame(height: 72)
            .background(Color(.backgroundField), in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Edit")
    }

    private var datePicker: some View {
        VStack(spacing: 16) {
            DatePicker("Date", selection: $pickedDate)
                .datePickerStyle(.graphical)
                .tint(Color(.brandPrimary))

            PrimaryButton(title: "Done") {
                date = pickedDate
                isPickingDate = false
            }
        }
        .padding(20)
        .presentationDetents([.height(560)])
    }

    // Contoh: Nov 28, 2026, 12:15
    private func fullDate(_ date: Date) -> String {
        let day = date.formatted(.dateTime.month(.abbreviated).day().year()
            .locale(Locale(identifier: "en_US")))
        let time = date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
            .locale(TransactionRecord.dateLocale))
        return "\(day), \(time)"
    }

    private var isEditing: Binding<Bool> {
        Binding(
            get: { editing != nil },
            set: { if !$0 { editing = nil } }
        )
    }

    private func startEditing(_ target: TextEdit, current: String) {
        draft = current
        editing = target
    }

    private func applyDraft() {
        switch editing {
        case .amount:
            if let value = Int(draft.filter(\.isNumber)), value > 0 {
                amount = value
            }
        case .payee:
            let name = draft.trimmingCharacters(in: .whitespaces)
            if !name.isEmpty { payee = name }
        case nil:
            break
        }
    }
}

struct NoteSection: View {
    @Binding var note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FormSectionTitle(title: "Note")

            TextField("Add a note", text: $note)
                .font(.plusJakarta(17, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .tint(Color(.brandPrimary))
                .submitLabel(.done)
                .padding(.horizontal, 20)
                .frame(height: 54)
                .background(Color(.backgroundField), in: .capsule)
        }
    }
}

// Info notifikasi ke partner plus tombol simpan
struct SaveFooter: View {
    let partnerName: String
    let partnerRole: PartnerRole
    var title = "Save expense"
    var action: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                PartnerAvatar(name: partnerName, role: partnerRole, size: 26)
                    .accessibilityHidden(true)
                Text("\(partnerName) is notified when you save")
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.textSecondary))
            }

            PrimaryButton(title: title, action: action)
        }
        .frame(maxWidth: .infinity)
    }
}
