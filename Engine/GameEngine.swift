import Foundation

// MARK: - Effects, PlayerAction, TurnPhase enums are unchanged
public enum Effect {
    case moved(to: Int), cashDelta(Int), passiveDelta(Int), expenseFixedDelta(Int), skipTurns(Int), enteredFastTrack, victory, message(String)
}
public enum PlayerAction {
    case rollDice, buy(cardId: String), pass(cardId: String), takeLoan(amount: Int), repayLoan(amount: Int), endTurn
}
public enum TurnPhase: Equatable {
    case idle, rolled(steps: Int), landed(SpaceType), awaitingDecision(cardId: String), resolved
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
        self.catalog = catalog
        self.state = state
        self.eventManager = eventManager
        self.rng = SplitMix64(seed: state.rngSeed)
        if let prof = catalog.professionsById[state.player.professionId], state.player.fixedExpenses <= 0 {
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
    
    // THE FIX: This function now correctly uses the EventManager
    public mutating func resolveLanding() -> (effects: [Effect]?, pendingCardId: String?, pendingEvent: (any GameEvent)?) {
        guard case .landed(let type) = phase else { return ([.message("Not landed")], nil, nil) }

        // Event-driven spaces now correctly use the eventManager
        if type == .smallDeal || type == .bigDeal || type == .market || type == .doodad || type == .expense {
            let (effects, event) = eventManager.drawAndApply(to: &state, catalog: catalog)
            phase = .resolved
            return (effects, nil, event)
        }

        // Other spaces are handled as before
        switch type {
        case .paycheck:
            let fx = resolvePaycheck(); phase = .resolved; return (fx, nil, nil)
        case .payday:
            let fx = resolvePayday();   phase = .resolved; return (fx, nil, nil)
        case .jobLoss:
            state.player.skipTurns = 2; phase = .resolved
            return ([.skipTurns(2), .message("Job Loss: skip 2 turns")], nil, nil)
        case .dream:
            // Dream is now also an event, handled by the EventManager
             let (effects, event) = eventManager.drawAndApply(to: &state, catalog: catalog)
             phase = .resolved
             return (effects, nil, event)
        case .victory:
            phase = .resolved; return ([.victory], nil, nil)
        default:
                    phase = .resolved
                    return ([], nil, nil)
                }
    }

    public mutating func apply(action: PlayerAction) -> [Effect]? {
        switch (phase, action) {
        case (_, .endTurn):
            phase = .idle
            return []
        // Other actions like loan/repay
        case (_, .takeLoan(let amount)):
            state.player.cash += amount
            state.player.bankLoan += amount
            state.player.fixedExpenses += amount / 10
            return [.cashDelta(amount), .message("Borrowed $\(amount)")]
        case (_, .repayLoan(let amount)):
            guard state.player.cash >= amount, state.player.bankLoan > 0 else { return [.message("Cannot repay")] }
            let repayAmount = min(amount, state.player.bankLoan)
            state.player.cash -= repayAmount
            state.player.bankLoan -= repayAmount
            state.player.fixedExpenses -= repayAmount / 10
            if state.player.fixedExpenses < 0 { state.player.fixedExpenses = 0}
            return [.cashDelta(-repayAmount), .message("Repaid $\(repayAmount)")]
        default:
            return [.message("Invalid action for phase")]
        }
    }

    // Resolvers like resolvePaycheck and resolvePayday are unchanged
    private mutating func resolvePaycheck() -> [Effect] {
        guard let prof = catalog.professionsById[state.player.professionId] else { return [.message("Unknown profession")] }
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
}


