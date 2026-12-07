//
//  DotGrid.swift
//  Padu
//

import SwiftUI

// Barisan titik yang terisi dari kiri, dipakai di kartu Recap.
// Dipakai di "Who paid" untuk pembagian suami dan istri.
struct DotGrid: View {
    var rows = 1
    /// 0...1, porsi titik yang diberi `filled`
    let fraction: Double
    let filled: Color
    let empty: Color
    var dot: CGFloat = 6
    var spacing: CGFloat = 2.9

    var body: some View {
        Canvas { context, size in
            let step = dot + spacing
            let columns = max(Int((size.width + spacing) / step), 1)
            let filledColumns = Int((Double(columns) * min(max(fraction, 0), 1)).rounded())

            for column in 0..<columns {
                for row in 0..<rows {
                    let rect = CGRect(x: CGFloat(column) * step, y: CGFloat(row) * step, width: dot, height: dot)
                    context.fill(Path(ellipseIn: rect), with: .color(column < filledColumns ? filled : empty))
                }
            }
        }
        .frame(height: CGFloat(rows) * dot + CGFloat(rows - 1) * spacing)
        .accessibilityHidden(true)
    }
}

#Preview {
    DotGrid(rows: 2, fraction: 0.6, filled: PartnerRole.husband.color, empty: PartnerRole.wife.color, dot: 4, spacing: 3)
        .padding()
}
