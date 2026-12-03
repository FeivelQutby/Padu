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
                .foregroundStyle(Color(.onBrand).opacity(0.85))
                .padding(.top, 132)

            // Angkanya memudar di ujung kiri dan kanan
            Text(totalSpent)
                .font(.plusJakarta(50))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(.onBrand).opacity(0.65), Color(.onBrand), Color(.onBrand), Color(.onBrand).opacity(0.55)],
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
                    colors: [
                        Color(.brand),
                        Color(.brand).mix(with: Color(.accentSoft), by: 0.45),
                        Color(.accentSoft)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                DotPattern()
            }
        }
        .clipShape(.rect(bottomLeadingRadius: 40, bottomTrailingRadius: 40))
        // Sambungan warna ke atas supaya nggak ada celah waktu layar ditarik ke bawah
        .background(alignment: .top) {
            Color(.brand)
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
        .foregroundStyle(Color(.onBrand).opacity(0.9))
        .padding(.horizontal, 20)
        .frame(height: 35)
        .background(Color(.onBrand).opacity(0.08), in: .capsule)
        .overlay {
            Capsule()
                .strokeBorder(Color(.brand).opacity(0.8))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TransactionHeader(totalSpent: "Rp8.520.000", trend: "57% this month")
}
