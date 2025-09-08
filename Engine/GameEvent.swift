// Game/Engine/Events/GameEvent.swift
import Foundation

public protocol GameEvent {
    var title: String { get }
    var description: String { get }
    /// Apply the event, mutate state, and return Effects for the UI.
    func apply(to state: inout GameState, catalog: GameCatalog) -> [Effect]
}

// Example one-shot expense (can model doodads/expenses)
public struct ExpenseEvent: GameEvent {
    public let title: String
    public let description: String
    public let amount: Int       // positive number means a cost

    public init(title: String, description: String, amount: Int) {
        self.title = title
        self.description = description
        self.amount = amount
    }

    public func apply(to state: inout GameState, catalog: GameCatalog) -> [Effect] {
        state.player.cash -= amount
        return [.cashDelta(-amount), .message(description)]
    }
}

// Example market event that can touch global state via a closure
public struct MarketEvent: GameEvent {
    public let title: String
    public let description: String
    public let effect: (inout GameState) -> Void

    public init(title: String, description: String,
                effect: @escaping (inout GameState) -> Void) {
        self.title = title
        self.description = description
        self.effect = effect
    }

    public func apply(to state: inout GameState, catalog: GameCatalog) -> [Effect] {
        effect(&state)
        return [.message(description)]
    }
}

