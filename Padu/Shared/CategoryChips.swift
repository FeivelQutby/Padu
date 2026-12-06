//
//  CategoryChips.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

enum ExpenseCategory: String, CaseIterable, Identifiable, Codable {
    case essential = "Essential"
    case secondary = "Secondary"
    case wants = "Wants"
    case unexpected = "Unexpected"

    var id: Self { self }

    var color: Color {
        switch self {
        case .essential: Color(.categoryEssential)
        case .secondary: Color(.categorySecondary)
        case .wants: Color(.categoryWants)
        case .unexpected: Color(.categoryUnexpected)
        }
    }
}

// Deretan pilihan kategori yang bisa digeser ke samping
struct CategoryChips: View {
    @Binding var selection: ExpenseCategory
    // Jarak chip pertama dan terakhir dari tepi
    var inset: CGFloat
    var height: CGFloat = 52

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(ExpenseCategory.allCases) { category in
                    chip(category)
                }
            }
            .padding(.horizontal, inset)
            .padding(.vertical, 1)
        }
        .scrollIndicators(.hidden)
    }

    private func chip(_ category: ExpenseCategory) -> some View {
        let isSelected = selection == category

        return Button {
            selection = category
        } label: {
            Text(category.rawValue)
                .font(.plusJakarta(15, .medium))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .padding(.horizontal, 18)
                .frame(height: height)
                .background(isSelected ? category.color : Color(.backgroundField), in: .capsule)
                .overlay {
                    if isSelected {
                        Capsule()
                            .strokeBorder(Color(.brandPrimary), lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var category = ExpenseCategory.essential

    CategoryChips(selection: $category, inset: 16)
}
