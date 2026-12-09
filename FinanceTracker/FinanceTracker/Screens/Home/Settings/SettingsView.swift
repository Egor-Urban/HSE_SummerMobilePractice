// ./FinanceTracker/FinanceTracker/Screens/Home/Settings/SettingsView.swift

import SwiftUI
import OSLog



struct SettingsView: View {
    let data: DataModule
    private let auth = AuthModule()

    @State private var showPlaces = false


    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
                Text("Finance tracker")
                    .font(AppTheme.Font.screenTitle)
                    .fontWeight(.bold)

                Text("Settings")
                    .font(AppTheme.Font.sectionTitle)

                VStack(spacing: 0) {
                    SettingsRow(title: "Manage Places") {
                        showPlaces = true
                    }


                    Divider()

                    SettingsRow(title: "Remove account", role: .destructive) {
                        AppLogger.app.info("Remove account tapped")
                        Task {
                            await auth.deleteAccount()
                        }
                    }

                    Divider()

                    SettingsRow(title: "Log out", role: .destructive) {
                        AppLogger.app.info("Log out tapped")
                        Task {
                            await auth.logout()
                        }
                    }
                }
                .background(AppTheme.Color.surface)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                )
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(isPresented: $showPlaces) {
            PlacesSettingsView(data: data)
        }
    }
}


private struct SettingsRow: View {
    enum Role { case `default`, destructive }

    let title: String
    var role: Role = .default
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundStyle(role == .destructive ? Color.red : AppTheme.Color.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.md)
                .background(isPressed ? AppTheme.Color.surface.opacity(0.5) : Color.clear)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        ._onButtonGesture(
            pressing: { pressing in
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = pressing
                }
            }, perform: {})
    }
}
