//
//  PaymentStore.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Ruang bersama antara app Padu dan Share Extension
enum AppGroup {
    // Dari Info.plist (key PaduAppGroup), supaya ikut Bundle ID yang dipakai build ini
    static let id: String = {
        let value = Bundle.main.object(forInfoDictionaryKey: "PaduAppGroup") as? String
        guard let value, value.hasPrefix("group."), !value.contains("$(") else { return "group.com.padu.dua" }
        return value
    }()

    static var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id)
    }

    static var defaults: UserDefaults? {
        UserDefaults(suiteName: id)
    }
}

// Info pasangan yang dibutuhkan extension. Ditulis oleh app, dibaca extension
struct PaymentContext: Codable, Equatable {
    var userName: String
    var userRole: PartnerRole
    var partnerName: String
    var isPaired: Bool
    // Dipakai Share Extension untuk langsung mengirim ke server.
    // Opsional, supaya data lama yang belum punya field ini tetap terbaca.
    var userId: String?
    var pairId: String?
    var memberIds: [String]?

    var partnerRole: PartnerRole {
        userRole == .husband ? .wife : .husband
    }

    private static let key = "paymentContext"

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        AppGroup.defaults?.set(data, forKey: Self.key)
    }

    static func load() -> PaymentContext? {
        guard let data = AppGroup.defaults?.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(PaymentContext.self, from: data)
    }
}

// Satu pembayaran = satu file JSON plus fotonya, jadi app dan extension nggak saling timpa
enum PaymentStore {
    private static var directory: URL? {
        guard let url = AppGroup.container?.appending(path: "payments", directoryHint: .isDirectory) else {
            return nil
        }
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static func file(_ id: UUID, _ type: String) -> URL? {
        directory?.appending(path: "\(id.uuidString).\(type)")
    }

    @discardableResult
    static func save(_ record: TransactionRecord, photo: UIImage? = nil) -> Bool {
        guard let url = file(record.id, "json") else { return false }

        do {
            if let data = photo?.jpegData(compressionQuality: 0.8), let photoURL = file(record.id, "jpg") {
                try data.write(to: photoURL, options: .atomic)
            }
            try JSONEncoder().encode(record).write(to: url, options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func contains(_ id: UUID) -> Bool {
        guard let url = file(id, "json") else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    // Terbaru di atas
    static func load() -> [TransactionRecord] {
        guard let directory,
              let urls = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        else { return [] }

        return urls
            .filter { $0.pathExtension == "json" }
            .compactMap { try? JSONDecoder().decode(TransactionRecord.self, from: Data(contentsOf: $0)) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    static func hasPhoto(for id: UUID) -> Bool {
        guard let url = file(id, "jpg") else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    static func deletePhoto(for id: UUID) {
        guard let url = file(id, "jpg") else { return }
        try? FileManager.default.removeItem(at: url)
    }

    static func photo(for id: UUID) -> UIImage? {
        guard let url = file(id, "jpg") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func deleteAll() {
        guard let directory else { return }
        try? FileManager.default.removeItem(at: directory)
    }
}
