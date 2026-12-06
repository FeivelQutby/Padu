//
//  SignInSheet.swift
//  Padu
//

import SwiftUI

// Sheet dari tombol "Get started". Setelah login berhasil, RootView pindah ke register
// dan sheet ini ikut hilang.
struct SignInSheet: View {
    let signIn: SocialSignInViewModel

    // Tinggi sheet mengikuti isinya (termasuk pesan error kalau muncul)
    @State private var contentHeight: CGFloat = 380

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Sign in to Padu")
                    .font(.plusJakarta(32))
                    .foregroundStyle(Color(.textPrimary))
                    .accessibilityAddTraits(.isHeader)

                Text("So you and your partner can share records. We never post anything.")
                    .font(.plusJakarta(15))
                    .foregroundStyle(Color(.textSecondary))
            }

            SignInButtons(
                isLoading: signIn.isLoading,
                errorMessage: signIn.errorMessage,
                onApple: { Task { await signIn.signInWithApple() } },
                onGoogle: { Task { await signIn.signInWithGoogle() } }
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 36)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Ukur tinggi aslinya isi, bukan tinggi sheet. Kalau nggak, sheet nggak pernah ikut
        // tumbuh waktu muncul spinner atau pesan error, dan teksnya terpotong.
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(.backgroundSurface))
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        SignInSheet(signIn: AppContainer.live().makeSocialSignInViewModel())
    }
}
