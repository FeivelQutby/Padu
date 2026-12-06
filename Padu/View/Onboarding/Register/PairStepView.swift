//
//  PairStepView.swift
//  Padu
//

import SwiftUI

// Langkah terakhir register: ajakan untuk pairing. Tombolnya ada di RegisterView.
struct PairStepView: View {
    let userName: String

    var body: some View {
        VStack(spacing: 24) {
            PairingDotCard(userName: userName, partnerName: "Partner")

            RegisterHeader(
                title: Text("Pair with your partner"),
                subtitle: "Padu works for two. Invite your partner, or join if they already invited you."
            )
        }
    }
}

#Preview {
    PairStepView(userName: "Dimas")
        .padding()
}
