
import Foundation

// MARK: - Effects emitted to the UI layer
// The engine never draws UI. It returns Effects so the UI can animate/toast.
public enum Effect {
    case moved(to: Int)              // board position changed
    case cashDelta(Int)              // cash +/-
    case passiveDelta(Int)           // passive income +/-
    case expenseFixedDelta(Int)      // fixed expenses +/-
    case skipTurns(Int)              // set skip turns (e.g., job loss)
    case enteredFastTrack            // crossed Rat Race threshold
    case victory                     // final win condition met
    case message(String)             // for logs/toasts
}

// MARK: - Player input the UI can send into the engine
// Things to register when the player click on the UI
public enum PlayerAction {
    case rollDice
    case buy(cardId: String)         // confirm purchase for pending deal/dream
    case pass(cardId: String)        // decline pending deal/dream
    case endTurn                     // advance to next turn (resets phase)
}

// Turn phases prevent illegal sequences (e.g., move before roll).
public enum TurnPhase: Equatable {
    case idle                        // waiting to roll
    case rolled(steps: Int)          // dice result known
    case landed(SpaceType)           // landed on a space; ready to resolve
    case awaitingDecision(cardId: String) // waiting for Buy/Pass
    case resolved                    // resolution done; need endTurn to return to idle
}

// Expose a minimal API so UI can drive turns.
public protocol GameEngineType {
    var phase: TurnPhase { get }
    var playerSnapshot: PlayerState { get }    // read-only for UI debug/hud
    var pendingDecisionCard: Card? { get }     // nil unless awaiting Buy/Pass
    mutating func rollDice() -> (steps: Int, effects: [Effect])
    mutating func move(by steps: Int) -> [Effect]
    mutating func resolveLanding() -> (effects: [Effect], pendingDecisionCardId: String?)
    mutating func apply(action: PlayerAction) -> [Effect]
}

// MARK: - Engine implementation
public struct GameEngine: GameEngineType {
    private var catalog: GameCatalog
    // Mutable runtime state (persist this to save progress).
    private(set) public var state: GameState

    // Cached board loops for speed
    private var rr: [BoardSpace]
    private var ft: [BoardSpace]

    // Turn flow control
    private(set) public var phase: TurnPhase = .idle

    // Deterministic RNG
    private var rng: SplitMix64

    // MARK: Init + validation
    public init(catalog: GameCatalog, initial state: GameState) {
        
        // Basic data integrity checks help catch JSON/content mistakes early.
        precondition(catalog.professionsById[state.player.professionId] != nil, "Unknown professionId")
        self.catalog = catalog
        self.state = state
        self.rr = catalog.board.ratRace.spaces
        self.ft = catalog.board.fastTrack.spaces
        self.rng = SplitMix64(seed: state.rngSeed)

        // If Design forgot to set player.fixedExpenses from profession, auto-correct on startup.
        if let prof = catalog.professionsById[state.player.professionId],
           state.player.fixedExpenses <= 0 {
            self.state.player.fixedExpenses = prof.fixedExpenses
        }
    }

    // Easy HUD accessors for UI/tests
    public var playerSnapshot: PlayerState { state.player }
    public var pendingDecisionCard: Card? {
        if case .awaitingDecision(let id) = phase { return catalog.cardsById[id] }
        return nil
    }

    // MARK: Turn: Roll → Move → Resolve → (optional Buy/Pass) → End
    public mutating func rollDice() -> (steps: Int, effects: [Effect]) {
        guard case .idle = phase else {
            return (0, [.message("Invalid action: rollDice only in .idle")])
        }
        // Handle skip turns (e.g., job loss). We consume one skip and finish turn immediately.
        if state.player.skipTurns > 0 {
            state.player.skipTurns -= 1
            phase = .resolved
            return (0, [.skipTurns(state.player.skipTurns + 1), .message("Turn skipped")])
        }
        let steps = rng.nextInt(1...6)
        phase = .rolled(steps: steps)
        return (steps, [.message("Rolled \(steps)")])
    }

