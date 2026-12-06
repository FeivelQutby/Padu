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

    /// - Parameter startsWithCode: true kalau user memilih "I have an invite code" di register,
    ///   jadi langsung ke layar input kode.
    init(pairing: PairingStore, startsWithCode: Bool = false, onFinish: @escaping () -> Void) {
        self.pairing = pairing
        self.onFinish = onFinish
        _joinStep = State(initialValue: startsWithCode ? JoinStep.enterCode : nil)
    }
    @State private var code = ""
    // Lagi cek kode ke server, cegah tap dobel
    @State private var isChecking = false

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
                    inviterName: pairing.partnerName,
                    inviteeName: pairing.userName,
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
        .background(Color(.backgroundScreen))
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
                inviterName: pairing.partnerName,
                inviteeName: pairing.userName,
                onClose: onFinish
            )
        case .paired, .completed:
            PairedView(pairing: pairing) {
                pairing.acknowledgePaired()
                onFinish()
            }
        }
    }

    // Dari kode yang diketik: langsung gabung (B1 -> B3)
    private func submitCode() {
        join()
    }

    // Gabung ke undangan partner. Kalau gagal, tampilkan layar error (B5/B6)
    private func join() {
        guard !isChecking else { return }
        isChecking = true
        Task {
            // Ditutup bareng status jadi .joining, supaya langsung ke layar B3 tanpa kedip
            withAnimation { joinStep = nil }
            if let error = await pairing.join(code: code) {
                withAnimation { joinStep = .failed(error) }
            }
            isChecking = false
        }
    }

    // Dari link undangan: cek dulu, lalu tampilkan siapa yang mengundang (B2)
    private func openLink() {
        guard let linkCode = pairing.linkCode, !isChecking else { return }
        pairing.linkCode = nil
        code = linkCode
        isChecking = true
        Task {
            let error = await pairing.lookUp(code: linkCode)
            withAnimation {
                joinStep = error.map { .failed($0) } ?? .accept
            }
            isChecking = false
        }
    }

    private func retry(after error: InviteError) {
        switch error {
        case .alreadyPaired:
            withAnimation { joinStep = nil }
        case .inviteFull, .ownInvite:
            // Kode ini nggak bisa dipakai, jadi dikosongkan
            code = ""
            withAnimation { joinStep = .enterCode }
        case .codeNotFound, .connection, .unknown:
            // Kode dibiarkan supaya bisa diperbaiki atau dicoba lagi
            withAnimation { joinStep = .enterCode }
        }
    }

    private func shareInvite() {
        ShareSheet.presentInvite(for: pairing)
    }
}

#Preview {
    PairingView(pairing: PairingStore(), onFinish: {})
}
