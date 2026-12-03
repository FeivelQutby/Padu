//
//  WaitingPartnerView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct WaitingPartnerView: View {
    let userName: String
    let partnerName: String
    var onClose: () -> Void
    var onResend: () -> Void

    var body: some View {
        PairingScaffold(onClose: onClose) {
            PairingDotCard(userName: userName, partnerName: partnerName)

            PairingTitle(
                title: "Waiting for \(partnerName)…",
                subtitle: "We will let you know when your partner accepts. You can close this screen."
            )
            .padding(.top, 28)
        } actions: {
            PairingButton(title: "Done", action: onClose)
            PairingButton(title: "Resend invite", kind: .secondary, action: onResend)
        }
    }
}

// Kartu titik-titik: titiknya membesar kalau dekat avatar
private struct PairingDotCard: View {
    let userName: String
    let partnerName: String

    // Posisi avatar relatif terhadap lebar kartu
    private let avatarX: [CGFloat] = [0.3, 0.7]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                Canvas { context, canvas in
                    let columns = 16
                    let rows = 11
                    let stepX = canvas.width / CGFloat(columns)
                    let stepY = canvas.height / CGFloat(rows)

                    for column in 0..<columns {
                        for row in 0..<rows {
                            let point = CGPoint(
                                x: (CGFloat(column) + 0.5) * stepX,
                                y: (CGFloat(row) + 0.5) * stepY
                            )
                            let distance = avatarX
                                .map { hypot(point.x - canvas.width * $0, point.y - canvas.height / 2) }
                                .min() ?? 0
                            let closeness = max(0, 1 - distance / 130)
                            let diameter = 2.5 + 6 * closeness
                            let dot = CGRect(
                                x: point.x - diameter / 2,
                                y: point.y - diameter / 2,
                                width: diameter,
                                height: diameter
                            )
                            context.fill(Path(ellipseIn: dot), with: .color(Color(.brand)))
                        }
                    }
                }
                .accessibilityHidden(true)

                PartnerAvatar(name: userName, role: .husband, size: 72)
                    .position(x: size.width * avatarX[0], y: size.height / 2)
                PartnerAvatar(name: partnerName, role: .wife, size: 72)
                    .position(x: size.width * avatarX[1], y: size.height / 2)
            }
        }
        .frame(height: 230)
        .background(Color(.field))
        .clipShape(.rect(cornerRadius: 28))
    }
}

#Preview {
    WaitingPartnerView(userName: "Dimas", partnerName: "Sari", onClose: {}, onResend: {})
        .background(Color(.background))
}
