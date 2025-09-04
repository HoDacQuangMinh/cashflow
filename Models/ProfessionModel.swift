import Foundation

// Starting template for players
public struct Profession: Codable, Equatable {
    public let id: String
    public let title: LocalizedText
    public let salary: Int            // per paycheck
    public let fixedExpenses: Int     // baseline fixedExpenses, can be changed by cards
    public let startingCash: Int
}

