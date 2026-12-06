//
//  RegisterComponents.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Judul dan subjudul yang polanya sama di semua langkah register
struct RegisterHeader: View {
    let title: Text
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            title
                .font(.plusJakarta(30))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .accessibilityAddTraits(.isHeader)

            Text(subtitle)
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    // Kartu putih transparan seperti di desain
    func registerCard() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background {
                // Shadow ditaruh di latarnya saja supaya isi kartu nggak ikut berbayang
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.backgroundSurface).opacity(0.55))
                    .shadow(color: .black.opacity(0.06), radius: 12, y: 6)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(Color(.backgroundSurface).opacity(0.8))
            }
    }
}
