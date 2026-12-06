//
//  PairedView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct PairedView: View {
    let pairing: PairingStore
    var onGoHome: () -> Void

    private var totalIncome: Int {
        pairing.userIncome + pairing.partnerIncome
    }

    var body: some View {
        PairingScaffold {
            Image(systemName: "checkmark")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(Color(.brandPrimary))
                .frame(width: 72, height: 72)
                .background(Color(.brandAccentSoft), in: .circle)
                .accessibilityHidden(true)

            PairingTitle(
                title: "You and \(pairing.pairedWithName) are paired",
                subtitle: "Your records are now visible to each other."
            )
            .padding(.top, 28)

            incomeCard
                .padding(.top, 28)
        } actions: {
            PairingButton(title: "Go to Home", action: onGoHome)
        }
    }

    private var incomeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    PartnerAvatar(name: pairing.userName, role: pairing.userRole, size: 40)
                    PartnerAvatar(name: pairing.partnerName, role: pairing.partnerRole, size: 40)
                }

                Text("Combined income")
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.textSecondary))
            }

            Text(rupiah(totalIncome))
                .font(.plusJakarta(32, .heavy))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            incomeBar

            incomeRow(name: pairing.userName, amount: pairing.userIncome, role: pairing.userRole)
            incomeRow(name: pairing.partnerName, amount: pairing.partnerIncome, role: pairing.partnerRole)
        }
        .padding(20)
        .overlay {
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(Color(.backgroundField))
        }
    }

    // Panjang tiap bagian mengikuti porsi pendapatan
    private var incomeBar: some View {
        GeometryReader { proxy in
            let spacing: CGFloat = 4
            let share = totalIncome > 0 ? CGFloat(pairing.userIncome) / CGFloat(totalIncome) : 0.5
            let userWidth = (proxy.size.width - spacing) * share

            HStack(spacing: spacing) {
                Capsule()
                    .fill(pairing.userRole.color)
                    .frame(width: userWidth)
                Capsule()
                    .fill(pairing.partnerRole.color)
            }
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }

    private func incomeRow(name: String, amount: Int, role: PartnerRole) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(role.color)
                .frame(width: 8, height: 8)

            Text(name)
                .font(.plusJakarta(15))

            Spacer()

            Text(rupiah(amount))
                .font(.plusJakarta(15, .bold))
        }
        .foregroundStyle(Color(ColorResource.textPrimary))
        .accessibilityElement(children: .combine)
    }

    private func rupiah(_ value: Int) -> String {
        "Rp" + value.formatted(.number.locale(Locale(identifier: "id_ID")))
    }
}

#Preview {
    PairedView(pairing: PairingStore(), onGoHome: {})
        .background(Color(.backgroundScreen))
}
