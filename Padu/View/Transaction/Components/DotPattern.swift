//
//  DotPattern.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Digambar pakai Canvas supaya nggak perlu bikin ratusan view Circle
struct DotPattern: View {
    var spacing: CGFloat = 14
    var dotSize: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            for x in stride(from: spacing, to: size.width, by: spacing) {
                for y in stride(from: spacing, to: size.height, by: spacing) {
                    let dot = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                    context.fill(Path(ellipseIn: dot), with: .color(Color(.textOnBrand).opacity(0.1)))
                }
            }
        }
        // Titiknya cuma kelihatan di bagian tengah
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black, location: 0.45),
                    .init(color: .black, location: 0.75),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    DotPattern()
        .background(Color(.brandPrimary))
}
