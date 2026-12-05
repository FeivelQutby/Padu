//
//  InviteShareItem.swift
//  Padu
//

import LinkPresentation
import UIKit

// Isi undangan untuk share sheet iOS (desain A2).
// Kartu di atas sheet: ikon Padu, "Join me on Padu", dan domain link.
// Isinya menyesuaikan tujuan: AirDrop dapat link saja (langsung membuka Padu di HP partner),
// WhatsApp, Messages, Mail, dan lainnya dapat pesan lengkap berisi link dan kode.
@MainActor
final class InviteShareItem: NSObject {
    private let code: String
    private let url: URL
    private let title = "Join me on Padu"

    init?(code: String) {
        guard let url = URL(string: InviteLink.shareText(for: code)) else { return nil }
        self.code = code
        self.url = url
    }

    private var message: String {
        """
        Join me on Padu so we can track our spending together.
        Tap to join: \(url.absoluteString)
        Or open Padu and enter the code \(code)
        """
    }

    // Ikon app untuk kartu di atas share sheet
    private static var appIcon: UIImage? {
        if let image = UIImage(named: "AppIcon") { return image }
        guard let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
              let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let files = primary["CFBundleIconFiles"] as? [String],
              let name = files.last else { return nil }
        return UIImage(named: name)
    }
}

extension InviteShareItem: @preconcurrency UIActivityItemSource {
    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        url
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? {
        // AirDrop: kirim link saja, supaya di HP partner langsung membuka Padu
        activityType == .airDrop ? url : message
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        subjectForActivityType activityType: UIActivity.ActivityType?
    ) -> String {
        title
    }

    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = title
        metadata.originalURL = url
        metadata.url = url
        if let icon = Self.appIcon {
            metadata.iconProvider = NSItemProvider(object: icon)
        }
        return metadata
    }
}
