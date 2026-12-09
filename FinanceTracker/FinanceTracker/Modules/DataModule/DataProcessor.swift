// ./FinanceTracker/FinanceTracker/Modules/DataModule/DataProcessor.swift

import Foundation



struct DashboardItem: Identifiable {
    let id = UUID()
    let name: String
    let balance: Double
    var isTotal: Bool = false
}


enum DataProcessor {
    static func dashboard(transactions: [Transaction], placeStore: PlaceStore) -> [DashboardItem] {
        var balances: [String: Double] = [:]

        for bank in placeStore.banks {
            balances[bank] = 0
        }

        for tx in transactions {
            switch tx.type {
            case .receipt:
                if let to = tx.to {
                    balances[to, default: 0] += tx.sum
                }
            case .waste:
                if let from = tx.from {
                    balances[from, default: 0] -= tx.sum
                }
            case .selfAccount:
                if let from = tx.from {
                    balances[from, default: 0] -= tx.sum
                }
                if let to = tx.to {
                    balances[to, default: 0] += tx.sum
                }
            }
        }

        let totalBalance = placeStore.banks.reduce(0) { $0 + (balances[$1] ?? 0) }

        var items = [DashboardItem(name: "All money", balance: totalBalance, isTotal: true)]
        for bank in placeStore.banks {
            items.append(DashboardItem(name: bank, balance: balances[bank] ?? 0))
        }

        return items
    }


    static func description(for transaction: Transaction) -> String {
        switch transaction.type {
        case .receipt:
            return "+\(Int(transaction.sum)) ₽ (\(transaction.to ?? ""))"
        case .waste:
            return "-\(Int(transaction.sum)) ₽ (\(transaction.from ?? ""))"
        case .selfAccount:
            return "\(Int(transaction.sum)) ₽ (\(transaction.from ?? "") → \(transaction.to ?? ""))"
        }
    }
}
