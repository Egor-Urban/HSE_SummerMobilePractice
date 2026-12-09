// ./FinanceTracker/FinanceTracker/Screens/Home/HomeScreen.swift

import SwiftUI



struct HomeScreen: View {
    let dataModule: DataModule

    private var nav: NavigationManager { NavigationManager.shared }


    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            content

            FloatingAddButton {
                NavigationManager.shared.navigate(to: .editTransaction(uuid: nil))
            }
            .padding(.trailing, AppTheme.Spacing.lg)
            .padding(.bottom, 90)

            CustomTabBar(
                selectedTab: Binding(get: { nav.selectedTab }, set: { nav.selectedTab = $0 })
            )
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .background(AppTheme.Color.background)
    }


    @ViewBuilder
    private var content: some View {
        switch nav.selectedTab {
        case .dashboard:
            DashboardView(dataModule: dataModule)
        case .history:
            HistoryView(dataModule: dataModule)
        case .goals:
            GoalsView()
        case .settings:
            SettingsView(data: dataModule)
        }
    }
}
