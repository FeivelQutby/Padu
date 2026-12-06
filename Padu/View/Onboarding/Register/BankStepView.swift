//
//  BankStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Urutan case menentukan urutan tile di layar
enum Bank: String, CaseIterable, Identifiable {
    case bca = "BCA"
    case bri = "BRI"
    case mandiri = "Mandiri"
    case bni = "BNI"
    case goPay = "GoPay"
    case shopeePay = "ShopeePay"
    case dana = "DANA"
    case ovo = "OVO"

    enum Category: String, CaseIterable, Identifiable {
        case bank = "Banks"
        case eWallet = "E-wallet"

        var id: Self { self }
    }

    var id: Self { self }

    var category: Category {
        switch self {
        case .bca, .bri, .mandiri, .bni: .bank
        case .goPay, .shopeePay, .dana, .ovo: .eWallet
        }
    }

    // Nama image set di Assets. Kalau belum ada, tile-nya pakai teks.
    var logoName: String {
        switch self {
        case .bca: "BCAlogo"
        case .bri: "BRIlogo"
        case .mandiri: "Mandirilogo"
        case .bni: "BNIlogo"
        case .goPay: "GoPaylogo"
        case .shopeePay: "ShopeePaylogo"
        case .dana: "DANAlogo"
        case .ovo: "OVOlogo"
        }
    }

    // Nama image set kartu yang tampil di Home
    var cardName: String {
        switch self {
        case .bca: "BCAcard"
        case .bri: "BRIcard"
        case .mandiri: "mandiricard"
        case .bni: "BNIcard"
        case .goPay: "GoPaycard"
        case .shopeePay: "ShopeePaycard"
        case .dana: "DANAcard"
        case .ovo: "OVOcard"
        }
    }
}

struct BankStepView: View {
    @Binding var selectedBanks: Set<Bank>

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            RegisterHeader(
                title: Text("Which banks do you use?"),
                subtitle: "Padu uses this to match your receipts."
            )

            ForEach(Bank.Category.allCases) { category in
                categoryCard(category)
            }
        }
    }

    private func categoryCard(_ category: Bank.Category) -> some View {
        let banks = Bank.allCases.filter { $0.category == category }
        let selectedCount = banks.filter(selectedBanks.contains).count

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(category.rawValue)
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(ColorResource.textPrimary))

                Spacer()

                Text("\(selectedCount) selected")
                    .font(.plusJakarta(13))
                    .foregroundStyle(Color(.textSecondary))
            }
            .padding(.horizontal, 4)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(banks) { bank in
                    bankTile(bank)
                }
            }
        }
        .padding(.vertical, 4)
        .registerCard()
    }

    private func bankTile(_ bank: Bank) -> some View {
        let isSelected = selectedBanks.contains(bank)
        let shape = RoundedRectangle(cornerRadius: 16)

        return Button {
            // Tap sekali untuk pilih, tap lagi untuk batal
            if isSelected {
                selectedBanks.remove(bank)
            } else {
                selectedBanks.insert(bank)
            }
        } label: {
            shape
                .fill(isSelected ? Color(.categoryEssential) : Color(.backgroundSurface).opacity(0.7))
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    bankLogo(bank)
                        .padding(.horizontal, 8)
                }
                .overlay {
                    shape.strokeBorder(
                        isSelected ? Color(.brandPrimary) : Color(.backgroundSurface),
                        lineWidth: isSelected ? 2 : 1
                    )
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(.textOnBrand), Color(.brandPrimary))
                            .padding(6)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(bank.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func bankLogo(_ bank: Bank) -> some View {
        if UIImage(named: bank.logoName) != nil {
            Image(bank.logoName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 36)
        } else {
            Text(bank.rawValue)
                .font(.plusJakarta(13, .bold))
                .foregroundStyle(Color(ColorResource.textPrimary))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

#Preview {
    @Previewable @State var banks: Set<Bank> = [.bri, .bni, .ovo]

    BankStepView(selectedBanks: $banks)
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background {
            AppBackground()
        }
}
