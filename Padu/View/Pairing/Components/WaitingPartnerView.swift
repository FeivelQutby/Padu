//
//  WaitingPartnerView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Undangan sudah dikirim. Nggak ada tombol back, satu-satunya jalan keluar adalah Done.
struct WaitingPartnerView: View {
    let userName: String
    let partnerName: String
    var onDone: () -> Void

    var body: some View {
        PairingScaffold {
            PairingDotCard(userName: userName, partnerName: partnerName)

            PairingTitle(
                title: "Waiting for \(partnerName)…",
                subtitle: "We will let you know when your partner accepts. You can close this screen."
            )
            .padding(.top, 28)
        } actions: {
            PairingButton(title: "Done", action: onDone)
        }
    }
}

#Preview {
    WaitingPartnerView(userName: "Dimas", partnerName: "Sari", onDone: {})
        .background(Color(.backgroundScreen))
}
