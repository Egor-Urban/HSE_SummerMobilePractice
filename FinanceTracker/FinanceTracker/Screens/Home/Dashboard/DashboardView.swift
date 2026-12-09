// ./FinanceTracker/FinanceTracker/Screens/Home/Dashboard/DashboardView.swift

import SwiftUI



struct DashboardView: View {
    let dataModule: DataModule


    var body: some View {
        let dashboard = DataProcessor.dashboard(transactions: dataModule.transactions, placeStore: dataModule.placeStore)

        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
                Text("Finance tracker")
                    .font(AppTheme.Font.screenTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.Color.textPrimary)

                Text("Dashboard")
                    .font(AppTheme.Font.sectionTitle)

                DashboardCard(items: dashboard)

                Text("Transactions")
                    .font(AppTheme.Font.sectionTitle)

                VStack(spacing: 0) {
                    let last10 = Array(
                        dataModule.transactions
                            .sorted { $0.date > $1.date }
                            .prefix(10)
                    )

                    ForEach(last10) { tx in
                        TransactionRow(transaction: tx)

                        if tx.id != last10.last?.id {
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
            .padding()
        }
    }
}
