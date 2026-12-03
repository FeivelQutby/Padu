//
//  RecapDateCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct RecapDateCard: View {
    let pairing: PairingStore

    @State private var isPicking = false
    @State private var pickedDate = Date.now

    private var isWaiting: Bool {
        pairing.proposedRecapDate != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ManageIcon(name: "calendar")

                VStack(alignment: .leading, spacing: 2) {
                    Text("Recap date")
                        .font(.plusJakarta(14))
                        .foregroundStyle(Color(.labelSecondary))
                    Text(pairing.recapDate.manageText)
                        .font(.plusJakarta(16, .bold))
                        .foregroundStyle(Color(ColorResource.label))
                }

                Spacer()

                Button {
                    pickedDate = max(pairing.proposedRecapDate ?? pairing.recapDate, .now)
                    isPicking = true
                } label: {
                    Text("Change")
                        .font(.plusJakarta(14, .bold))
                        .foregroundStyle(Color(.onBrand))
                        .padding(.horizontal, 16)
                        .frame(height: 38)
                        .background(Color(.brand), in: .capsule)
                }
                .buttonStyle(.plain)
            }

            Text(badgeText)
                .font(.plusJakarta(12, .medium))
                .foregroundStyle(Color(.brand))
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(isWaiting ? Color(.unexpected) : Color(.accentSoft), in: .capsule)

            Text("A proposed date takes effect when your partner agrees, or after 3 days with no reply.")
                .font(.plusJakarta(12))
                .foregroundStyle(Color(.labelSecondary))
        }
        .manageCard()
        .sheet(isPresented: $isPicking) {
            picker
        }
    }

    private var badgeText: String {
        if let proposed = pairing.proposedRecapDate {
            "\(proposed.manageText) waiting for \(pairing.partnerName)"
        } else {
            "Agreed by both"
        }
    }

    private var picker: some View {
        VStack(spacing: 16) {
            DatePicker("Recap date", selection: $pickedDate, in: Date.now..., displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(Color(.brand))

            PrimaryButton(title: "Propose date") {
                pairing.proposeRecapDate(pickedDate)
                isPicking = false
            }
        }
        .padding(20)
        .presentationDetents([.height(500)])
    }
}

#Preview {
    RecapDateCard(pairing: PairingStore())
        .padding()
        .background(Color(.background))
}
