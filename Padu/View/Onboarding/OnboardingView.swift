//
//  OnboardingView.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import SwiftUI

// Satu halaman sambutan. "Get started" membuka sheet sign in, dan begitu login berhasil
// RootView pindah sendiri ke register.
struct OnboardingView: View {
    let signIn: SocialSignInViewModel

    @State private var isSigningIn = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                    .padding(.top, 72)

                receiptCard
                    .padding(.top, 56)

                VStack(spacing: 28) {
                    SampleRow(
                        name: "Dimas", role: .husband, title: "Warung Contoh",
                        caption: "Dimas · Essential · 12:15", amount: "-Rp85.000"
                    )
                    SampleRow(
                        name: "Sari", role: .wife, title: "Salary",
                        caption: "Sari · Income · 08:15", amount: "+Rp6.000.000"
                    )
                }
                .padding(.top, 32)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        // Cuma bisa digeser kalau layarnya kekecilan (misalnya iPhone SE)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Get started") { isSigningIn = true }
                .padding(.horizontal, 16)
                .padding(.bottom, 2)
        }
        .background {
            AppBackground()
        }
        .sheet(isPresented: $isSigningIn) {
            SignInSheet(signIn: signIn)
        }
    }

    private var header: some View {
        VStack(spacing: 16) {
            Text("Record money,\n\(Text("together").foregroundStyle(Color(.brandAccentStrong)))\(Text("."))")
                .font(.plusJakarta(40))
                .foregroundStyle(Color(.textPrimary))
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text("Share a payment from your bank app. Padu saves it for both of you.")
                .font(.plusJakarta(16))
                .foregroundStyle(Color(.textSecondary))
                .multilineTextAlignment(.center)
        }
    }

    private var receiptCard: some View {
        HStack(spacing: 16) {
            WelcomeReceiptThumbnail()

            VStack(alignment: .leading, spacing: 8) {
                Text("Receipt screenshot")
                    .font(.plusJakarta(18, .bold))
                    .foregroundStyle(Color(.textPrimary))

                Text("Shared from your payment app. The photo is saved and your partner can view it.")
                    .font(.plusJakarta(14))
                    .foregroundStyle(Color(.textSecondary))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.backgroundSurface), in: .rect(cornerRadius: 30))
        .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
        .accessibilityElement(children: .combine)
    }
}

// Contoh catatan di halaman sambutan
private struct SampleRow: View {
    let name: String
    let role: PartnerRole
    let title: String
    let caption: String
    let amount: String

    var body: some View {
        HStack(alignment: .center, spacing: 13) {
            PartnerAvatar(name: name, role: role, size: 38)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.plusJakarta(16, .semibold))
                    .foregroundStyle(Color(.textPrimary))
                Text(caption)
                    .font(.plusJakarta(12))
                    .foregroundStyle(Color(.textSecondary))
            }

            Spacer(minLength: 8)

            Text(amount)
                .font(.plusJakarta(16, .semibold))
                .foregroundStyle(Color(.textPrimary))
        }
        .accessibilityElement(children: .combine)
    }
}

// Pakai gambar "receiptSample" dari Assets kalau sudah ada. Kalau belum, gambar sketsa struk.
private struct WelcomeReceiptThumbnail: View {
    var body: some View {
        Group {
            if UIImage(named: "receiptSample") != nil {
                Image("receiptSample")
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: 92, height: 150)
        .clipShape(.rect(cornerRadius: 10))
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        ZStack {
            Color(.backgroundField)

            VStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(Color(.textOnBrand), Color(.partnerHusband))
                    .padding(.top, 14)

                ForEach(0..<6, id: \.self) { index in
                    Capsule()
                        .fill(Color(.textSecondary).opacity(0.25))
                        .frame(width: index.isMultiple(of: 2) ? 64 : 48, height: 4)
                }

                Spacer()
            }
        }
    }
}

#Preview {
    OnboardingView(signIn: AppContainer.live().makeSocialSignInViewModel())
}
