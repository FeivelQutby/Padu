//
//  IncomeStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct IncomeStepView: View {
    @Binding var income: Int

    @State private var incomeText = ""
    @FocusState private var isIncomeFocused: Bool

    private let maxIncome = 999_999_999_999

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("What do you \(Text("earn").foregroundStyle(Color(.brandPrimary))) each\nmonth?"),
                subtitle: "You and your partner see each other's income, so planning is honest."
            )

            VStack(alignment: .leading, spacing: 12) {
                Text("Monthly income")
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(.textSecondary))

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Rp")
                        .font(.plusJakarta(24, .bold))
                        .foregroundStyle(Color(.textSecondary))

                    TextField("0", text: $incomeText)
                        .font(.plusJakarta(44, .heavy))
                        .foregroundStyle(Color(ColorResource.textPrimary))
                        .tint(Color(ColorResource.textPrimary))
                        .keyboardType(.numberPad)
                        .focused($isIncomeFocused)
                        .minimumScaleFactor(0.5)
                        .accessibilityLabel("Monthly income in rupiah")
                }

                HStack(spacing: 8) {
                    quickAddButton(millions: 1)
                    quickAddButton(millions: 5)
                    quickAddButton(millions: 10)
                }
            }
            .registerCard()

            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
                    .frame(width: 32, height: 32)
                    .background(Color(.brandAccentSoft), in: .circle)

                Text("Only you and your partner can see this. Change it anytime in Manage.")
                    .font(.plusJakarta(12))
                    .foregroundStyle(Color(.textSecondary))
            }
            .registerCard()
        }
        .contentShape(.rect)
        .onTapGesture { isIncomeFocused = false }
        .onAppear { incomeText = formatted(income) }
        .onChange(of: incomeText) {
            // Ambil angkanya saja, lalu tulis ulang pakai titik ribuan
            let digits = incomeText.filter(\.isWholeNumber)
            income = min(Int(digits) ?? 0, maxIncome)
            incomeText = formatted(income)
        }
    }

    private func formatted(_ value: Int) -> String {
        value == 0 ? "" : value.formatted(.number.locale(Locale(identifier: "id_ID")))
    }

    private func quickAddButton(millions: Int) -> some View {
        Button {
            incomeText = formatted(min(income + millions * 1_000_000, maxIncome))
        } label: {
            Text("+ \(millions) jt")
                .font(.plusJakarta(13, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(Color(.backgroundSurface), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    @Previewable @State var income = 9_000_000

    IncomeStepView(income: $income)
        .padding()
}
