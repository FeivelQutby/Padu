//
//  BankCardStack.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct BankCardStack: View {
    // Urut dari yang dipilih duluan; yang pertama tampil paling depan.
    // Maksimal empat supaya tumpukannya nggak kepenuhan
    var banks: [Bank]

    private let maxCards = 4
    // Jarak dari atas tumpukan sampai kartu paling depan
    private let frontTop: CGFloat = 55

    private var shown: [Bank] {
        Array(banks.prefix(maxCards))
    }

    var body: some View {
        // Bagian bawah kartu sengaja lewat dari frame, nanti dipotong sama hero
        Color.clear
            .frame(height: 155)
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    // Dari paling belakang ke paling depan
                    ForEach(Array(shown.enumerated().reversed()), id: \.element) { index, bank in
                        card(bank.cardName)
                            .padding(.horizontal, 32 + 16 * CGFloat(index))
                            .offset(y: max(0, frontTop - 18 * CGFloat(index)))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityHidden(true)
    }

    private func card(_ image: String) -> some View {
        Image(image)
            .resizable()
            .scaledToFit()
            // Menutup sudut gambar yang nggak transparan
            .clipShape(.rect(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 8, y: -2)
    }
}

#Preview {
    BankCardStack(banks: [.bca, .mandiri, .ovo])
        .background(Color(.brandAccentSoft))
}
