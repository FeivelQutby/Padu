//
//  PairedView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Muncul otomatis begitu partner accept, di layar mana pun user berada
struct PairedView: View {
    let pairing: PairingStore
    var onGoHome: () -> Void

    var body: some View {
        PairingScaffold {
            hero

            PairingTitle(
                title: "You and \(pairing.pairedWithName) are paired",
                subtitle: "Your records are now visible to each other."
            )
            .padding(.top, 20)
        } actions: {
            PairingButton(title: "Go to Home", action: onGoHome)
        }
        .background {
            LinearGradient(
                colors: [Color(.backgroundScreen), Color(.brandAccentSoft)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    // Kartu titik-titik dengan dua avatar yang saling tumpang tindih
    private var hero: some View {
        ZStack {
            PairedDotPattern()
                .fill(Color(.brandPrimary))

            ZStack {
                HStack(spacing: -14) {
                    avatar(name: pairing.userName, role: pairing.userRole, photoURL: pairing.userPhotoURL)
                    avatar(name: pairing.partnerName, role: pairing.partnerRole)
                }

                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(.brandPrimary))
                    .frame(width: 28, height: 28)
                    .background(Color(.brandAccent), in: .circle)
                    .overlay { Circle().strokeBorder(Color(.backgroundSurface), lineWidth: 2) }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .background(Color(.backgroundField), in: .rect(cornerRadius: 28))
        .clipShape(.rect(cornerRadius: 28))
        .accessibilityHidden(true)
    }

    private func avatar(name: String, role: PartnerRole, photoURL: URL? = nil) -> some View {
        PartnerAvatar(name: name, role: role, size: 84, photoURL: photoURL)
            .overlay { Circle().strokeBorder(Color(.backgroundSurface), lineWidth: 3) }
    }
}

// Titik yang mengecil ke arah tepi, kayak di desain
private struct PairedDotPattern: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step: CGFloat = 24
        let columns = Int(rect.width / step)
        let rows = Int(rect.height / step)
        let xInset = (rect.width - CGFloat(columns - 1) * step) / 2
        let yInset = (rect.height - CGFloat(rows - 1) * step) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxDistance = hypot(rect.width, rect.height) / 2

        for row in 0..<rows {
            for column in 0..<columns {
                let point = CGPoint(x: xInset + CGFloat(column) * step, y: yInset + CGFloat(row) * step)
                let distance = hypot(point.x - center.x, point.y - center.y) / maxDistance
                // Ukuran bergelombang supaya terlihat hidup, makin jauh makin kecil
                let wave = 0.5 + 0.5 * sin(Double(column) * 0.9 + Double(row) * 0.7)
                let radius = (1.5 + 2.5 * CGFloat(wave)) * (1 - 0.5 * distance)
                path.addEllipse(in: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
            }
        }
        return path
    }
}

#Preview {
    PairedView(pairing: PairingStore(), onGoHome: {})
}
