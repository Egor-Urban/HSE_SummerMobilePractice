// ./FinanceTracker/FinanceTracker/Modules/DataModule/DataModulePersistence.swift.swift

import Foundation
import OSLog



extension DataModule {
    var transactionsFileURL: URL { documents_url("transactions.json") }
    var placesFileURL: URL { documents_url("places.json") }


    func addFrom(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !placeStore.from.contains(trimmed) else {
            return
        }
        placeStore = PlaceStore(from: placeStore.from + [trimmed], to: placeStore.to, banks: placeStore.banks)
        persistPlaces(placeStore)
    }


    func addTo(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !placeStore.to.contains(trimmed) else {
            return
        }
        placeStore = PlaceStore(from: placeStore.from, to: placeStore.to + [trimmed], banks: placeStore.banks)
        persistPlaces(placeStore)
    }


    func removeFrom(at offsets: IndexSet) {
        let updated = placeStore.from.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map(\.element)
        placeStore = PlaceStore(from: updated, to: placeStore.to, banks: placeStore.banks)
        persistPlaces(placeStore)
    }


    func removeTo(at offsets: IndexSet) {
        let updated = placeStore.to.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map(\.element)
        placeStore = PlaceStore(from: placeStore.from, to: updated, banks: placeStore.banks)
        persistPlaces(placeStore)
    }


    func addBank(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !placeStore.banks.contains(trimmed) else {
            return
        }
        placeStore = PlaceStore(from: placeStore.from, to: placeStore.to, banks: placeStore.banks + [trimmed])
        persistPlaces(placeStore)
    }


    func removeBank(at offsets: IndexSet) {
        let updated = placeStore.banks.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map(\.element)
        placeStore = PlaceStore(from: placeStore.from, to: placeStore.to, banks: updated)
        persistPlaces(placeStore)
    }


    private func documents_url(_ filename: String) -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(filename)
    }


    func addTransaction(_ transaction: Transaction) {
        transactions.append(transaction)
        persistTransactions()
    }


    func updateTransaction(_ transaction: Transaction) {
        guard let index = transactions.firstIndex(where: { $0.id == transaction.id }) else {
            return
        }
        transactions[index] = transaction
        persistTransactions()
    }


    func deleteTransaction(id: UUID) {
        transactions.removeAll { $0.id == id }
        persistTransactions()
    }


    func persistTransactions() {
        ensure_documents_file_exists(filename: "transactions")
        write(encode(transactions), to: transactionsFileURL, label: "transactions")
    }


    func ensureFileExists(for file: String) {
        ensure_documents_file_exists(filename: file)
    }


    func reloadTransactions() {
        ensure_documents_file_exists(filename: "transactions")
        if let data = try? Data(contentsOf: transactionsFileURL) {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            transactions = (try? decoder.decode([Transaction].self, from: data)) ?? []
        }
    }


    func persistPlaces(_ store: PlaceStore) {
        ensure_documents_file_exists(filename: "places")
        write(encode(store), to: placesFileURL, label: "places")
    }


    func loadPlaces() -> PlaceStore {
        ensure_documents_file_exists(filename: "places")
        guard let data = try? Data(contentsOf: placesFileURL),
            let store = try? JSONDecoder().decode(PlaceStore.self, from: data)
        else {
            return PlaceStore(from: [], to: [], banks: [])
        }

        return store
    }


    private func ensure_documents_file_exists(filename: String) {
        let dest = documents_url("\(filename).json")
        guard !FileManager.default.fileExists(atPath: dest.path) else {
            return
        }
        if let src = Bundle.main.url(forResource: filename, withExtension: "json") {
            try? FileManager.default.copyItem(at: src, to: dest)
        }
    }


    private func encode<T: Encodable>(_ value: T) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        return try? encoder.encode(value)
    }


    private func write(_ data: Data?, to url: URL, label: String) {
        guard let data else {
            AppLogger.app.error("[\(label)] encode failed")

            return
        }
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            AppLogger.app.error("[\(label)] write failed: \(error)")
        }
    }
}
