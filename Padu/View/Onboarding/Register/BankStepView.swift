//
//  BankStepView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Urutan case menentukan urutan chip di layar
enum Bank: String, CaseIterable, Identifiable {
    case bca = "BCA"
    case mandiri = "Mandiri"
    case bni = "BNI"
    case bri = "BRI"
    case cimbNiaga = "CIMB Niaga"
    case jago = "Jago"
    case seaBank = "SeaBank"
    case blu = "blu"
    case goPay = "GoPay"
    case ovo = "OVO"
    case dana = "DANA"
    case shopeePay = "ShopeePay"
    case linkAja = "LinkAja"

    var id: Self { self }
}

struct BankStepView: View {
    @Binding var selectedBanks: Set<Bank>

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("Which banks do you use?"),
                subtitle: "Pick the banks and e-wallets you pay from. Padu uses this to match your receipts."
            )

            VStack(alignment: .leading, spacing: 14) {
                Text("Banks and e-wallets")
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(.labelSecondary))

                FlowLayout(spacing: 8) {
                    ForEach(Bank.allCases) { bank in
                        bankChip(bank)
                    }
                }
            }
            .registerCard()

            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(ColorResource.label))
                    .frame(width: 32, height: 32)
                    .background(Color(.accentSoft), in: .circle)

                Text("We never connect to your accounts. You can edit this anytime in Manage.")
                    .font(.plusJakarta(12))
                    .foregroundStyle(Color(.labelSecondary))
            }
            .registerCard()
        }
    }

    private func bankChip(_ bank: Bank) -> some View {
        let isSelected = selectedBanks.contains(bank)

        return Button {
            // Tap sekali untuk pilih, tap lagi untuk batal
            if isSelected {
                selectedBanks.remove(bank)
            } else {
                selectedBanks.insert(bank)
            }
        } label: {
            Text(bank.rawValue)
                .font(.plusJakarta(14, .semibold))
                .foregroundStyle(isSelected ? Color(.brand) : Color(ColorResource.label))
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(isSelected ? Color(.essential) : Color(.field), in: .capsule)
                .overlay {
                    if isSelected {
                        Capsule()
                            .strokeBorder(Color(.brand), lineWidth: 1.5)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// Menyusun view ke samping, pindah baris kalau sudah nggak muat
private struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames = frames(for: subviews, maxWidth: proposal.width ?? .infinity)
        let width = frames.map(\.maxX).max() ?? 0
        let height = frames.map(\.maxY).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, frames(for: subviews, maxWidth: bounds.width)) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func frames(for subviews: Subviews, maxWidth: CGFloat) -> [CGRect] {
        var origin = CGPoint.zero
        var rowHeight: CGFloat = 0

        return subviews.map { subview in
            let size = subview.sizeThatFits(.unspecified)

            if origin.x > 0, origin.x + size.width > maxWidth {
                origin = CGPoint(x: 0, y: origin.y + rowHeight + spacing)
                rowHeight = 0
            }

            let frame = CGRect(origin: origin, size: size)
            origin.x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            return frame
        }
    }
}

#Preview {
    @Previewable @State var banks: Set<Bank> = [.bca, .goPay]

    BankStepView(selectedBanks: $banks)
        .padding()
}
