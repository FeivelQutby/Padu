//
//  MainTabView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Transaction", systemImage: "creditcard") {
                ContentView()
            }
            Tab("Recap", systemImage: "calendar") {
                ContentView()
            }
            Tab("Manage", systemImage: "sun.max") {
                ContentView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
