//
//  TransactionView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct TransactionView: View {
    let pairing: PairingStore
    let transactions: TransactionStore

    @Environment(\.scenePhase) private var scenePhase
    @State private var isScanning = false
    @State private var toast: ToastMessage?
    #if DEBUG
    @State private var showsShareDemo = false
    #endif

    var body: some View {
        NavigationStack {
            home
                .toast($toast)
                // Kirim pembayaran yang disimpan lewat Share Extension ke server
                .onAppear { transactions.uploadSharedPayments() }
                .onChange(of: scenePhase) {
                    if scenePhase == .active { transactions.uploadSharedPayments() }
                }
                .navigationDestination(isPresented: $isScanning) {
                    ReceiptDetailsView(pairing: pairing) { record in
                        add(record)
                        toast = .saved(partnerName: pairing.partnerName)
                    }
                }
                #if DEBUG
                .fullScreenCover(isPresented: $showsShareDemo) {
                    SharePaymentDemoView(pairing: pairing, onSave: add)
                }
                #endif
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: ExpenseListRoute.self) { route in
                    ExpenseListView(route: route, transactions: transactions)
                }
                .navigationDestination(for: UUID.self) { id in
                    if let record = transactions.records.first(where: { $0.id == id }) {
                        ExpenseDetailView(record: record, pairing: pairing) { transactions.update($0) }
                    }
                }
        }
    }

    private func add(_ record: TransactionRecord) {
        transactions.add(record)
    }

    // Contoh: "42% this month" artinya 42% dari income berdua sudah terpakai
    private var trendText: String {
        let combinedIncome = pairing.userIncome + pairing.partnerIncome
        guard let percent = transactions.percentOfIncome(combinedIncome: combinedIncome) else {
            return "This month"
        }
        return "\(percent)% this month"
    }

    private var home: some View {
        ScrollView {
            VStack(spacing: 26) {
                if pairing.isPaired {
                    TransactionHeader(
                        totalSpent: TransactionRecord.rupiah(transactions.spentThisMonth),
                        trend: trendText,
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
            // Sementara langsung ke hasil baca dummy, nanti pilih atau foto struk dulu
            isScanning = true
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
        #if DEBUG
        // Tahan tombolnya buat nyoba flow share dari app bank
        .contextMenu {
            Button("Simulate share from bank app") { showsShareDemo = true }
            // Dua toast ini belum punya pemicu asli karena upload dan cek koneksi belum ada
            Button("Show upload failed toast") { toast = .photoNotUploaded }
            Button("Show offline toast") { toast = .offline }
        }
        #endif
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

                NavigationLink("View All", value: ExpenseListRoute.all)
                .font(.plusJakarta(16))
                .foregroundStyle(Color(.labelSecondary))
                .buttonStyle(.plain)
            }

            if transactions.records.isEmpty {
                EmptyExpensesCard(partnerName: pairing.partnerName, isPaired: true)
            }

            // Lima terbaru, sisanya lewat "View All"
            ForEach(transactions.records.prefix(5)) { record in
                NavigationLink(value: record.id) {
                    TransactionRow(record: record)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    TransactionView(pairing: PairingStore(), transactions: TransactionStore())
}
