//
//  MainTabView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct MainTabView: View {
    let session: SessionStore
    let pairing: PairingStore
    let transactions: TransactionStore

    enum Page {
        case transaction, recap, manage
    }

    // Disimpan di RootView supaya tab-nya nggak balik ke awal setelah layar pairing ditutup
    @Binding var selection: Page
    var onInvite: () -> Void

    var body: some View {
        TabView(selection: $selection) {
            Tab(value: Page.transaction) {
                TransactionView(pairing: pairing, transactions: transactions)
            } label: {
                tabLabel("Transaction", page: .transaction,
                         selected: "creditcard.fill", unselected: "creditcard")
            }
            Tab(value: Page.recap) {
                RecapView(pairing: pairing, transactions: transactions)
            } label: {
                tabLabel("Recap", page: .recap,
                         selected: "calendar.badge", unselected: "calendar")
            }
            Tab(value: Page.manage) {
                ManageView(session: session, pairing: pairing, transactions: transactions, onInvite: onInvite)
            } label: {
                tabLabel("Manage", page: .manage,
                         selected: "sun.max", unselected: "sun.min")
            }
        }
        .tint(Color(.brandPrimary))
    }

    private func tabLabel(_ title: String, page: Page, selected: String, unselected: String) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: selection == page ? selected : unselected)
                // Tab bar otomatis pakai versi .fill, ini mematikannya
                .environment(\.symbolVariants, .none)
        }
    }
}

#Preview {
    @Previewable @State var page = MainTabView.Page.transaction

    MainTabView(session: AppContainer.live().session, pairing: PairingStore(), transactions: TransactionStore(),
                selection: $page, onInvite: {})
}
