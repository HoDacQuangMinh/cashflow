import Foundation

// Player State
public struct PlayerState: Codable, Equatable {
    public var uid: String
    public var professionId: String
    public var cash: Int
    public var passiveIncome: Int
    public var fixedExpenses: Int
    public var bankLoan: Int
    public var positionIndex: Int
    public var onFastTrack: Bool
    public var skipTurns: Int
    public var ownedAssets: [String]

    // THE FIX: Add bankLoan to the initializer
    public init(uid: String, professionId: String, cash: Int, passiveIncome: Int, fixedExpenses: Int, bankLoan: Int) {
        self.uid = uid
        self.professionId = professionId
        self.cash = cash
        self.passiveIncome = passiveIncome
        self.fixedExpenses = fixedExpenses
        self.bankLoan = bankLoan // Now it's correctly set
        self.positionIndex = 0
        self.onFastTrack = false
        self.skipTurns = 0
        self.ownedAssets = []
    }
}

// --- The rest of the file is unchanged ---
public struct Decks: Codable, Equatable {
    public var smallDeal: [String]
    public var bigDeal: [String]
    public var expense: [String]
    public var market: [String]
    public var dream: [String]?
}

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


