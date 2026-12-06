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

    var body: some View {
        Text(name.prefix(1))
            .font(.plusJakarta(size * 0.4, .bold))
            .foregroundStyle(role.color)
            .frame(width: size, height: size)
            .background(role.softColor, in: .circle)
            .overlay {
                Circle().strokeBorder(Color(.backgroundSurface), lineWidth: 2)
            }
            .accessibilityLabel(name)
    }
}
