// ./FinanceTracker/FinanceTracker/Screens/Home/Components/TransactionRow.swift

import SwiftUI



struct TransactionRow: View {
    let transaction: Transaction


    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yy"

        return f
    }()


    private var icon: String {
        switch transaction.type {
        case .receipt: return "arrowshape.down.fill"
        case .waste: return "arrowshape.up.fill"
        case .selfAccount: return "creditcard.fill"
        }
    }


    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Circle()
                .fill(AppTheme.Color.accent)
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: icon)
                        .font(.callout)
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.label)
                    .font(.system(size: 15, weight: .medium))
                Text(DataProcessor.description(for: transaction))
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.Color.textSecondary)
            }

            Spacer()

            Text(Self.formatter.string(from: transaction.date))
                .font(.system(size: 13))
                .foregroundStyle(AppTheme.Color.textSecondary)
        }
        .padding(.vertical, 10)
        .padding(.horizontal)
    }
}
