//
//  PartnerAvatar.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Sementara pakai inisial, ganti dengan foto kalau sudah ada
struct PartnerAvatar: View {
    let name: String
    let role: PartnerRole
    let size: CGFloat
    /// Foto akun; kalau nil atau gagal dimuat, tampil inisial
    var photoURL: URL? = nil

    var body: some View {
        initial
            .frame(width: size, height: size)
            .background(role.softColor, in: .circle)
            .overlay {
                if let photoURL {
                    AsyncImage(url: photoURL) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        }
                    }
                    .clipShape(.circle)
                }
            }
            .overlay {
                Circle().strokeBorder(Color(.backgroundSurface), lineWidth: 1)
            }
            .accessibilityLabel(name)
    }

    private var initial: some View {
        Text(name.prefix(1))
            .font(.plusJakarta(size * 0.4, .bold))
            .foregroundStyle(role.color)
    }
}
