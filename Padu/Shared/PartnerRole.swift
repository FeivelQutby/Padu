//
//  PartnerRole.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

enum PartnerRole: String, CaseIterable, Codable {
    case husband, wife

    var title: String {
        self == .husband ? "Husband" : "Wife"
    }

    var color: Color {
        self == .husband ? Color(.partnerHusband) : Color(.partnerWife)
    }

    var softColor: Color {
        self == .husband ? Color(.partnerHusbandBg) : Color(.partnerWifeBg)
    }
}
