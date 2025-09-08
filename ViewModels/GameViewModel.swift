import Foundation

// Helper struct to make any GameEvent identifiable for SwiftUI sheets
struct IdentifiableGameEvent: Identifiable {
    let id = UUID()
    let event: any GameEvent
}

final class GameViewModel: ObservableObject {
    // MARK: - Public State for the UI
    @Published var effectsLog: [String] = []
    @Published var player: PlayerState
    @Published var showLoanSheet = false
    @Published var diceRollResult: [Int]?
    
    // These two properties handle the two different types of pop-ups
    @Published var pendingCard: Card? // For decision-based cards (Buy/Pass)
    @Published var pendingEvent: IdentifiableGameEvent? // For informational events (OK)

    // MARK: - Internals
    private(set) var engine: GameEngine!
    private(set) var catalog: GameCatalog!
    private var eventManager: EventManager!

    // MARK: - Init
    init() {
        // --- Setup Game Data ---
        let board = BoardSpec(
            ratRace: BoardLoop(spaces: [
                .init(id: "RR1", type: .paycheck), .init(id: "RR2", type: .smallDeal),
                .init(id: "RR3", type: .expense), .init(id: "RR4", type: .market),
                .init(id: "RR5", type: .paycheck), .init(id: "RR6", type: .bigDeal),
                .init(id: "RR7", type: .doodad), .init(id: "RR8", type: .jobLoss)
            ]),
            fastTrack: BoardLoop(spaces: [.init(id: "FT1", type: .dream)])
        )

        let profs = [
            Profession(id: "TEACHER", title: .init(en: "Teacher", vi: "Giáo viên"), salary: 500000, fixedExpenses: 300000, startingCash: 300000)
        ]

        let cards: [Card] = [
            Card(id: "SDR1", type: .smallDeal, title: .init(en: "Rent Room", vi: "Cho thuê"), desc: .init(en: "Rent a spare room.", vi: "Cho thuê phòng."), cost: 100000, effects: [.init(kind: .passive, delta: 50000, tag: nil)], tags: [], weight: 1),
            Card(id: "BDR1", type: .bigDeal, title: .init(en: "Buy Apartment", vi: "Mua chung cư"), desc: .init(en: "4-plex with good tenants.", vi: "Chung cư 4 phòng."), cost: 400000, effects: [.init(kind: .passive, delta: 200000, tag: nil)], tags: [], weight: 1),
            Card(id: "DR1", type: .dream, title: .init(en: "Build School", vi: "Xây trường"), desc: .init(en: "Fund a school.", vi: "Gây quỹ."), cost: 5000000, effects: [], tags: [], weight: 1)
        ]

        let catalog = GameCatalog(board: board, cards: cards, professions: profs)
        self.catalog = catalog

        let player = PlayerState(uid: "local", professionId: "TEACHER",
                                 cash: 300000, passiveIncome: 0, fixedExpenses: 300000, bankLoan: 0)

        let decks = Decks(smallDeal: ["SDR1"], bigDeal: ["BDR1"], expense: [], market: [], dream: ["DR1"])
        
        let gameState = GameState(player: player, decks: decks, rngSeed: UInt64(Date().timeIntervalSince1970))
        
        // --- Initialize Engine with Event Manager ---
        self.eventManager = EventManager()
        self.engine = GameEngine(catalog: catalog, initial: gameState, eventManager: eventManager)
        
        self.player = engine.playerSnapshot
        effectsLog.append("Game Ready. Your turn!")
    }

    // MARK: - Computed Properties for UI
    var profession: Profession? {
        catalog.professionsById[player.professionId]
    }

    // MARK: - User Actions
    func rollMoveResolve() {
        diceRollResult = nil
        
        let (d1, d2, e1) = engine.rollDice()
        append(e1)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
            self.diceRollResult = [d1, d2]
        })
        
        let steps = d1 + d2
        guard steps > 0 else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: { self.endOfStepUIUpdate() })
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            let e2 = self.engine.move(by: steps)
            self.append(e2)

            // This is the key logic: check for both cards and events
            let (e3, pendingId, event) = self.engine.resolveLanding()
            self.append(e3)

            if let event = event {
                self.pendingEvent = IdentifiableGameEvent(event: event)
            }

            if pendingId != nil {
                self.pendingCard = self.engine.pendingDecisionCard
            }
            
            self.endOfStepUIUpdate()
        })
    }
    
    // --- Actions for Card-based Pop-ups ---
    func buyPending() {
        guard let id = pendingCard?.id else { return }
        let fx = engine.apply(action: .buy(cardId: id))
        append(fx)
        pendingCard = nil
        endOfStepUIUpdate()
    }

    func passPending() {
        guard let id = pendingCard?.id else { return }
        let fx = engine.apply(action: .pass(cardId: id))
        append(fx)
        pendingCard = nil
        endOfStepUIUpdate()
    }
    
    // --- Actions for Event-based Pop-ups ---
    func dismissEvent() {
        pendingEvent = nil
        endTurn() // Automatically end turn after an event
    }
    
    // --- Other Game Actions ---
    func takeLoan(amount: Int) {
        let fx = engine.apply(action: .takeLoan(amount: amount))
        append(fx)
    }
    
    func repayLoan(amount: Int) {
        let fx = engine.apply(action: .repayLoan(amount: amount))
        append(fx)
    }

    func endTurn() {
        let fx = engine.apply(action: .endTurn)
        append(fx)
        endOfStepUIUpdate()
    }

    // MARK: - Private Helpers
    private func endOfStepUIUpdate() {
        player = engine.playerSnapshot
    }

    private func append(_ effects: [Effect]?) {
        guard let effects = effects else { return }
        for ef in effects {
            switch ef {
            case .moved(let to): effectsLog.append("Moved → \(to)")
            case .cashDelta(let v): effectsLog.append("Cash Δ \(v)")
            case .passiveDelta(let v): effectsLog.append("Passive Δ \(v)")
            case .expenseFixedDelta(let v): effectsLog.append("Expenses Δ \(v)")
            case .skipTurns(let n): effectsLog.append("Skip \(n) turns")
            case .enteredFastTrack: effectsLog.append("ENTERED FAST TRACK!")
            case .victory: effectsLog.append("VICTORY! 🎉")
            case .message(let m): effectsLog.append(m)
            }
        }
        if effectsLog.count > 100 { effectsLog.removeFirst(effectsLog.count - 100) }
    }
}


