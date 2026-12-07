//
//  ShareRootView.swift
//  PaduShare
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

struct ShareRootView: View {
    let context: PaymentContext?
    let photo: UIImage?
    var onClose: () -> Void

    @State private var isPresented = false
    @State private var height: CGFloat = 450
    // Pengiriman ke server yang sedang berjalan
    @State private var upload: Task<Void, Never>?

    var body: some View {
        // Latarnya bening, yang kelihatan cuma sheet dengan tinggi mengikuti isinya
        Color.clear
            .ignoresSafeArea()
            .onAppear { isPresented = true }
            // Extension baru ditutup setelah animasi turun selesai
            // Kalau sheet ditutup dengan digeser, kiriman ke server tetap ditunggu dulu
            .sheet(isPresented: $isPresented, onDismiss: finish) {
                content
                    .presentationDetents([.height(height)])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Color(.backgroundScreen))
                    .preferredColorScheme(.light)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let context, context.isPaired, let photo {
            AddPaymentView(
                context: context,
                photo: photo,
                onSave: { save($0, photo: photo, context: context) },
                onClose: close,
                onHeightChange: { height = $0 }
            )
        } else if context?.isPaired != true {
            message(title: "Finish setting up Padu",
                    detail: "Open Padu, sign in and pair with your partner, then share the receipt again.")
        } else {
            message(title: "No picture found",
                    detail: "Share a screenshot or picture of your receipt.")
        }
    }

    // Disimpan di HP dulu (pasti berhasil walaupun offline), lalu langsung dikirim ke server
    // supaya partner dapat datanya tanpa menunggu app Padu dibuka
    private func save(_ record: TransactionRecord, photo: UIImage, context: PaymentContext) -> Bool {
        guard PaymentStore.save(record, photo: photo) else { return false }

        upload = Task {
            guard await ShareUploader.upload(record, photo: photo, context: context) else { return }
            // Sudah di server: tandai supaya app Padu nggak mengirim ulang
            var sent = record
            sent.isUploading = false
            sent.authorId = context.userId
            PaymentStore.save(sent)
        }
        return true
    }

    private func finish() {
        Task {
            await upload?.value
            onClose()
        }
    }

    // Tunggu kiriman selesai (paling lama 10 detik) sebelum extension ditutup,
    // karena iOS menghentikan extension begitu sheet hilang
    private func close() {
        Task {
            await upload?.value
            isPresented = false
        }
    }

    private func message(title: String, detail: String) -> some View {
        VStack(spacing: 10) {
            Spacer()
            Text(title)
                .font(.plusJakarta(22, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
            Text(detail)
                .font(.plusJakarta(14))
                .foregroundStyle(Color(.textSecondary))
                .padding(.horizontal, 32)
            Spacer()
            PrimaryButton(title: "Close", action: close)
                .padding(16)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .background(Color(.backgroundScreen))
        .onAppear { height = 310 }
    }
}
