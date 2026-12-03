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

    @State private var isCopied = false

    var body: some View {
        PairingScaffold(onClose: onClose) {
            Image(systemName: "person.2")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color(.brand))
                .frame(width: 56, height: 56)
                .background(Color(.accentSoft), in: .circle)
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
            PairingButton(title: "I have an invite code", kind: .secondary) {
                // TODO: layar input kode undangan, desainnya belum ada
            }
        }
    }

    private var linkField: some View {
        HStack(spacing: 12) {
            Text(inviteLink)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(ColorResource.label))
                .lineLimit(1)

            Spacer(minLength: 0)

            Button(isCopied ? "Copied" : "Copy", action: copyLink)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.label))
                .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 24)
        .frame(height: 52)
        .background(Color(.field), in: .capsule)
    }

    private func channelRow(title: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.label))
                .frame(width: 40, height: 40)
                .background(Color(.field), in: .circle)
                .accessibilityHidden(true)

            Text(title)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.label))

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
                    .foregroundStyle(Color(ColorResource.label))
                    .frame(width: 70, height: 36)
                    .background(Color(.field), in: .capsule)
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
    InvitePartnerView(inviteCode: "K7M2QX", inviteLink: "padu.app/join/K7M2QX", onClose: {}, onShare: {})
        .background(Color(.background))
}
