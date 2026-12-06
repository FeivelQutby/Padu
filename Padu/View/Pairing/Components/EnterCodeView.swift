//
//  EnterCodeView.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

struct EnterCodeView: View {
    let userName: String
    let partnerName: String
    @Binding var code: String
    var onClose: () -> Void
    var onSubmit: () -> Void
    var onDismiss: () -> Void

    private let codeLength = 6

    private var isComplete: Bool {
        code.count == codeLength
    }

    var body: some View {
        PairingScaffold(onClose: onClose) {
            PairingDotCard(userName: userName, partnerName: partnerName)

            PairingTitle(
                title: "Enter invite code",
                subtitle: "Ask your partner for the code in Padu, or open the link they sent."
            )
            .padding(.top, 24)

            codeField
                .padding(.top, 20)
        } actions: {
            PairingButton(title: "Join", action: onSubmit)
                .disabled(!isComplete)
                .opacity(isComplete ? 1 : 0.45)
            PairingButton(title: "Not now", kind: .secondary, action: onDismiss)
        }
        .onChange(of: code) {
            // Cuma huruf dan angka, huruf besar, maksimal 6
            let cleaned = clean(code)
            if cleaned != code { code = cleaned }
        }
    }

    private var codeField: some View {
        HStack(spacing: 12) {
            TextField("Invite code", text: $code)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .tint(Color(.brandPrimary))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .submitLabel(.join)
                .onSubmit {
                    if isComplete { onSubmit() }
                }

            Button("Paste", action: paste)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 24)
        .frame(height: 52)
        .background(Color(.backgroundField), in: .capsule)
    }

    // Yang di-paste boleh kodenya saja atau link undangannya
    private func paste() {
        guard let text = UIPasteboard.general.string else { return }
        code = clean(text.components(separatedBy: "join/").last ?? text)
    }

    private func clean(_ text: String) -> String {
        String(text.uppercased().filter { $0.isLetter || $0.isNumber }.prefix(codeLength))
    }
}

#Preview {
    @Previewable @State var code = "K7M2QX"

    EnterCodeView(userName: "Dimas", partnerName: "Sari", code: $code, onClose: {}, onSubmit: {}, onDismiss: {})
        .background(Color(.backgroundScreen))
}
