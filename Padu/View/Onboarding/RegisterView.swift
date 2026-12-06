//
//  RegisterView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct RegisterView: View {
    let signIn: SocialSignInViewModel
    var onBack: () -> Void
    var onFinish: (ProfileDraft) -> Void

    enum Step: Int {
        case signIn, profile, income, banks, walkthrough
    }

    @State private var step: Step

    // Disimpan ke profil begitu register selesai (lihat onFinish)
    @State private var name: String

    /// - Parameter signedInUser: kalau sudah login (baru sign in, atau app ditutup di tengah
    ///   register), langsung mulai dari langkah profile.
    init(
        signIn: SocialSignInViewModel,
        signedInUser: AppUser?,
        onBack: @escaping () -> Void,
        onFinish: @escaping (ProfileDraft) -> Void
    ) {
        self.signIn = signIn
        self.onBack = onBack
        self.onFinish = onFinish
        _step = State(initialValue: signedInUser == nil ? .signIn : .profile)
        _name = State(initialValue: signedInUser?.displayName ?? "")
    }
    @State private var role = PartnerRole.husband
    @State private var income = 0
    @State private var banks: Set<Bank> = []

    // Cuma profile, income, dan banks yang punya progress bar
    private let progressSteps: [Step] = [.profile, .income, .banks]

    private var canContinue: Bool {
        switch step {
        case .profile: !name.trimmingCharacters(in: .whitespaces).isEmpty
        case .income: income > 0
        case .banks: !banks.isEmpty
        case .walkthrough, .signIn: true
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            topBar

            ScrollView {
                stepContent
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollIndicators(.hidden)

            bottomBar
                .padding(.horizontal, 16)
                .padding(.bottom, 2)
        }
        .padding(.top, 4)
        .background {
            AppBackground()
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            // Di profile nggak ada back: sebelumnya cuma sign in, dan user sudah login
            if step != .profile {
                Button(action: goBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(ColorResource.textPrimary))
                        .frame(width: 40, height: 40)
                        .background(Color(.backgroundSurface).opacity(0.8), in: .circle)
                        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }

            if let index = progressSteps.firstIndex(of: step) {
                HStack(spacing: 18) {
                    ForEach(progressSteps.indices, id: \.self) { item in
                        Capsule()
                            .fill(item <= index ? Color(ColorResource.textPrimary) : Color(.backgroundSurface).opacity(0.6))
                            .frame(height: 5)
                    }
                }
                Text("\(index + 1)/\(progressSteps.count)")
                    .font(.plusJakarta(12, .bold))
                    .foregroundStyle(Color(.textSecondary))
            } else {
                Spacer()
            }
        }
        .frame(height: 40)
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .profile:
            ProfileStepView(name: $name, role: $role)
        case .income:
            IncomeStepView(income: $income)
        case .banks:
            BankStepView(selectedBanks: $banks)
        case .walkthrough:
            WalkthroughStepView()
        case .signIn:
            RegisterHeader(
                title: Text("Sign in to Padu"),
                subtitle: "So you and your partner can share records. We never post anything."
            )
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        if step == .signIn {
            SignInButtons(
                isLoading: signIn.isLoading,
                errorMessage: signIn.errorMessage,
                onApple: { Task { didSignIn(await signIn.signInWithApple()) } },
                onGoogle: { Task { didSignIn(await signIn.signInWithGoogle()) } }
            )
        } else {
            PrimaryButton(
                title: "Continue",
                action: goForward
            )
            .disabled(!canContinue)
        }
    }

    // Lanjut ke profile cuma kalau login berhasil. Nama diisi otomatis dari akun Apple/Google.
    private func didSignIn(_ user: AppUser?) {
        guard let user else { return }
        if name.trimmingCharacters(in: .whitespaces).isEmpty, let displayName = user.displayName {
            name = displayName
        }
        goForward()
    }

    private func goForward() {
        // Nggak ada langkah berikutnya artinya register sudah selesai
        guard let next = Step(rawValue: step.rawValue + 1) else {
            onFinish(ProfileDraft(
                name: name.trimmingCharacters(in: .whitespaces),
                role: role,
                incomeIdr: income,
                // Urutannya ikut urutan tile di layar
                banks: Bank.allCases.filter(banks.contains).map(\.rawValue)
            ))
            return
        }
        withAnimation { step = next }
    }

    private func goBack() {
        guard let previous = Step(rawValue: step.rawValue - 1) else {
            onBack()
            return
        }
        withAnimation { step = previous }
    }
}

#Preview {
    RegisterView(
        signIn: AppContainer.live().makeSocialSignInViewModel(),
        signedInUser: nil,
        onBack: {},
        onFinish: { _ in }
    )
}
