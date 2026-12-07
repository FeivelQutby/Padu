//
//  RegisterView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

/// Ke mana user diarahkan begitu register selesai
enum PairingEntry {
    /// "Invite my partner": kode dan link undangan
    case invite
    /// "I have an invite code": langsung ke input kode
    case code
}

// Enam langkah setelah login: nama, role, income, expenses, banks, lalu ajakan pairing
struct RegisterView: View {
    let pairing: PairingStore
    /// Dipanggil kalau user selesai dari pairing (Done, atau sudah paired), artinya register selesai
    var onDone: () -> Void

    enum Step: Int, CaseIterable {
        case name, role, income, expenses, banks, pair
    }

    @State private var step = Step.name
    // Pairing dibuka di dalam register, jadi tombol back-nya bisa kembali ke langkah "Pair with your partner"
    @State private var pairingEntry: PairingEntry?

    // Disimpan ke profil begitu register selesai (lihat onFinish)
    @State private var name: String
    @State private var role = PartnerRole.husband
    @State private var income = 0
    @State private var expenses: Set<FrequentExpense> = []
    @State private var banks: Set<Bank> = []

    /// - Parameter signedInUser: user yang baru login. Namanya diisi otomatis dari akun Apple/Google.
    init(signedInUser: AppUser?, pairing: PairingStore, onDone: @escaping () -> Void) {
        self.pairing = pairing
        self.onDone = onDone
        _name = State(initialValue: String((signedInUser?.displayName ?? "").prefix(ProfileDraft.maxNameLength)))
    }

    private var canContinue: Bool {
        switch step {
        case .name: !name.trimmingCharacters(in: .whitespaces).isEmpty
        case .income: income > 0
        case .banks: !banks.isEmpty
        case .role, .expenses, .pair: true
        }
    }

    var body: some View {
        if let entry = pairingEntry {
            PairingView(
                pairing: pairing,
                startsWithCode: entry == .code,
                onBack: { withAnimation { pairingEntry = nil } },
                onFinish: onDone
            )
        } else {
            steps
        }
    }

    private var steps: some View {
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
            // Di langkah pertama nggak ada back: sebelumnya cuma sign in, dan user sudah login
            if step != .name {
                Button(action: goBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(.textPrimary))
                        .frame(width: 40, height: 40)
                        .background(Color(.backgroundSurface).opacity(0.8), in: .circle)
                        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }

            HStack(spacing: 6) {
                ForEach(Step.allCases, id: \.self) { item in
                    Capsule()
                        .fill(item.rawValue <= step.rawValue ? Color(.textPrimary) : Color(.backgroundSurface).opacity(0.6))
                        .frame(height: 4)
                }
            }
            Text("\(step.rawValue + 1)/\(Step.allCases.count)")
                .font(.plusJakarta(12, .bold))
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(height: 40)
        .padding(.horizontal, 16)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(step.rawValue + 1) of \(Step.allCases.count)")
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case .name:
            NameStepView(name: $name)
        case .role:
            RoleStepView(role: $role)
        case .income:
            IncomeStepView(income: $income)
        case .expenses:
            ExpensesStepView(selected: $expenses)
        case .banks:
            BankStepView(selectedBanks: $banks)
        case .pair:
            PairStepView(userName: name)
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        if step == .pair {
            VStack(spacing: 12) {
                PrimaryButton(title: "Invite my partner") { finish(.invite) }
                OutlineButton(title: "I have an invite code") { finish(.code) }
            }
        } else {
            PrimaryButton(title: step == .banks ? "Continue" : "Next", action: goForward)
                .disabled(!canContinue)
        }
    }

    private func goForward() {
        guard let next = Step(rawValue: step.rawValue + 1) else { return }
        withAnimation { step = next }
    }

    private func goBack() {
        guard let previous = Step(rawValue: step.rawValue - 1) else { return }
        withAnimation { step = previous }
    }

    private func finish(_ entry: PairingEntry) {
        let draft = ProfileDraft(
                name: name.trimmingCharacters(in: .whitespaces),
                role: role,
                incomeIdr: income,
                // Urutannya ikut urutan tile di layar
                banks: Bank.allCases.filter(banks.contains).map(\.rawValue),
                expenses: FrequentExpense.allCases.filter(expenses.contains).map(\.rawValue)
        )
        // Profil disimpan dulu karena kode undangan dibuat dari profil
        Task { await pairing.completeRegistration(draft) }
        withAnimation { pairingEntry = entry }
    }
}

// Tombol bergaris tepi di bawah tombol utama
private struct OutlineButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.plusJakarta(17, .bold))
                .foregroundStyle(Color(.brandPrimary))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .overlay {
                    Capsule().strokeBorder(Color(.brandPrimary), lineWidth: 2)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    RegisterView(signedInUser: nil, pairing: PairingStore(), onDone: {})
}
