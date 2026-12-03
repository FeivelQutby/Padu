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
    case mandiri = "Mandiri"
    case bni = "BNI"
    case bri = "BRI"
    case cimbNiaga = "CIMB Niaga"
    case bsi = "BSI"
    case jago = "Jago"
    case blu = "blu"
    case seaBank = "SeaBank"
    case goPay = "GoPay"
    case ovo = "OVO"
    case dana = "DANA"
    case shopeePay = "ShopeePay"
    case linkAja = "LinkAja"

    var id: Self { self }

    // nil artinya logonya belum ada di Assets, tile-nya pakai teks
    var logoName: String? {
        switch self {
        case .bca: "BCAlogo"
        case .mandiri: "Mandirilogo"
        case .bni: "BNIlogo"
        case .bri: "BRIlogo"
        case .cimbNiaga: "CIMBlogo"
        case .bsi: "BSIlogo"
        case .jago: "Jagologo"
        case .blu: "blulogo"
        case .seaBank, .goPay, .ovo, .dana, .shopeePay, .linkAja: nil
        }
    }

    // Yang punya logo dianggap populer dan tampil tanpa harus dicari
    var isPopular: Bool {
        logoName != nil
    }
}

struct BankStepView: View {
    @Binding var selectedBanks: Set<Bank>

    @State private var query = ""
    @FocusState private var isSearchFocused: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var visibleBanks: [Bank] {
        if isSearching {
            let keyword = query.trimmingCharacters(in: .whitespaces)
            return Bank.allCases.filter { $0.rawValue.localizedCaseInsensitiveContains(keyword) }
        }
        // Bank di luar daftar populer tetap kelihatan kalau sudah dipilih
        return Bank.allCases.filter { $0.isPopular || selectedBanks.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            RegisterHeader(
                title: Text("Which banks do you use?"),
                subtitle: "Padu uses this to match your receipts."
            )

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(isSearching ? "Search results" : "Popular banks")
                        .font(.plusJakarta(13, .semibold))
                        .foregroundStyle(Color(ColorResource.label))

                    Spacer()

                    Text("\(selectedBanks.count) selected")
                        .font(.plusJakarta(13))
                        .foregroundStyle(Color(.labelSecondary))
                }

                searchField

                if visibleBanks.isEmpty {
                    Text("No banks found")
                        .font(.plusJakarta(13))
                        .foregroundStyle(Color(.labelSecondary))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                } else {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(visibleBanks) { bank in
                            bankTile(bank)
                        }
                    }
                }
            }
            .registerCard()

            Text("Can't find yours? Search above, or add it later in Manage.")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(.labelSecondary))
                .accessibilityHidden(true)

            TextField("Search banks", text: $query)
                .font(.plusJakarta(16))
                .foregroundStyle(Color(ColorResource.label))
                .tint(Color(.brand))
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isSearchFocused)
        }
        .padding(.horizontal, 18)
        .frame(height: 46)
        .background(Color(.field), in: .capsule)
        .contentShape(.capsule)
        .onTapGesture { isSearchFocused = true }
    }

    private func bankTile(_ bank: Bank) -> some View {
        let isSelected = selectedBanks.contains(bank)
        let shape = RoundedRectangle(cornerRadius: 24)

        return Button {
            // Tap sekali untuk pilih, tap lagi untuk batal
            if isSelected {
                selectedBanks.remove(bank)
            } else {
                selectedBanks.insert(bank)
            }
        } label: {
            shape
                .fill(isSelected ? Color(.essential) : Color(.surface).opacity(0.7))
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    bankLogo(bank)
                        .padding(.horizontal, 12)
                }
                .overlay {
                    shape.strokeBorder(
                        isSelected ? Color(.brand) : Color(.surface),
                        lineWidth: isSelected ? 2 : 1
                    )
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color(.onBrand), Color(.brand))
                            .padding(10)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(bank.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func bankLogo(_ bank: Bank) -> some View {
        if let logoName = bank.logoName {
            Image(logoName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 48)
        } else {
            Text(bank.rawValue)
                .font(.plusJakarta(15, .bold))
                .foregroundStyle(Color(ColorResource.label))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

#Preview {
    @Previewable @State var banks: Set<Bank> = [.bni, .bri]

    BankStepView(selectedBanks: $banks)
        .padding()
}
