//
//  PreferencesCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct PreferencesCard: View {
    @AppStorage("notifyPartnerPayments") private var notifiesPartnerPayments = true

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ManageCardTitle(title: "Preferences")

            HStack(spacing: 12) {
                ManageIcon(name: "bell")
                text(title: "Partner payments", detail: "Notify me when your partner records a payment")
                Toggle("Partner payments", isOn: $notifiesPartnerPayments)
                    .labelsHidden()
                    .tint(Color(.brand))
            }

            HStack(spacing: 12) {
                ManageIcon(name: "cloud")
                text(title: "Receipt photos", detail: "Photos are private and removed after the next month's recap.")
            }
        }
        .manageCard()
    }

    private func text(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.label))
            Text(detail)
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PreferencesCard()
        .padding()
        .background(Color(.background))
}
