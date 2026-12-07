//
//  PartnerRole.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import Foundation

// Model saja. Warna ada di Shared/PartnerRole+Color.swift
enum PartnerRole: String, CaseIterable, Codable {
    case husband, wife

    var title: String {
        self == .husband ? "Husband" : "Wife"
    }
}
