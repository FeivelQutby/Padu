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
        .background(Color(.background))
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
            .foregroundStyle(Color(.onBrand))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color(.brand), in: .capsule)
        }
        .buttonStyle(.plain)
    }

    private var recentTransactions: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Recent Transactions")
                    .font(.plusJakarta(21, .bold))
                    .foregroundStyle(Color(ColorResource.label))
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Button("View All") {
                    // TODO: buka daftar lengkap
                }
                .font(.plusJakarta(15))
                .foregroundStyle(Color(.labelSecondary))
                .buttonStyle(.plain)
            }

            ForEach(records) { record in
                TransactionRow(record: record)
            }
        }
    }
}

#Preview {
    MainTabView(session: AppContainer.live().session)
}
