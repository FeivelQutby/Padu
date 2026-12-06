//
//  IncomeCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct IncomeCard: View {
    let pairing: PairingStore
    var onEdit: () -> Void

    private var total: Int {
        pairing.userIncome + (pairing.isPaired ? pairing.partnerIncome : 0)
    }

    // Porsi pendapatan user di garis titik-titik
    private var userShare: Double {
        total > 0 ? Double(pairing.userIncome) / Double(total) : 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ManageCardTitle(title: "Income")
                Spacer()
                Text(pairing.isPaired ? "Combined" : "Only you")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.textSecondary))
            }

            Text(rupiah(total))
                .font(.plusJakarta(34, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            dottedBar

            row(name: "\(pairing.userName) (you)", initialName: pairing.userName,
                amount: pairing.userIncome, role: pairing.userRole) {
                Button(action: onEdit) {
                    ManageIcon(name: "pencil", size: 32, background: Color(.backgroundField))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit your income")
            }

            if pairing.isPaired {
                row(name: pairing.partnerName, initialName: pairing.partnerName,
                    amount: pairing.partnerIncome, role: pairing.partnerRole) {
                    // Pendapatan partner cuma bisa diubah dari HP partner
                    ManageIcon(name: "lock", size: 32, background: Color(.backgroundField))
                }
            }
        }
        .manageCard()
    }

    private var dottedBar: some View {
        Canvas { context, size in
            let dot: CGFloat = 6
            let count = max(Int(size.width / 9), 2)
            let step = (size.width - dot) / CGFloat(count - 1)
            let userCount = Int((Double(count) * userShare).rounded())

            for index in 0..<count {
                let color = index < userCount ? pairing.userRole.color : pairing.partnerRole.color
                let rect = CGRect(x: CGFloat(index) * step, y: 0, width: dot, height: dot)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }

    private func row(
        name: String,
        initialName: String,
        amount: Int,
        role: PartnerRole,
        @ViewBuilder accessory: () -> some View
    ) -> some View {
        HStack(spacing: 12) {
            Text(initialName.prefix(1))
                .font(.plusJakarta(14, .bold))
                .foregroundStyle(role.color)
                .frame(width: 36, height: 36)
                .background(role.softColor, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.plusJakarta(15))
                Text(rupiah(amount))
                    .font(.plusJakarta(16, .bold))
            }
            .foregroundStyle(Color(ColorResource.textPrimary))

            Spacer()

            accessory()
        }
    }

    private func rupiah(_ value: Int) -> String {
        "Rp" + value.formatted(.number.locale(Locale(identifier: "id_ID")))
    }
}

#Preview {
    IncomeCard(pairing: PairingStore(), onEdit: {})
        .padding()
        .background(Color(.backgroundScreen))
}
