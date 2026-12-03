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
            HStack{
                Circle()
                    .frame(width: 84)
                    .foregroundColor(Color(.husband))
                    .offset(x:15)
                Circle()
                    .frame(width: 84)
                    .foregroundColor(Color(.wife))
                    .offset(x:-15)
            }
            Text("Padu")
                .font(.plusJakarta(64, .heavy))
                .foregroundColor(Color(ColorResource.label))
            Text("Money, Together")
                .font(.plusJakarta(16, .medium))
                .foregroundColor(Color(.labelSecondary))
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
