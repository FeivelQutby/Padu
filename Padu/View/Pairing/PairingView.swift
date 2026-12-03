//
//  PairingView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct PairingView: View {
    let pairing: PairingStore
    var onFinish: () -> Void

    var body: some View {
        Group {
            switch pairing.status {
            case .notInvited:
                InvitePartnerView(
                    inviteCode: pairing.inviteCode,
                    inviteLink: pairing.inviteLink,
                    onClose: onFinish,
                    onShare: shareInvite
                )
            case .waiting:
                WaitingPartnerView(
                    userName: pairing.userName,
                    partnerName: pairing.partnerName,
                    onClose: onFinish,
                    onResend: shareInvite
                )
            case .paired, .completed:
                PairedView(pairing: pairing) {
                    pairing.acknowledgePaired()
                    onFinish()
                }
            }
        }
        .background(Color(.background))
    }

    private func shareInvite() {
        ShareSheet.present(items: ["Join me on Padu: https://\(pairing.inviteLink)"]) { completed in
            // Pindah ke waiting cuma kalau benar-benar terkirim
            if completed {
                pairing.inviteSent()
            }
        }
    }
}

#Preview {
    PairingView(pairing: PairingStore(), onFinish: {})
}
