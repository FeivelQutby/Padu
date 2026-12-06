//
//  WalkthroughStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct WalkthroughStepView: View {
    private let steps: [(title: String, description: String)] = [
        ("Share a receipt", "From your bank or e-wallet app, tap Share and choose Padu."),
        ("Confirm and categorize", "Check the amount and payee, pick a category, add a note."),
        ("Review together", "Your partner is notified. Review the month on a date you both agree.")
    ]

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("How \(Text("Padu").foregroundStyle(Color(.brandPrimary))) works"),
                subtitle: "Three steps, every time you pay."
            )

            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(spacing: 14) {
                    Text("\(index + 1)")
                        .font(.plusJakarta(15, .bold))
                        .foregroundStyle(Color(.textOnBrand))
                        .frame(width: 36, height: 36)
                        .background(Color(ColorResource.textPrimary), in: .circle)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.plusJakarta(15, .bold))
                            .foregroundStyle(Color(ColorResource.textPrimary))
                        Text(step.description)
                            .font(.plusJakarta(13))
                            .foregroundStyle(Color(.textSecondary))
                    }
                }
                .registerCard()
                .accessibilityElement(children: .combine)
            }
        }
    }
}

#Preview {
    WalkthroughStepView()
        .padding()
}
