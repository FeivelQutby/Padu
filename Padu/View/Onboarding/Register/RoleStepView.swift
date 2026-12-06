//
//  RoleStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct RoleStepView: View {
    @Binding var role: PartnerRole

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("Are you the husband or the wife?"),
                subtitle: "Your role sets your color on records: blue or orange."
            )

            VStack(alignment: .leading, spacing: 12) {
                Text("You are the")
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(.textSecondary))

                HStack(spacing: 10) {
                    ForEach(PartnerRole.allCases, id: \.self) { option in
                        roleButton(option)
                    }
                }
            }
            .registerCard()
        }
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
                            .foregroundStyle(Color(.textOnBrand), Color(.textPrimary))
                    }
                }

                Text(option.title)
                    .font(.plusJakarta(17, .bold))
                    .foregroundStyle(Color(.textPrimary))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(option.softColor, in: .rect(cornerRadius: 18))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(Color(.textPrimary), lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var role = PartnerRole.husband

    RoleStepView(role: $role)
        .padding()
}
