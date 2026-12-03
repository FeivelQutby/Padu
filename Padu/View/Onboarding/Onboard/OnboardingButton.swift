//
//  PrimaryButton.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct OnboardButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                Image(systemName: systemImage)
            }
            .font(.plusJakarta(17, .bold))
            .foregroundStyle(Color(red: 18 / 255, green: 35 / 255, blue: 12 / 255))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [.paduLime, .paduLimeDark],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: .capsule
            )
            .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardButton(title: "Continue", systemImage: "checkmark") {}
        .padding()
}
