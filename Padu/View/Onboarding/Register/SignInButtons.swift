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
            button("Continue with Apple", foreground: Color(.onBrand), background: Color(ColorResource.label))
            button("Continue with Google", foreground: Color(ColorResource.label), background: Color(.field))

            Text("By continuing you agree to the Terms and Privacy Policy.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.horizontal, 12)
        }
    }

    private func button(_ title: String, foreground: Color, background: Color) -> some View {
        Button(action: onSignIn) {
            Text(title)
                .font(.plusJakarta(16, .bold))
                .foregroundStyle(foreground)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(background, in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SignInButtons {}
        .padding()
}
