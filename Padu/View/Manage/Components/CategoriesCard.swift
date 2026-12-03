//
//  CategoriesCard.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case essential = "Essential"
    case secondary = "Secondary"
    case wants = "Wants"
    case unexpected = "Unexpected"

    var id: Self { self }

    var color: Color {
        switch self {
        case .essential: Color(.essential)
        case .secondary: Color(.secondary)
        case .wants: Color(.wants)
        case .unexpected: Color(.unexpected)
        }
    }
}

struct CategoriesCard: View {
    @State private var selected = ExpenseCategory.essential

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ManageCardTitle(title: "Expense categories")
                .padding(.horizontal, 18)

            // Chip-nya boleh lewat sampai tepi kartu waktu digeser
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(ExpenseCategory.allCases) { category in
                        chip(category)
                    }
                }
                .padding(.horizontal, 18)
            }
            .scrollIndicators(.hidden)

            Text("Choose one when you save a receipt.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
                .padding(.horizontal, 18)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.surface))
        .clipShape(.rect(cornerRadius: 30))
    }

    private func chip(_ category: ExpenseCategory) -> some View {
        let isSelected = selected == category

        return Button {
            selected = category
        } label: {
            Text(category.rawValue)
                .font(.plusJakarta(15, .medium))
                .foregroundStyle(Color(ColorResource.label))
                .padding(.horizontal, 18)
                .frame(height: 52)
                .background(isSelected ? category.color : Color(.field), in: .capsule)
                .overlay {
                    if isSelected {
                        Capsule()
                            .strokeBorder(Color(.brand), lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    CategoriesCard()
        .padding()
        .background(Color(.background))
}
