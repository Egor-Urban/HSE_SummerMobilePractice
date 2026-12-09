// ./FinanceTracker/FinanceTracker/Screens/Home/Components/CustomTabBar.swift

import SwiftUI



struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    @Namespace private var tabNamespace
    @State private var animatingTab: TabItem? = nil


    var body: some View {
        HStack(spacing: 0) {
            tab_button(icon: "list.dash", title: "Dashboard", tab: .dashboard)
            tab_button(icon: "clock.fill", title: "History", tab: .history)
            tab_button(icon: "flag.fill", title: "Goals", tab: .goals)
            tab_button(icon: "gearshape.fill", title: "Settings", tab: .settings)
        }
        .frame(height: 60)
        .glassEffect()
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }


    @ViewBuilder
    private func tab_button(icon: String, title: String, tab: TabItem) -> some View {
        let isSelected = selectedTab == tab
        let isBouncing = animatingTab == tab

        Button {
            guard selectedTab != tab else {
                return
            }

            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            animatingTab = tab

            withAnimation(.spring(response: 0.4, dampingFraction: 0.65, blendDuration: 0)) {
                selectedTab = tab
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                animatingTab = nil
            }

        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(
                        .system(size: 18, weight: isSelected ? .semibold : .regular)
                    )
                    .scaleEffect(isBouncing ? 1.25 : 1.0)
                    .offset(y: isBouncing ? -2 : 0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isBouncing)

                Text(title)
                    .font(
                        .system(size: 11, weight: isSelected ? .semibold : .medium)
                    )
                    .opacity(isSelected ? 1 : 0.6)
                    .animation(.easeInOut(duration: 0.2), value: isSelected)
            }
            .foregroundStyle(
                isSelected
                    ? AppTheme.Color.accent
                    : AppTheme.Color.textSecondary
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .scaleEffect(
                isSelected
                    ? (isBouncing ? CGSize(width: 1.06, height: 1.04) : CGSize(width: 1.0, height: 1.0))
                    : CGSize(width: 1.0, height: 1.0)
            )
            .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isBouncing)
            .background {
                if isSelected {
                    Capsule()
                        .fill(AppTheme.Color.accent.opacity(0.15))
                        .matchedGeometryEffect(id: "indicator", in: tabNamespace)
                        .scaleEffect(isBouncing ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.45), value: isBouncing)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
