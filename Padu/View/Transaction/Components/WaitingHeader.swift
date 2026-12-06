//
//  WaitingHeader.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Hero Home selama partner belum gabung, menggantikan total dan kartu bank
struct WaitingHeader: View {
    let partnerName: String
    // false kalau undangannya belum pernah dikirim
    let isInviteSent: Bool
    var onInvite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(isInviteSent ? "Waiting for \(partnerName)" : "Invite \(partnerName)")
                .font(.plusJakarta(34, .bold))
                .foregroundStyle(Color(.textOnBrand).opacity(0.9))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)

            Text("Your totals, cards and expenses appear here once \(partnerName) joins Padu.")
                .font(.plusJakarta(17))
                .foregroundStyle(Color(.textOnBrand).opacity(0.7))
                .padding(.top, 14)

            Button(action: onInvite) {
                Text(isInviteSent ? "Resend invite" : "Send invite")
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.textOnBrand).opacity(0.85))
                    .padding(.horizontal, 22)
                    .frame(height: 36)
                    .background(Color(.textOnBrand).opacity(0.08), in: .capsule)
                    .overlay {
                        Capsule()
                            .strokeBorder(Color(.brandPrimary).opacity(0.8))
                    }
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .padding(.top, 16)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 40)
        .padding(.top, 84)
        .frame(maxHeight: .infinity, alignment: .top)
        .heroStyle(height: 320)
    }
}

#Preview {
    WaitingHeader(partnerName: "Sari", isInviteSent: true, onInvite: {})
}
