import Foundation

// MARK: - Effects emitted to the UI layer
public enum Effect {
    case moved(to: Int)
    case cashDelta(Int)
    case passiveDelta(Int)
    case expenseFixedDelta(Int)
    case skipTurns(Int)
    case enteredFastTrack
    case victory
    case message(String)
}

// MARK: - Player input
public enum PlayerAction {
    case rollDice
    case buy(cardId: String)
    case pass(cardId: String)
    case takeLoan(amount: Int)
    case repayLoan(amount: Int)
    case endTurn
}

// MARK: - Turn phases
public enum TurnPhase: Equatable {
    case idle
    case rolled(steps: Int)
    case landed(SpaceType)
    case awaitingDecision(cardId: String)
    case resolved
}

// MARK: - Game Engine Protocol
public protocol GameEngineType {
    var phase: TurnPhase { get }
    var playerSnapshot: PlayerState { get }
    var pendingDecisionCard: Card? { get }
    mutating func rollDice() -> (d1: Int, d2: Int, effects: [Effect]?)
    mutating func move(by steps: Int) -> [Effect]?
    mutating func resolveLanding() -> (effects: [Effect]?, pendingCardId: String?, pendingEvent: (any GameEvent)?)
    mutating func apply(action: PlayerAction) -> [Effect]?
}

// MARK: - Game Engine Implementation
public struct GameEngine: GameEngineType {
    private var catalog: GameCatalog
    private var eventManager: EventManager
    public private(set) var state: GameState
    public private(set) var phase: TurnPhase = .idle
    private var rng: SplitMix64
    private var rr: [BoardSpace] { catalog.board.ratRace.spaces }
    private var ft: [BoardSpace] { catalog.board.fastTrack.spaces }
    
    init(catalog: GameCatalog, initial state: GameState, eventManager: EventManager) {
        precondition(catalog.professionsById[state.player.professionId] != nil, "Unknown professionId")
        self.catalog = catalog
        self.state = state
        self.eventManager = eventManager
        self.rng = SplitMix64(seed: state.rngSeed)

        if let prof = catalog.professionsById[state.player.professionId],
           state.player.fixedExpenses <= 0 {
            self.state.player.fixedExpenses = prof.fixedExpenses
        }
    }

    public var playerSnapshot: PlayerState { state.player }
    public var pendingDecisionCard: Card? {
        if case .awaitingDecision(let id) = phase { return catalog.cardsById[id] }
        return nil
    }

    public mutating func rollDice() -> (d1: Int, d2: Int, effects: [Effect]?) {
        guard case .idle = phase else { return (0, 0, [.message("Invalid action")]) }
        if state.player.skipTurns > 0 {
            let remaining = state.player.skipTurns
            state.player.skipTurns -= 1
            phase = .resolved
            return (0, 0, [.skipTurns(remaining), .message("Turn skipped")])
        }
        let d1 = rng.nextInt(1...6)
        let d2 = rng.nextInt(1...6)
        phase = .rolled(steps: d1 + d2)
        return (d1, d2, [.message("Rolled \(d1), \(d2)")])
    }

    public mutating func move(by steps: Int) -> [Effect]? {
        guard case .rolled = phase else { return [.message("Invalid action")] }
        let track = state.player.onFastTrack ? ft : rr
        guard !track.isEmpty else { phase = .resolved; return [.message("Board is empty")] }
        
        let newIndex = (state.player.positionIndex + steps)
        var effects: [Effect] = []
        if !state.player.onFastTrack && newIndex >= track.count {
            effects.append(contentsOf: resolvePaycheck())
        }
        
        state.player.positionIndex = newIndex % track.count
        let space = track[state.player.positionIndex].type
        phase = .landed(space)
        
        effects.append(.moved(to: state.player.positionIndex))
        effects.append(.message("Landed: \(space)"))
        return effects
    }
    
    public mutating func resolveLanding() -> (effects: [Effect]?, pendingCardId: String?, pendingEvent: (any GameEvent)?) {
        guard case .landed(let type) = phase else { return ([.message("Not landed")], nil, nil) }

        // Decision-based spaces use cards
        if type == .smallDeal || type == .bigDeal {
             let (fx, cid) = drawDeal(from: state.decks.smallDeal)
             return (fx, cid, nil)
        }

        // Automatic event spaces use the EventManager
        if type == .market || type == .doodad || type == .expense {
            let (effects, event) = eventManager.drawAndApply(to: &state, catalog: catalog)
            phase = .resolved
            return (effects, nil, event)
        }

        // Other spaces are handled by the switch
        switch type {
        case .paycheck:
            let fx = resolvePaycheck(); phase = .resolved; return (fx, nil, nil)
        case .payday:
            let fx = resolvePayday();   phase = .resolved; return (fx, nil, nil)
        case .jobLoss:
            state.player.skipTurns = 2; phase = .resolved
            return ([.skipTurns(2), .message("Job Loss: skip 2 turns")], nil, nil)
        case .dream:
            let (fx, cid) = drawDream()
            return (fx, cid, nil)
        case .victory:
            phase = .resolved; return ([.victory], nil, nil)
        default:
             phase = .resolved; return ([], nil, nil)
        }
    }

