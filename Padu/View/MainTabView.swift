//
//  MainTabView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct MainTabView: View {
    let session: SessionStore

    var body: some View {
        TabView {
            Tab("Transaction", systemImage: "creditcard") {
                TransactionView()
            }
            Tab("Recap", systemImage: "calendar") {
                RecapView()
            }
            Tab("Manage", systemImage: "sun.max") {
                ManageView(session: session)
            }
        }
        .tint(Color(.brand))
    }
}

#Preview {
    MainTabView(session: AppContainer.live().session)
}
