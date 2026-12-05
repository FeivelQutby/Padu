//
//  MonthStrip.swift
//  Padu
//

import SwiftUI

// Deretan bulan: yang lewat teks biasa, yang belum datang lingkaran putus-putus
struct MonthStrip: View {
    let months: [Date]
    @Binding var selection: Date

    private let currentMonth = Date.now.startOfMonth

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(months, id: \.self) { month in
                        item(month)
                            .id(month)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 6)
            }
            .scrollIndicators(.hidden)
            // Bulan lalu ditaruh paling kiri
            .onAppear { proxy.scrollTo(currentMonth.addingMonths(-1), anchor: .leading) }
            .onChange(of: selection) {
                withAnimation { proxy.scrollTo(selection, anchor: .center) }
            }
        }
    }

    private func item(_ month: Date) -> some View {
        let isSelected = month == selection
        let isFuture = month > currentMonth
        let isCurrent = month == currentMonth
        let isJanuary = Calendar.current.component(.month, from: month) == 1

        return VStack(spacing: 10) {
            Text(isCurrent ? "Now" : isJanuary ? month.yearText : " ")
                .font(.plusJakarta(12, isCurrent ? .medium : .regular))
                .foregroundStyle(Color(isCurrent ? ColorResource.label : ColorResource.labelSecondary))

            Button {
                withAnimation { selection = month }
            } label: {
                Text(month.monthText(.abbreviated))
                    .font(.plusJakarta(14, isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? Color(.onBrand) : Color(.brand))
                    .frame(width: 54, height: 54)
                    .background {
                        if isSelected {
                            Circle()
                                .fill(Color(.brand))
                                .overlay { Circle().strokeBorder(Color(.surface), lineWidth: 4) }
                                .shadow(color: .black.opacity(0.14), radius: 6, y: 3)
                        } else if isFuture {
                            Circle()
                                .strokeBorder(Color(.brand), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                        } else if isCurrent {
                            Circle()
                                .strokeBorder(Color(.brand), lineWidth: 1.2)
                        }
                    }
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            // Bulan yang belum datang belum punya recap
            .disabled(isFuture)
            .accessibilityLabel("\(month.monthText(.wide)) \(month.yearText)")
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}

#Preview {
    @Previewable @State var month = Date.now.startOfMonth

    MonthStrip(months: (-2...6).map { Date.now.startOfMonth.addingMonths($0) }, selection: $month)
        .background(Color(.background))
}
