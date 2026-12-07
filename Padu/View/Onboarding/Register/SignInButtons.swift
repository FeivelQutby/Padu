//
//  SignInButtons.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct SignInButtons: View {
    var isLoading = false
    var errorMessage: String?
    var onApple: () -> Void
    var onGoogle: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // Aturan desain Apple: tombol Sign in with Apple harus hitam, putih,
            // atau putih bergaris tepi. Warna brand bisa bikin app ditolak saat review.
            button(
                "Continue with Apple",
                icon: Image(systemName: "apple.logo"),
                foreground: .white,
                background: .black,
                action: onApple
            )

            button(
                "Continue with Google",
                icon: Image(.googleLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20),
                foreground: Color(.brandPrimary),
                stroke: Color(.brandPrimary),
                action: onGoogle
            )

            if isLoading {
                ProgressView()
                    .tint(Color(.brandPrimary))
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.plusJakarta(13, .medium))
                    .foregroundStyle(Color(.statusError))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }

            // Link ke halaman di Firebase Hosting (lihat AppLinks)
            Text(legalText)
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
                .tint(Color(.brandPrimary))
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.horizontal, 12)
        }
        .disabled(isLoading)
    }

    // Teks dengan dua link yang bisa ditap
    private var legalText: AttributedString {
        let markdown = "By continuing you agree to the [Terms](\(AppLinks.terms.absoluteString)) "
            + "and [Privacy Policy](\(AppLinks.privacyPolicy.absoluteString))."
        return (try? AttributedString(markdown: markdown))
            ?? AttributedString("By continuing you agree to the Terms and Privacy Policy.")
    }

    private func button<Icon: View>(
        _ title: String,
        icon: Icon,
        foreground: Color,
        background: Color = .clear,
        stroke: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                icon
                Text(title)
            }
            .font(.plusJakarta(16, .bold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(background, in: .capsule)
            .overlay {
                if let stroke {
                    Capsule()
                        .strokeBorder(stroke, lineWidth: 2)
                }
            }
            .contentShape(.capsule)
            .opacity(isLoading ? 0.6 : 1)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SignInButtons(onApple: {}, onGoogle: {})
        .padding()
}
