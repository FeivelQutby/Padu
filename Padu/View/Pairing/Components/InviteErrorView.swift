//
//  InviteErrorView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Expired, undangan sendiri, dan sudah paired belum ada desainnya
enum InviteError {
    case codeNotFound, inviteFull

    var title: String {
        switch self {
        case .codeNotFound: "Code not found"
        case .inviteFull: "This invite is full"
        }
    }

    var message: String {
        switch self {
        case .codeNotFound: "Check the code with your partner and try again."
        case .inviteFull: "Two partners already use this invite. Ask your partner for a new one."
        }
    }

    var tips: [(icon: String, text: String)] {
        switch self {
        case .codeNotFound:
            [("link", "Check all 6 characters"),
             ("checkmark", "Ask your partner to open Invite partner")]
        case .inviteFull:
            [("target", "Or ask your partner for a new link"),
             ("link", "Or enter a different code")]
        }
    }

    var retryTitle: String {
        switch self {
        case .codeNotFound: "Try again"
        case .inviteFull: "Enter another code"
        }
    }

    var badgeColor: Color {
        switch self {
        case .codeNotFound: Color(.accentSoft)
        case .inviteFull: Color(.error)
        }
    }

    var badgeIconColor: Color {
        switch self {
        case .codeNotFound: Color(.brand)
        case .inviteFull: Color(.onBrand)
        }
    }
}

struct InviteErrorView: View {
    let error: InviteError
    var onRetry: () -> Void
    var onDismiss: () -> Void

    var body: some View {
        PairingScaffold {
            Image(systemName: "exclamationmark")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(error.badgeIconColor)
                .frame(width: 56, height: 56)
                .background(error.badgeColor, in: .circle)
                .padding(.top, 28)
                .accessibilityHidden(true)

            PairingTitle(title: error.title, subtitle: error.message)
                .padding(.top, 28)

            VStack(spacing: 0) {
                ForEach(error.tips, id: \.text) { tip in
                    divider
                    tipRow(icon: tip.icon, text: tip.text)
                }
            }
            .padding(.top, 20)
        } actions: {
            PairingButton(title: error.retryTitle, action: onRetry)
            PairingButton(title: "Not now", kind: .secondary, action: onDismiss)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color(.field))
            .frame(height: 1)
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.label))
                .frame(width: 40, height: 40)
                .background(Color(.field), in: .circle)
                .accessibilityHidden(true)

            Text(text)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(ColorResource.label))

            Spacer(minLength: 0)
        }
        .frame(minHeight: 64)
    }
}

#Preview("Code not found") {
    InviteErrorView(error: .codeNotFound, onRetry: {}, onDismiss: {})
        .background(Color(.background))
}

#Preview("Invite full") {
    InviteErrorView(error: .inviteFull, onRetry: {}, onDismiss: {})
        .background(Color(.background))
}
