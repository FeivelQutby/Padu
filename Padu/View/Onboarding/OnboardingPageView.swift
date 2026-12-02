//
//  OnboardingPageView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct OnboardingPageView: View {
    let page: OnboardingPage

    private let textPrimary = Color(red: 17 / 255, green: 17 / 255, blue: 17 / 255)
    private let accentGreen = Color(red: 63 / 255, green: 125 / 255, blue: 44 / 255)

    var body: some View {
        ZStack(alignment: .bottom) {
            hero
            text
        }
    }

    // Ditaruh di overlay supaya ukuran gambar yang besar nggak ikut melebarkan layout
    @ViewBuilder
    private var hero: some View {
        switch page.hero {
        case .phoneMockup:
            Color.clear
                .overlay(alignment: .top) {
                    Image("phoneMockupLight")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 367)
                        .rotationEffect(.degrees(5))
                        .padding(.top, 74)
                        .offset(x: -20)
                }
                // Bikin bagian bawah mockup memudar supaya teks tetap kebaca
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0.65),
                            .init(color: .black.opacity(0.12), location: 0.8),
                            .init(color: .black.opacity(0.05), location: 0.92),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .accessibilityHidden(true)
        case .image(let name):
            Color.clear
                .overlay(alignment: .top) {
                    Image(name)
                        .resizable()
                        .scaledToFit()
                }
                .accessibilityHidden(true)
        }
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("\(page.titleStart)\(Text(page.titleHighlight).foregroundStyle(accentGreen))\(page.titleEnd)")
                .font(.plusJakarta(32))
                .foregroundStyle(textPrimary)

            Text(page.description)
                .font(.plusJakarta(14))
                .foregroundStyle(textPrimary.opacity(0.62))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
    }
}

#Preview {
    OnboardingPageView(page: OnboardingPage.all[1])
}
