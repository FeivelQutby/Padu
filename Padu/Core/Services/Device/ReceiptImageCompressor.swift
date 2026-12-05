import UIKit

/// Shrinks receipt photos so they fit in one Firestore document (max 1 MiB).
/// Screenshots of bank receipts stay readable at this size.
enum ReceiptImageCompressor {
    /// Leaves room for the other fields in the document
    static let maxBytes = 700_000

    static func jpegData(for image: UIImage) -> Data? {
        var longestSide: CGFloat = 1600
        while longestSide >= 600 {
            let resized = resize(image, longestSide: longestSide)
            for quality in [0.7, 0.55, 0.4] {
                if let data = resized.jpegData(compressionQuality: quality), data.count <= maxBytes {
                    return data
                }
            }
            longestSide -= 300
        }
        return nil
    }

    private static func resize(_ image: UIImage, longestSide: CGFloat) -> UIImage {
        let size = image.size
        let scale = min(1, longestSide / max(size.width, size.height))
        guard scale < 1 else { return image }

        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
