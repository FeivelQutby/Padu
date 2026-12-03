//
//  TransactionHeader.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct TransactionHeader: View {
    let totalSpent: String
    let trend: String

    var body: some View {
        VStack(spacing: 0) {
            Text("Spent this month")
                .font(.plusJakarta(15))
                .foregroundStyle(.white.opacity(0.85))
                .padding(.top, 132)

            // Angkanya memudar di ujung kiri dan kanan
            Text(totalSpent)
                .font(.plusJakarta(50))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white.opacity(0.65), .white, .white, .white.opacity(0.55)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .padding(.top, 8)
                .padding(.horizontal, 16)

            trendPill
                .padding(.top, 4)

            Spacer(minLength: 0)

            BankCardStack()
        }
        .frame(maxWidth: .infinity)
        .frame(height: 461)
        .background {
            ZStack {
                LinearGradient(
                    colors: [.paduHeaderTop, .paduHeaderMiddle, .paduHeaderBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                DotPattern()
            }
        }
        .clipShape(.rect(bottomLeadingRadius: 40, bottomTrailingRadius: 40))
        // Sambungan warna ke atas supaya nggak ada celah waktu layar ditarik ke bawah
        .background(alignment: .top) {
            Color.paduHeaderTop
                .frame(height: 600)
                .offset(y: -600)
        }
    }

    private var trendPill: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.up.right")
            Text(trend)
        }
        .font(.plusJakarta(14))
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 20)
        .frame(height: 35)
        .background(.white.opacity(0.08), in: .capsule)
        .overlay {
            Capsule()
                .strokeBorder(Color.paduHeaderTop.opacity(0.8))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TransactionHeader(totalSpent: "Rp8.520.000", trend: "57% this month")
}
