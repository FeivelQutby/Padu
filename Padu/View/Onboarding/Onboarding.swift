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
        VStack(spacing: 6) {
            
            Text("Padu")
                .font(.plusJakarta(64, .heavy))
                .foregroundColor(Color(red: 17 / 255.0, green: 17 / 255.0, blue: 17 / 255.0)
)
            Text("Money, Together")
                .font(.plusJakarta(16, .medium))
                .foregroundColor(Color(red: 17 / 255.0, green: 17 / 255.0, blue: 17 / 255.0))
                .opacity(0.62)
            
            
//            Button("Mulai", action: onFinish)
//                .buttonStyle(.glassProminent)
//                .controlSize(.large)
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
