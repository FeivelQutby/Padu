//
//  ExpenseCategory.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import Foundation

// Model saja. Warna ada di Shared/CategoryChips.swift
enum ExpenseCategory: String, CaseIterable, Identifiable, Codable {
    case essential = "Essential"
    case secondary = "Secondary"
    case wants = "Wants"
    case unexpected = "Unexpected"

    var id: Self { self }
}
