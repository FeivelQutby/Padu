//
//  TransactionView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct TransactionView: View {
    let pairing: PairingStore

    private let records = TransactionRecord.samples

    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                if pairing.isPaired {
                    TransactionHeader(
                        bankName: "Blu",
                        totalSpent: "Rp520.000",
                        trend: "57% this month",
                        userName: pairing.userName,
                        userRole: pairing.userRole
                    )
                } else {
                    WaitingHeader(
                        partnerName: pairing.partnerName,
                        isInviteSent: pairing.status != .notInvited,
                        onInvite: { ShareSheet.presentInvite(for: pairing) }
                    )
                }

                // Belum ada yang bisa dicatat sebelum partner gabung
                scanButton
                    .disabled(!pairing.isPaired)
                    .opacity(pairing.isPaired ? 1 : 0.4)
                    .padding(.horizontal, 16)

                Group {
                    if pairing.isPaired {
                        recentExpenses
                    } else {
                        emptyExpenses
                    }
                }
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

    private var emptyExpenses: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Recent Expenses")
            EmptyExpensesCard(partnerName: pairing.partnerName)
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.plusJakarta(22, .bold))
            .foregroundStyle(Color(ColorResource.label))
            .accessibilityAddTraits(.isHeader)
    }

    private var recentExpenses: some View {
        VStack(spacing: 24) {
            HStack(alignment: .firstTextBaseline) {
                sectionTitle("Recent Expenses")

                Spacer()

                Button("View All") {
                    // TODO: buka daftar lengkap
                }
                .font(.plusJakarta(16))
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
    TransactionView(pairing: PairingStore())
}
