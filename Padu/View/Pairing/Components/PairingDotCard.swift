//
//  PairingDotCard.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Kartu titik-titik: titiknya membesar kalau dekat avatar
struct PairingDotCard: View {
    let userName: String
    let partnerName: String
    // true: avatar saling menempel dengan ikon link di tengah
    var isLinked = false

    // Posisi avatar relatif terhadap lebar kartu
    private var avatarX: [CGFloat] {
        isLinked ? [0.42, 0.58] : [0.3, 0.7]
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                dots
                    .accessibilityHidden(true)

                PartnerAvatar(name: userName, role: .husband, size: 74)
                    .position(x: size.width * avatarX[0], y: size.height / 2)
                PartnerAvatar(name: partnerName, role: .wife, size: 74)
                    .position(x: size.width * avatarX[1], y: size.height / 2)

                if isLinked {
                    Image(systemName: "link")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(.brandPrimary))
                        .frame(width: 34, height: 34)
                        .background(Color(.brandAccentSoft), in: .circle)
                        .position(x: size.width / 2, y: size.height / 2)
                        .accessibilityHidden(true)
                }
            }
        }
        .frame(height: 232)
        .background(Color(.backgroundField))
        .clipShape(.rect(cornerRadius: 28))
    }

    private var dots: some View {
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
                    context.fill(Path(ellipseIn: dot), with: .color(Color(.brandPrimary)))
                }
            }
        }
    }
}

#Preview {
    PairingDotCard(userName: "Dimas", partnerName: "Sari", isLinked: true)
        .padding()
}
