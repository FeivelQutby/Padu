//
//  SignInView.swift
//  Padu
//

import SwiftUI

/// Shown to someone who already finished onboarding on this phone but is signed out.
/// After signing in, RootView switches to the main tabs on its own.
struct SignInView: View {
    let signIn: SocialSignInViewModel

    var body: some View {
        VStack(spacing: 20) {
            ScrollView {
                RegisterHeader(
                    title: Text("Welcome \(Text("back").foregroundStyle(Color(.brand)))"),
                    subtitle: "Sign in to see the records you share with your partner."
                )
                .padding(.horizontal, 16)
                .padding(.top, 48)
            }
            .scrollIndicators(.hidden)

            SignInButtons(
                isLoading: signIn.isLoading,
                errorMessage: signIn.errorMessage,
                onApple: { Task { await signIn.signInWithApple() } },
                onGoogle: { Task { await signIn.signInWithGoogle() } }
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 2)
        }
        .background {
            AppBackground()
        }
    }
}

#Preview {
    SignInView(signIn: AppContainer.live().makeSocialSignInViewModel())
}
