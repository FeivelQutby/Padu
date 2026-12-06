//
//  MonthStrip.swift
//  Padu
//

import SwiftUI

// Deretan bulan di atas Recap. Bulan lalu bisa dipilih, bulan depan bergaris putus-putus.
struct MonthStrip: View {
    let months: [Date]
    let currentMonth: Date
    @Binding var selection: Date

    @State private var position = ScrollPosition(idType: Date.self)

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .bottom, spacing: 16) {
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
                    .font(.plusJakarta(13, .semibold))
                    .foregroundStyle(isSelected ? Color(.textOnBrand) : Color(ColorResource.textPrimary))
                    .frame(width: 46, height: 46)
                    .background {
                        if isSelected {
                            Circle()
                                .fill(Color(.brandPrimary))
                                .overlay {
                                    Circle().strokeBorder(Color(.backgroundSurface), lineWidth: 4)
                                }
                        } else if isFuture {
                            Circle()
                                .strokeBorder(Color(.brandPrimary), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                        }
                    }
            }
            .buttonStyle(.plain)
            // Bulan depan belum ada isinya
            .disabled(isFuture)
            .accessibilityLabel(month.formatted(.dateTime.month(.wide).year().locale(TransactionRecord.dateLocale)))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }

    // "Now" di bulan ini, tahun di bulan Januari dan di bulan paling awal
    private func label(for month: Date) -> String {
        if month == currentMonth { return "Now" }
        let calendar = Calendar.current
        if month == months.first || calendar.component(.month, from: month) == 1 {
            return String(calendar.component(.year, from: month))
        }
        return " "
    }
}
