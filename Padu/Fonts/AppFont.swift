//
//  AppFont.swift
//  JASTIP
//
//  Created by Feivel Qutby on 24/10/26.
//


import SwiftUI
import CoreText

enum AppFont {
    // Plus Jakarta Sans
    static func plusJakarta(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .heavy:
            return .custom("PlusJakartaSans-ExtraBold", size: size)
        case .bold:
            return .custom("PlusJakartaSans-Bold", size: size)
        case .semibold:
            return .custom("PlusJakartaSans-SemiBold", size: size)
        case .medium:
            return .custom("PlusJakartaSans-Medium", size: size)
        case .light:
            return .custom("PlusJakartaSans-Light", size: size)
        case .ultraLight:
            return .custom("PlusJakartaSans-ExtraLight", size: size)
        default:
            return .custom("PlusJakartaSans-Regular", size: size)
        }
    }
}

// Extension biar bisa dipanggil langsung: .font(.plusJakarta(16, .bold)) atau .font(.spaceGrotesk(16, .bold))
extension Font {
    static func plusJakarta(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        AppFont.plusJakarta(size: size, weight: weight)
    }
}
