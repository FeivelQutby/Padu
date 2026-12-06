//
//  AcceptInviteView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Muncul kalau app dibuka dari link undangan
struct AcceptInviteView: View {
    let inviterName: String
    let inviteeName: String
    var onAccept: () -> Void
    var onDismiss: () -> Void

    private let sharedItems: [(icon: String, title: String)] = [
        ("wallet.bifold", "Expenses you record"),
        ("person.2", "Your monthly income"),
        ("photo", "Receipt photos")
    ]

    var body: some View {
        PairingScaffold(onClose: onDismiss) {
            PairingDotCard(userName: inviterName, partnerName: inviteeName)

            PairingTitle(
                title: "\(inviterName) invited you to Padu",
                subtitle: "Accept to see each other’s records and income. Padu syncs through your own iCloud."
            )
            .padding(.top, 24)

            VStack(spacing: 0) {
                ForEach(sharedItems, id: \.title) { item in
                    Rectangle()
                        .fill(Color(.backgroundField))
                        .frame(height: 1)
                    row(icon: item.icon, title: item.title)
                }
            }
            .padding(.top, 16)
        } actions: {
            PairingButton(title: "Accept and join", action: onAccept)
            PairingButton(title: "Not now", kind: .secondary, action: onDismiss)
        }
    }

    private func row(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .frame(width: 40, height: 40)
                .background(Color(.backgroundField), in: .circle)
                .accessibilityHidden(true)

            Text(title)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))

            Spacer(minLength: 0)
        }
        .frame(height: 64)
    }
}

#Preview {
    AcceptInviteView(inviterName: "Dimas", inviteeName: "Sari", onAccept: {}, onDismiss: {})
        .background(Color(.backgroundScreen))
}
