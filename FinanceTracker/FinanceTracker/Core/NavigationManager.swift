// ./FinanceTracker/FinanceTracker/Core/NavigationManager.swift

import SwiftUI
import OSLog



enum Screen: Equatable {
    case loading
    case home
    case networkError
    case enterEmail(email: String)
    case termsOfUse(email: String)
    case enterOtp(email: String)
    case editTransaction(uuid: UUID?)
}


@Observable
final class NavigationManager {
    static let shared = NavigationManager()


    private init() {}


    var currentScreen: Screen = .loading
    var selectedTab: TabItem = .dashboard
    private var history: [Screen] = []


    func navigate(to screen: Screen) {
        AppLogger.ui.debug("Navigate - \(String(describing: screen))")
        history.append(currentScreen)
        currentScreen = screen
    }


    func navigateBack() {
        guard let previous = history.popLast() else {
            return
        }
        AppLogger.ui.debug("Navigate back - \(String(describing: previous))")
        currentScreen = previous
    }


    func replace(with screen: Screen) {
        AppLogger.ui.debug("Replace - \(String(describing: screen))")
        currentScreen = screen
    }
}
