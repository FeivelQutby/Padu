//
//  RecapData.swift
//  Padu
//

import SwiftUI

struct RecapShare: Identifiable {
    let name: String
    let role: PartnerRole
    let amount: Int

    var id: String { name }
}

struct PayeeTotal: Identifiable {
    let name: String
    let amount: Int
    let count: Int

    var id: String { name }
}

// Ringkasan satu bulan, semuanya dihitung dari daftar transaksi
struct MonthlyRecap {
    let month: Date
    let expenses: [TransactionRecord]
    let incomes: [RecapShare]

    init(month: Date, records: [TransactionRecord], incomes: [RecapShare]) {
        self.month = month
        self.expenses = records
            .filter { !$0.isIncome && Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }
            .sorted { $0.date > $1.date }
        self.incomes = incomes
    }

    var isEmpty: Bool { expenses.isEmpty }
    var total: Int { expenses.reduce(0) { $0 - $1.amount } }
    var combinedIncome: Int { incomes.reduce(0) { $0 + $1.amount } }

    func total(of category: ExpenseCategory) -> Int {
        expenses.filter { $0.category == category }.reduce(0) { $0 - $1.amount }
    }

    var paidBy: [RecapShare] {
        incomes.map { person in
            let paid = expenses.filter { $0.person == person.name }.reduce(0) { $0 - $1.amount }
            return RecapShare(name: person.name, role: person.role, amount: paid)
        }
    }

    var topPayees: [PayeeTotal] {
        Dictionary(grouping: expenses, by: \.title)
            .map { name, records in
                PayeeTotal(name: name, amount: records.reduce(0) { $0 - $1.amount }, count: records.count)
            }
            .sorted { ($0.amount, $1.name) > ($1.amount, $0.name) }
            .prefix(3)
            .map { $0 }
    }

    static func share(_ amount: Int, of total: Int) -> Double {
        total > 0 ? Double(amount) / Double(total) : 0
    }

    static func percent(_ amount: Int, of total: Int) -> Int {
        Int((share(amount, of: total) * 100).rounded())
    }
}

extension Date {
    // Pakai en_US supaya September disingkat "Sep"
    func monthText(_ style: Date.FormatStyle.Symbol.Month) -> String {
        formatted(.dateTime.month(style).locale(Locale(identifier: "en_US")))
    }

    var yearText: String {
        String(Calendar.current.component(.year, from: self))
    }

    func addingMonths(_ value: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: value, to: self) ?? self
    }

    var startOfMonth: Date {
        Calendar.current.dateInterval(of: .month, for: self)?.start ?? self
    }
}

// MARK: - Data contoh

// Bulan ini dan bulan lalu ada isinya, bulan sebelumnya sengaja kosong
enum RecapSample {
    static let incomes = [
        RecapShare(name: "Dimas", role: .husband, amount: 9_000_000),
        RecapShare(name: "Sari", role: .wife, amount: 6_000_000)
    ]

    static var records: [TransactionRecord] {
        let thisMonth = Date.now.startOfMonth
        return make(thisMonth, [
            ("PLN", 850_000, .essential, 0),
            ("Indomaret", 500_000, .essential, 1),
            ("Indomaret", 450_000, .essential, 0),
            ("Indomaret", 300_000, .essential, 1),
            ("Kos Melati", 800_000, .essential, 0),
            ("Pertamina", 700_000, .essential, 0),
            ("PDAM", 660_000, .essential, 0),
            ("Warung Contoh", 400_000, .secondary, 0),
            ("Warung Contoh", 330_000, .secondary, 1),
            ("Warung Contoh", 250_000, .secondary, 0),
            ("Guardian", 724_000, .secondary, 1),
            ("Uniqlo", 804_000, .wants, 1),
            ("Shopee", 650_000, .wants, 0),
            ("Cinema XXI", 250_000, .wants, 1),
            ("Apotek Sehat", 500_000, .unexpected, 1),
            ("Bengkel Jaya", 352_000, .unexpected, 0)
        ], lastDay: Calendar.current.component(.day, from: .now))
        + make(thisMonth.addingMonths(-1), [
            ("Kos Melati", 3_000_000, .essential, 0),
            ("Indomaret", 1_800_000, .essential, 1),
            ("Shopee", 1_650_000, .secondary, 0),
            ("Uniqlo", 1_732_000, .wants, 1),
            ("Bengkel Jaya", 1_500_000, .unexpected, 0)
        ], lastDay: 28)
    }

    private static func make(
        _ month: Date,
        _ items: [(String, Int, ExpenseCategory, Int)],
        lastDay: Int
    ) -> [TransactionRecord] {
        items.enumerated().map { index, item in
            let (title, amount, category, payer) = item
            var parts = Calendar.current.dateComponents([.year, .month], from: month)
            parts.day = lastDay - index % lastDay
            parts.hour = 9 + index % 10
            parts.minute = (index * 7) % 60
            let date = Calendar.current.date(from: parts) ?? month

            return TransactionRecord(
                title: title, amount: -amount, date: date,
                person: incomes[payer].name, role: incomes[payer].role,
                category: category, hasPhoto: false,
                recordedAt: date.formatted(.dateTime.month(.abbreviated).day().hour().minute()
                    .locale(TransactionRecord.dateLocale)),
                createdAt: date
            )
        }
    }
}
