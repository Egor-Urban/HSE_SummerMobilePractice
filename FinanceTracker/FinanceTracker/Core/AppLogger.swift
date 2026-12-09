// ./FinanceTracker/FinanceTracker/Core/AppLogger.swift

import OSLog



enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier!

    static let network = Logger(subsystem: subsystem, category: "Network")
    static let auth = Logger(subsystem: subsystem, category: "Auth")
    static let ui = Logger(subsystem: subsystem, category: "UI")
    static let app = Logger(subsystem: subsystem, category: "App")
    static let transaction = Logger(subsystem: subsystem, category: "Transaction")
    static let sync = Logger(subsystem: subsystem, category: "Sync")


}
