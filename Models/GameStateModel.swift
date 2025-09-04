import Foundation

// Player State
public struct PlayerState: Codable, Equatable {
    public var uid: String
    public var professionId: String   // could be TEACHER, DOCTOR, etc
    public var cash: Int
    public var passiveIncome: Int
    public var fixedExpenses: Int
    public var positionIndex: Int     // position into current loop
    public var onFastTrack: Bool      // check if the player is on fastTrack or not
    public var skipTurns: Int         // if > 0 then you skip turn
    public var ownedAssets: [String]  // card IDs you bought, used for selling later

    public init(uid: String, professionId: String, cash: Int, passiveIncome: Int, fixedExpenses: Int) {
        self.uid = uid
        self.professionId = professionId
        self.cash = cash
        self.passiveIncome = passiveIncome
        self.fixedExpenses = fixedExpenses
        self.positionIndex = 0
        self.onFastTrack = false
        self.skipTurns = 0
        self.ownedAssets = []
    }
}

// Which card is available to draw depending on space type
public struct Decks: Codable, Equatable {
    public var smallDeal: [String]
    public var bigDeal: [String]
    public var expense: [String]
    public var market: [String]
    public var dream: [String]?   // optional we can make dream be available in the fastTrack instead of start
}

// Think of it as the "database" made from JSON Game Design member made
public struct GameCatalog {
    public let board: BoardSpec
    public let cardsById: [String: Card]
    public let professionsById: [String: Profession]

    public init(board: BoardSpec, cards: [Card], professions: [Profession]) {
        self.board = board
        self.cardsById = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0) })
        self.professionsById = Dictionary(uniqueKeysWithValues: professions.map { ($0.id, $0) })
    }
}

// Game engine state, persist this for Resume system
public struct GameState: Codable, Equatable {
    public var player: PlayerState
    public var decks: Decks
    public var rngSeed: UInt64

    public init(player: PlayerState, decks: Decks, rngSeed: UInt64) {
        self.player = player
        self.decks = decks
        self.rngSeed = rngSeed
    }
}

