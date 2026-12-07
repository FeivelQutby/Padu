//
//  CategoriesCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct CategoriesCard: View {
    @State private var selected = ExpenseCategory.essential

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ManageCardTitle(title: "Expense categories")
                .padding(.horizontal, 18)

            // Chip-nya boleh lewat sampai tepi kartu waktu digeser
            CategoryChips(selection: $selected, inset: 18)

            Text("Choose one when you save a receipt.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
                .padding(.horizontal, 18)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.backgroundSurface))
        .clipShape(.rect(cornerRadius: 30))
    }
}

#Preview {
    CategoriesCard()
        .padding()
        .background(Color(.backgroundScreen))
}
