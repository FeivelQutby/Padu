//
//  ToastView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Semua pesan toast di app dikumpulkan di sini
enum ToastMessage: Equatable {
    case saved(partnerName: String)
    case photoNotUploaded
    case offline

    var text: String {
        switch self {
        case .saved(let partnerName): "Saved. \(partnerName) is notified."
        case .photoNotUploaded: "Photo not uploaded."
        case .offline: "You’re offline. We’ll save it later."
        }
    }

    // Teks tombol di ujung toast, nil kalau toast-nya cuma info
    var actionTitle: String? {
        self == .photoNotUploaded ? "Try again" : nil
    }

    // Yang ada tombolnya tampil lebih lama biar sempat ditap
    var duration: Duration {
        actionTitle == nil ? .seconds(3) : .seconds(5)
    }
}

struct ToastView: View {
    let message: ToastMessage
    var onAction: () -> Void = {}

    var body: some View {
        HStack(spacing: 6) {
            Text(message.text)
                .font(.plusJakarta(15, .medium))

            if let actionTitle = message.actionTitle {
                Button(action: onAction) {
                    Text(actionTitle)
                        .font(.plusJakarta(15, .bold))
                        .underline()
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(Color(.textOnBrand))
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .padding(.horizontal, 20)
        .frame(height: 46)
        .background(Color(ColorResource.textPrimary), in: .capsule)
        .padding(.horizontal, 16)
    }
}

extension View {
    /// Tampilkan toast di atas layar, hilang sendiri setelah beberapa detik.
    /// - Parameter onAction: dipanggil kalau tombol di toast ditap
    func toast(_ message: Binding<ToastMessage?>, onAction: @escaping (ToastMessage) -> Void = { _ in }) -> some View {
        overlay(alignment: .top) {
            if let current = message.wrappedValue {
                ToastView(message: current) {
                    message.wrappedValue = nil
                    onAction(current)
                }
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.default, value: message.wrappedValue)
        .task(id: message.wrappedValue) {
            guard let current = message.wrappedValue else { return }
            AccessibilityNotification.Announcement(current.text).post()

            do {
                try await Task.sleep(for: current.duration)
                message.wrappedValue = nil
            } catch {}
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ToastView(message: .saved(partnerName: "Sari"))
        ToastView(message: .photoNotUploaded)
        ToastView(message: .offline)
    }
}
