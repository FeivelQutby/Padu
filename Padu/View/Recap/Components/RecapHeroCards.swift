//
//  RecapHeroCards.swift
//  Padu
//

import SwiftUI

// Kartu hijau "Total expenses" di atas Recap (desain 02 Recap)
struct RecapExpensesCard: View {
    let recap: MonthlyRecap

    private var monthTitle: String {
        recap.month.formatted(.dateTime.month(.abbreviated).year().locale(TransactionRecord.dateLocale)).uppercased()
    }

    private var previousMonthName: String {
        let previous = Calendar.current.date(byAdding: .month, value: -1, to: recap.month) ?? recap.month
        return previous.formatted(.dateTime.month(.wide).locale(TransactionRecord.dateLocale))
    }

    // Contoh: "Spending is down 12% from October, but 57% of your income is already gone."
    private var summary: String {
        guard let percent = recap.percentOfIncomeSpent else {
            return "Add your incomes in Manage to compare."
        }
        let income = recap.remaining >= 0
            ? "\(percent)% of your income is already gone."
            : "you're \(TransactionRecord.rupiah(-recap.remaining)) over your income."

        guard let change = recap.changeFromPrevious, change != 0 else {
            return income.prefix(1).uppercased() + income.dropFirst()
        }
        let direction = change < 0 ? "down" : "up"
        let joiner = change < 0 ? "but" : "and"
        return "Spending is \(direction) \(abs(change))% from \(previousMonthName), \(joiner) \(income)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("TOTAL EXPENSES · \(monthTitle)")
                .font(.plusJakarta(12, .medium))
                .foregroundStyle(.white.opacity(0.92))

            // Angkanya memudar di ujung kiri dan kanan, sama kayak di Home
            Text(TransactionRecord.rupiah(recap.total))
                .font(.plusJakarta(44))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white.opacity(0.6), .white, .white, .white.opacity(0.55)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .padding(.top, 8)

            Text(summary)
                .font(.plusJakarta(15))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)

            HStack(spacing: 14) {
                stat(title: "Total spent", amount: recap.total,
                     badge: recap.percentOfIncomeSpent.map { ("arrow.up.right", $0) })

                if recap.percentOfIncomeSpent != nil {
                    stat(title: recap.remaining >= 0 ? "Remaining" : "Over", amount: abs(recap.remaining),
                         badge: recap.changeFromPrevious.flatMap { change in
                             change == 0 ? nil : (change < 0 ? "arrow.down.right" : "arrow.up.right", abs(change))
                         })
                }
            }
            .padding(.top, 18)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            LinearGradient(colors: [Color(.brandPrimary), Color(.brandPrimaryEnd)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        .clipShape(.rect(cornerRadius: 28))
    }

    private func stat(title: String, amount: Int, badge: (icon: String, percent: Int)?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.plusJakarta(13))
                    .lineLimit(1)

                if let badge {
                    HStack(spacing: 3) {
                        Image(systemName: badge.icon)
                            .font(.system(size: 9, weight: .bold))
                        Text("\(badge.percent)%")
                            .font(.plusJakarta(11, .medium))
                    }
                    .foregroundStyle(Color(.brandPrimary))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(.white.opacity(0.75), in: .capsule)
                    .fixedSize()
                }
            }

            Text(TransactionRecord.rupiah(amount))
                .font(.plusJakarta(17, .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.12), in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.12))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    RecapExpensesCard(recap: MonthlyRecap(records: TransactionRecord.samples, month: .now, combinedIncome: 15_000_000))
        .padding()
}
