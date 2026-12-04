//
//  ManageView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct ManageView: View {
    let session: SessionStore
    let pairing: PairingStore
    var onInvite: () -> Void

    private enum TextEdit {
        case name, income
    }

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var editing: TextEdit?
    @State private var draft = ""
    @State private var isPickingRole = false
    @State private var isConfirmingDelete = false
    @State private var isConfirmingUnpair = false
    @State private var isWorking = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                title

                PartnerStatusCard(pairing: pairing, onInvite: onInvite)

                IncomeCard(pairing: pairing) {
                    startEditing(.income, current: String(pairing.userIncome))
                }

                // Tanggal recap cuma bisa disepakati kalau sudah berdua
                if pairing.isPaired {
                    RecapDateCard(pairing: pairing)
                }

                profileCard
                CategoriesCard()
                PreferencesCard()
                accountCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color(.background))
        .alert(editing == .income ? "Your monthly income" : "Your name", isPresented: isEditing) {
            TextField(editing == .income ? "Income" : "Name", text: $draft)
                .keyboardType(editing == .income ? .numberPad : .default)
            Button("Cancel", role: .cancel) {}
            Button("Save", action: saveDraft)
        }
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Manage")
                .font(.plusJakarta(36))
                .foregroundStyle(Color(ColorResource.label))
                .accessibilityAddTraits(.isHeader)
            Text("Your profile, income and shared settings")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.labelSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            ManageCardTitle(title: "Your profile")
                .padding(.bottom, 6)

            profileRow("Name", value: pairing.userName) {
                startEditing(.name, current: pairing.userName)
            }

            profileRow("Role", value: pairing.userRole.title) {
                isPickingRole = true
            }
            .confirmationDialog("You are the", isPresented: $isPickingRole, titleVisibility: .visible) {
                ForEach(PartnerRole.allCases, id: \.self) { role in
                    Button(role.title) { pairing.userRole = role }
                }
            }
        }
        .manageCard()
    }

    private func profileRow(_ label: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(label)
                    .font(.plusJakarta(15))
                    .foregroundStyle(Color(.labelSecondary))
                Spacer()
                Text(value)
                    .font(.plusJakarta(15, .bold))
                    .foregroundStyle(Color(ColorResource.label))
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(.labelSecondary))
            }
            .frame(height: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    // Hapus akun wajib ada di dalam app (aturan App Store)
    private var accountCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            ManageCardTitle(title: "Account")
                .padding(.bottom, 4)

            // Belum ada desainnya, sementara di sini
            if pairing.isPaired {
                accountRow("Unpair from \(pairing.partnerName)", icon: "person.2.slash",
                           tint: Color(ColorResource.label), background: Color(.field)) {
                    isConfirmingUnpair = true
                }
                .confirmationDialog(
                    "Unpair from \(pairing.partnerName)?",
                    isPresented: $isConfirmingUnpair,
                    titleVisibility: .visible
                ) {
                    Button("Unpair", role: .destructive) {
                        Task { await run { try await pairing.unpair() } }
                    }
                } message: {
                    Text("You will stop seeing each other's records and income. You can pair again with a new invite.")
                }
            }

            accountRow("Sign Out", icon: "rectangle.portrait.and.arrow.right",
                       tint: Color(ColorResource.label), background: Color(.field)) {
                Task { await run { try await session.signOut() } }
            }

            accountRow("Delete Account", icon: "trash",
                       tint: Color(.error), background: Color(.error).opacity(0.12)) {
                isConfirmingDelete = true
            }
            .confirmationDialog(
                "Permanently delete your account?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete Account", role: .destructive, action: deleteAccount)
            } message: {
                Text("Your account and its data can't be recovered.")
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.plusJakarta(13, .medium))
                    .foregroundStyle(Color(.error))
            }
        }
        .manageCard()
        .disabled(isWorking)
    }

    private func accountRow(
        _ label: String,
        icon: String,
        tint: Color,
        background: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ManageIcon(name: icon, tint: tint, background: background)
                Text(label)
                    .font(.plusJakarta(15, .bold))
                    .foregroundStyle(tint)
                Spacer()
            }
            .frame(height: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var isEditing: Binding<Bool> {
        Binding(
            get: { editing != nil },
            set: { if !$0 { editing = nil } }
        )
    }

    private func startEditing(_ field: TextEdit, current: String) {
        draft = current
        editing = field
    }

    private func saveDraft() {
        switch editing {
        case .name:
            let name = draft.trimmingCharacters(in: .whitespaces)
            if !name.isEmpty { pairing.userName = name }
        case .income:
            if let income = Int(draft.filter(\.isNumber)), income > 0 {
                pairing.userIncome = income
            }
        case nil:
            break
        }
    }

    private func deleteAccount() {
        Task {
            await run {
                // Data pairing dan profil dihapus dulu, karena setelah akun hilang sudah nggak bisa
                try await pairing.deleteMyData()
                try await session.deleteAccount()
            }
            // Akun baru nanti harus lewat onboarding dan pairing lagi
            if session.currentUser == nil {
                pairing.reset()
                PaymentStore.deleteAll()
                hasSeenOnboarding = false
            }
        }
    }

    private func run(_ action: () async throws -> Void) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await action()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
        } catch let error as PairingError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = AuthError.unknown.localizedDescription
        }
    }
}

#Preview {
    ManageView(session: AppContainer.live().session, pairing: PairingStore(), onInvite: {})
}
