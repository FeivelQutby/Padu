//
//  PartnerStatusCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Kartu hijau paling atas: beda isi sebelum dan sesudah paired
struct PartnerStatusCard: View {
    let pairing: PairingStore
    var onInvite: () -> Void

    private var isPaired: Bool {
        pairing.isPaired
    }

    private var title: String {
        isPaired ? "\(pairing.userName) & \(pairing.partnerName)" : pairing.userName
    }

    private var roles: String {
        isPaired
            ? "\(pairing.userRole.title) and \(pairing.partnerRole.title.lowercased())"
            : pairing.userRole.title
    }

    private var message: String {
        guard isPaired else {
            return "Pair with your partner to start recording. You will see each other's records and income."
        }
        guard let date = pairing.pairedSince else {
            return "You are paired. Your records are visible to each other."
        }
        return "Paired since \(date.manageText). Your records are visible to each other."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                HStack(spacing: 8) {
                    PartnerAvatar(name: pairing.userName, role: pairing.userRole, size: 48, photoURL: pairing.userPhotoURL)
                    if isPaired {
                        PartnerAvatar(name: pairing.partnerName, role: pairing.partnerRole, size: 48)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.plusJakarta(19, .bold))
                        .foregroundStyle(Color(.textOnBrand))
                    Text(roles)
                        .font(.plusJakarta(13))
                        .foregroundStyle(Color(.textOnBrand).opacity(0.75))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)

                Spacer(minLength: 0)

                statusBadge
            }

            Text(message)
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textOnBrand).opacity(0.85))

            if !isPaired {
                Button(action: onInvite) {
                    Text("Invite partner")
                        .font(.plusJakarta(15, .bold))
                        .foregroundStyle(Color(.textOnBrand))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color(.brandPrimary), in: .capsule)
                        .overlay {
                            Capsule()
                                .strokeBorder(Color(.textOnBrand).opacity(0.1))
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background {
            ZStack {
                Color(.brandPrimary)
                // Semburat terang di kanan atas
                RadialGradient(
                    colors: [Color(.brandAccentSoft).opacity(0.35), .clear],
                    center: UnitPoint(x: 0.85, y: 0),
                    startRadius: 0,
                    endRadius: 220
                )
                LinearGradient(colors: [.clear, .black.opacity(0.2)], startPoint: .top, endPoint: .bottom)
            }
        }
        .clipShape(.rect(cornerRadius: 30))
    }

    private var statusBadge: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(Color(.brandAccentSoft))
                .frame(width: 7, height: 7)
            Text(isPaired ? "Paired" : "Not paired")
        }
        .font(.plusJakarta(11, .medium))
        .foregroundStyle(Color(.textOnBrand))
        .padding(.horizontal, 10)
        .frame(height: 22)
        .background(Color(.textOnBrand).opacity(0.2), in: .capsule)
        .fixedSize()
    }
}

extension Date {
    // Contoh: Nov 12, 2026
    var manageText: String {
        formatted(.dateTime.month(.abbreviated).day().year().locale(Locale(identifier: "en_US")))
    }
}

#Preview {
    PartnerStatusCard(pairing: PairingStore(), onInvite: {})
        .padding()
}
