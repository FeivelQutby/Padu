//
//  NameStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct NameStepView: View {
    @Binding var name: String

    @FocusState private var isNameFocused: Bool

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("Hi there! What's your name?"),
                subtitle: "Your partner sees this on every record you share."
            )

            VStack(alignment: .leading, spacing: 12) {
                Text("Your name")
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(.textSecondary))

                TextField("Your name", text: $name)
                    .font(.plusJakarta(16, .bold))
                    .foregroundStyle(Color(.textPrimary))
                    .tint(Color(.brandPrimary))
                    .textContentType(.givenName)
                    .submitLabel(.done)
                    .focused($isNameFocused)
                    // initial: nama bawaan akun Apple/Google juga ikut dipotong
                    .onChange(of: name, initial: true) { _, value in
                        if value.count > ProfileDraft.maxNameLength {
                            name = String(value.prefix(ProfileDraft.maxNameLength))
                        }
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 52)
                    .background(Color(.backgroundField), in: .capsule)
            }
            .registerCard()
        }
        .contentShape(.rect)
        .onTapGesture { isNameFocused = false }
    }
}

#Preview {
    @Previewable @State var name = "Dimas"

    NameStepView(name: $name)
        .padding()
}
