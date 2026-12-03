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
        content
            .onOpenURL { url in
                // Kalau belum register, kodenya disimpan dulu dan dipakai begitu pairing muncul
                if pairing.receive(url), hasSeenOnboarding, !showSplash {
                    withAnimation { showPairing = true }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if showSplash {
            SplashView {
                withAnimation {
                    // Selama belum paired, pairing dibuka lagi tiap app dijalankan
                    showPairing = hasSeenOnboarding && !pairing.isPaired
                    showSplash = false
                }
            }
        } else if showPairing {
            PairingView(pairing: pairing) {
                withAnimation { showPairing = false }
            }
        } else if hasSeenOnboarding {
            MainTabView()
                // Muncul di atas tab utama begitu partner accept
                .fullScreenCover(isPresented: .constant(pairing.status == .paired)) {
                    PairedView(pairing: pairing, onGoHome: pairing.acknowledgePaired)
                        .background(Color(.background))
                }
        } else if showRegister {
            RegisterView(
                onBack: { withAnimation { showRegister = false } },
                onFinish: {
                    withAnimation {
                        hasSeenOnboarding = true
                        showPairing = true
                    }
                }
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
