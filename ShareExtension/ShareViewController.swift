//
//  ShareViewController.swift
//  PaduShare
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI
import UniformTypeIdentifiers
import os

// Pintu masuk waktu user pilih Padu di share sheet
final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        // Bening supaya app yang nge-share tetap kelihatan di belakang sheet
        view.backgroundColor = .clear

        Task { @MainActor in
            show(photo: await loadPhoto())
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        clearSystemBackground()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        clearSystemBackground()
    }

    // iOS membungkus extension di dalam kartu sheet yang punya latar putih sendiri.
    // Semua pembungkusnya (sampai window) dibuat bening, jadi yang kelihatan cuma sheet Padu.
    private func clearSystemBackground() {
        var current: UIView? = view
        while let container = current {
            container.backgroundColor = .clear
            container.isOpaque = false
            container.layer.shadowOpacity = 0
            current = container.superview
        }
    }

    private func show(photo: UIImage?) {
        let root = ShareRootView(
            context: PaymentContext.load(),
            photo: photo,
            onClose: { [weak self] in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        )

        let host = UIHostingController(rootView: root)
        host.view.backgroundColor = .clear
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(host.view)
        host.didMove(toParent: self)
    }

    private let log = Logger(subsystem: "com.padu.dua.Share", category: "share")

    private func loadPhoto() async -> UIImage? {
        let providers = (extensionContext?.inputItems as? [NSExtensionItem] ?? [])
            .flatMap { $0.attachments ?? [] }

        // Diagnosa: app pengirim ngasih tipe apa saja
        log.info("Tipe yang dikirim: \(providers.map(\.registeredTypeIdentifiers), privacy: .public)")

        guard let provider = providers.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.image.identifier)
        }), let image = await loadImage(from: provider) else { return nil }

        // Dikecilkan karena memori extension terbatas
        let longestSide = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / longestSide)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return await image.byPreparingThumbnail(ofSize: size) ?? image
    }

    // Gambar bisa datang sebagai UIImage, Data, atau alamat file. Dicoba satu per satu.
    private func loadImage(from provider: NSItemProvider) async -> UIImage? {
        // Cara 1: objek UIImage langsung
        if provider.canLoadObject(ofClass: UIImage.self) {
            let image: UIImage? = await withCheckedContinuation { continuation in
                _ = provider.loadObject(ofClass: UIImage.self) { object, _ in
                    continuation.resume(returning: object as? UIImage)
                }
            }
            if let image { return image }
        }

        // Cara 2: pakai tipe persis yang didaftarkan pengirim (misal public.png), bukan "image" umum
        let type = provider.registeredTypeIdentifiers
            .first { UTType($0)?.conforms(to: .image) == true } ?? UTType.image.identifier

        return await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: type) { item, _ in
                let image: UIImage? = switch item {
                case let image as UIImage: image
                case let data as Data: UIImage(data: data)
                case let url as URL: (try? Data(contentsOf: url)).flatMap(UIImage.init(data:))
                default: nil
                }
                continuation.resume(returning: image)
            }
        }
    }
}
