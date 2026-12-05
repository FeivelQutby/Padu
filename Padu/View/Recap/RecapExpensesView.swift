//
//  RecapExpensesView.swift
//  Padu
//

import SwiftUI

// Daftar pengeluaran satu bulan, dikelompokkan per hari
struct RecapExpensesView: View {
    let title: String
    let expenses: [TransactionRecord]

    private var days: [(day: Date, records: [TransactionRecord])] {
        Dictionary(grouping: expenses) { Calendar.current.startOfDay(for: $0.date) }
            .map { (day: $0.key, records: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.day > $1.day }
    }

    private var total: Int {
        expenses.reduce(0) { $0 - $1.amount }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("\(expenses.count == 1 ? "1 expense" : "\(expenses.count) expenses") · \(TransactionRecord.rupiah(total))")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.labelSecondary))

                ForEach(days, id: \.day) { group in
                    VStack(alignment: .leading, spacing: 14) {
                        Text(group.day.formatted(.dateTime.weekday(.wide).day().month(.wide)
                            .locale(TransactionRecord.dateLocale)))
                            .font(.plusJakarta(15, .bold))
                            .foregroundStyle(Color(ColorResource.label))
                            .accessibilityAddTraits(.isHeader)

                        ForEach(group.records) { record in
                            NavigationLink(value: RecapRoute.expense(record.id)) {
                                TransactionRow(record: record)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .manageCard()
                }
            }
            .padding(16)
        }
        .scrollIndicators(.hidden)
        .background(Color(.background))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(title)
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(ColorResource.label))
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .tint(Color(.brand))
    }
}

#Preview {
    NavigationStack {
        RecapExpensesView(title: "All expenses", expenses: RecapSample.records)
    }
}
