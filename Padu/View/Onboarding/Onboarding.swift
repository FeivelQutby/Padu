//
//  Onboarding.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct Onboarding: View {
    var onFinish: () -> Void

    var body: some View {
        VStack {
            Spacer()
            Button("Mulai", action: onFinish)
                .buttonStyle(.glassProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background {
            Image("bglight")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}

#Preview {
    Onboarding(onFinish: {})
}
