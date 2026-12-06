//
//  RecapCards.swift
//  Padu
//

import SwiftUI

// Kartu putih di Recap: per kategori, siapa yang bayar, dan top payees

struct RecapCardTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(Color(ColorResource.textPrimary))
            .accessibilityAddTraits(.isHeader)
    }
}

private extension View {
    func recapCard(cornerRadius: CGFloat = 28) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.backgroundSurface), in: .rect(cornerRadius: cornerRadius))
    }
}

// MARK: - Spend by Category

struct CategorySpendCard: View {
    let recap: MonthlyRecap

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            RecapCardTitle(title: "Spend by Category")

            CategoryRing(categories: recap.categories)
                .overlay {
                    VStack(spacing: 2) {
                        Text(TransactionRecord.rupiah(recap.total))
                            .font(.plusJakarta(16, .semibold))
                            .foregroundStyle(Color(ColorResource.textPrimary))
                        Text("TOTAL")
                            .font(.plusJakarta(11, .medium))
                            .foregroundStyle(Color(.textSecondary))
                    }
                }
                .frame(maxWidth: .infinity)

            VStack(spacing: 10) {
                ForEach(recap.categories) { item in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(RecapPalette.color(for: item.category))
                            .frame(width: 10, height: 10)
                        Text(item.category.rawValue)
                            .font(.plusJakarta(16))
                        Spacer()
                        Text(TransactionRecord.rupiah(item.amount))
                            .font(.plusJakarta(16, .semibold))
                        Text("\(item.percent)%")
                            .font(.plusJakarta(11, .medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(RecapPalette.color(for: item.category).opacity(0.18),
                                        in: .rect(cornerRadius: 10))
                    }
                    .foregroundStyle(Color(ColorResource.textPrimary))
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .recapCard()
    }
}

// Cincin titik: searah jarum jam dari atas, warnanya ikut porsi tiap kategori
struct CategoryRing: View {
    let categories: [MonthlyRecap.CategoryTotal]

    private let outerCount = 50
    private let innerCount = 36

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = min(size.width, size.height) / 2 - 4
            let colors = dotColors()

            for index in 0..<outerCount {
                drawDot(in: &context, center: center, radius: outerRadius, index: index,
                        count: outerCount, size: 7, color: colors[index])
            }
            for index in 0..<innerCount {
                drawDot(in: &context, center: center, radius: outerRadius - 18, index: index,
                        count: innerCount, size: 4, color: Color(.textSecondary).opacity(0.2))
            }
        }
        .frame(width: 176, height: 176)
        .accessibilityHidden(true)
    }

    private func drawDot(
        in context: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        index: Int,
        count: Int,
        size: CGFloat,
        color: Color
    ) {
        let angle = -Double.pi / 2 + 2 * Double.pi * Double(index) / Double(count)
        let point = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
        let rect = CGRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)
        context.fill(Path(ellipseIn: rect), with: .color(color))
    }

    // Bagi 50 titik sesuai porsi, sisanya ke kategori terbesar supaya totalnya pas
    private func dotColors() -> [Color] {
        let total = categories.reduce(0) { $0 + $1.amount }
        guard total > 0 else { return Array(repeating: Color(.backgroundField), count: outerCount) }

        var counts = categories.map { Int((Double($0.amount) / Double(total) * Double(outerCount)).rounded()) }
        if let largest = categories.indices.max(by: { categories[$0].amount < categories[$1].amount }) {
            counts[largest] += outerCount - counts.reduce(0, +)
        }

        var colors: [Color] = []
        for (item, count) in zip(categories, counts) where count > 0 {
            colors += Array(repeating: RecapPalette.color(for: item.category), count: count)
        }
        return Array(colors.prefix(outerCount))
            + Array(repeating: Color(.backgroundField), count: max(outerCount - colors.count, 0))
    }
}

// MARK: - Who paid

struct WhoPaidCard: View {
    let recap: MonthlyRecap
    let pairing: PairingStore

    private func name(for role: PartnerRole) -> String {
        role == pairing.userRole ? pairing.userName : pairing.partnerName
    }

    private var husbandShare: Double {
        guard recap.total > 0 else { return 0.5 }
        let husband = recap.payers.first { $0.role == .husband }?.amount ?? 0
        return Double(husband) / Double(recap.total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RecapCardTitle(title: "Who paid")

            DotGrid(
                rows: 2,
                fraction: husbandShare,
                filled: RecapPalette.color(for: .husband),
                empty: RecapPalette.color(for: .wife),
                spacing: 5.8
            )

            ForEach(recap.payers) { payer in
                HStack(spacing: 10) {
                    Circle()
                        .fill(RecapPalette.color(for: payer.role))
                        .frame(width: 10, height: 10)
                    Text("\(name(for: payer.role)) · \(payer.percent)%")
                        .font(.plusJakarta(16))
                    Spacer()
                    Text(TransactionRecord.rupiah(payer.amount))
                        .font(.plusJakarta(16, .semibold))
                }
                .foregroundStyle(Color(ColorResource.textPrimary))
                .accessibilityElement(children: .combine)
            }
        }
        .recapCard()
    }
}

// MARK: - Top payees

struct TopPayeesCard: View {
    let recap: MonthlyRecap

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RecapCardTitle(title: "Top payees")

            ForEach(recap.topPayees()) { payee in
                NavigationLink(value: ExpenseListRoute.payee(key: payee.key, title: payee.title, month: recap.month)) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(payee.title)
                                .font(.plusJakarta(16, .semibold))
                                .foregroundStyle(Color(ColorResource.textPrimary))
                            Text(payee.count == 1 ? "1 expense" : "\(payee.count) expenses")
                                .font(.plusJakarta(13))
                                .foregroundStyle(Color(.textSecondary))
                        }
                        Spacer()
                        Text(TransactionRecord.rupiah(payee.amount))
                            .font(.plusJakarta(16, .semibold))
                            .foregroundStyle(Color(ColorResource.textPrimary))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color(.textSecondary))
                            .frame(width: 16, height: 16)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .recapCard(cornerRadius: 24)
    }
}
