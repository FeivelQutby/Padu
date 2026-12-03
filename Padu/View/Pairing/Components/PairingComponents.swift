//
//  PairingComponents.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Kerangka yang sama di semua layar pairing: tombol X, konten, lalu tombol di bawah
struct PairingScaffold<Content: View, Actions: View>: View {
    var onClose: (() -> Void)?
    @ViewBuilder var content: Content
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if let onClose {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color(ColorResource.label))
                            .frame(width: 44, height: 44)
                            .background(Color(.surface).opacity(0.8), in: .circle)
                            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
                Spacer()
            }
            .frame(height: 44)
            .padding(.horizontal, 24)
            .padding(.top, 4)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 16)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 16) {
                actions
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 6)
        }
    }
}

struct PairingTitle: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.plusJakarta(30))
                .foregroundStyle(Color(ColorResource.label))
                .accessibilityAddTraits(.isHeader)

            Text(subtitle)
                .font(.plusJakarta(15))
                .foregroundStyle(Color(.labelSecondary))
        }
    }
}

struct PairingButton: View {
    enum Kind {
        case primary, secondary
    }

    let title: String
    var kind = Kind.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.plusJakarta(16, .bold))
                .foregroundStyle(kind == .primary ? Color(.onBrand) : Color(ColorResource.label))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(kind == .primary ? Color(.brand) : Color(.field), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

// Sementara pakai inisial, ganti dengan foto kalau sudah ada
struct PartnerAvatar: View {
    let name: String
    let role: PartnerRole
    let size: CGFloat

    var body: some View {
        Text(name.prefix(1))
            .font(.plusJakarta(size * 0.4, .bold))
            .foregroundStyle(role.color)
            .frame(width: size, height: size)
            .background(role.softColor, in: .circle)
            .overlay {
                Circle().strokeBorder(Color(.surface), lineWidth: 2)
            }
            .accessibilityLabel(name)
    }
}
