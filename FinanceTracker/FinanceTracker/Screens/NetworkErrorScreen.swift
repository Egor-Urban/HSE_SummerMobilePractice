// ./FinanceTracker/FinanceTracker/Screens/NetworkErrorScreen.swift

import SwiftUI



struct NetworkErrorScreen: View {
    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "antenna.radiowaves.left.and.right.slash")
                .font(AppTheme.Font.icon)
                .foregroundStyle(AppTheme.Color.danger)
                .padding(.bottom, AppTheme.Spacing.lg)

            Text("No internet connection")
                .font(AppTheme.Font.sectionTitle)
                .padding(.bottom, AppTheme.Spacing.xs)

            Text("Check your connection and try again")
                .font(AppTheme.Font.body)
                .foregroundStyle(AppTheme.Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, AppTheme.Spacing.xxl)

            Button("Retry") {
                NavigationManager.shared.navigate(to: .loading)
            }
            .font(AppTheme.Font.button)
            .foregroundStyle(AppTheme.Color.surface)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Color.accent)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
        }
        .padding(AppTheme.Spacing.md)
    }
}
