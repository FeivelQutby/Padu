//
//  SplashView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Image("logo")
                .resizable()
                .frame(maxWidth: 284, maxHeight: 284)
            Text("Padu")
                .font(.plusJakarta(64, .heavy))
                .foregroundColor(Color(ColorResource.textPrimary))
            Text("Money, Together")
                .font(.plusJakarta(16, .medium))
                .foregroundColor(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppBackground()
        }
        .task {
            do {
                try await Task.sleep(for: .seconds(1.5))
                onFinish()
            } catch {}
        }
    }
}

#Preview {
    SplashView(onFinish: {})
}
