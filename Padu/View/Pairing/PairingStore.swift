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
    private static let pairedSinceKey = "pairedSince"

    private(set) var status: Status = UserDefaults.standard.bool(forKey: isPairedKey) ? .completed : .notInvited {
        didSet {
            if status == .paired {
                UserDefaults.standard.set(true, forKey: Self.isPairedKey)
                pairedSince = .now
                UserDefaults.standard.set(pairedSince, forKey: Self.pairedSinceKey)
            }
        }
    }

    var isPaired: Bool {
        status == .paired || status == .completed
    }

    private(set) var pairedSince = UserDefaults.standard.object(forKey: pairedSinceKey) as? Date

    // Data contoh, belum ada backend pairing. Perubahan dari Manage belum disimpan permanen
    var userName = "Dimas"
    var userRole = PartnerRole.husband
    var userIncome = 9_000_000
    let partnerName = "Sari"
    let partnerIncome = 6_000_000
    let inviteCode = "K7M2QX"

    // Kode contoh buat nyoba: yang valid dan yang sudah penuh, sisanya dianggap nggak ketemu
    private let partnerCode = "SARI26"
    private let fullCode = "FULL26"

    var partnerRole: PartnerRole {
        userRole == .husband ? .wife : .husband
    }

    // Tanggal recap yang sudah disepakati, awalnya akhir bulan ini
    private(set) var recapDate = Calendar.current.dateInterval(of: .month, for: .now)?
        .end.addingTimeInterval(-1) ?? .now
    // Usulan yang masih menunggu jawaban partner
    private(set) var proposedRecapDate: Date?
    private var recapTask: Task<Void, Never>?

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

    func proposeRecapDate(_ date: Date) {
        guard !Calendar.current.isDate(date, inSameDayAs: recapDate) else { return }
        withAnimation { proposedRecapDate = date }

        // Pura-pura partnernya setuju setelah beberapa detik
        recapTask?.cancel()
        recapTask = Task {
            do {
                try await Task.sleep(for: .seconds(10))
                withAnimation {
                    recapDate = date
                    proposedRecapDate = nil
                }
            } catch {}
        }
    }

    // Info yang dibagikan ke Share Extension
    func paymentContext(isSignedIn: Bool) -> PaymentContext {
        PaymentContext(userName: userName, userRole: userRole, partnerName: partnerName,
                       isPaired: isPaired && isSignedIn)
    }

    // Dipakai waktu akun dihapus
    func reset() {
        waitingTask?.cancel()
        recapTask?.cancel()
        UserDefaults.standard.removeObject(forKey: Self.isPairedKey)
        UserDefaults.standard.removeObject(forKey: Self.pairedSinceKey)
        status = .notInvited
        pairedSince = nil
        proposedRecapDate = nil
        linkCode = nil
        isInvitee = false
    }

    // Dipanggil setelah user lihat layar paired
    func acknowledgePaired() {
        withAnimation { status = .completed }
    }
}
