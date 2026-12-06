//
//  BankCardStack.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct BankCardStack: View {
    private struct Layer: Identifiable {
        let image: String
        let inset: CGFloat
        // Jarak dari atas tumpukan
        let top: CGFloat

        var id: String { image }
    }

    // Urut dari paling belakang ke paling depan
    private let layers = [
        Layer(image: "CIMBcard", inset: 64, top: 0),
        Layer(image: "mandiricard", inset: 49, top: 25),
        Layer(image: "blucard", inset: 32, top: 55)
    ]

    var body: some View {
        // Bagian bawah kartu sengaja lewat dari frame, nanti dipotong sama hero
        Color.clear
            .frame(height: 155)
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    ForEach(layers) { layer in
                        card(layer.image)
                            .padding(.horizontal, layer.inset)
                            .offset(y: layer.top)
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
    BankCardStack()
        .background(Color(.brandAccentSoft))
}
