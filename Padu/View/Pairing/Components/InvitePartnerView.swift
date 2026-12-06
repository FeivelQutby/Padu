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
    var onClose: () -> Void
    var onShare: () -> Void
    var onEnterCode: () -> Void

    @State private var isCopied = false

    var body: some View {
        PairingScaffold(onClose: onClose) {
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

            linkField
                .padding(.top, 24)

        } actions: {
            PairingButton(title: "Send invite", action: onShare)
            PairingButton(title: "I have an invite code", kind: .secondary, action: onEnterCode)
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

    private func channelRow(title: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .frame(width: 40, height: 40)
                .background(Color(.backgroundField), in: .circle)
                .accessibilityHidden(true)

            Text(title)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))

            Spacer()

            // iOS nggak bisa langsung buka AirDrop dkk, jadi lewat share sheet
            Button {
                if title == "Copy link" {
                    copyLink()
                } else {
                    onShare()
                }
            } label: {
                Text("Send")
                    .font(.plusJakarta(14, .semibold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
                    .frame(width: 70, height: 36)
                    .background(Color(.backgroundField), in: .capsule)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Send via \(title)")
        }
    }

    private func copyLink() {
        UIPasteboard.general.string = "https://\(inviteLink)"
        isCopied = true
    }
}

#Preview {
    InvitePartnerView(inviteCode: "K7M2QX", inviteLink: "padu.app/join/K7M2QX", onClose: {}, onShare: {}, onEnterCode: {})
        .background(Color(.backgroundScreen))
}
