//
//  TransactionView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import PhotosUI
import SwiftUI

struct TransactionView: View {
    let pairing: PairingStore
    let transactions: TransactionStore

    @Environment(\.scenePhase) private var scenePhase
    @Environment(NetworkMonitor.self) private var network: NetworkMonitor?
    @State private var isScanning = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?
    @State private var toast: ToastMessage?
    #if DEBUG
    @State private var showsShareDemo = false
    #endif

    var body: some View {
        NavigationStack {
            home
                .toast($toast) { message in
                    // "Try again" di toast foto gagal (desain 08)
                    if message == .photoNotUploaded { transactions.retryFailedPhotos() }
                }
                .onChange(of: transactions.failedPhotoIds) { old, new in
                    if new.count > old.count { toast = .photoNotUploaded }
                }
                // Gambar struk yang dipilih langsung dibaca (desain 02)
                .onChange(of: pickedItem) {
                    Task { await openPickedImage() }
                }
                // Kirim pembayaran yang disimpan lewat Share Extension ke server
                .onAppear { transactions.uploadSharedPayments() }
                .onChange(of: scenePhase) {
                    if scenePhase == .active { transactions.uploadSharedPayments() }
                }
                .navigationDestination(isPresented: $isScanning) {
                    ReceiptDetailsView(pairing: pairing, image: pickedImage) { record in
                        transactions.add(record, photo: pickedImage)
                        showSavedToast()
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
                        ExpenseDetailView(record: record, pairing: pairing, transactions: transactions) {
                            transactions.update($0)
                        }
                    }
                }
        }
    }

    private func add(_ record: TransactionRecord) {
        transactions.add(record)
        showSavedToast()
    }

    // Offline: tetap tersimpan dan terkirim nanti (desain 11). Online: partner dikabari (desain 05)
    private func showSavedToast() {
        toast = network?.isOnline == false ? .offline : .saved(partnerName: pairing.partnerName)
    }

    private func openPickedImage() async {
        guard let pickedItem else { return }
        defer { self.pickedItem = nil }
        guard let data = try? await pickedItem.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        pickedImage = image
        isScanning = true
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
                        userRole: pairing.userRole,
                        userPhotoURL: pairing.userPhotoURL,
                        isEmpty: transactions.records.isEmpty,
                        banks: pairing.cardBanks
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
        .background(Color(.backgroundScreen))
    }

    // Pilih screenshot bukti bayar dari Photos. Kamera scanner (frame "Scanner" di Figma)
    // menyusul bersama pembacaan struk otomatis
    private var scanButton: some View {
        PhotosPicker(selection: $pickedItem, matching: .images) {
            HStack(spacing: 14) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 20, weight: .medium))
                Text("Scan Receipt")
                    .font(.plusJakarta(17, .bold))
            }
            .foregroundStyle(Color(.textOnBrand))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color(.brandPrimary), in: .capsule)
        }
        .buttonStyle(.plain)
        #if DEBUG
        // Tahan tombolnya buat nyoba flow share dari app bank
        .contextMenu {
            Button("Simulate share from bank app") { showsShareDemo = true }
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
            .foregroundStyle(Color(ColorResource.textPrimary))
            .accessibilityAddTraits(.isHeader)
    }

    private var recentExpenses: some View {
        VStack(spacing: 24) {
            HStack(alignment: .firstTextBaseline) {
                sectionTitle("Recent Expenses")

                Spacer()

                NavigationLink("View All", value: ExpenseListRoute.all)
                .font(.plusJakarta(16))
                .foregroundStyle(Color(.textSecondary))
                .buttonStyle(.plain)
            }

            if transactions.records.isEmpty {
                FirstReceiptGuideCard(partnerName: pairing.partnerName) {
                    // Contoh struk belum ada, sementara buka form catat pengeluaran
                    pickedImage = nil
                    isScanning = true
                }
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
