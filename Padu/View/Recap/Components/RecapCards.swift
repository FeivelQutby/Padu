//
//  RecapCards.swift
//  Padu
//

import SwiftUI

struct TotalExpensesCard: View {
    let recap: MonthlyRecap
    let previous: MonthlyRecap

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("TOTAL EXPENSES · \(recap.month.monthText(.abbreviated).uppercased()) \(recap.month.yearText)")
                    .font(.plusJakarta(11, .medium))
                    .opacity(0.85)
                Spacer(minLength: 8)
                if let comparison {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color(.accentSoft))
                            .frame(width: 8, height: 8)
                        Text(comparison)
                    }
                    .font(.plusJakarta(11, .medium))
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(Color(.onBrand).opacity(0.16), in: .capsule)
                }
            }

            RecapAmount(value: recap.total)

            DotBar(segments: [DotSegment(share: spentShare, color: Color(.onBrand))],
                   rest: Color(.onBrand).opacity(0.25), rows: 3)

            Text(summary)
                .font(.plusJakarta(13))
                .opacity(0.9)
        }
        .recapHero(base: Color(.brand), glow: Color(red: 0.45, green: 0.47, blue: 0.24))
    }

    private var spentShare: Double {
        MonthlyRecap.share(recap.total, of: recap.combinedIncome)
    }

    private var summary: String {
        let percent = MonthlyRecap.percent(recap.total, of: recap.combinedIncome)
        let left = recap.combinedIncome - recap.total
        let rest = left >= 0
            ? "\(TransactionRecord.rupiah(left)) left."
            : "\(TransactionRecord.rupiah(-left)) over."
        return "\(percent)% of combined income spent. \(rest)"
    }

    // nil kalau bulan lalu nggak ada datanya
    private var comparison: String? {
        guard !previous.isEmpty else { return nil }
        let change = MonthlyRecap.percent(recap.total - previous.total, of: previous.total)
        let month = previous.month.monthText(.abbreviated)
        if change == 0 { return "Same as \(month)" }
        return "\(abs(change))% \(change < 0 ? "lower" : "higher") than \(month)"
    }
}

struct CombinedIncomeCard: View {
    let recap: MonthlyRecap
    let previous: MonthlyRecap

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("COMBINED INCOME")
                .font(.plusJakarta(11, .medium))
                .opacity(0.85)

            RecapAmount(value: recap.combinedIncome)

            DotBar(segments: recap.incomes.map {
                DotSegment(share: MonthlyRecap.share($0.amount, of: recap.combinedIncome),
                           color: $0.role == .husband ? Color(.onBrand) : RecapColor.wife)
            })

            ForEach(recap.incomes) { income in
                HStack {
                    Text(income.name)
                    Spacer()
                    Text(TransactionRecord.rupiah(income.amount))
                }
                .font(.plusJakarta(15, .semibold))
            }

            if !previous.isEmpty, previous.combinedIncome == recap.combinedIncome {
                Text("Same as \(previous.month.monthText(.wide))")
                    .font(.plusJakarta(13))
                    .opacity(0.75)
            }
        }
        .recapHero(base: Color(red: 0.17, green: 0.21, blue: 0.43), glow: Color(red: 0.39, green: 0.42, blue: 0.73))
    }
}

struct CategorySpendCard: View {
    let recap: MonthlyRecap

    var body: some View {
        VStack(spacing: 16) {
            RecapCardTitle(title: "Spend by Category")

            DotRing(segments: ExpenseCategory.allCases.map {
                DotSegment(share: MonthlyRecap.share(recap.total(of: $0), of: recap.total),
                           color: RecapColor.category($0))
            })
            .frame(width: 168, height: 168)
            .overlay {
                VStack(spacing: 2) {
                    Text(TransactionRecord.rupiah(recap.total))
                        .font(.plusJakarta(15, .bold))
                        .foregroundStyle(Color(ColorResource.label))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text("TOTAL")
                        .font(.plusJakarta(11))
                        .foregroundStyle(Color(.labelSecondary))
                }
                .padding(.horizontal, 26)
            }

            VStack(spacing: 8) {
                ForEach(ExpenseCategory.allCases) { category in
                    row(category)
                }
            }
        }
        .manageCard()
    }

