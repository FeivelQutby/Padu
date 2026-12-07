//
//  TransactionHeader.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct TransactionHeader: View {
    let totalSpent: String
    let trend: String
    let userName: String
    var userRole = PartnerRole.husband
    var userPhotoURL: URL?
    /// Belum ada pengeluaran: ganti pil tren dengan ajakan mencatat yang pertama
    var isEmpty = false
    /// Bank dan e-wallet yang dipilih waktu register
    var banks: [Bank] = []

    var body: some View {
        VStack(spacing: 0) {
            Text("Spent this month")
                .font(.plusJakarta(16))
                .foregroundStyle(Color(.textOnBrand).opacity(0.85))
                .padding(.top, 124)

            // Angkanya memudar di ujung kiri dan kanan
            Text(totalSpent)
                .font(.plusJakarta(64))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(.textOnBrand).opacity(0.65), Color(.textOnBrand), Color(.textOnBrand), Color(.textOnBrand).opacity(0.55)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .padding(.top, 6)
                .padding(.horizontal, 40)

            if isEmpty {
                Text("Your first receipt is one tap away")
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.textOnBrand).opacity(0.85))
                    .padding(.top, 14)
            } else {
                trendPill
                    .padding(.top, 2)
            }

            Spacer(minLength: 0)

            BankCardStack(banks: banks)
        }
        .heroStyle(height: 463)
        .overlay(alignment: .topTrailing) {
            // Sementara inisial, ganti kalau foto profil sudah ada
            PartnerAvatar(name: userName, role: userRole, size: 53, photoURL: userPhotoURL)
                .padding(.top, 64)
                .padding(.trailing, 16)
        }
    }

    private var trendPill: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.up.right")
            Text(trend)
        }
        .font(.plusJakarta(14))
        .foregroundStyle(Color(.textOnBrand).opacity(0.9))
        .padding(.horizontal, 20)
        .frame(height: 35)
        .background(Color(.textOnBrand).opacity(0.08), in: .capsule)
        .overlay {
            Capsule()
                .strokeBorder(Color(.brandPrimary).opacity(0.8))
        }
        .accessibilityElement(children: .combine)
    }
}

extension View {
    // Latar hijau bertitik dengan sudut bawah membulat, dipakai semua hero di Home
    func heroStyle(height: CGFloat) -> some View {
        self
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background {
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(.brandPrimary),
                            Color(.brandPrimary).mix(with: Color(.brandAccentSoft), by: 0.45),
                            Color(.brandAccentSoft)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    DotPattern()
                }
            }
            .clipShape(.rect(bottomLeadingRadius: 40, bottomTrailingRadius: 40))
            // Sambungan warna ke atas supaya nggak ada celah waktu layar ditarik ke bawah
            .background(alignment: .top) {
                Color(.brandPrimary)
                    .frame(height: 600)
                    .offset(y: -600)
            }
    }
}

#Preview {
    TransactionHeader(totalSpent: "Rp520.000", trend: "57% this month", userName: "Dimas")
}
