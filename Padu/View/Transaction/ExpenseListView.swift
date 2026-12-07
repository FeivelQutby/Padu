//
//  ExpenseListView.swift
//  Padu
//

import SwiftUI

// Daftar lengkap pengeluaran: "View All" di Home, "See all expenses" dan Top payees di Recap
enum ExpenseListRoute: Hashable {
    case all
    case month(Date)
    case payee(key: String, title: String, month: Date)
}

struct ExpenseListView: View {
    let route: ExpenseListRoute
    let transactions: TransactionStore

    private var title: String {
        switch route {
        case .all:
            "All Expenses"
        case .month(let month):
            month.formatted(.dateTime.month(.wide).year().locale(TransactionRecord.dateLocale))
        case .payee(_, let title, _):
            title
        }
    }

    private var records: [TransactionRecord] {
        let calendar = Calendar.current
        switch route {
        case .all:
            return transactions.records
        case .month(let month):
            return transactions.records.filter {
                calendar.isDate($0.date, equalTo: month, toGranularity: .month)
            }
        case .payee(let key, _, let month):
            return transactions.records.filter {
                MonthlyRecap.payeeKey($0.title) == key
                    && calendar.isDate($0.date, equalTo: month, toGranularity: .month)
            }
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 24) {
                if records.isEmpty {
                    Text("No expenses yet.")
                        .font(.plusJakarta(15))
                        .foregroundStyle(Color(.textSecondary))
                        .padding(.top, 40)
                }

                ForEach(records) { record in
                    // Detail dibuka lewat navigationDestination(for: UUID.self) di halaman asalnya
                    NavigationLink(value: record.id) {
                        TransactionRow(record: record)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .scrollIndicators(.hidden)
        .background(Color(.backgroundScreen))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        ExpenseListView(route: .all, transactions: TransactionStore())
    }
}
