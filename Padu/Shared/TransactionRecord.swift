//
//  TransactionRecord.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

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

    // Kapan dicatat, contoh: 28 Nov, 10:22
    var recordedAt: String {
        createdAt.formatted(.dateTime.day().month(.abbreviated)
            .hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(Self.dateLocale))
    }

    var isIncome: Bool {
        amount > 0
    }

    var amountText: String {
        (isIncome ? "+" : "-") + Self.rupiah(abs(amount))
    }

    var shortDate: String {
        let time = date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
            .locale(Self.dateLocale))
        if Calendar.current.isDateInToday(date) { return "Today, \(time)" }
        let day = date.formatted(.dateTime.month(.abbreviated).day().locale(Self.dateLocale))
        return "\(day), \(time)"
    }

    // Di baris list: jamnya kalau hari ini, selain itu tanggalnya (jam lengkap ada di halaman detail)
    var rowTime: String {
        if Calendar.current.isDateInToday(date) {
            return date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
                .locale(Self.dateLocale))
        }
        return date.formatted(.dateTime.month(.abbreviated).day().locale(Self.dateLocale))
    }

    var tag: String {
        if isUploading { return "Uploading" }
        if isWaitingToSync { return "Waiting to sync" }
        return isIncome ? "Income" : category.rawValue
    }

    static let dateLocale = Locale(identifier: "en_GB")

    static func rupiah(_ value: Int) -> String {
        "Rp" + value.formatted(.number.locale(Locale(identifier: "id_ID")))
    }

    private static func day(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day,
                                                   hour: hour, minute: minute)) ?? .now
    }

    private static func today(_ hour: Int, _ minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    // Data contoh, cuma buat Preview
    static let samples: [TransactionRecord] = [
        TransactionRecord(title: "Warung Contoh", amount: -85_000, date: today(12, 15),
                          person: "Dimas", role: .husband, note: "Lunch together",
                          isWaitingToSync: true),
        TransactionRecord(title: "Salary", amount: 6_000_000, date: today(8, 15),
                          person: "Sari", role: .wife),
        TransactionRecord(title: "Indomaret", amount: -142_500, date: day(11, 28, 10, 22),
                          person: "Sari", role: .wife, note: "Weekly groceries", hasPhoto: false),
        TransactionRecord(title: "Electricity", amount: -450_000, date: day(11, 27, 16, 5),
                          person: "Dimas", role: .husband, hasPhoto: false)
    ]
}
