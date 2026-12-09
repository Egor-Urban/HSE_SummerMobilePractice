// ./FinanceTracker/FinanceTracker/App/FinanceTrackerApp.swift

// Version: 1.0
// Project: FinanceTracker
// Developer: Egor Urban

import SwiftUI
import OSLog



@main
struct FinanceTrackerApp: App {
    @State private var nav = NavigationManager.shared
    @State private var dataModule = DataModule()
    @State private var syncModule: SyncModule?


    init() {
        AppLogger.app.info("Application launched")
    }


    var body: some Scene {
        WindowGroup {
            currentScreen
                .environment(dataModule)
                .onChange(of: nav.currentScreen) { _, newScreen in
                    handle_screen_change(newScreen)
                }
                .background(AppTheme.Color.background)

        }
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch nav.currentScreen {
        case .loading:
            LoadingScreen()
        case .home:
            HomeScreen(dataModule: dataModule)
        case .networkError:
            NetworkErrorScreen()
        case .enterEmail(let email):
            EnterEmailScreen(email_arg: email)
        case .termsOfUse(let email):
            TermsOfUseScreen(email: email)
        case .enterOtp(let email):
            EnterOtpScreen(email: email)
        case .editTransaction(let uuid):
            EditTransactionView(uuid: uuid, dataModule: dataModule)
        }
    }


    private func handle_screen_change(_ screen: Screen) {
        switch screen {
        case .home:
            guard syncModule == nil else {
                return
            }
            let sync = SyncModule(dataModule: dataModule)
            syncModule = sync
            sync.start()
        case .enterEmail, .loading:
            syncModule?.stop()
            syncModule = nil
            dataModule.clearLocalFiles()
        default:
            break
        }
    }
}
