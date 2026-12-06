//
//  InviteErrorView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// B5 dan B6 ada desainnya. Undangan sendiri, sudah paired, dan koneksi
// belum ada desainnya, jadi sementara pakai layout yang sama
enum InviteError: Equatable {
    case codeNotFound, inviteFull, ownInvite, alreadyPaired, connection, unknown

    init(_ error: any Error) {
        switch error as? PairingError {
        case .codeNotFound: self = .codeNotFound
        case .inviteFull: self = .inviteFull
        case .ownInvite: self = .ownInvite
        case .alreadyPaired: self = .alreadyPaired
        case .network: self = .connection
        default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .codeNotFound: "Code not found"
        case .inviteFull: "This invite is full"
        case .ownInvite: "This is your own code"
        case .alreadyPaired: "You're already paired"
        case .connection: "No connection"
        case .unknown: "Something went wrong"
        }
    }

    var message: String {
        switch self {
        case .codeNotFound: "Check the code with your partner and try again."
        case .inviteFull: "Two partners already use this invite. Ask your partner for a new one."
        case .ownInvite: "Send this code to your partner. Enter the code from their Padu instead."
        case .alreadyPaired: "Unpair in Manage first if you want to pair with someone else."
        case .connection: "Pairing needs the internet. Check your connection and try again."
        case .unknown: "We couldn't pair you right now. Please try again."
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
        case .ownInvite:
            [("person.2", "Your partner enters your code on their phone"),
             ("link", "Or enter the code your partner sent you")]
        case .alreadyPaired:
            [("sun.max", "Go to Manage to see your partner")]
        case .connection, .unknown:
            [("wifi", "Check Wi-Fi or mobile data"),
             ("arrow.clockwise", "Then try again")]
        }
    }

    var retryTitle: String {
        switch self {
        case .codeNotFound, .connection, .unknown: "Try again"
        case .inviteFull, .ownInvite: "Enter another code"
        case .alreadyPaired: "Back"
        }
    }

    var badgeColor: Color {
        switch self {
        case .codeNotFound, .ownInvite, .connection, .unknown: Color(.brandAccentSoft)
        case .inviteFull, .alreadyPaired: Color(.statusError)
        }
    }

    var badgeIconColor: Color {
        switch self {
        case .codeNotFound, .ownInvite, .connection, .unknown: Color(.brandPrimary)
        case .inviteFull, .alreadyPaired: Color(.textOnBrand)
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
            .fill(Color(.backgroundField))
            .frame(height: 1)
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .frame(width: 40, height: 40)
                .background(Color(.backgroundField), in: .circle)
                .accessibilityHidden(true)

            Text(text)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(ColorResource.textPrimary))

            Spacer(minLength: 0)
        }
        .frame(minHeight: 64)
    }
}

#Preview("Code not found") {
    InviteErrorView(error: .codeNotFound, onRetry: {}, onDismiss: {})
        .background(Color(.backgroundScreen))
}

#Preview("Invite full") {
    InviteErrorView(error: .inviteFull, onRetry: {}, onDismiss: {})
        .background(Color(.backgroundScreen))
}
