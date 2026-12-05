//
//  RecapDots.swift
//  Padu
//

import SwiftUI

// Warna titik di Recap lebih pekat daripada warna chip, supaya titik kecilnya kelihatan
enum RecapColor {
    static let husband = Color(red: 0.45, green: 0.56, blue: 0.83)
    static let wife = Color(red: 0.88, green: 0.66, blue: 0.43)

    static func partner(_ role: PartnerRole) -> Color {
        role == .husband ? husband : wife
    }

    static func category(_ category: ExpenseCategory) -> Color {
        switch category {
        case .essential: Color(.brand)
        case .secondary: Color(red: 0.50, green: 0.66, blue: 0.40)
        case .wants: wife
        case .unexpected: Color(red: 0.87, green: 0.77, blue: 0.40)
        }
    }
}

struct DotSegment {
    let share: Double
    let color: Color
}

// Bar dari titik-titik, tiap segmen dapat bagian kolom sesuai porsinya
struct DotBar: View {
    let segments: [DotSegment]
    var rest = Color.clear
    var rows = 1

    private let dot: CGFloat = 5
    private let step: CGFloat = 7.5

    var body: some View {
        Canvas { context, size in
            let columns = max(Int((size.width - dot) / step) + 1, 1)
            let gap = columns > 1 ? (size.width - dot) / CGFloat(columns - 1) : 0

            for column in 0..<columns {
                let position = (Double(column) + 0.5) / Double(columns)
                var end = 0.0
                let color = segments.first { segment in
                    end += segment.share
                    return position <= end
                }?.color ?? rest

                for row in 0..<rows {
                    let rect = CGRect(x: CGFloat(column) * gap, y: CGFloat(row) * step, width: dot, height: dot)
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .frame(height: dot + CGFloat(rows - 1) * step)
        .accessibilityHidden(true)
    }
}

// Donat dari titik-titik, plus lingkaran titik samar di dalamnya
struct DotRing: View {
    let segments: [DotSegment]

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2

            func draw(count: Int, radius: CGFloat, dot: CGFloat, color: (Double) -> Color) {
                for index in 0..<count {
                    let position = (Double(index) + 0.5) / Double(count)
                    // Mulai dari jam 12, searah jarum jam
                    let angle = position * 2 * .pi - .pi / 2
                    let rect = CGRect(x: center.x + radius * cos(angle) - dot / 2,
                                      y: center.y + radius * sin(angle) - dot / 2,
                                      width: dot, height: dot)
                    context.fill(Path(ellipseIn: rect), with: .color(color(position)))
                }
            }

            draw(count: 56, radius: radius - 4, dot: 6.5) { position in
                var end = 0.0
                return segments.first { segment in
                    end += segment.share
                    return position <= end
                }?.color ?? Color(.field)
            }
            draw(count: 40, radius: radius - 20, dot: 3.5) { _ in Color(.field) }
        }
        .accessibilityHidden(true)
    }
}
