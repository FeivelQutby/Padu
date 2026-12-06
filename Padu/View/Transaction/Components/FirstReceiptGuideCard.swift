//
//  FirstReceiptGuideCard.swift
//  Padu
//
//  Created by Feivel Qutby on 07/12/26.
//

import SwiftUI

// Panduan singkat di Home begitu sudah berpasangan tapi belum ada pengeluaran (desain A5)
struct FirstReceiptGuideCard: View {
    let partnerName: String
    var onTrySample: () -> Void

    private let steps = ["Open your bank app", "Tap Share", "Choose Padu"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Try your first receipt")
                .font(.plusJakarta(20, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .accessibilityAddTraits(.isHeader)

            Text("Takes 10 seconds. \(partnerName) sees it right away.")
                .font(.plusJakarta(15))
                .foregroundStyle(Color(.textSecondary))
                .padding(.top, 2)

            HStack(alignment: .top, spacing: 12) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(index + 1)")
                            .font(.plusJakarta(13, .bold))
                            .foregroundStyle(Color(.textOnBrand))
                            .frame(width: 26, height: 26)
                            .background(Color(.brandPrimary), in: .circle)

                        Text(step)
                            .font(.plusJakarta(14))
                            .foregroundStyle(Color(ColorResource.textPrimary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Step \(index + 1): \(step)")
                }
            }
            .padding(.top, 16)

            Button(action: onTrySample) {
                Text("Try with a sample receipt")
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(.brandPrimary))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .overlay {
                        Capsule().strokeBorder(Color(.brandPrimary), lineWidth: 2)
                    }
            }
            .buttonStyle(.plain)
            .padding(.top, 16)
        }
        .padding(20)
        .background(Color(.backgroundSurface), in: .rect(cornerRadius: 28))
    }
}

#Preview {
    FirstReceiptGuideCard(partnerName: "Sari", onTrySample: {})
        .padding()
        .background(Color(.backgroundScreen))
}
