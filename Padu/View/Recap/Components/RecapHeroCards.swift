//
//  RecapHeroCards.swift
//  Padu
//

import SwiftUI

// Kartu hijau "Total expenses" dan kartu ungu "Combined income" di atas Recap
struct RecapExpensesCard: View {
    let recap: MonthlyRecap

    private var monthTitle: String {
        recap.month.formatted(.dateTime.month(.abbreviated).year().locale(TransactionRecord.dateLocale)).uppercased()
    }

    private var summary: String {
        guard let percent = recap.percentOfIncomeSpent else {
            return "Add your incomes in Manage to compare."
        }
        if recap.remaining >= 0 {
            return "\(percent)% of combined income spent. \(TransactionRecord.rupiah(recap.remaining)) left."
        }
        return "\(percent)% of combined income spent. \(TransactionRecord.rupiah(-recap.remaining)) over."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("TOTAL EXPENSES · \(monthTitle)")
                    .font(.plusJakarta(11, .medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let change = recap.changeFromPrevious, change != 0 {
                    changePill(change)
                }
            }

            Text(TransactionRecord.rupiah(recap.total))
                .font(.plusJakarta(34, .bold))
                .tracking(-1)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            DotGrid(
                rows: 4,
                fraction: Double(recap.percentOfIncomeSpent ?? 0) / 100,
                filled: .white,
                empty: .white.opacity(0.15)
            )

            Text(summary)
                .font(.plusJakarta(13))
                .foregroundStyle(.white)
        }
        .recapHero(colors: RecapPalette.expensesGradient)
    }

    private func changePill(_ change: Int) -> some View {
        let previousMonth = Calendar.current.date(byAdding: .month, value: -1, to: recap.month) ?? recap.month
        let name = previousMonth.formatted(.dateTime.month(.abbreviated).locale(TransactionRecord.dateLocale))

        return HStack(spacing: 6) {
            Circle()
                .fill(RecapPalette.pillDot)
                .frame(width: 6, height: 6)
            Text("\(abs(change))% \(change < 0 ? "lower" : "higher") than \(name)")
                .font(.plusJakarta(11, .medium))
                .foregroundStyle(.white)
        }
        .padding(.leading, 10)
        .padding(.trailing, 12)
        .padding(.vertical, 5)
        .background(.white.opacity(0.25), in: .capsule)
        .fixedSize()
    }
}

struct RecapIncomeCard: View {
    let pairing: PairingStore

    private var total: Int {
        pairing.userIncome + pairing.partnerIncome
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("COMBINED INCOME")
                .font(.plusJakarta(11, .medium))
                .foregroundStyle(.white.opacity(0.92))

            Text(TransactionRecord.rupiah(total))
                .font(.plusJakarta(34, .bold))
                .tracking(-1)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            DotGrid(
                fraction: total > 0 ? Double(pairing.userIncome) / Double(total) : 0.5,
                filled: .white,
                empty: RecapPalette.incomePartnerDot
            )

            VStack(spacing: 8) {
                row(name: pairing.userName, amount: pairing.userIncome)
                row(name: pairing.partnerName, amount: pairing.partnerIncome)
            }
        }
        .recapHero(colors: RecapPalette.incomeGradient)
    }

    private func row(name: String, amount: Int) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(TransactionRecord.rupiah(amount))
        }
        .font(.plusJakarta(16, .semibold))
        .foregroundStyle(.white)
        .accessibilityElement(children: .combine)
    }
}

private extension View {
    // Gradasi dengan dua cahaya lembut di pojok, seperti di desain
    func recapHero(colors: [Color]) -> some View {
        self
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    RadialGradient(colors: [.white.opacity(0.18), .clear],
                                   center: UnitPoint(x: 0.95, y: 0), startRadius: 0, endRadius: 140)
                    RadialGradient(colors: [.white.opacity(0.12), .clear],
                                   center: UnitPoint(x: 0, y: 1.1), startRadius: 0, endRadius: 160)
                }
            }
            .clipShape(.rect(cornerRadius: 28))
    }
}