    // Move function
    public mutating func move(by steps: Int) -> [Effect] {
        guard case .rolled = phase else {
            return [.message("Invalid action: move only after rollDice")]
        }
        let track = state.player.onFastTrack ? ft : rr
        guard !track.isEmpty else {
            phase = .resolved
            return [.message("Board loop is empty")]
        }
        // Wrap around the loop when at the end of the board (Rat Race of Fast Track)
        let newIndex = (state.player.positionIndex + steps) % track.count
        state.player.positionIndex = newIndex
        let space = track[newIndex].type
        phase = .landed(space)
        return [.moved(to: newIndex), .message("Landed: \(space)")]
    }

    public mutating func resolveLanding() -> (effects: [Effect], pendingDecisionCardId: String?) {
        guard case .landed(let type) = phase else { return ([.message("Invalid action: not landed")], nil) }

        switch type {
        case .paycheck:
            let fx = resolvePaycheck()
            phase = .resolved
            return (fx, nil)

        case .payday:
            let fx = resolvePayday()
            phase = .resolved
            return (fx, nil)

        case .smallDeal:
            return drawDeal(from: state.decks.smallDeal)

        case .bigDeal:
            return drawDeal(from: state.decks.bigDeal)

        case .expense:
            return applyOneShot(from: state.decks.expense)

        case .market:
            return applyOneShot(from: state.decks.market)

        case .jobLoss:
            state.player.skipTurns = 2
            phase = .resolved
            return ([.skipTurns(2), .message("Job Loss: skip next 2 turns")], nil)

        case .dream:
            return drawDream()

        case .victory:
            phase = .resolved
            return ([.victory, .message("Victory!")], nil)

        case .doodad:
            // MVP: treat doodad like an expense draw.
            return applyOneShot(from: state.decks.expense)
        }
    }

    public mutating func apply(action: PlayerAction) -> [Effect] {
        switch (phase, action) {

        case (.awaitingDecision(let cid), .buy(let id)) where id == cid:
            let card = catalog.cardsById[cid]!
            let fx = apply(card: card, purchase: true)
            phase = .resolved
            return fx

        case (.awaitingDecision(let cid), .pass(let id)) where id == cid:
            phase = .resolved
            return [.message("Passed: \(catalog.cardsById[cid]?.title.en ?? cid)")]

        case (_, .endTurn):
            // If you later add turn-scoped modifiers, reset them here.
            phase = .idle
            return []

        case (_, .rollDice):
            // Convenience: forward rollDice() if user taps the wrong button.
            let (s, fx) = rollDice()
            return [.message("Auto-rerouted rollDice")] + fx + (s > 0 ? [] : [])

        default:
            return [.message("Invalid action for current phase")]
        }
    }

    // MARK: - Space resolvers

    // Paycheck = salary - fixedExpenses + passiveIncome. Also checks Rat Race escape.
    private mutating func resolvePaycheck() -> [Effect] {
        guard let prof = catalog.professionsById[state.player.professionId] else {
            return [.message("Unknown profession"), .cashDelta(0)]
        }
        // Net income this cycle:
        let net = prof.salary - state.player.fixedExpenses + state.player.passiveIncome
        state.player.cash += net
        var out: [Effect] = [.cashDelta(net), .message("Paycheck net: \(net)")]

        // Escape Rat Race if passive covers expenses.
        if !state.player.onFastTrack && state.player.passiveIncome >= state.player.fixedExpenses {
            state.player.onFastTrack = true
            state.player.positionIndex = 0 // jump to FT1
            out.append(.enteredFastTrack)
            out.append(.message("Escaped Rat Race!"))
        }
        return out
    }

