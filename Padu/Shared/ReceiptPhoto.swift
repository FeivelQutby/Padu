//
//  ReceiptPhoto.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Kartu foto struk dengan keterangan di sampingnya
struct ReceiptPhotoCard: View {
    let message: String
    var image: UIImage?

    var body: some View {
        HStack(spacing: 16) {
            ReceiptThumbnail(image: image)
                .frame(width: 78, height: 170)
                .clipShape(.rect(cornerRadius: 4))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text("Receipt screenshot")
                    .font(.plusJakarta(17, .bold))
                Text(message)
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.labelSecondary))
            }
        }
        .foregroundStyle(Color(ColorResource.label))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Color(.surface), in: .rect(cornerRadius: 24))
    }
}

// Kalau belum ada fotonya, pakai image set "receiptSample" atau ikon
struct ReceiptThumbnail: View {
    var image: UIImage?
    var iconSize: CGFloat = 28

    var body: some View {
        if let image = image ?? UIImage(named: "receiptSample") {
            // Color.clear yang nentuin ukuran, jadi foto nggak mendorong layout
            Color.clear
                .overlay {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
        } else {
            Image(systemName: "receipt")
                .font(.system(size: iconSize))
                .foregroundStyle(Color(.labelSecondary))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.field))
        }
    }
}
