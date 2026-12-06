//
//  ShareSheet.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Share sheet bawaan iOS ditampilkan langsung (kayak "More" di IG/TikTok),
// jangan dibungkus .sheet SwiftUI supaya animasinya asli punya sistem
@MainActor
enum ShareSheet {
    // Dipakai layar pairing dan hero Home
    // markAsSent false: layar pairing cuma mau tahu sharenya selesai, pindah ke waiting lewat tombol "I sent my invite"
    static func presentInvite(
        for pairing: PairingStore,
        markAsSent: Bool = true,
        onComplete: ((Bool) -> Void)? = nil
    ) {
        // Kode undangan masih dibuat di server
        guard pairing.isInviteReady, let item = InviteShareItem(code: pairing.inviteCode) else { return }

        // Pilihan yang nggak ada gunanya buat undangan disembunyikan.
        // AirDrop, Messages, WhatsApp, Mail, Copy, dll tetap muncul (desain A2).
        let hidden: [UIActivity.ActivityType] = [
            .addToReadingList, .print, .assignToContact, .saveToCameraRoll, .openInIBooks
        ]
        present(items: [item], excluding: hidden) { completed in
            // Pindah ke waiting cuma kalau benar-benar terkirim
            if completed, markAsSent {
                pairing.inviteSent()
            }
            onComplete?(completed)
        }
    }

    static func present(
        items: [Any],
        excluding excludedTypes: [UIActivity.ActivityType] = [],
        onComplete: @escaping (Bool) -> Void
    ) {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }

        guard var presenter = scene?.keyWindow?.rootViewController else { return }

        // Cari layar paling atas
        while let next = presenter.presentedViewController {
            presenter = next
        }

        // Hindari dobel kalau tombolnya ditap dua kali
        guard !(presenter is UIActivityViewController) else { return }

        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.excludedActivityTypes = excludedTypes
        controller.completionWithItemsHandler = { _, completed, _, _ in
            onComplete(completed)
        }

        // Wajib di iPad, diabaikan di iPhone
        controller.popoverPresentationController?.sourceView = presenter.view
        controller.popoverPresentationController?.sourceRect = CGRect(
            x: presenter.view.bounds.midX, y: presenter.view.bounds.maxY, width: 0, height: 0
        )

        presenter.present(controller, animated: true)
    }
}