    // Fast Track payday = usually passive payout only (no salary/expenses).
    private mutating func resolvePayday() -> [Effect] {
        let delta = state.player.passiveIncome
        state.player.cash += delta
        return [.cashDelta(delta), .message("Payday +\(delta)")]
    }

    // For deal spaces: pick a card and ask the player to Buy/Pass.
    private mutating func drawDeal(from deckIds: [String]) -> (effects: [Effect], pendingDecisionCardId: String?) {
        let cards = deckIds.compactMap { catalog.cardsById[$0] }
        guard !cards.isEmpty else {
            phase = .resolved
            return ([.message("No deals configured")], nil)
        }
        let card = weightedDraw(items: cards, weight: { max(1, $0.weight) }, rng: &rng)
        phase = .awaitingDecision(cardId: card.id)
        return ([.message("Deal: \(card.title.en)")], card.id)
    }

    // For dream space: pick a dream; let the player buy to win.
    private mutating func drawDream() -> (effects: [Effect], pendingDecisionCardId: String?) {
        guard let dreamIds = state.decks.dream, !dreamIds.isEmpty else {
            phase = .resolved
            return ([.message("No dreams configured")], nil)
        }
        let cards = dreamIds.compactMap { catalog.cardsById[$0] }
        let card = weightedDraw(items: cards, weight: { max(1, $0.weight) }, rng: &rng)
        phase = .awaitingDecision(cardId: card.id)
        return ([.message("Dream: \(card.title.en)")], card.id)
    }

    // For expense/market: draw and apply immediately (no player decision).
    private mutating func applyOneShot(from deckIds: [String]) -> (effects: [Effect], pendingDecisionCardId: String?) {
        let cards = deckIds.compactMap { catalog.cardsById[$0] }
        guard !cards.isEmpty else {
            phase = .resolved
            return ([.message("No cards configured")], nil)
        }
        let card = weightedDraw(items: cards, weight: { max(1, $0.weight) }, rng: &rng)
        let fx = apply(card: card, purchase: false)
        phase = .resolved
        return (fx, nil)
    }

    // MARK: - Card application

    // Apply the effects of a card. If `purchase == true`, charge cost + record asset.
    // Returns a list of Effects for the UI to animate/log.
    private mutating func apply(card: Card, purchase: Bool) -> [Effect] {
        var out: [Effect] = []

        // Deals/Dreams: only pay cost when the player chooses Buy.
        if purchase {
            guard state.player.cash >= card.cost else { return [.message("Not enough cash")] }
            state.player.cash -= card.cost
            state.player.ownedAssets.append(card.id)
            out.append(.cashDelta(-card.cost))
            out.append(.message("Purchased: \(card.title.en)"))
        } else if card.type == .expense {
            // Optional: respect card.cost for one-shot expense cards if you decide to use it.
            if card.cost > 0 {
                state.player.cash -= card.cost
                out.append(.cashDelta(-card.cost))
            }
        }

        // Apply declarative effects in order.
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
                    // percentage increase: compute delta and apply
                    let inc = Int((Double(state.player.fixedExpenses) * Double(e.delta)) / 100.0)
                    state.player.fixedExpenses += inc
                    out.append(.expenseFixedDelta(inc))
                } else {
                    state.player.fixedExpenses += e.delta
                    // Clamp to zero to avoid negative expenses via sell/refund later.
                    if state.player.fixedExpenses < 0 { state.player.fixedExpenses = 0 }
                    out.append(.expenseFixedDelta(e.delta))
                }

            case .modifier:
                // MVP: just surface a message. If you want turn-scoped modifiers,
                // store them in a small struct and apply in paycheck/payday, then clear on endTurn.
                out.append(.message("Modifier: \(e.tag ?? "?") \(e.delta)"))

            case .message:
                out.append(.message(card.desc.en))
            }
        }

        // Final victory: dream purchase ends the game immediately.
        if purchase && card.type == .dream {
            out.append(.victory)
            out.append(.message("Dream achieved!"))
        }

        return out
    }
}
