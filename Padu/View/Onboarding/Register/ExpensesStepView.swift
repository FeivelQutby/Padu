//
//  ExpensesStepView.swift
//  Padu
//

import SwiftUI

// Pengeluaran yang rutin dibayar, dipilih waktu register
enum FrequentExpense: String, CaseIterable, Identifiable {
    case groceries = "Groceries"
    case rent = "Rent"
    case utilities = "Utilities"
    case transport = "Transport"
    case diningOut = "Dining out"
    case subscriptions = "Subscriptions"
    case internet = "Internet"
    case health = "Health"
    case kids = "Kids"
    case pets = "Pets"

    var id: Self { self }
}

struct ExpensesStepView: View {
    @Binding var selected: Set<FrequentExpense>

    var body: some View {
        VStack(spacing: 24) {
            RegisterHeader(
                title: Text("Which expenses do you pay often?"),
                subtitle: "Pick the ones you share. Padu pre-sorts them when you record."
            )

            VStack(alignment: .leading, spacing: 14) {
                Text("Pick all that apply")
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(Color(.textSecondary))

                WrapLayout(spacing: 10) {
                    ForEach(FrequentExpense.allCases) { expense in
                        chip(expense)
                    }
                }
            }
            .registerCard()

            RegisterNote(text: "Only you and your partner see this. Change it anytime in Manage.")
        }
    }

    private func chip(_ expense: FrequentExpense) -> some View {
        let isSelected = selected.contains(expense)

        return Button {
            if isSelected {
                selected.remove(expense)
            } else {
                selected.insert(expense)
            }
        } label: {
            Text(expense.rawValue)
                .font(.plusJakarta(14, isSelected ? .bold : .medium))
                .foregroundStyle(Color(.textPrimary))
                .padding(.horizontal, 16)
                .frame(height: 38)
                .background(isSelected ? Color(.brandAccentSoft) : Color(.backgroundSurface).opacity(0.7), in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color(.brandPrimary) : Color(.backgroundSurface),
                            lineWidth: isSelected ? 2 : 1
                        )
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// Chip turun ke baris berikutnya kalau sudah nggak muat
private struct WrapLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(in: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(in: bounds.width, subviews: subviews)
        for (subview, origin) in zip(subviews, result.origins) {
            subview.place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }

    private func arrange(in width: CGFloat, subviews: Subviews) -> (origins: [CGPoint], size: CGSize) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            maxX = max(maxX, x - spacing)
        }
        return (origins, CGSize(width: maxX, height: y + rowHeight))
    }
}

#Preview {
    @Previewable @State var selected: Set<FrequentExpense> = [.groceries, .rent]

    ExpensesStepView(selected: $selected)
        .padding()
}
