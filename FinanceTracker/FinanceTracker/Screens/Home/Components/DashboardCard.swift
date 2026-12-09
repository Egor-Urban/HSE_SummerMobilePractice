// ./FinanceTracker/FinanceTracker/Screens/Home/Components/DashboardCard.swift

import SwiftUI



struct DashboardCard: View {
    let items: [DashboardItem]


    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                DashboardRow(item: item)

                if index != items.count - 1 {
                    Divider()
                        .padding(.horizontal)
                }
            }
        }
        .background(AppTheme.Color.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
        )
    }
}


private struct DashboardRow: View {
    let item: DashboardItem

    var body: some View {
        HStack {
            Text(item.name)
                .font(AppTheme.Font.body)
                .foregroundStyle(AppTheme.Color.textPrimary)

            Spacer()

            Text("\(Int(item.balance)) ₽")
                .font(AppTheme.Font.body)
                .foregroundStyle(
                    item.isTotal
                        ? AppTheme.Color.accent
                        : AppTheme.Color.textPrimary
                )
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
    }
}
