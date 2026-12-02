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

    var body: some View {
        if showSplash {
            SplashView {
                withAnimation { showSplash = false }
            }
        } else if hasSeenOnboarding {
            MainTabView()
        } else if showRegister {
            RegisterView(
                onBack: { withAnimation { showRegister = false } },
                onFinish: { withAnimation { hasSeenOnboarding = true } }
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
