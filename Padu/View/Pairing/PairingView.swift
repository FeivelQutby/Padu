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

    // Alur gabung pakai kode, nil artinya lagi nggak di alur ini
    private enum JoinStep {
        case enterCode
        case accept
        case failed(InviteError)
    }

    @State private var joinStep: JoinStep?
    @State private var code = ""

    var body: some View {
        Group {
            switch joinStep {
            case .enterCode:
                EnterCodeView(
                    userName: pairing.userName,
                    partnerName: pairing.partnerName,
                    code: $code,
                    onClose: { withAnimation { joinStep = nil } },
                    onSubmit: submitCode,
                    onDismiss: onFinish
                )
            case .accept:
                AcceptInviteView(
                    inviterName: pairing.userName,
                    inviteeName: pairing.partnerName,
                    onAccept: join,
                    onDismiss: onFinish
                )
            case .failed(let error):
                InviteErrorView(
                    error: error,
                    onRetry: { retry(after: error) },
                    onDismiss: onFinish
                )
            case nil:
                invitePages
            }
        }
        .background(Color(.background))
        .onChange(of: pairing.linkCode, initial: true) {
            openLink()
        }
    }

    @ViewBuilder
    private var invitePages: some View {
        switch pairing.status {
        case .notInvited:
            InvitePartnerView(
                inviteCode: pairing.inviteCode,
                inviteLink: pairing.inviteLink,
                onClose: onFinish,
                onShare: shareInvite,
                onEnterCode: { withAnimation { joinStep = .enterCode } }
            )
        case .waiting:
            WaitingPartnerView(
                userName: pairing.userName,
                partnerName: pairing.partnerName,
                onClose: onFinish,
                onResend: shareInvite
            )
        case .joining:
            PairingProgressView(
                inviterName: pairing.userName,
                inviteeName: pairing.partnerName,
                onClose: onFinish
            )
        case .paired, .completed:
            PairedView(pairing: pairing) {
                pairing.acknowledgePaired()
                onFinish()
            }
        }
    }

    private func submitCode() {
        if let error = pairing.validate(code: code) {
            withAnimation { joinStep = .failed(error) }
        } else {
            join()
        }
    }

    private func join() {
        withAnimation { joinStep = nil }
        pairing.join()
    }

    private func openLink() {
        guard let linkCode = pairing.linkCode else { return }
        pairing.linkCode = nil
        code = linkCode
        withAnimation {
            joinStep = pairing.validate(code: linkCode).map { .failed($0) } ?? .accept
        }
    }

    private func retry(after error: InviteError) {
        // Kode yang sudah penuh dihapus, kode salah dibiarkan supaya bisa diperbaiki
        if error == .inviteFull { code = "" }
        withAnimation { joinStep = .enterCode }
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
