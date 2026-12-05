//
//  EmptyExpensesCard.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Penjelasan kenapa daftar pengeluaran masih kosong
struct EmptyExpensesCard: View {
    let partnerName: String
    // true: sudah berpasangan tapi belum ada yang dicatat
    var isPaired = false

    private var message: String {
        isPaired
            ? "Scan a receipt, or share one from your bank app. Everything you and \(partnerName) record appears here."
            : "Once \(partnerName) joins, every payment you and \(partnerName) record appears in this list."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: "receipt")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(.onBrand))
                .frame(width: 40, height: 40)
                .background(Color(.brand), in: .circle)
                .accessibilityHidden(true)

            Text("Expenses will show up here")
                .font(.plusJakarta(17, .bold))
                .padding(.top, 14)

            Text(message)
                .font(.plusJakarta(16))
                .padding(.top, 6)
        }
        .foregroundStyle(Color(ColorResource.label))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.field), in: .rect(cornerRadius: 28))
    }
}

#Preview {
    EmptyExpensesCard(partnerName: "Sari")
        .padding()
}
