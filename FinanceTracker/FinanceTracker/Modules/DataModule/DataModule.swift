// ./FinanceTracker/FinanceTracker/Modules/DataModule/DataModule.swift

import Foundation
import Combine
import Observation



@Observable
@MainActor
final class DataModule {
    var transactions: [Transaction] = []
    var placeStore: PlaceStore = PlaceStore(from: [], to: [], banks: [])


    init() {
        load_transactions()
        placeStore = loadPlaces()
    }


    func clearLocalFiles() {
        let fm = FileManager.default
        try? fm.removeItem(at: transactionsFileURL)
        try? fm.removeItem(at: placesFileURL)
        reloadTransactions()
        placeStore = loadPlaces()
    }


    private func load_transactions() {
        guard
            let url = Bundle.main.url(forResource: "transactions", withExtension: "json")
        else {
            print("transactions.json not found")

            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            transactions = try decoder.decode([Transaction].self, from: data)
        } catch {
            print("Failed to load transactions:", error)
        }
    }


    static func load_file(_ name: String, _ ext: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext),
            let text = try? String(contentsOf: url)
        else {
            return "Failed to load terms"
        }

        return text
    }
}
