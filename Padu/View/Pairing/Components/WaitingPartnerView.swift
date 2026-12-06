//
//  WaitingPartnerView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct WaitingPartnerView: View {
    let userName: String
    let partnerName: String
    var onClose: () -> Void
    var onResend: () -> Void

    var body: some View {
        PairingScaffold(onClose: onClose) {
            PairingDotCard(userName: userName, partnerName: partnerName)

            PairingTitle(
                title: "Waiting for \(partnerName)…",
                subtitle: "We will let you know when your partner accepts. You can close this screen."
            )
            .padding(.top, 28)
        } actions: {
            PairingButton(title: "Done", action: onClose)
            PairingButton(title: "Resend invite", kind: .secondary, action: onResend)
        }
    }
}

#Preview {
    WaitingPartnerView(userName: "Dimas", partnerName: "Sari", onClose: {}, onResend: {})
        .background(Color(.backgroundScreen))
}