    // THE FIX: This function is now correctly marked as 'mutating'
    public mutating func apply(action: PlayerAction) -> [Effect]? {
        switch (phase, action) {
        case (.awaitingDecision(let cid), .buy(let id)) where id == cid:
            let card = catalog.cardsById[cid]!
            // THE FIX: Corrected function call
            let fx = apply(card: card, purchase: true)
            phase = .resolved
            return fx

        case (.awaitingDecision(let cid), .pass(let id)) where id == cid:
            phase = .resolved
            return [.message("Passed: \(catalog.cardsById[cid]?.title.en ?? cid)")]
            
        case (_, .takeLoan(let amount)):
            state.player.cash += amount
            state.player.bankLoan += amount
            state.player.fixedExpenses += (amount / 1000) * 100
            return [.cashDelta(amount), .message("Borrowed $\(amount)")]
            
        case (_, .repayLoan(let amount)):
            guard state.player.cash >= amount, state.player.bankLoan > 0 else {
                return [.message("Cannot repay loan.")]
            }
            let repayAmount = min(amount, state.player.bankLoan)
            state.player.cash -= repayAmount
            state.player.bankLoan -= repayAmount
            state.player.fixedExpenses -= (repayAmount / 1000) * 100
            if state.player.fixedExpenses < 0 { state.player.fixedExpenses = 0 }
            return [.cashDelta(-repayAmount), .message("Repaid $\(repayAmount) of loan.")]

        case (_, .endTurn):
            phase = .idle
            return []

        default:
            return [.message("Invalid action for current phase")]
        }
    }

    // MARK: - Resolvers
    private mutating func resolvePaycheck() -> [Effect] {
        guard let prof = catalog.professionsById[state.player.professionId] else {
            return [.message("Unknown profession")]
        }
        let net = (prof.salary + state.player.passiveIncome) - state.player.fixedExpenses
        state.player.cash += net
        var out: [Effect] = [.cashDelta(net), .message("Paycheck: $+\(net)")]

        if !state.player.onFastTrack && state.player.passiveIncome >= state.player.fixedExpenses {
            state.player.onFastTrack = true
            state.player.positionIndex = 0
            out.append(.enteredFastTrack)
            out.append(.message("Escaped Rat Race!"))
        }
        return out
    }

    private mutating func resolvePayday() -> [Effect] {
        let delta = state.player.passiveIncome
        state.player.cash += delta
        return [.cashDelta(delta), .message("Payday +\(delta)")]
    }

    private mutating func drawDeal(from deckIds: [String]) -> (effects: [Effect]?, pendingDecisionCardId: String?) {
        let cards = deckIds.compactMap { catalog.cardsById[$0] }
        guard !cards.isEmpty else { phase = .resolved; return ([.message("No deals configured")], nil) }
        let card = weightedDraw(items: cards, weight: { max(1, $0.weight) }, rng: &rng)
        phase = .awaitingDecision(cardId: card.id)
        return ([.message("Deal: \(card.title.en)")], card.id)
    }
    
    private mutating func drawDream() -> (effects: [Effect]?, pendingDecisionCardId: String?) {
        guard let dreamIds = state.decks.dream, !dreamIds.isEmpty else {
            phase = .resolved; return ([.message("No dreams configured")], nil)
        }
        let cards = dreamIds.compactMap { catalog.cardsById[$0] }
        let card = weightedDraw(items: cards, weight: { max(1, $0.weight) }, rng: &rng)
        phase = .awaitingDecision(cardId: card.id)
        return ([.message("Dream: \(card.title.en)")], card.id)
    }
    
    private mutating func apply(card: Card, purchase: Bool) -> [Effect] {
        var out: [Effect] = []

        if purchase {
            guard state.player.cash >= card.cost else { return [.message("Not enough cash")] }
            state.player.cash -= card.cost
            state.player.ownedAssets.append(card.id)
            out.append(.cashDelta(-card.cost))
            out.append(.message("Purchased: \(card.title.en)"))
        } else if card.type == .expense {
            if card.cost > 0 {
                state.player.cash -= card.cost
                out.append(.cashDelta(-card.cost))
            }
        }

        for e in card.effects {
            switch e.kind {
            case .cash:
                state.player.cash += e.delta
                out.append(.cashDelta(e.delta))
            case .passive:
                state.player.passiveIncome += e.delta
                out.append(.passiveDelta(e.delta))
            case .expenseFixed:
                if e.tag == "percent" {
                    let inc = Int((Double(state.player.fixedExpenses) * Double(e.delta)) / 100.0)
                    state.player.fixedExpenses += inc
                    out.append(.expenseFixedDelta(inc))
                } else {
                    state.player.fixedExpenses += e.delta
                    if state.player.fixedExpenses < 0 { state.player.fixedExpenses = 0 }
                    out.append(.expenseFixedDelta(e.delta))
                }
            case .modifier:
                out.append(.message("Modifier: \(e.tag ?? "?") \(e.delta)"))
            case .message:
                out.append(.message(card.desc.en))
            }
        }

        if purchase && card.type == .dream {
            out.append(.victory)
            out.append(.message("Dream achieved!"))
        }
        return out
    }
}


