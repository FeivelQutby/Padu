//
//  PartnerRole+Color.swift
//  Padu
//
//  Created by Feivel Qutby on 07/12/26.
//

import SwiftUI

// Tampilan role. Ada di Shared karena Share Extension juga memakainya
extension PartnerRole {
    var color: Color {
        self == .husband ? Color(.partnerHusband) : Color(.partnerWife)
    }

    var softColor: Color {
        self == .husband ? Color(.partnerHusbandBg) : Color(.partnerWifeBg)
    }
}
