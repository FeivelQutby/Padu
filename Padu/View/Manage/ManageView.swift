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
    let transactions: TransactionStore
    var onInvite: () -> Void

    private enum TextEdit {
        case name, income
    }

    @Environment(\.openURL) private var openURL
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
                PreferencesCard(pairing: pairing)
                accountCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color(.backgroundScreen))
        .onChange(of: draft) { _, value in
            if editing == .name, value.count > ProfileDraft.maxNameLength {
                draft = String(value.prefix(ProfileDraft.maxNameLength))
            }
        }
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
                .foregroundStyle(Color(ColorResource.textPrimary))
                .accessibilityAddTraits(.isHeader)
            Text("Your profile, income and shared settings")
                .font(.plusJakarta(13))
                .foregroundStyle(Color(.textSecondary))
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
                    .foregroundStyle(Color(.textSecondary))
                Spacer()
                Text(value)
                    .font(.plusJakarta(15, .bold))
                    .foregroundStyle(Color(ColorResource.textPrimary))
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(.textSecondary))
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
                           tint: Color(ColorResource.textPrimary), background: Color(.backgroundField)) {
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

            // Wajib ada untuk App Store (catatan Figma: Manage needs Privacy policy)
            accountRow("Privacy Policy", icon: "hand.raised",
                       tint: Color(ColorResource.textPrimary), background: Color(.backgroundField)) {
                openURL(AppLinks.privacyPolicy)
            }

            accountRow("Sign Out", icon: "rectangle.portrait.and.arrow.right",
                       tint: Color(ColorResource.textPrimary), background: Color(.backgroundField)) {
                Task { await run { try await session.signOut() } }
            }

            accountRow("Delete Account", icon: "trash",
                       tint: Color(.statusError), background: Color(.statusError).opacity(0.12)) {
                isConfirmingDelete = true
            }
            .confirmationDialog(
                "Permanently delete your account?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete Account", role: .destructive, action: deleteAccount)
            } message: {
                Text("You'll confirm with Apple or Google first. Your account, records and pairing are removed and can't be recovered.")
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.plusJakarta(13, .medium))
                    .foregroundStyle(Color(.statusError))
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
            let name = String(draft.prefix(ProfileDraft.maxNameLength))
                .trimmingCharacters(in: .whitespaces)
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
                // 1. Konfirmasi dulu lewat Apple/Google dan cek loginnya ke server. Kalau batal atau gagal, belum ada yang terhapus
                let confirmation = try await session.confirmIdentityForDeletion()
                // 2. Catatan, data pairing, dan profil dihapus, karena setelah akun hilang sudah nggak bisa
                try await transactions.deleteMyRecords()
                try await pairing.deleteMyData()
                // 3. Hapus akunnya (untuk Apple sekalian mencabut izin Sign in with Apple)
                try await session.deleteAccount(confirmedWith: confirmation)
            }
            // Bersihin sisa data akun yang dihapus
            if session.currentUser == nil {
                pairing.reset()
                PaymentStore.deleteAll()
            }
        }
    }

    private func run(_ action: () async throws -> Void) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await action()
        } catch AuthError.cancelled {
            // User menutup sheet Apple/Google, nggak perlu pesan error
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
    ManageView(session: AppContainer.live().session, pairing: PairingStore(), transactions: TransactionStore(), onInvite: {})
}
