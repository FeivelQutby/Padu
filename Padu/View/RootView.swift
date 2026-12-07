//
//  RootView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct RootView: View {
    let container: AppContainer

    // Splash cuma sekali waktu app dibuka
    @State private var hasLaunched = false
    @State private var showSplash = true
    @State private var showPairing = false
    // true selama register belum selesai, termasuk waktu pairing di akhir register.
    // Tanpa ini register hilang begitu profil tersimpan, dan back nggak bisa kembali ke langkah terakhir.
    @State private var isRegistering = false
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

    // ID user yang profil dan pairingnya sudah selesai dibaca
    private var loadedUserId: String? {
        guard let id = session.currentUser?.id, pairing.isLoaded(for: id) else { return nil }
        return id
    }

    // Splash ditahan sampai login dan status pairing sudah terbaca
    private var isReady: Bool {
        !showSplash
            && session.state != .loading
            && (session.currentUser == nil || loadedUserId != nil)
    }

    var body: some View {
        // Dibungkus ZStack supaya .task di bawah nggak ikut diulang tiap layarnya ganti
        ZStack {
            content
        }
        // Data register ditolak server: kasih tahu, dan bisa dikirim ulang tanpa ngetik lagi
        .alert("Couldn't save your profile", isPresented: isShowingSaveError, presenting: pairing.unsavedDraft) { draft in
            Button("Try again") { Task { await pairing.completeRegistration(draft) } }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("Your details weren't saved. Try sending them again.")
        }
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
            await pairing.start(user: session.currentUser)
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
        .onChange(of: isReady) { _, ready in
            guard ready else { return }
            withAnimation { hasLaunched = true }
        }
        // Selama belum paired, pairing dibuka lagi tiap app dijalankan atau habis login
        .onChange(of: loadedUserId) { _, id in
            guard id != nil else { return }
            showPairing = pairing.isRegistered && !pairing.isPaired
        }
        .onChange(of: session.currentUser?.id) { _, id in
            guard id == nil else { return }
            showPairing = false
            isRegistering = false
            page = .transaction
        }
        // Google Sign-In balik ke app lewat URL
        .onOpenURL { url in
            _ = container.googleSignIn.handle(url)
            // Kalau belum register, kodenya disimpan dulu dan dipakai begitu pairing muncul
            if pairing.receive(url), pairing.isRegistered {
                withAnimation { showPairing = true }
            }
        }
    }

    // Urutannya: belum login -> onboarding, login tapi profil belum lengkap -> register,
    // selain itu pairing atau tab utama
    @ViewBuilder
    private var content: some View {
        if !hasLaunched {
            SplashView {
                withAnimation { showSplash = false }
            }
        } else if let user = session.currentUser {
            if loadedUserId == nil {
                loading
            } else if pairing.loadFailed {
                loadError(user)
            } else if !pairing.isRegistered || isRegistering {
                register(for: user)
            } else if showPairing {
                PairingView(pairing: pairing) {
                    // Habis paired tujuannya Home, selain itu balik ke tab sebelumnya
                    if pairing.isPaired { page = .transaction }
                    withAnimation { showPairing = false }
                }
            } else {
                MainTabView(session: session, pairing: pairing, transactions: transactions, selection: $page) {
                    withAnimation { showPairing = true }
                }
                // Muncul di atas tab utama begitu partner accept
                .fullScreenCover(isPresented: .constant(pairing.status == .paired)) {
                    PairedView(pairing: pairing, onGoHome: pairing.acknowledgePaired)
                        .background(Color(.backgroundScreen))
                }
            }
        } else {
            OnboardingView(signIn: signIn)
        }
    }

    private func register(for user: AppUser) -> some View {
        RegisterView(signedInUser: user, pairing: pairing, onDone: finishRegistration)
            .onAppear { isRegistering = true }
    }

    // Done di pairing: ke Home. Kalau partner belum gabung, Home-nya versi "belum paired".
    private func finishRegistration() {
        if pairing.isPaired { page = .transaction }
        showPairing = false
        withAnimation { isRegistering = false }
    }

    private var isShowingSaveError: Binding<Bool> {
        Binding(
            get: { pairing.unsavedDraft != nil },
            set: { if !$0 { pairing.discardUnsavedDraft() } }
        )
    }

    private var loading: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                AppBackground()
            }
    }

    // Gagal baca profil: jangan dianggap belum register, nanti data lamanya ketimpa
    private func loadError(_ user: AppUser) -> some View {
        VStack(spacing: 16) {
            Text("Couldn't load your account. Check your connection and try again.")
                .font(.plusJakarta(15))
                .foregroundStyle(Color(.textSecondary))
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Try again") {
                Task { await pairing.start(user: user) }
            }
            Button("Sign Out") {
                Task { try? await session.signOut() }
            }
            .font(.plusJakarta(15, .bold))
            .foregroundStyle(Color(ColorResource.textPrimary))
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppBackground()
        }
    }
}

#Preview {
    RootView(container: .live())
}
