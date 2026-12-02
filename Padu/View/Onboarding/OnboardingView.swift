//
//  OnboardingView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct OnboardingView: View {
    var onFinish: () -> Void

    @State private var currentPage = 0

    private let pages = OnboardingPage.all
    private let textPrimary = Color(red: 17 / 255, green: 17 / 255, blue: 17 / 255)
    private let cream = Color(red: 245 / 255, green: 243 / 255, blue: 232 / 255)

    private var isLastPage: Bool {
        currentPage == pages.count - 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            pager

            // Dots dan tombol di luar pager supaya diam waktu halaman digeser
            pageIndicator
                .padding(.top, 16)
                .padding(.horizontal, 16)

            nextButton
                .padding(.top, 36)
                .padding(.horizontal, 16)
                .padding(.bottom, 2)
        }
        .background(alignment: .bottom) {
            bottomFade
        }
        .background {
            AppBackground()
        }
    }

    private var pager: some View {
        TabView(selection: $currentPage) {
            ForEach(pages) { page in
                OnboardingPageView(page: page)
                    .ignoresSafeArea(edges: .top)
                    .tag(page.id)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea(edges: .top)
    }

    private var bottomFade: some View {
        LinearGradient(
            stops: [
                .init(color: cream.opacity(0), location: 0),
                .init(color: cream.opacity(0.88), location: 0.28),
                .init(color: cream.opacity(0.95), location: 0.6),
                .init(color: cream, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 400)
        // Sambungan warna solid sampai ke bawah home indicator
        .overlay(alignment: .bottom) {
            cream
                .frame(height: 100)
                .offset(y: 100)
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 5) {
            ForEach(pages) { page in
                Capsule()
                    .fill(textPrimary.opacity(page.id == currentPage ? 1 : 0.2))
                    .frame(width: page.id == currentPage ? 21 : 10, height: 4)
            }
        }
        .animation(.snappy, value: currentPage)
        .accessibilityElement()
        .accessibilityLabel("Page \(currentPage + 1) of \(pages.count)")
    }

    private var nextButton: some View {
        Button {
            if isLastPage {
                onFinish()
            } else {
                withAnimation { currentPage += 1 }
            }
        } label: {
            HStack(spacing: 10) {
                Text(isLastPage ? "Get started" : "Next")
                Image(systemName: "arrow.right")
            }
            .font(.plusJakarta(17, .bold))
            .foregroundStyle(Color(red: 18 / 255, green: 35 / 255, blue: 12 / 255))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 204 / 255, green: 235 / 255, blue: 147 / 255),
                        Color(red: 134 / 255, green: 191 / 255, blue: 85 / 255)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: .capsule
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
