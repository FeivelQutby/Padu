//
//  ReceiptParser.swift
//  Padu
//

import Foundation

// Tahap 2 OCR: cari arti dari baris-baris teks hasil ReceiptTextReader.
// Murni hitungan tanpa Vision dan UI, supaya gampang dites dengan teks buatan.
enum ReceiptParser {
    // Kata di dekat angka yang menandakan itu nominal yang dibayar
    static let amountLabels = ["total", "nominal", "jumlah", "amount", "bayar", "pembayaran"]
    // Kata di dekat angka yang menandakan itu BUKAN nominal yang dibayar
    static let otherLabels = ["saldo", "biaya", "admin", "fee", "diskon", "cashback", "poin", "limit"]

    // MARK: - Nominal

    static func amount(in lines: [ReceiptLine]) -> Int? {
        var best: (value: Int, score: Int, height: CGFloat)?

        for (index, line) in lines.enumerated() {
            let label = nearbyText(for: index, in: lines).lowercased()
            let hasAmountLabel = amountLabels.contains(where: { label.contains($0) })
            let hasOtherLabel = otherLabels.contains(where: { label.contains($0) })

            let withCurrency = rupiahValues(in: line.text).map { (value: $0, hasCurrency: true) }
            // Angka tanpa "Rp" cuma dipakai kalau jelas ada label nominal di dekatnya,
            // supaya nomor referensi atau nomor rekening nggak ikut terpilih
            let withoutCurrency = hasAmountLabel && !hasOtherLabel
                ? bareValues(in: line.text).map { (value: $0, hasCurrency: false) }
                : []

            for (value, hasCurrency) in withCurrency + withoutCurrency where value > 0 {
                var score = 0
                if hasAmountLabel { score += 2 }
                if hasOtherLabel { score -= 3 }
                // Kalau sama-sama dekat label, yang pakai "Rp" lebih meyakinkan
                if hasCurrency { score += 1 }

                // Nilai sama: pilih yang tulisannya paling besar.
                // Layar "berhasil" biasanya menampilkan nominal dengan huruf paling besar
                let isBetter = best.map {
                    score > $0.score || (score == $0.score && line.box.height > $0.height)
                } ?? true
                if isBetter {
                    best = (value: value, score: score, height: line.box.height)
                }
            }
        }
        return best?.value
    }

