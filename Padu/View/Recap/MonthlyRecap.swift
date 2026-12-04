//
//  MonthlyRecap.swift
//  Padu
//

import Foundation

// Ringkasan satu bulan, dihitung dari catatan pengeluaran berdua.
// Murni hitungan tanpa UI, supaya gampang dites.
struct MonthlyRecap {
    struct CategoryTotal: Identifiable {
        let category: ExpenseCategory
        let amount: Int
        let percent: Int
        var id: ExpenseCategory { category }
    }

    struct PayerTotal: Identifiable {
        let role: PartnerRole
        let amount: Int
        let percent: Int
        var id: PartnerRole { role }
    }

    struct PayeeTotal: Identifiable {
        let key: String
        let title: String
        let amount: Int
        let count: Int
        var id: String { key }
    }

    /// Awal bulan yang diringkas
    let month: Date
    /// Pengeluaran bulan ini, terbaru di atas
    let expenses: [TransactionRecord]
    let total: Int
    let previousTotal: Int
    let combinedIncome: Int

    init(records: [TransactionRecord], month: Date, combinedIncome: Int, calendar: Calendar = .current) {
        let start = calendar.startOfMonth(for: month)
        let previous = calendar.date(byAdding: .month, value: -1, to: start) ?? start

        self.month = start
        self.combinedIncome = combinedIncome
        self.expenses = records
            .filter { !$0.isIncome && calendar.isDate($0.date, equalTo: start, toGranularity: .month) }
            .sorted { $0.date > $1.date }
        self.total = expenses.reduce(0) { $0 + abs($1.amount) }
        self.previousTotal = records
            .filter { !$0.isIncome && calendar.isDate($0.date, equalTo: previous, toGranularity: .month) }
            .reduce(0) { $0 + abs($1.amount) }
    }

    var isEmpty: Bool {
        expenses.isEmpty
    }

    // MARK: - Total vs income

    /// Persen income berdua yang sudah terpakai. nil kalau income belum diisi.
    var percentOfIncomeSpent: Int? {
        guard combinedIncome > 0 else { return nil }
        return Self.percent(total, of: combinedIncome)
    }

    /// Sisa income. Minus artinya pengeluaran melebihi income.
    var remaining: Int {
        combinedIncome - total
    }

    /// Perubahan dibanding bulan lalu dalam persen. Plus artinya lebih tinggi.
    var changeFromPrevious: Int? {
        guard previousTotal > 0 else { return nil }
        return Self.percent(total - previousTotal, of: previousTotal)
    }

    // MARK: - Per kategori, per orang, per tempat

    var categories: [CategoryTotal] {
        ExpenseCategory.allCases.map { category in
            let amount = expenses.filter { $0.category == category }.reduce(0) { $0 + abs($1.amount) }
            return CategoryTotal(category: category, amount: amount, percent: Self.percent(amount, of: total))
        }
    }

    var payers: [PayerTotal] {
        PartnerRole.allCases.map { role in
            let amount = expenses.filter { $0.role == role }.reduce(0) { $0 + abs($1.amount) }
            return PayerTotal(role: role, amount: amount, percent: Self.percent(amount, of: total))
        }
    }

    /// Tempat dengan total terbesar. Nama yang beda huruf besar kecilnya dianggap sama.
    func topPayees(limit: Int = 3) -> [PayeeTotal] {
        Dictionary(grouping: expenses, by: { Self.payeeKey($0.title) })
            .map { key, records in
                PayeeTotal(
                    key: key,
                    title: records.first?.title ?? key,
                    amount: records.reduce(0) { $0 + abs($1.amount) },
                    count: records.count
                )
            }
            .sorted { $0.amount == $1.amount ? $0.title < $1.title : $0.amount > $1.amount }
            .prefix(limit)
            .map { $0 }
    }

    static func payeeKey(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func percent(_ part: Int, of whole: Int) -> Int {
        guard whole != 0 else { return 0 }
        return Int((Double(part) / Double(whole) * 100).rounded())
    }
}

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        dateInterval(of: .month, for: date)?.start ?? startOfDay(for: date)
    }
}
