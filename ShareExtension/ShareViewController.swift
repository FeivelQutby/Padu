//
//  ShareViewController.swift
//  PaduShare
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI
import UniformTypeIdentifiers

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

    private func loadPhoto() async -> UIImage? {
        let items = extensionContext?.inputItems as? [NSExtensionItem] ?? []
        let provider = items
            .flatMap { $0.attachments ?? [] }
            .first { $0.hasItemConformingToTypeIdentifier(UTType.image.identifier) }
        guard let provider else { return nil }

        let data: Data? = await withCheckedContinuation { continuation in
            _ = provider.loadDataRepresentation(for: .image) { data, _ in
                continuation.resume(returning: data)
            }
        }
        guard let image = data.flatMap(UIImage.init(data:)) else { return nil }

        // Dikecilkan karena memori extension terbatas
        let longestSide = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / longestSide)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return await image.byPreparingThumbnail(ofSize: size) ?? image
    }
}
