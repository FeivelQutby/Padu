//
//  RootView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct RootView: View {
    let container: AppContainer

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showSplash = true
    @State private var showRegister = false
    @State private var showPairing = false
    @State private var pairing: PairingStore
    @State private var transactions: TransactionStore
    @State private var page = MainTabView.Page.transaction
    @State private var signIn: SocialSignInViewModel

    init(container: AppContainer) {
        self.container = container
        _signIn = State(initialValue: container.makeSocialSignInViewModel())
        let pairing = container.makePairingStore()
        let transactions = container.makeTransactionStore()
        // Toggle "Partner payments" di Manage menentukan notifikasi muncul atau nggak
        transactions.shouldNotifyPartnerPayments = { pairing.notifiesPartnerPayments }
        _pairing = State(initialValue: pairing)
        _transactions = State(initialValue: transactions)
    }

    private var session: SessionStore {
        container.session
    }

    // Berubah kalau user ganti, atau pasangannya jadi lengkap / putus
    private var transactionScope: String {
        let pair = pairing.pair
        return "\(session.currentUser?.id ?? "-")|\(pair?.id ?? "-")|\(pair?.isComplete == true)"
    }

    // Splash ditahan sampai login dan status pairing sudah terbaca
    private var isReady: Bool {
        !showSplash
            && session.state != .loading
            && (session.currentUser == nil || !hasSeenOnboarding || pairing.isLoaded)
    }

    var body: some View {
        content
            // Share Extension butuh tahu siapa pasangannya
            .onChange(of: pairing.paymentContext(isSignedIn: session.currentUser != nil), initial: true) { _, context in
                context.save()
            }
            // Cek apakah masih ada sesi login tersimpan di HP ini
            .task {
                await session.restore()
            }
            // Profil dan pairing ikut akun yang lagi login
            .task(id: session.currentUser?.id) {
                await pairing.start(user: session.currentUser, createProfileIfMissing: hasSeenOnboarding)
            }
            // Izin notifikasi diminta begitu sudah berpasangan (notifikasi partner, desain 06)
            .onChange(of: pairing.isPaired, initial: true) { _, isPaired in
                guard isPaired else { return }
                Task { await container.notifier.requestPermission() }
            }
            // Status online dipakai toast offline (desain 11)
            .environment(container.network)
            // Pengeluaran bersama ikut pasangan yang lagi aktif
            .task(id: transactionScope) {
                transactions.start(userId: session.currentUser?.id, pair: pairing.pair)
            }
            // Selama belum paired, pairing dibuka lagi tiap app dijalankan
            .onChange(of: isReady) { _, ready in
                guard ready else { return }
                withAnimation {
                    showPairing = hasSeenOnboarding && session.currentUser != nil && !pairing.isPaired
                }
            }
            // Google Sign-In balik ke app lewat URL
            .onOpenURL { url in
                _ = container.googleSignIn.handle(url)
                // Kalau belum register, kodenya disimpan dulu dan dipakai begitu pairing muncul
                if pairing.receive(url), hasSeenOnboarding, !showSplash {
                    withAnimation { showPairing = true }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if !isReady {
            SplashView {
                withAnimation { showSplash = false }
            }
        } else if showPairing {
            PairingView(pairing: pairing) {
                // Habis paired tujuannya Home, selain itu balik ke tab sebelumnya
                if pairing.isPaired { page = .transaction }
                withAnimation { showPairing = false }
            }
        } else if hasSeenOnboarding {
            if session.currentUser != nil {
                MainTabView(session: session, pairing: pairing, transactions: transactions, selection: $page) {
                    withAnimation { showPairing = true }
                }
                    // Muncul di atas tab utama begitu partner accept
                    .fullScreenCover(isPresented: .constant(pairing.status == .paired)) {
                        PairedView(pairing: pairing, onGoHome: pairing.acknowledgePaired)
                            .background(Color(.background))
                    }
            } else {
                // Sudah pernah onboarding tapi sedang logout: cukup login ulang
                SignInView(signIn: signIn)
            }
        } else if showPairing {
            PairingView(pairing: pairing) {
                withAnimation { hasSeenOnboarding = true }
            }
        } else if showRegister {
            RegisterView(
                signIn: signIn,
                signedInUser: session.currentUser,
                onBack: { withAnimation { showRegister = false } },
                onFinish: { draft in
                    Task { await pairing.completeRegistration(draft) }
                    withAnimation {
                        hasSeenOnboarding = true
                        showPairing = true
                    }
                }
            )
        } else {
            OnboardingView {
                withAnimation { showRegister = true }
            }
        }
    }
}

#Preview {
    RootView(container: .live())
}
