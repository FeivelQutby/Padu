//
//  TransactionView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct TransactionView: View {
    private let records = TransactionRecord.samples

    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                TransactionHeader(totalSpent: "Rp8.520.000", trend: "57% this month")

                scanButton
                    .padding(.horizontal, 16)

                recentTransactions
                    .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        .background(Color.paduSurface)
    }

    private var scanButton: some View {
        Button {
            // TODO: buka scanner struk
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 20, weight: .medium))
                Text("Scan Receipt")
                    .font(.plusJakarta(17, .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color.paduButtonDark, in: .capsule)
        }
        .buttonStyle(.plain)
    }

    private var recentTransactions: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Recent Transactions")
                    .font(.plusJakarta(21, .bold))
                    .foregroundStyle(Color.paduText)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Button("View All") {
                    // TODO: buka daftar lengkap
                }
                .font(.plusJakarta(15))
                .foregroundStyle(Color.paduText.opacity(0.62))
                .buttonStyle(.plain)
            }

            ForEach(records) { record in
                TransactionRow(record: record)
            }
        }
    }
}

#Preview {
    MainTabView()
}
