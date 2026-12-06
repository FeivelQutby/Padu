//
//  Bank.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import Foundation

// Urutan case menentukan urutan tile di layar
enum Bank: String, CaseIterable, Identifiable {
    case bca = "BCA"
    case bri = "BRI"
    case mandiri = "Mandiri"
    case bni = "BNI"
    case goPay = "GoPay"
    case shopeePay = "ShopeePay"
    case dana = "DANA"
    case ovo = "OVO"

    enum Category: String, CaseIterable, Identifiable {
        case bank = "Banks"
        case eWallet = "E-wallet"

        var id: Self { self }
    }

    var id: Self { self }

    var category: Category {
        switch self {
        case .bca, .bri, .mandiri, .bni: .bank
        case .goPay, .shopeePay, .dana, .ovo: .eWallet
        }
    }

    // Nama image set di Assets. Kalau belum ada, tile-nya pakai teks.
    var logoName: String {
        switch self {
        case .bca: "BCAlogo"
        case .bri: "BRIlogo"
        case .mandiri: "Mandirilogo"
        case .bni: "BNIlogo"
        case .goPay: "GoPaylogo"
        case .shopeePay: "ShopeePaylogo"
        case .dana: "DANAlogo"
        case .ovo: "OVOlogo"
        }
    }

    // Nama image set kartu yang tampil di Home
    var cardName: String {
        switch self {
        case .bca: "BCAcard"
        case .bri: "BRIcard"
        case .mandiri: "mandiricard"
        case .bni: "BNIcard"
        case .goPay: "GoPaycard"
        case .shopeePay: "ShopeePaycard"
        case .dana: "DANAcard"
        case .ovo: "OVOcard"
        }
    }
}
