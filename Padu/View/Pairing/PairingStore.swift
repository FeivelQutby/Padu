//
//  PairingStore.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Status pairing disimpan di sini supaya tetap jalan walaupun PairingView sudah ditutup
@Observable
final class PairingStore {
    enum Status {
        case notInvited, waiting, paired, completed
    }

    private(set) var status = Status.notInvited

    // Data contoh, belum ada backend pairing
    let userName = "Dimas"
    let partnerName = "Sari"
    let userIncome = 9_000_000
    let partnerIncome = 6_000_000
    let inviteCode = "K7M2QX"

    var inviteLink: String {
        "padu.app/join/\(inviteCode)"
    }

    private var waitingTask: Task<Void, Never>?

    func inviteSent() {
        guard status == .notInvited || status == .waiting else { return }
        withAnimation { status = .waiting }

        // Pura-pura partnernya accept setelah beberapa detik
        waitingTask?.cancel()
        waitingTask = Task {
            do {
                try await Task.sleep(for: .seconds(10))
                withAnimation { status = .paired }
            } catch {}
        }
    }

    // Dipanggil setelah user lihat layar paired
    func acknowledgePaired() {
        withAnimation { status = .completed }
    }
}
