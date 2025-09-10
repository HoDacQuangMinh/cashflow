/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Ho Dac Quang Minh
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 09/09/2025
*/
import Foundation
import SwiftUI
import AudioToolbox
import AVFoundation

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
    
    @Published var pendingCard: Card? // Decision-based popups
    @Published var pendingEvent: IdentifiableGameEvent? // Informational popups

    // MARK: - Internals
    private(set) var engine: GameEngine!
    private(set) var catalog: GameCatalog!
    private var eventManager: EventManager!

    // MARK: - Init
    init() {
        // Setup Game Data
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
            Profession(id: "TEACHER", title: .init(en: "Teacher", vi: "Giáo viên"), salary: 500_000, fixedExpenses: 300_000, startingCash: 300_000)
        ]

        let cards: [Card] = [
            Card(id: "SDR1", type: .smallDeal, title: .init(en: "Rent Room", vi: "Cho thuê"), desc: .init(en: "Rent a spare room.", vi: "Cho thuê phòng."), cost: 100_000, effects: [.init(kind: .passive, delta: 50_000, tag: nil)], tags: [], weight: 1),
            Card(id: "BDR1", type: .bigDeal, title: .init(en: "Buy Apartment", vi: "Mua chung cư"), desc: .init(en: "4-plex with good tenants.", vi: "Chung cư 4 phòng."), cost: 400_000, effects: [.init(kind: .passive, delta: 200_000, tag: nil)], tags: [], weight: 1),
            Card(id: "DR1", type: .dream, title: .init(en: "Build School", vi: "Xây trường"), desc: .init(en: "Fund a school.", vi: "Gây quỹ."), cost: 5_000_000, effects: [], tags: [], weight: 1)
        ]

        let catalog = GameCatalog(board: board, cards: cards, professions: profs)
        self.catalog = catalog

        let player = PlayerState(uid: "local", professionId: "TEACHER",
                                 cash: 300_000, passiveIncome: 0, fixedExpenses: 300_000, bankLoan: 0)

        let decks = Decks(smallDeal: ["SDR1"], bigDeal: ["BDR1"], expense: [], market: [], dream: ["DR1"])
        let gameState = GameState(player: player, decks: decks, rngSeed: UInt64(Date().timeIntervalSince1970))
        
        self.eventManager = EventManager()
        self.engine = GameEngine(catalog: catalog, initial: gameState, eventManager: eventManager)
        
        self.player = engine.playerSnapshot
        effectsLog.append("Game Ready. Your turn!")
    }

    // MARK: - Computed Properties
    var profession: Profession? { catalog.professionsById[player.professionId] }

    // MARK: - User Actions
    // MARK: - User Actions
    func rollMoveResolve() {
        diceRollResult = nil
        
        // Play dice roll sound
        AudioManager.shared.playSoundEffect(fileName: "roll", fileExtension: "wav")

        let (d1, d2, e1) = engine.rollDice()
        append(e1)
        
        // 🎲 Show dice roll result
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.diceRollResult = [d1, d2]
        }
        
        // ⏳ Hide dice after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.diceRollResult = nil
        }
        
        let steps = d1 + d2
        guard steps > 0 else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.endOfStepUIUpdate() }
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let e2 = self.engine.move(by: steps)
            self.append(e2)

            let (e3, pendingId, event) = self.engine.resolveLanding()
            self.append(e3)

            if let event = event {
                self.pendingEvent = IdentifiableGameEvent(event: event)
            }

            if pendingId != nil {
                self.pendingCard = self.engine.pendingDecisionCard
            }
            
            self.endOfStepUIUpdate()
        }
    }

    
    // Card Actions
    func buyPending() {
        guard let id = pendingCard?.id else { return }
        append(engine.apply(action: .buy(cardId: id)))
        pendingCard = nil
        endOfStepUIUpdate()
    }

    func passPending() {
        guard let id = pendingCard?.id else { return }
        append(engine.apply(action: .pass(cardId: id)))
        pendingCard = nil
        endOfStepUIUpdate()
    }
    
    // Event Actions
    func dismissEvent() {
        pendingEvent = nil
        endTurn()
    }
    
    // Loan Actions
    func takeLoan(amount: Int) { append(engine.apply(action: .takeLoan(amount: amount))) }
    func repayLoan(amount: Int) { append(engine.apply(action: .repayLoan(amount: amount))) }
    func endTurn() { append(engine.apply(action: .endTurn)); endOfStepUIUpdate() }

    // MARK: - Private Helpers
    private func endOfStepUIUpdate() { player = engine.playerSnapshot }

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


