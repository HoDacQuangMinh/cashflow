//
//  DealEvent.swift
//  Game
//
//  Created by 鄭志宏 on 2025/8/29.
//


import Foundation

struct DealEvent: GameEvent {
    let title: String
    let description: String
    let cost: Int
    let reward: Int

    func apply(to state: inout GameState, catalog: GameCatalog) -> [Effect] {
        var out: [Effect] = [.message(description)]
        guard state.player.cash >= cost else {
            out.append(.message("Not enough cash"))
            return out
        }
        state.player.cash -= cost
        out.append(.cashDelta(-cost))
        // record as a generic owned asset note (optional)
        state.player.ownedAssets.append("DEAL:\(title)")
        state.player.cash += reward
        out.append(.cashDelta(reward))
        return out
    }
}


