// ./FinanceTracker/FinanceTracker/Screens/Home/Goals/GoalsView.swift

import SwiftUI
import OSLog



struct GoalsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
            Text("Finance tracker")
                .font(AppTheme.Font.screenTitle)
                .fontWeight(.bold)

            Text("Goals")
                .font(AppTheme.Font.sectionTitle)

            Spacer()

            VStack(spacing: AppTheme.Spacing.md) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.Color.textSecondary)

                Text("Coming soon")
                    .font(.body)
                    .foregroundStyle(AppTheme.Color.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
