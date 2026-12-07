//
//  SharePaymentDemoView.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

#if DEBUG
// Pura-pura jadi layar app bank, buat nyoba sheet sebelum Share Extension dibuat
struct SharePaymentDemoView: View {
    let pairing: PairingStore
    var onSave: (TransactionRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isSharing = false

    var body: some View {
        VStack {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(Color(.textOnBrand), Color(.brandPrimary))
                Text("Payment successful")
                    .font(.plusJakarta(18, .bold))
                Text("Rp85.000")
                    .font(.plusJakarta(32))
                Text("Warung Contoh · Nov 28, 2026, 12:15")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.textSecondary))
            }
            .foregroundStyle(Color(ColorResource.textPrimary))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(Color(.backgroundSurface), in: .rect(cornerRadius: 28))
            .padding(16)

            Spacer()
        }
        .background(Color(.backgroundScreen))
        .task { isSharing = true }
        .sheet(isPresented: $isSharing, onDismiss: { dismiss() }) {
            AddPaymentSheet(context: pairing.paymentContext(isSignedIn: true), onSave: onSave)
        }
    }
}
#endif
