//
//  PairingProgressView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct PairingProgressView: View {
    let inviterName: String
    let inviteeName: String
    var onClose: () -> Void

    var body: some View {
        PairingScaffold(onClose: onClose) {
            PairingDotCard(userName: inviterName, partnerName: inviteeName, isLinked: true)

            PairingTitle(
                title: "Pairing with \(inviterName)…",
                subtitle: "You will see each other’s records and income."
            )
            .padding(.top, 24)
        } actions: {
            EmptyView()
        }
    }
}

#Preview {
    PairingProgressView(inviterName: "Dimas", inviteeName: "Sari", onClose: {})
        .background(Color(.backgroundScreen))
}
