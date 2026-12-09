// ./FinanceTracker/FinanceTracker/Modules/DataModule/Models/Place.swift

import Foundation



struct PlaceStore: Codable {
    let from: [String]
    let to: [String]
    let banks: [String]

    enum CodingKeys: String, CodingKey {
        case from = "From"
        case to = "To"
        case banks = "Banks"
    }
}


extension PlaceStore {
    var allFrom: [String] { banks + from }
    var allTo: [String] { banks + to }
}
