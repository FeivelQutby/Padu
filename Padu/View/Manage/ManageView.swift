//
//  ManageView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

struct ManageView: View {
    let session: SessionStore

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var isConfirmingDelete = false
    @State private var isWorking = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("ManageView")

            // Sementara: tombol akun buat testing login. Pindahkan ke desain final nanti.
            // Hapus akun wajib ada di dalam app (aturan App Store).
            VStack(spacing: 12) {
                Button("Sign Out") {
                    Task { await run { try await session.signOut() } }
                }
                Button("Delete Account", role: .destructive) {
                    isConfirmingDelete = true
                }
            }
            .font(.plusJakarta(16, .bold))
            .disabled(isWorking)

            if let errorMessage {
                Text(errorMessage)
                    .font(.plusJakarta(13, .medium))
                    .foregroundStyle(Color(.error))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
            }
        }
        .confirmationDialog(
            "Permanently delete your account?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Account", role: .destructive) {
                Task {
                    await run { try await session.deleteAccount() }
                    // Akun baru nanti harus lewat onboarding lagi
                    if session.currentUser == nil {
                        hasSeenOnboarding = false
                    }
                }
            }
        } message: {
            Text("Your account and its data can't be recovered.")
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
        } catch {
            errorMessage = AuthError.unknown.localizedDescription
        }
    }
}

#Preview {
    ManageView(session: AppContainer.live().session)
}
