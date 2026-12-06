//
//  ReceiptCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Bukti pembayaran, atau keterangan kalau fotonya sudah dihapus
struct ReceiptCard: View {
    let record: TransactionRecord
    // Foto dari HP atau server. nil selama masih dimuat
    var image: UIImage?
    var onTap: () -> Void = {}

    var body: some View {
        if record.hasPhoto {
            photo
        } else {
            removed
        }
    }

    // Tap foto untuk lihat layar penuh (desain 10)
    private var photo: some View {
        Button(action: onTap) {
            ReceiptPhotoCard(message: "\(record.person) shared this on \(sharedOn).", image: image)
        }
        .buttonStyle(.plain)
        .disabled(image == nil)
        .accessibilityHint("Shows the receipt full screen")
    }

    private var removed: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Photo removed")
                .font(.plusJakarta(17, .bold))
            Text("Photos are removed after the next month's recap. The amount, payee and note stay.")
                .font(.plusJakarta(14))
                .foregroundStyle(Color(.textSecondary))
        }
        .foregroundStyle(Color(ColorResource.textPrimary))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(Color(.backgroundSurface), in: .rect(cornerRadius: 24))
    }

    private var sharedOn: String {
        let locale = TransactionRecord.dateLocale
        let day = record.date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US")))
        let time = record.date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(locale))
        return "\(day), \(time)"
    }
}

#Preview {
    VStack {
        ReceiptCard(record: TransactionRecord.samples[0])
        ReceiptCard(record: TransactionRecord.samples[2])
    }
    .padding()
    .background(Color(.backgroundScreen))
}
