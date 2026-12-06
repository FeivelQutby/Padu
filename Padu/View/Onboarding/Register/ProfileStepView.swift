//
//  ProfileStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct ProfileStepView: View {
    @Binding var name: String
    @Binding var role: PartnerRole

    @FocusState private var isNameFocused: Bool

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("Tell us \(Text("about you").foregroundStyle(Color(.brandPrimary)))"),
                subtitle: "Your partner sees this on every record you share."
            )

            VStack(alignment: .leading, spacing: 12) {
                label("Your name")

                TextField("Your name", text: $name)
                    .font(.plusJakarta(16, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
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

                label("You are the")
                    .padding(.top, 8)

                HStack(spacing: 10) {
                    ForEach(PartnerRole.allCases, id: \.self) { option in
                        roleButton(option)
                    }
                }

                Text("Your role sets your color on records: blue or orange.")
                    .font(.plusJakarta(12))
                    .foregroundStyle(Color(.textSecondary))
                    .padding(.top, 4)
            }
            .registerCard()
        }
        .contentShape(.rect)
        .onTapGesture { isNameFocused = false }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.plusJakarta(13, .semibold))
            .foregroundStyle(Color(.textSecondary))
    }

    private func roleButton(_ option: PartnerRole) -> some View {
        let isSelected = role == option

        return Button {
            role = option
        } label: {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Text(option.title.prefix(1))
                        .font(.plusJakarta(15, .bold))
                        .foregroundStyle(Color(.textOnBrand))
                        .frame(width: 36, height: 36)
                        .background(option.color, in: .circle)

                    Spacer()

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Color(.textOnBrand), Color(ColorResource.textPrimary))
                    }
                }

                Text(option.title)
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(option.softColor, in: .rect(cornerRadius: 18))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(Color(ColorResource.textPrimary), lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var name = "Dimas"
    @Previewable @State var role = PartnerRole.husband

    ProfileStepView(name: $name, role: $role)
        .padding()
}
