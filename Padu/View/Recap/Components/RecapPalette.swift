//
//  RecapPalette.swift
//  Padu
//

import SwiftUI

// Warna khusus halaman Recap, diambil dari desain Figma (02 Recap).
// Warna kategori di sini lebih pekat dari chip kategori, supaya kelihatan di cincin titik.
enum RecapPalette {
    static func color(for category: ExpenseCategory) -> Color {
        switch category {
        case .essential: Color(red: 31 / 255, green: 63 / 255, blue: 29 / 255)
        case .secondary: Color(red: 111 / 255, green: 168 / 255, blue: 90 / 255)
        case .wants: Color(red: 232 / 255, green: 168 / 255, blue: 103 / 255)
        case .unexpected: Color(red: 227 / 255, green: 198 / 255, blue: 90 / 255)
        }
    }
}
