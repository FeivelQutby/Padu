//
//  RecapView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

enum RecapRoute: Hashable {
    // payee nil berarti semua pengeluaran di bulan itu
    case expenses(payee: String?)
    case expense(UUID)
}

struct RecapView: View {
    let pairing: PairingStore

    // Sementara data contoh, nanti diganti transaksi asli
    @State private var records = RecapSample.records
    @State private var month = Date.now.startOfMonth

    private let months = (-2...6).map { Date.now.startOfMonth.addingMonths($0) }

    private var recap: MonthlyRecap {
        recap(for: month)
    }

    private func recap(for month: Date) -> MonthlyRecap {
        MonthlyRecap(month: month, records: records, incomes: RecapSample.incomes)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                header
                MonthStrip(months: months, selection: $month)

                if recap.isEmpty {
                    emptyState
                } else {
                    content
                }
            }
            .background(Color(.background))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: RecapRoute.self, destination: destination)
        }
    }

    private var header: some View {
        Text("Monthly Recap")
            .font(.plusJakarta(18, .bold))
            .foregroundStyle(Color(ColorResource.label))
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .overlay(alignment: .trailing) {
                if !recap.isEmpty { monthMenu }
            }
            .padding(.horizontal, 16)
    }

    // Lompat ke bulan yang sudah ada recap-nya
    private var monthMenu: some View {
        Menu {
            Picker("Month", selection: $month) {
                ForEach(months.filter { !recap(for: $0).isEmpty }.reversed(), id: \.self) { item in
                    Text("\(item.monthText(.wide)) \(item.yearText)").tag(item)
                }
            }
        } label: {
            Image(systemName: "calendar")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(ColorResource.label))
                .frame(width: 44, height: 44)
                .background(Color(.surface), in: .circle)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
        }
        .accessibilityLabel("Choose month")
    }

    private var content: some View {
        let previous = recap(for: month.addingMonths(-1))

        return ScrollView {
            VStack(spacing: 20) {
                TotalExpensesCard(recap: recap, previous: previous)
                CombinedIncomeCard(recap: recap, previous: previous)
                CategorySpendCard(recap: recap)
                WhoPaidCard(recap: recap)
                TopPayeesCard(payees: recap.topPayees)

                NavigationLink(value: RecapRoute.expenses(payee: nil)) {
                    Text(recap.expenses.count == 1 ? "See 1 expense" : "See all \(recap.expenses.count) expenses")
                        .font(.plusJakarta(17, .bold))
                        .foregroundStyle(Color(.onBrand))
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color(.brand), in: .capsule)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        // Ganti bulan mulai lagi dari atas
        .id(month)
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Text("0")
                .font(.plusJakarta(24, .bold))
                .foregroundStyle(Color(ColorResource.label))
                .frame(width: 88, height: 88)
                .background(Color(.essential), in: .circle)
                .accessibilityHidden(true)

            VStack(spacing: 14) {
                Text("No recap yet")
                    .font(.plusJakarta(22, .bold))
                    .foregroundStyle(Color(ColorResource.label))
                Text(emptyMessage)
                    .font(.plusJakarta(16))
                    .foregroundStyle(Color(.labelSecondary))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyMessage: String {
        let period = month == Date.now.startOfMonth ? "this month" : "in \(month.monthText(.wide))"
        return "Your recap appears after you and your partner record expenses \(period)."
    }

    @ViewBuilder
    private func destination(_ route: RecapRoute) -> some View {
        switch route {
        case .expenses(let payee):
            RecapExpensesView(
                title: payee ?? "\(month.monthText(.wide)) \(month.yearText)",
                expenses: recap.expenses.filter { payee == nil || $0.title == payee }
            )
        case .expense(let id):
            if let record = records.first(where: { $0.id == id }) {
                ExpenseDetailView(record: record, pairing: pairing, onSave: update)
            }
        }
    }

    private func update(_ record: TransactionRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[index] = record
    }
}

#Preview {
    RecapView(pairing: PairingStore())
}
