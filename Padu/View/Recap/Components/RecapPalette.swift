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

    static func color(for role: PartnerRole) -> Color {
        switch role {
        case .husband: Color(red: 110 / 255, green: 147 / 255, blue: 218 / 255)
        case .wife: Color(red: 232 / 255, green: 168 / 255, blue: 103 / 255)
        }
    }

    static let expensesGradient = [
        Color(red: 63 / 255, green: 111 / 255, blue: 54 / 255),
        Color(red: 42 / 255, green: 80 / 255, blue: 40 / 255),
        Color(red: 22 / 255, green: 48 / 255, blue: 26 / 255)
    ]

    static let incomeGradient = [
        Color(red: 79 / 255, green: 85 / 255, blue: 176 / 255),
        Color(red: 58 / 255, green: 69 / 255, blue: 148 / 255),
        Color(red: 38 / 255, green: 52 / 255, blue: 110 / 255)
    ]

    /// Titik bagian partner di kartu income
    static let incomePartnerDot = Color(red: 1, green: 214 / 255, blue: 160 / 255)
    /// Titik kecil di pill "lower than"
    static let pillDot = Color(red: 142 / 255, green: 224 / 255, blue: 122 / 255)
}
