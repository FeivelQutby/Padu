//
//  RecapView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Ringkasan bulanan berdua (desain 02 Recap dan 04 Recap empty)
struct RecapView: View {
    let pairing: PairingStore
    let transactions: TransactionStore

    @State private var selectedMonth = Calendar.current.startOfMonth(for: .now)

    private var currentMonth: Date {
        Calendar.current.startOfMonth(for: .now)
    }

    private var recap: MonthlyRecap {
        MonthlyRecap(
            records: transactions.records,
            month: selectedMonth,
            combinedIncome: pairing.userIncome + pairing.partnerIncome
        )
    }

    // Dari catatan paling awal (minimal 2 bulan ke belakang) sampai 4 bulan ke depan
    private var months: [Date] {
        let calendar = Calendar.current
        let twoMonthsAgo = calendar.date(byAdding: .month, value: -2, to: currentMonth) ?? currentMonth
        let earliestRecord = transactions.records.map(\.date).min().map(calendar.startOfMonth(for:))
        let start = min(earliestRecord ?? twoMonthsAgo, twoMonthsAgo)
        let end = calendar.date(byAdding: .month, value: 4, to: currentMonth) ?? currentMonth

        var months: [Date] = []
        var month = start
        while month <= end {
            months.append(month)
            guard let next = calendar.date(byAdding: .month, value: 1, to: month) else { break }
            month = next
        }
        return months
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    VStack(spacing: 12) {
                        Divider()
                        MonthStrip(months: months, currentMonth: currentMonth, selection: $selectedMonth,
                                   husbandShare: husbandShare(in:))
                        Divider()
                    }

                    if recap.isEmpty {
                        RecapEmptyView()
                            .padding(.top, 120)
                    } else {
                        content
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Color(.backgroundScreen))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ExpenseListRoute.self) { route in
                ExpenseListView(route: route, transactions: transactions)
            }
            .navigationDestination(for: UUID.self) { id in
                if let record = transactions.records.first(where: { $0.id == id }) {
                    ExpenseDetailView(record: record, pairing: pairing, transactions: transactions) {
                            transactions.update($0)
                        }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Monthly Recap")
                .font(.plusJakarta(32))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .accessibilityAddTraits(.isHeader)

            Text("How your month went, together.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private func husbandShare(in month: Date) -> Double? {
        let recap = MonthlyRecap(records: transactions.records, month: month, combinedIncome: 0)
        guard recap.total > 0 else { return nil }
        let husband = recap.payers.first { $0.role == .husband }?.amount ?? 0
        return Double(husband) / Double(recap.total)
    }

    private var content: some View {
        VStack(spacing: 24) {
            RecapExpensesCard(recap: recap)
            CategorySpendCard(recap: recap)
            WhoPaidCard(recap: recap, pairing: pairing)
            TopPayeesCard(recap: recap)

            NavigationLink(value: ExpenseListRoute.month(recap.month)) {
                Text(recap.expenses.count == 1 ? "See 1 expense" : "See all \(recap.expenses.count) expenses")
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(.textOnBrand))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color(.brandPrimary), in: .rect(cornerRadius: 27))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
    }
}

// Belum ada pengeluaran di bulan yang dipilih
struct RecapEmptyView: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("0")
                .font(.plusJakarta(22, .bold))
                .foregroundStyle(Color(.brandPrimary))
                .frame(width: 72, height: 72)
                .background(Color(.brandAccentSoft), in: .circle)
                .accessibilityHidden(true)

            Text("No recap yet")
                .font(.plusJakarta(20, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .padding(.top, 20)

            Text("Your recap appears after you and your partner record expenses this month.")
                .font(.plusJakarta(15))
                .foregroundStyle(Color(.textSecondary))
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .padding(.horizontal, 48)
        }
    }
}

#Preview {
    RecapView(pairing: PairingStore(), transactions: TransactionStore())
}

#Preview("Empty") {
    RecapEmptyView()
}
