//
//  RootView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showSplash = true
    @State private var showRegister = false
    @State private var showPairing = false
    @State private var pairing = PairingStore()

    var body: some View {
        if showSplash {
            SplashView {
                withAnimation { showSplash = false }
            }
        } else if hasSeenOnboarding {
            MainTabView()
                // Muncul di atas tab utama begitu partner accept
                .fullScreenCover(isPresented: .constant(pairing.status == .paired)) {
                    PairedView(pairing: pairing, onGoHome: pairing.acknowledgePaired)
                        .background(Color(.background))
                }
        } else if showPairing {
            PairingView(pairing: pairing) {
                withAnimation { hasSeenOnboarding = true }
            }
        } else if showRegister {
            RegisterView(
                onBack: { withAnimation { showRegister = false } },
                onFinish: { withAnimation { showPairing = true } }
            )
        } else {
            OnboardingView {
                withAnimation { showRegister = true }
            }
        }
    }
}

#Preview {
    RootView()
}
