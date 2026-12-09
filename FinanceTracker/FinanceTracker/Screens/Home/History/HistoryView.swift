// ./FinanceTracker/FinanceTracker/Screens/Home/History/HistoryView.swift

import SwiftUI
import OSLog



struct HistoryView: View {
    let dataModule: DataModule


    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
                Text("Finance tracker")
                    .font(AppTheme.Font.screenTitle)
                    .fontWeight(.bold)

                Text("History")
                    .font(AppTheme.Font.sectionTitle)

                VStack(spacing: 0) {
                    let last1000 = Array(
                        dataModule.transactions
                            .sorted { $0.date > $1.date }
                            .prefix(1000)
                    )

                    ForEach(last1000) { tx in
                        HistoryRow(
                            transaction: tx,
                            onTap: { id in
                                open_transaction(id)
                            }
                        )

                        if tx.id != last1000.last?.id {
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


    private func open_transaction(_ id: UUID) {
        AppLogger.transaction.info("Opened transaction: \(id)")
        NavigationManager.shared.navigate(to: .editTransaction(uuid: id))

    }
}
