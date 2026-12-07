//
//  ManageComponents.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

extension View {
    // Kartu putih di layar Manage
    func manageCard() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(Color(.backgroundSurface), in: .rect(cornerRadius: 30))
    }
}

struct ManageCardTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.plusJakarta(16, .bold))
            .foregroundStyle(Color(ColorResource.textPrimary))
            .accessibilityAddTraits(.isHeader)
    }
}

// Ikon di dalam lingkaran, dipakai di beberapa baris Manage
struct ManageIcon: View {
    let name: String
    var size: CGFloat = 40
    var tint = Color(ColorResource.textPrimary)
    var background = Color(.categoryEssential)

    var body: some View {
        Image(systemName: name)
            .font(.system(size: size * 0.4, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(background, in: .circle)
            .accessibilityHidden(true)
    }
}
