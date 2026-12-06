//
//  AddPaymentSheet.swift
//  Padu
//
//  Created by Feivel Qutby on 04/12/26.
//

import SwiftUI

// Versi sheet di dalam app, dipakai buat nyoba tanpa Share Extension
struct AddPaymentSheet: View {
    let context: PaymentContext
    var onSave: (TransactionRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var height: CGFloat = 450

    var body: some View {
        AddPaymentView(
            context: context,
            onSave: { record in
                onSave(record)
                return true
            },
            onClose: { dismiss() },
            onHeightChange: { height = $0 }
        )
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(.backgroundScreen))
    }
}

#Preview {
    Color.gray
        .sheet(isPresented: .constant(true)) {
            AddPaymentSheet(context: PairingStore().paymentContext(isSignedIn: true), onSave: { _ in })
        }
}
