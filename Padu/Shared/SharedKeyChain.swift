//
//  SharedKeychain.swift
//  Padu
//

import Foundation

// Keychain yang dipakai bareng app dan Share Extension, supaya login Firebase
// juga terbaca di extension tanpa login ulang.
// Nilainya dari key "PaduKeychainGroup" di Info.plist kedua target (lihat project.yml),
// yang berisi Team ID + nama grup, misalnya "A1B2C3D4E5.com.padu.Padu.shared".
enum SharedKeychain {
    static var accessGroup: String? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "PaduKeychainGroup") as? String,
              !group.isEmpty, !group.hasPrefix("$(") else { return nil }
        return group
    }
}