    // Semua angka rupiah dalam satu baris, misalnya "Rp 85.000" atau "IDR 85,000.00"
    static func rupiahValues(in text: String) -> [Int] {
        text.matches(of: #/(?i)(?:rp|idr)\s*\.?\s*(\d[\d.,]*)/#)
            .compactMap { number(from: String($0.output.1)) }
    }

    // Angka berformat ribuan tanpa "Rp", misalnya "85.000" atau "1,240,000.00".
    // Harus ada pemisah ribuan, jadi "2611281215" (nomor referensi) atau "12.15" (jam) nggak ikut
    static func bareValues(in text: String) -> [Int] {
        text.replacing(#/(?i)(?:rp|idr)\s*\.?\s*\d[\d.,]*/#, with: " ")
            .matches(of: #/\b(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{1,2})?)\b/#)
            .compactMap { number(from: String($0.output.1)) }
    }

    // "85.000" -> 85000, "85.000,00" -> 85000, "85,000.00" -> 85000
    static func number(from raw: String) -> Int? {
        var digits = raw
        // Titik atau koma di ujung, misalnya "50.000."
        while let last = digits.last, !last.isNumber {
            digits.removeLast()
        }
        // 1-2 angka setelah pemisah terakhir itu sen, dibuang.
        // 3 angka berarti pemisah ribuan, jadi dibiarkan
        if let separator = digits.lastIndex(where: { $0 == "." || $0 == "," }) {
            let decimals = digits.distance(from: separator, to: digits.endIndex) - 1
            if (1...2).contains(decimals) {
                digits = String(digits[..<separator])
            }
        }
        return Int(digits.filter(\.isNumber))
    }

    // MARK: - Tanggal

    // Nama bulan Indonesia dan Inggris, lengkap dan singkat
    static let months: [String: Int] = [
        "jan": 1, "januari": 1, "january": 1,
        "feb": 2, "februari": 2, "february": 2,
        "mar": 3, "maret": 3, "march": 3,
        "apr": 4, "april": 4,
        "mei": 5, "may": 5,
        "jun": 6, "juni": 6, "june": 6,
        "jul": 7, "juli": 7, "july": 7,
        "agu": 8, "agt": 8, "ags": 8, "agustus": 8, "aug": 8, "august": 8,
        "sep": 9, "sept": 9, "september": 9,
        "okt": 10, "oktober": 10, "oct": 10, "october": 10,
        "nov": 11, "november": 11,
        "des": 12, "desember": 12, "dec": 12, "december": 12
    ]

    // Tanggal transaksi. Baris yang tanggalnya ditemani jam lebih dipercaya
    static func date(in lines: [ReceiptLine], calendar: Calendar = .current, now: Date = .now) -> Date? {
        var firstWithoutTime: Date?

        for (index, line) in lines.enumerated() {
            guard let found = dayMonthYear(in: line.text) else { continue }

            // Jam dicari di baris yang sama dulu (tanpa bagian tanggalnya), lalu baris atas dan bawah
            let rest = line.text.replacingOccurrences(of: found.text, with: " ")
            let clock = time(in: rest, strict: false)
                ?? (index + 1 < lines.count ? time(in: lines[index + 1].text, strict: true) : nil)
                ?? (index > 0 ? time(in: lines[index - 1].text, strict: true) : nil)

            var parts = DateComponents(year: found.year, month: found.month, day: found.day)
            parts.hour = clock?.hour ?? 0
            parts.minute = clock?.minute ?? 0

            // Tanggal mustahil (31 Februari) atau jauh di masa depan berarti salah baca
            guard let date = calendar.date(from: parts),
                  calendar.component(.day, from: date) == found.day,
                  date < now.addingTimeInterval(24 * 60 * 60) else { continue }

            if clock != nil { return date }
            firstWithoutTime = firstWithoutTime ?? date
        }
        return firstWithoutTime
    }

    // "28 Nov 2026", "28 November 2026", "28/11/2026", "28-11-26", "2026-11-28"
    static func dayMonthYear(in text: String) -> (day: Int, month: Int, year: Int, text: String)? {
        if let match = text.firstMatch(of: #/(?i)\b(\d{1,2})\s+([a-z]{3,9})\.?\s+(\d{4})\b/#),
           let day = Int(match.output.1),
           let month = months[match.output.2.lowercased()],
           let year = Int(match.output.3) {
            return valid(day, month, year, String(match.output.0))
        }
        if let match = text.firstMatch(of: #/\b(\d{4})-(\d{1,2})-(\d{1,2})\b/#),
           let year = Int(match.output.1), let month = Int(match.output.2), let day = Int(match.output.3) {
            return valid(day, month, year, String(match.output.0))
        }
        // Di Indonesia urutannya hari/bulan/tahun
        if let match = text.firstMatch(of: #/\b(\d{1,2})[-/.](\d{1,2})[-/.](\d{2}|\d{4})\b/#),
           let day = Int(match.output.1), let month = Int(match.output.2), let year = Int(match.output.3) {
            return valid(day, month, year < 100 ? 2000 + year : year, String(match.output.0))
        }
        return nil
    }

    private static func valid(_ day: Int, _ month: Int, _ year: Int, _ text: String)
        -> (day: Int, month: Int, year: Int, text: String)? {
        guard (1...31).contains(day), (1...12).contains(month), (2000...2100).contains(year) else { return nil }
        return (day: day, month: month, year: year, text: text)
    }

    // "12:15", "12:15:30", "12.15 WIB". Di baris lain (strict) harus pakai titik dua atau zona waktu,
    // supaya angka biasa nggak dikira jam
    static func time(in text: String, strict: Bool) -> (hour: Int, minute: Int)? {
        let lower = text.lowercased()
        let hasZone = lower.contains("wib") || lower.contains("wita") || lower.contains("wit")

        for match in text.matches(of: #/\b(\d{1,2})([:.])(\d{2})(?:[:.]\d{2})?\b/#) {
            guard let hour = Int(match.output.1), let minute = Int(match.output.3),
                  hour < 24, minute < 60 else { continue }
            if strict && match.output.2 != ":" && !hasZone { continue }
            return (hour: hour, minute: minute)
        }
        return nil
    }

    // MARK: - Nama penerima

    // Label yang biasanya ada di depan atau di atas nama penerima. Yang panjang dicek duluan
    static let payeeLabels = [
        "nama penerima", "nama merchant", "pembayaran ke", "dibayar ke", "transfer ke",
        "penerima", "kepada", "tujuan", "merchant", "recipient", "pay to", "to", "ke"
    ]
    // Kata yang menandakan teks itu bukan nama orang atau toko
    static let notNameWords = [
        "berhasil", "sukses", "success", "pembayaran", "transfer", "rekening", "saldo",
        "nominal", "total", "biaya", "admin", "referensi", "ref", "transaksi", "status", "catatan"
    ]

    static func payee(in lines: [ReceiptLine]) -> String? {
        value(after: payeeLabels, in: lines, clean: cleanName)
    }

    // Rapikan calon nama. nil kalau ternyata bukan nama
    static func cleanName(_ text: String) -> String? {
        var name = text
            // Nomor rekening di belakang nama: "WARUNG BU TINI - 1234567890"
            .replacing(#/\s*[-|•]?\s*\d{6,}\s*$/#, with: "")
            // Kode QRIS di belakang nama merchant: "Kopi Kenangan QR BRI 11"
            .replacing(#/(?i)\s+QR(IS)?\b.*$/#, with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: " :-|•"))
        name = name.replacing(#/\s+/#, with: " ")

        let lower = name.lowercased()
        let letters = name.filter(\.isLetter).count
        let digits = name.filter(\.isNumber).count

        guard letters >= 2,
              digits <= letters,
              rupiahValues(in: name).isEmpty,
              dayMonthYear(in: name) == nil,
              !notNameWords.contains(where: { lower.split(separator: " ").contains(Substring($0)) })
        else { return nil }
        return name
    }

    // MARK: - Berita transfer

    static let messageLabels = ["berita", "keterangan", "catatan", "pesan", "deskripsi", "remark", "note"]

    // Pesan yang ditulis pengirim, misalnya "bayar kos desember"
    static func message(in lines: [ReceiptLine]) -> String? {
        value(after: messageLabels, in: lines) { text in
            let message = text.trimmingCharacters(in: CharacterSet(charactersIn: " :-"))
            guard message.filter(\.isLetter).count >= 2,
                  rupiahValues(in: message).isEmpty,
                  dayMonthYear(in: message) == nil else { return nil }
            return message
        }
    }

    // MARK: - Nilai setelah label

    // Cari baris label, lalu ambil nilainya dari salah satu tempat ini:
    // 1. Baris yang sama: "Penerima: Warung Bu Tini"
    // 2. Sebelah kanannya, sebaris: "Pembayaran ke" ... "Kopi Kenangan"
    // 3. Tepat di bawahnya: "Ke 1740888621" lalu "MUHAMMAD ATHALLAH"
    static func value(after labels: [String], in lines: [ReceiptLine],
                      clean: (String) -> String?) -> String? {
        for (index, line) in lines.enumerated() {
            guard let rest = afterLabel(line.text, labels: labels) else { continue }

            if let value = clean(rest) { return value }

            let right = lines.enumerated()
                .filter { $0.offset != index && isSameRow(line, $0.element) && $0.element.box.minX > line.box.minX }
                .sorted { $0.element.box.minX < $1.element.box.minX }
            for candidate in right {
                if let value = clean(candidate.element.text) { return value }
            }

            if index + 1 < lines.count, afterLabel(lines[index + 1].text, labels: labels) == nil,
               let value = clean(lines[index + 1].text) {
                return value
            }
        }
        return nil
    }

    // Kalau baris adalah label, kembalikan sisa teks setelah label (bisa kosong). Yang dihitung label:
    // - label utuh: "Pembayaran ke", "Penerima:"
    // - label dengan titik dua: "Penerima: Budi"
    // - label lalu nomor rekening: "Ke 1740888621" (namanya ada di baris bawah)
    // "Merchant PAN" bukan label: di layout dua kolom label itu satu potong teks
    static func afterLabel(_ text: String, labels: [String]) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let lower = trimmed.lowercased()
        for label in labels {
            if lower == label || lower == label + ":" {
                return ""
            }
            if lower.hasPrefix(label + ":") {
                return String(trimmed.dropFirst(label.count + 1))
            }
            if lower.hasPrefix(label + " ") {
                let rest = lower.dropFirst(label.count + 1)
                let isAccountNumber = rest.contains(where: \.isNumber)
                    && rest.allSatisfy { $0.isNumber || $0 == " " || $0 == "-" }
                if isAccountNumber { return "" }
            }
        }
        return nil
    }

    // MARK: - Teks di sekitar satu baris

    // Label sebuah angka bisa ada di baris itu sendiri ("Total Rp 85.000"),
    // di sebelah kirinya pada tinggi yang sama ("Total" ... "Rp 85.000"),
    // atau tepat di atasnya ("Nominal" lalu "Rp 85.000" di bawahnya)
    static func nearbyText(for index: Int, in lines: [ReceiptLine]) -> String {
        let line = lines[index]
        var parts = [line.text]

        parts += lines.enumerated()
            .filter { $0.offset != index && isSameRow(line, $0.element) }
            .map { $0.element.text }

        // Baris di atasnya dipakai hanya kalau bukan angka rupiah lain
        if index > 0 {
            let above = lines[index - 1]
            if !isSameRow(line, above) && rupiahValues(in: above.text).isEmpty {
                parts.append(above.text)
            }
        }
        return parts.joined(separator: " ")
    }

    // Dua potong teks sebaris kalau titik tengah salah satunya ada di dalam tinggi yang lain
    static func isSameRow(_ a: ReceiptLine, _ b: ReceiptLine) -> Bool {
        (a.box.minY...a.box.maxY).contains(b.box.midY)
            || (b.box.minY...b.box.maxY).contains(a.box.midY)
    }
}
