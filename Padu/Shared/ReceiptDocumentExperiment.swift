//
//  ReceiptDocumentExperiment.swift
//  Padu
//
//  EKSPERIMEN SEMENTARA. Hapus file ini setelah hasilnya diputuskan.
//  Pertanyaannya: apakah Vision (RecognizeDocumentsRequest, iOS 26) bisa langsung
//  mengenali nominal Rupiah dan tanggal Indonesia, tanpa regex buatan kita?
//

#if DEBUG
import UIKit
import Vision
import os

private let experimentLog = Logger(subsystem: "com.padu.dua", category: "OCR-Doc")

enum ReceiptDocumentExperiment {
    static func run(on image: UIImage) async {
        guard let cgImage = image.cgImage else { return }

        do {
            let request = RecognizeDocumentsRequest()
            let observations = try await request.perform(on: cgImage)
            guard let document = observations.first?.document else {
                experimentLog.debug("DOC: tidak ada dokumen yang terbaca")
                return
            }

            var moneyCount = 0
            var dateCount = 0

            for (index, paragraph) in document.paragraphs.enumerated() {
                experimentLog.debug("DOC paragraf \(index, privacy: .public): \(paragraph.transcript, privacy: .public)")

                // Data yang dikenali Vision di paragraf ini
                for data in paragraph.detectedData {
                    let details = String(describing: data.match.details)
                    switch data.match.details {
                    case .moneyAmount:
                        moneyCount += 1
                        experimentLog.debug("DOC   UANG: \(details, privacy: .public)")
                    case .calendarEvent:
                        dateCount += 1
                        experimentLog.debug("DOC   TANGGAL: \(details, privacy: .public)")
                    default:
                        experimentLog.debug("DOC   LAINNYA: \(details, privacy: .public)")
                    }
                }
            }

            experimentLog.debug("DOC selesai: \(moneyCount, privacy: .public) uang, \(dateCount, privacy: .public) tanggal")
        } catch {
            experimentLog.debug("DOC gagal: \(error.localizedDescription, privacy: .public)")
        }
    }
}
#endif
