//
//  InvitePartnerView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct InvitePartnerView: View {
    let inviteCode: String
    let inviteLink: String
    var closeSymbol = "xmark"
    /// false selama kode undangan masih dibuat di server
    var isReady = true
    var onClose: () -> Void
    /// Buka share sheet; closure diisi true kalau undangan benar-benar terkirim
    var onShare: (@escaping (Bool) -> Void) -> Void
    /// Dipanggil saat "I sent my invite" ditekan, pindah ke "Waiting for partner"
    var onSent: () -> Void
    var onEnterCode: () -> Void

    @State private var isCopied = false
    /// Tombol bawah baru aktif setelah link disalin atau dibagikan
    @State private var hasSent = false

    var body: some View {
        PairingScaffold(onClose: onClose, closeSymbol: closeSymbol) {
            Image(systemName: "person.2")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color(.brandPrimary))
                .frame(width: 56, height: 56)
                .background(Color(.brandAccentSoft), in: .circle)
                .accessibilityHidden(true)

            PairingTitle(
                title: "Invite your partner",
                subtitle: "Share this link with your partner. Or give them the code \(inviteCode)."
            )
            .padding(.top, 24)

            HStack(spacing: 12) {
                linkField
                shareButton
            }
            .padding(.top, 24)

            Button("I have an invite code", action: onEnterCode)
                .font(.plusJakarta(15, .semibold))
                .foregroundStyle(Color(.brandPrimary))
                .buttonStyle(.plain)
                .padding(.top, 20)

        } actions: {
            PairingButton(title: "I sent my invite", action: onSent)
                .disabled(!hasSent)
                .opacity(hasSent ? 1 : 0.45)
                .animation(.easeOut(duration: 0.2), value: hasSent)
        }
    }

    private var linkField: some View {
        HStack(spacing: 12) {
            Text(inviteLink)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .lineLimit(1)

            Spacer(minLength: 0)

            Button(isCopied ? "Copied" : "Copy", action: copyLink)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 24)
        .frame(height: 52)
        .background(Color(.backgroundField), in: .capsule)
    }

    private var shareButton: some View {
        Button {
            guard isReady else { return }
            onShare { completed in
                if completed { hasSent = true }
            }
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .frame(width: 52, height: 52)
                .background(Color(.backgroundField), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Share invite")
    }

    private func copyLink() {
        // Jangan menyalin link yang kodenya masih "······"
        guard isReady else { return }
        UIPasteboard.general.string = "https://\(inviteLink)"
        isCopied = true
        hasSent = true
    }
}

#Preview {
    InvitePartnerView(inviteCode: "K7M2QX", inviteLink: "padu.app/join/K7M2QX", onClose: {}, onShare: { _ in }, onSent: {}, onEnterCode: {})
        .background(Color(.backgroundScreen))
}
