//
//  CategoryGuesser.swift
//  Padu
//

import Foundation

// Tebak kategori dari nama penerima dan berita transfer. Urutannya:
// 1. Riwayat: kategori yang terakhir dipilih user untuk penerima yang sama
// 2. Kata kunci di nama penerima (cocok untuk merchant: "Kopi Kenangan")
// 3. Kata kunci di berita transfer (cocok untuk transfer ke orang: "bayar kos")
// 4. nil: tetap pakai pilihan bawaan form
enum CategoryGuesser {
    static func guess(payee: String?, message: String?, history: [TransactionRecord]) -> ExpenseCategory? {
        // 1. Riwayat menang, karena itu pilihan user sendiri.
        // Kalau dulu user mengganti kategori Kopi Kenangan jadi Secondary, ke depannya ikut Secondary
        if let payee {
            let key = normalized(payee)
            if !key.isEmpty, let past = history
                .sorted(by: { $0.createdAt > $1.createdAt })
                .first(where: { !$0.isIncome && normalized($0.title) == key }) {
                return past.category
            }
        }

        // 2 dan 3. Nama orang ("Muhammad Athallah") nggak cocok kata kunci apa pun,
        // jadi untuk transfer yang menentukan biasanya berita transfernya
        return payee.flatMap(keywordCategory(in:)) ?? message.flatMap(keywordCategory(in:))
    }

    static func keywordCategory(in text: String) -> ExpenseCategory? {
        let key = normalized(text)
        let words = Set(key.split(separator: " ").map(String.init))
        for (category, list) in keywords {
            for keyword in list {
                // Satu kata dicocokkan per kata ("rs" nggak boleh cocok dengan "kursus"),
                // frasa dicocokkan sebagai potongan teks ("janji jiwa")
                let matches = keyword.contains(" ") ? key.contains(keyword) : words.contains(keyword)
                if matches { return category }
            }
        }
        return nil
    }

    // "KOPI KENANGAN - Sudirman!" -> "kopi kenangan sudirman"
    static func normalized(_ text: String) -> String {
        String(text.lowercased().map { $0.isLetter || $0.isNumber ? $0 : " " })
            .split(separator: " ")
            .joined(separator: " ")
    }

    // Tebakan awal. Silakan disesuaikan dengan arti tiap kategori di Padu.
    // Urutan dicek dari atas: kalau ada yang cocok di dua kategori, yang di atas menang
    static let keywords: [(ExpenseCategory, [String])] = [
        // Kebutuhan pokok: belanja harian, tagihan, bensin
        (.essential, [
            "indomaret", "alfamart", "alfamidi", "superindo", "hypermart", "lotte", "transmart",
            "hero", "giant", "pasar", "sayur", "beras", "pln", "listrik", "pdam", "telkom",
            "indihome", "pulsa", "bpjs", "pertamina", "spbu", "shell", "kos", "kost", "sewa",
            // Sering muncul di berita transfer
            "belanja", "bulanan", "cicilan", "kpr", "spp", "sekolah", "kuliah", "iuran", "air", "gas"
        ]),
        // Darurat: kesehatan dan perbaikan
        (.unexpected, [
            "rumah sakit", "rs", "klinik", "dokter", "apotek", "apotik", "kimia farma", "k24",
            "bengkel", "servis", "service", "obat", "berobat", "darurat"
        ]),
        // Keinginan: nongkrong, hiburan, langganan
        (.wants, [
            "kopi", "coffee", "cafe", "kafe", "starbucks", "kenangan", "janji jiwa", "fore",
            "tomoro", "chatime", "mixue", "boba", "bioskop", "cgv", "xxi", "cinema",
            "netflix", "spotify", "youtube", "steam", "game", "nonton", "jajan", "liburan", "hadiah"
        ]),
        // Pelengkap: makan di luar dan perawatan
        (.secondary, [
            "resto", "restoran", "restaurant", "warung", "bakso", "mie", "ayam", "sate",
            "padang", "mcd", "mcdonald", "kfc", "burger", "pizza", "laundry", "salon",
            "barbershop", "pangkas"
        ])
    ]
}
