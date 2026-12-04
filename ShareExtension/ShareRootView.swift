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

    var body: some View {
        // Latarnya bening, yang kelihatan cuma sheet dengan tinggi mengikuti isinya
        Color.clear
            .ignoresSafeArea()
            .onAppear { isPresented = true }
            // Extension baru ditutup setelah animasi turun selesai
            .sheet(isPresented: $isPresented, onDismiss: onClose) {
                content
                    .presentationDetents([.height(height)])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Color(.background))
                    .preferredColorScheme(.light)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let context, context.isPaired, let photo {
            AddPaymentView(
                context: context,
                photo: photo,
                onSave: { PaymentStore.save($0, photo: photo) },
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

    private func close() {
        isPresented = false
    }

    private func message(title: String, detail: String) -> some View {
        VStack(spacing: 10) {
            Spacer()
            Text(title)
                .font(.plusJakarta(22, .bold))
                .foregroundStyle(Color(ColorResource.label))
            Text(detail)
                .font(.plusJakarta(14))
                .foregroundStyle(Color(.labelSecondary))
                .padding(.horizontal, 32)
            Spacer()
            PrimaryButton(title: "Close", action: close)
                .padding(16)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .background(Color(.background))
        .onAppear { height = 310 }
    }
}
