//
//  TransactionRecord.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import Foundation

// Model saja. Format tampilan ada di Shared/TransactionRecord+Display.swift
// Namanya bukan "Transaction" karena bentrok dengan tipe bawaan SwiftUI
struct TransactionRecord: Identifiable, Codable {
    var id = UUID()
    var title: String
    // Minus berarti pengeluaran, plus berarti pemasukan
    var amount: Int
    var date: Date
    let person: String
    let role: PartnerRole
    var category = ExpenseCategory.essential
    var note = ""
    // false kalau fotonya sudah dihapus setelah recap
    var hasPhoto = true
    // true selama belum terkirim ke server (misalnya lagi offline)
    var isWaitingToSync = false
    // true selama baru tersimpan di HP dan belum dikirim app ke server (dari Share Extension)
    var isUploading = false
    // Buat ngurutin yang terbaru di atas
    var createdAt = Date.now
    // Akun yang mencatat. nil untuk catatan yang belum pernah dikirim ke server
    var authorId: String?

    var isIncome: Bool {
        amount > 0
    }
}