    private func row(_ category: ExpenseCategory) -> some View {
        let amount = recap.total(of: category)
        let isEssential = category == .essential

        return HStack(spacing: 10) {
            Circle()
                .fill(RecapColor.category(category))
                .frame(width: 9, height: 9)
            Text(category.rawValue)
                .font(.plusJakarta(15))
            Spacer()
            Text(TransactionRecord.rupiah(amount))
                .font(.plusJakarta(15, .semibold))
            Text("\(MonthlyRecap.percent(amount, of: recap.total))%")
                .font(.plusJakarta(11, .semibold))
                .foregroundStyle(isEssential ? Color(.onBrand) : Color(ColorResource.label))
                .frame(width: 40, height: 22)
                .background(isEssential ? Color(.brand) : category.color, in: .capsule)
        }
        .foregroundStyle(Color(ColorResource.label))
        .accessibilityElement(children: .combine)
    }
}

struct WhoPaidCard: View {
    let recap: MonthlyRecap

    var body: some View {
        VStack(spacing: 14) {
            RecapCardTitle(title: "Who paid")

            DotBar(segments: recap.paidBy.map {
                DotSegment(share: MonthlyRecap.share($0.amount, of: recap.total),
                           color: RecapColor.partner($0.role))
            }, rows: 2)

            ForEach(recap.paidBy) { person in
                HStack(spacing: 10) {
                    Circle()
                        .fill(RecapColor.partner(person.role))
                        .frame(width: 9, height: 9)
                    Text("\(person.name) · \(MonthlyRecap.percent(person.amount, of: recap.total))%")
                        .font(.plusJakarta(15))
                    Spacer()
                    Text(TransactionRecord.rupiah(person.amount))
                        .font(.plusJakarta(15, .semibold))
                }
                .foregroundStyle(Color(ColorResource.label))
                .accessibilityElement(children: .combine)
            }
        }
        .manageCard()
    }
}

struct TopPayeesCard: View {
    let payees: [PayeeTotal]

    var body: some View {
        VStack(spacing: 4) {
            RecapCardTitle(title: "Top payees")
                .padding(.bottom, 6)

            ForEach(payees) { payee in
                NavigationLink(value: RecapRoute.expenses(payee: payee.name)) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(payee.name)
                                .font(.plusJakarta(15, .semibold))
                                .foregroundStyle(Color(ColorResource.label))
                            Text(payee.count == 1 ? "1 expense" : "\(payee.count) expenses")
                                .font(.plusJakarta(13))
                                .foregroundStyle(Color(.labelSecondary))
                        }
                        Spacer()
                        Text(TransactionRecord.rupiah(payee.amount))
                            .font(.plusJakarta(15, .bold))
                            .foregroundStyle(Color(ColorResource.label))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(.labelSecondary))
                    }
                    .frame(minHeight: 52)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .manageCard()
    }
}

private struct RecapCardTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.plusJakarta(20, .bold))
            .foregroundStyle(Color(ColorResource.label))
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct RecapAmount: View {
    let value: Int

    var body: some View {
        Text(TransactionRecord.rupiah(value))
            .font(.plusJakarta(34, .bold))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

private extension View {
    // Kartu berwarna dengan semburat terang di pojok kanan atas
    func recapHero(base: Color, glow: Color) -> some View {
        self
            .foregroundStyle(Color(.onBrand))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background {
                ZStack {
                    base
                    RadialGradient(colors: [glow, glow.opacity(0)], center: .topTrailing,
                                   startRadius: 0, endRadius: 280)
                }
            }
            .clipShape(.rect(cornerRadius: 30))
    }
}
