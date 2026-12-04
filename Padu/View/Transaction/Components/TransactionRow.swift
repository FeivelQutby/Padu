//
//  TransactionRow.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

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
                Text("\(record.shortDate) · \(record.person) · \(record.tag)")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.labelSecondary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(record.recordedAt)
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.labelSecondary))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(record.amountText)
                .font(.plusJakarta(17, .bold))
                .foregroundStyle(Color(ColorResource.label))
        }
        .frame(minHeight: 52)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TransactionRow(record: TransactionRecord.samples[0])
        .padding()
}
