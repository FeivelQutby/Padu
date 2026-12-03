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

    private enum Page {
        case transaction, recap, manage
    }

    @State private var selection = Page.transaction

    var body: some View {
        TabView(selection: $selection) {
            Tab(value: Page.transaction) {
                TransactionView(pairing: pairing)
            } label: {
                tabLabel("Transaction", page: .transaction,
                         selected: "creditcard.fill", unselected: "creditcard")
            }
            Tab(value: Page.recap) {
                RecapView()
            } label: {
                tabLabel("Recap", page: .recap,
                         selected: "calendar.badge", unselected: "calendar")
            }
            Tab(value: Page.manage) {
                ManageView(session: session)
            } label: {
                tabLabel("Manage", page: .manage,
                         selected: "sun.max", unselected: "sun.min")
            }
        }
        .tint(Color(.brand))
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
    MainTabView(session: AppContainer.live().session, pairing: PairingStore())
}
