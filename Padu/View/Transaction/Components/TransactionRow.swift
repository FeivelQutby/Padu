//
//  TransactionRow.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Namanya bukan "Transaction" karena bentrok dengan tipe bawaan SwiftUI
struct TransactionRecord: Identifiable {
    let id = UUID()
    let title: String
    let date: String
    let person: String
    let role: PartnerRole
    let category: String
    let amount: String
    var recordedAt = "Jun 28, 10:22"
    
    // Data contoh
    static let samples: [TransactionRecord] = [
        TransactionRecord(title: "Warung Contoh", date: "Today, 12:15", person: "Dimas",
                          role: .husband, category: "Waiting to sync", amount: "-Rp85.000"),
        TransactionRecord(title: "Salary", date: "Today, 08:15", person: "Sari",
                          role: .wife, category: "Income", amount: "+Rp6.000.000"),
        TransactionRecord(title: "Indomaret", date: "Nov 28, 10:22", person: "Sari",
                          role: .wife, category: "Essential", amount: "-Rp142.500"),
        TransactionRecord(title: "Electricity", date: "Nov 27, 16:05", person: "Dimas",
                          role: .husband, category: "Essential", amount: "-Rp450.000")
    ]
}

struct TransactionRow: View {
    let record: TransactionRecord
    
    var body: some View {
        HStack(spacing: 14) {
            Text(record.person.prefix(1))
                .font(.plusJakarta(13, .bold))
                .foregroundStyle(record.role == .husband ? Color(.husband) : Color(.wife))
                .frame(width: 40, height: 40)
                .background(record.role.softColor, in: .circle)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.title)
                    .font(.plusJakarta(18, .semibold))
                    .foregroundStyle(Color(ColorResource.label))
                Text("\(record.date) · \(record.person) · \(record.category)")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.labelSecondary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(record.recordedAt)
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.labelSecondary))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(record.amount)
                .font(.plusJakarta(17, .bold))
                .foregroundStyle(Color(ColorResource.label))
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TransactionRow(record: TransactionRecord.samples[0])
        .padding()
}
