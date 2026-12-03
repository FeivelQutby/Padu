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
        case notInvited, waiting, joining, paired, completed
    }

    // Cuma status "sudah paired" yang disimpan permanen
    private static let isPairedKey = "isPaired"

    private(set) var status: Status = UserDefaults.standard.bool(forKey: isPairedKey) ? .completed : .notInvited {
        didSet {
            if status == .paired {
                UserDefaults.standard.set(true, forKey: Self.isPairedKey)
            }
        }
    }

    var isPaired: Bool {
        status == .paired || status == .completed
    }

    // Data contoh, belum ada backend pairing
    let userName = "Dimas"
    let partnerName = "Sari"
    let userIncome = 9_000_000
    let partnerIncome = 6_000_000
    let inviteCode = "K7M2QX"

    // Kode contoh buat nyoba: yang valid dan yang sudah penuh, sisanya dianggap nggak ketemu
    private let partnerCode = "SARI26"
    private let fullCode = "FULL26"

    var inviteLink: String {
        "padu.app/join/\(inviteCode)"
    }

    // Kode dari link undangan yang belum ditampilkan
    var linkCode: String?

    // true kalau user yang gabung ke undangan partnernya
    private(set) var isInvitee = false

    // Nama orang yang dipasangkan, dilihat dari sisi user
    var pairedWithName: String {
        isInvitee ? userName : partnerName
    }

    private var waitingTask: Task<Void, Never>?

    // Link undangan berbentuk padu://join/KODE
    func receive(_ url: URL) -> Bool {
        guard url.scheme == "padu", url.host() == "join", !isPaired else { return false }
        linkCode = url.lastPathComponent.uppercased()
        return true
    }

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

    // Cek kode dari partner. nil artinya valid
    func validate(code: String) -> InviteError? {
        switch code {
        case partnerCode: nil
        case fullCode: .inviteFull
        default: .codeNotFound
        }
    }

    func join() {
        isInvitee = true
        withAnimation { status = .joining }

        // Pura-pura proses pairing
        waitingTask?.cancel()
        waitingTask = Task {
            do {
                try await Task.sleep(for: .seconds(3))
                withAnimation { status = .paired }
            } catch {}
        }
    }

    // Dipanggil setelah user lihat layar paired
    func acknowledgePaired() {
        withAnimation { status = .completed }
    }
}
