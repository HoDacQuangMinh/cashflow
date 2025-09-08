import Foundation

final class EventManager {
    private var deck: [GameEvent] = []

    init() {
        // Load the initial set of events
        loadDefaultEvents()
    }

    // This function can be called to reset the deck
    private func loadDefaultEvents() {
        deck = [ // Reset the deck
            DealEvent(
                title: "Buy Stocks",
                description: "Small deal stock purchase.",
                cost: 100,
                reward: 150
            ),
            ExpenseEvent(
                title: "Car Repair",
                description: "Unexpected maintenance bill.",
                amount: 200
            ),
            MarketEvent(
                title: "Interest Rate Drop",
                description: "Loans are cheaper!"
            ) { state in
                // single-player state; adjust as needed
                state.player.cash += 50
            }
        ]
        // Shuffle the events for variety
        deck.shuffle()
    }

    func drawEvent() -> GameEvent? {
        // If the deck is empty, reload it before drawing.
        if deck.isEmpty {
            print("Event deck is empty. Reshuffling...")
            loadDefaultEvents()
        }
        
        // This is safer than removeFirst() if the deck could be empty
        guard !deck.isEmpty else { return nil }
        return deck.removeFirst()
    }

    /// Convenience: draw + immediately apply to the engine state
    func drawAndApply(to state: inout GameState, catalog: GameCatalog) -> (effects: [Effect]?, event: GameEvent?) {
        guard let ev = drawEvent() else { return (nil, nil) }
        let effects = ev.apply(to: &state, catalog: catalog)
        return (effects, ev)
    }
}
