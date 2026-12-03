//
//  BankCardStack.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct BankCardStack: View {
    // Urut dari paling belakang ke paling depan
    private let layers: [(height: CGFloat, inset: CGFloat)] = [
        (120, 81),
        (109, 65),
        (92, 49),
        (75, 33)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(layers.indices, id: \.self) { index in
                card
                    .frame(height: layers[index].height)
                    .overlay {
                        if index == layers.count - 1 {
                            bankRow
                        }
                    }
                    .padding(.horizontal, layers[index].inset)
            }
        }
    }

    private var card: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: 28,
            topTrailingRadius: 28,
            style: .continuous
        )

        return shape
            .fill(.ultraThinMaterial) // 1. Blurs whatever is behind the card
            .overlay {
                // 2. Keeps your subtle top-to-bottom white sheen
                shape.fill(
                    LinearGradient(
                        colors: [Color(.surface).opacity(0.6), Color(.surface).opacity(0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .overlay {
                // 3. Keeps your crisp top border
                shape.stroke(Color(.surface).opacity(0.9), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 6, y: -2)
    }


    private var bankRow: some View {
        HStack(spacing: 12) {
            Text("Banks you guys\nhave")
                .font(.plusJakarta(16, .medium))
                .foregroundStyle(Color(.brand))

            Spacer(minLength: 0)

            // Sementara pakai teks, ganti dengan Image kalau logo sudah masuk Assets
            HStack(spacing: 10) {
                bankName("Jago", color: Color(ColorResource.label))
                bankName("BCA", color: Color(ColorResource.label))
                bankName("mandiri", color: Color(ColorResource.label))
            }
        }
        .padding(.horizontal, 16)
    }

    private func bankName(_ name: String, color: Color) -> some View {
        Text(name)
            .font(.plusJakarta(12, .bold))
            .foregroundStyle(color)
    }
}

#Preview {
    BankCardStack()
        .background(Color(.accentSoft))
}
