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
    @State private var isWorking = false
    @State private var errorMessage: String?

    private var isWaiting: Bool {
        pairing.proposedRecapDate != nil
    }

    // Partner yang mengusulkan, jadi user ini yang perlu menjawab
    private var needsMyAnswer: Bool {
        isWaiting && !pairing.isRecapProposedByMe
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ManageIcon(name: "calendar")

                VStack(alignment: .leading, spacing: 2) {
                    Text("Recap date")
                        .font(.plusJakarta(14))
                        .foregroundStyle(Color(.textSecondary))
                    Text(pairing.recapDate.manageText)
                        .font(.plusJakarta(16, .bold))
                        .foregroundStyle(Color(ColorResource.textPrimary))
                }

                Spacer()

                Button {
                    pickedDate = max(pairing.proposedRecapDate ?? pairing.recapDate, .now)
                    isPicking = true
                } label: {
                    Text("Change")
                        .font(.plusJakarta(14, .bold))
                        .foregroundStyle(Color(.textOnBrand))
                        .padding(.horizontal, 16)
                        .frame(height: 38)
                        .background(Color(.brandPrimary), in: .capsule)
                }
                .buttonStyle(.plain)
            }

            Text(badgeText)
                .font(.plusJakarta(12, .medium))
                .foregroundStyle(Color(.brandPrimary))
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(isWaiting ? Color(.categoryUnexpected) : Color(.brandAccentSoft), in: .capsule)

            // Layar setuju dan tolak belum ada desainnya (Epic 4), sementara di kartu ini
            if needsMyAnswer {
                HStack(spacing: 10) {
                    answerButton("Agree", isPrimary: true) { try await pairing.respondToRecapProposal(accept: true) }
                    answerButton("Decline", isPrimary: false) { try await pairing.respondToRecapProposal(accept: false) }
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.plusJakarta(12, .medium))
                    .foregroundStyle(Color(.statusError))
            }

            Text("A proposed date takes effect when your partner agrees, or after 3 days with no reply.")
                .font(.plusJakarta(12))
                .foregroundStyle(Color(.textSecondary))
        }
        .manageCard()
        .disabled(isWorking)
        .sheet(isPresented: $isPicking) {
            picker
        }
    }

    private var badgeText: String {
        if let proposed = pairing.proposedRecapDate {
            needsMyAnswer
                ? "\(pairing.partnerName) proposed \(proposed.manageText)"
                : "\(proposed.manageText) waiting for \(pairing.partnerName)"
        } else {
            "Agreed by both"
        }
    }

    private func answerButton(
        _ title: String,
        isPrimary: Bool,
        action: @escaping () async throws -> Void
    ) -> some View {
        Button {
            Task { await run(action) }
        } label: {
            Text(title)
                .font(.plusJakarta(14, .bold))
                .foregroundStyle(isPrimary ? Color(.textOnBrand) : Color(ColorResource.textPrimary))
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(isPrimary ? Color(.brandPrimary) : Color(.backgroundField), in: .capsule)
        }
        .buttonStyle(.plain)
    }

    private func run(_ action: () async throws -> Void) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            try await action()
        } catch {
            errorMessage = (error as? PairingError)?.localizedDescription
                ?? PairingError.unknown.localizedDescription
        }
    }

    private var picker: some View {
        VStack(spacing: 16) {
            DatePicker("Recap date", selection: $pickedDate, in: Date.now..., displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(Color(.brandPrimary))

            PrimaryButton(title: "Propose date") {
                isPicking = false
                Task { await run { try await pairing.proposeRecapDate(pickedDate) } }
            }
        }
        .padding(20)
        .presentationDetents([.height(500)])
    }
}

#Preview {
    RecapDateCard(pairing: PairingStore())
        .padding()
        .background(Color(.backgroundScreen))
}
