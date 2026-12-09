// ./FinanceTracker/FinanceTracker/Modules/DataModule/Models/Transaction.swift

import Foundation



enum TransactionType: String, Codable {
    case receipt = "Receipt"
    case waste = "Waste"
    case selfAccount = "Self-account"
}


struct Transaction: Identifiable, Codable {
    let id: UUID
    let label: String
    let type: TransactionType
    let from: String?
    let to: String?
    let sum: Double
    let date: Date
}
