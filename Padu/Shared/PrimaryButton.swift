//
//  PrimaryButton.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Text(title)
            .font(.plusJakarta(17, .bold))
            .foregroundStyle(Color(.textOnBrand))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [Color(.brandPrimary), Color(.brandPrimaryEnd)],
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
    PrimaryButton(title: "Continue") {}
        .padding()
}
