import Foundation

// Card Types
public enum CardType: String, Codable {
    case smallDeal, bigDeal, expense, market, dream
}

// Type of card effects can be drawn
public enum EffectKind: String, Codable {
    case cash
    case passive
    case expenseFixed
    case modifier      // temporary rules tweak
    case message       // does nothing outside of narrative
}

// The card effects themselves
public struct CardEffect: Codable, Equatable {
    public let kind: EffectKind
    public let delta: Int      // amount
    public let tag: String?
}

// Localization
public struct LocalizedText: Codable, Equatable {
    public let en: String
    public let vi: String
}

// A card definition, for deal/dream
public struct Card: Codable, Equatable {
    public let id: String
    public let type: CardType
    public let title: LocalizedText
    public let desc:  LocalizedText
    public let cost: Int
    public let effects: [CardEffect]
    public let tags: [String]?
    public let weight: Int      // chance of drawing the card in the deck
}

