//
//  ReceiptTextReader.swift
//  Padu
//

import UIKit
import Vision

// Satu baris hasil OCR beserta letaknya di gambar
struct ReceiptLine: Sendable {
    let text: String
    // Skala 0...1 dari ukuran gambar. Aturan Vision: titik (0, 0) ada di KIRI BAWAH,
    // jadi makin besar y, makin ke atas letaknya di layar
    let box: CGRect
}

// Tahap 1 OCR: ubah gambar jadi baris-baris teks. Belum tahu artinya.
// Ada di folder Shared supaya bisa dipakai app dan Share Extension.
enum ReceiptTextReader {
    static func lines(in image: UIImage) async throws -> [ReceiptLine] {
        // Vision butuh data pixel mentahnya, bukan bungkus UIImage
        guard let cgImage = image.cgImage else { return [] }

        var request = RecognizeTextRequest()
        // Teks di bukti bayar kecil dan banyak angka, jadi pilih yang akurat
        request.recognitionLevel = .accurate
        // Jangan "dibetulkan" ke kata di kamus: bisa merusak angka dan nama toko
        request.usesLanguageCorrection = false

        let observations = try await request.perform(on: cgImage)

        // Satu observation kira-kira satu potong teks. Ambil tebakan terbaiknya saja
        let lines = observations.compactMap { observation -> ReceiptLine? in
            guard let text = observation.topCandidates(1).first?.string else { return nil }
            return ReceiptLine(text: text, box: observation.boundingBox.cgRect)
        }

        // Urutan dari Vision nggak dijamin, jadi diurutkan sendiri dari atas ke bawah
        return lines.sorted { $0.box.midY > $1.box.midY }
    }
}
