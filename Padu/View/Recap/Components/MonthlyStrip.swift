//
//  MonthStrip.swift
//  Padu
//

import SwiftUI

// Deretan bulan di atas Recap. Cincin tiap bulan menunjukkan porsi bayar suami dan istri,
// bulan depan bergaris putus-putus.
struct MonthStrip: View {
    let months: [Date]
    let currentMonth: Date
    @Binding var selection: Date
    /// Porsi bayar suami (0...1) di bulan itu. nil kalau belum ada pengeluaran.
    let husbandShare: (Date) -> Double?

    @State private var position = ScrollPosition(idType: Date.self)

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(months, id: \.self) { month in
                    item(month)
                        .id(month)
                }
            }
            .padding(.horizontal, 16)
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollPosition($position, anchor: .center)
        .onAppear {
            position.scrollTo(id: selection, anchor: .center)
        }
    }

    private func item(_ month: Date) -> some View {
        let isSelected = month == selection
        let isFuture = month > currentMonth

        return VStack(spacing: 6) {
            Text(label(for: month))
                .font(.plusJakarta(11, .medium))
                .foregroundStyle(Color(.textSecondary))
                .frame(height: 13)

            Button {
                withAnimation { selection = month }
            } label: {
                Text(month.formatted(.dateTime.month(.abbreviated).locale(TransactionRecord.dateLocale)))
                    .font(.plusJakarta(13, isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Color(ColorResource.textPrimary) : Color(.textSecondary))
                    .frame(width: 50, height: 50)
                    .background { ring(for: month, isSelected: isSelected, isFuture: isFuture) }
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            // Bulan depan belum ada isinya
            .disabled(isFuture)
            .accessibilityLabel(month.formatted(.dateTime.month(.wide).year().locale(TransactionRecord.dateLocale)))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }

    @ViewBuilder
    private func ring(for month: Date, isSelected: Bool, isFuture: Bool) -> some View {
        if isFuture {
            Circle()
                .strokeBorder(Color(.textSecondary).opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        } else {
            ZStack {
                Circle()
                    .stroke(Color(.textSecondary).opacity(0.15), lineWidth: 1)

                if let share = husbandShare(month) {
                    // Suami mulai dari atas searah jarum jam, sisanya istri
                    arc(from: 0, to: share, color: PartnerRole.husband.color)
                    arc(from: share, to: 1, color: PartnerRole.wife.color)
                }
            }
            .padding(1.5)
            .opacity(isSelected ? 1 : 0.65)
        }
    }

    // Ada jarak kecil di antara dua busur
    @ViewBuilder
    private func arc(from start: Double, to end: Double, color: Color) -> some View {
        let gap = 0.04
        if end - start > gap * 2 {
            Circle()
                .trim(from: start + gap, to: end - gap)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }

    // Tahun di bulan Januari dan di bulan paling awal
    private func label(for month: Date) -> String {
        let calendar = Calendar.current
        if month == months.first || calendar.component(.month, from: month) == 1 {
            return String(calendar.component(.year, from: month))
        }
        return " "
    }
}
