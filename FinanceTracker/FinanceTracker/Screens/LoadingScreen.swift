// ./FinanceTracker/FinanceTracker/Screens/LoadingScreen.swift

import SwiftUI



struct LoadingScreen: View {
    private let auth = AuthModule()


    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            ProgressView()
                .scaleEffect(1.5)

            Text("Loading")
                .font(AppTheme.Font.body)
                .foregroundStyle(AppTheme.Color.textSecondary)
        }
        .task {
            await auth.runStartupFlow()
        }
    }
}
