//
//  PreferencesCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct PreferencesCard: View {
    // Disimpan di profil, jadi ikut ke HP lain dan bisa dibaca notifikasi nanti
    @Bindable var pairing: PairingStore

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ManageCardTitle(title: "Preferences")

            HStack(spacing: 12) {
                ManageIcon(name: "bell")
                text(title: "Partner payments", detail: "Notify me when \(partnerName) records a payment")
                Toggle("Partner payments", isOn: $pairing.notifiesPartnerPayments)
                    .labelsHidden()
                    .tint(Color(.brandPrimary))
            }

            HStack(spacing: 12) {
                ManageIcon(name: "cloud")
                text(title: "Receipt photos", detail: "Photos are private and removed after the next month's recap.")
            }
        }
        .manageCard()
    }

    private var partnerName: String {
        pairing.isPaired ? pairing.partnerName : "your partner"
    }

    private func text(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
            Text(detail)
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PreferencesCard(pairing: PairingStore())
        .padding()
        .background(Color(.backgroundScreen))
}
