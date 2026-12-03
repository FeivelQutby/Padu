//
//  SignInButtons.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Tombol dummy, belum ada proses login sungguhan
struct SignInButtons: View {
    var onSignIn: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            button(
                "Continue with Apple",
                icon: Image(systemName: "apple.logo"),
                foreground: Color(.onBrand),
                background: Color(.brand)
            )
            
            button(
                "Continue with Google",
                // Nanti bisa diganti dengan Image(.googleLogo) kalau asetnya sudah ada
                icon: Text("G").font(.plusJakarta(18, .bold)),
                foreground: Color(.brand),
                stroke: Color(.brand)
            )

            Text("By continuing you agree to the Terms and Privacy Policy.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.horizontal, 12)
        }
    }

    private func button<Icon: View>(
        _ title: String,
        icon: Icon,
        foreground: Color,
        background: Color = .clear,
        stroke: Color? = nil
    ) -> some View {
        Button(action: onSignIn) {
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
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SignInButtons {}
        .padding()
}
