//
//  GameViewModel.swift
//  cashflow
//
//  Created by Minh Quang on 20/8/25.
//
import Foundation
import Combine
import SwiftUI

@MainActor
class GameViewModel: ObservableObject {
    
    // MARK: - Published Properties for the View
    @Published var gameEngine: GameEngine
    @Published var allPlayers: [Player]
    
    // Financial data for the current player
    @Published var passiveIncome: Double = 0
    @Published var totalExpenses: Double = 0
    @Published var cashOnHand: Double = 0
    
    // State for showing/hiding pop-up views
    @Published var showOpportunityCard = false
    @Published var showLoanSheet = false
    @Published var showFinancialStatement = false
    @Published var showController = true
    
    // Data for the current event
    @Published var currentOpportunity: Opportunity?
    @Published var diceRoll: Int = 1 // <-- ADDED THIS
    
    // Game state
    @Published var isGameOver: Bool = false
    @Published var didWin: Bool = false
    
    var currentPlayer: Player { gameEngine.currentPlayer }
    
    init(isContinuing: Bool = false) {
        // Create players with unique colors
        let player1 = Player(name: "p1", profession: .doctor, color: .blue)
        let player2 = Player(name: "p2", profession: .teacher, color: .red)
        
        let engine = GameEngine(players: [player1, player2])
        self.gameEngine = engine
        self.allPlayers = engine.players
        
        updatePublishedProperties()
    }
    
    // MARK: - Intents (Functions called by the Views)
    
    func takeTurn() {
        showController = false
        let result = gameEngine.takeTurn()
        
        // Update the dice roll value for the UI
        self.diceRoll = result.diceRoll // <-- ADDED THIS
        
        // Process the space the player landed on
        switch result.landedOn {
        case .opportunity(let opportunity):
            self.currentOpportunity = opportunity
            // Add a delay so the player can see the dice roll
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showOpportunityCard = true
            }
        default:
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showController = true
            }
        }
        
        updatePublishedProperties()
    }
    
    func buyOpportunity() {
        guard let opportunity = currentOpportunity else { return }
        
        if currentPlayer.cashOnHand >= opportunity.cost {
            currentPlayer.cashOnHand -= opportunity.cost
            let newAsset = Asset(name: opportunity.name, cost: opportunity.cost, cashFlow: opportunity.cashFlow)
            currentPlayer.profession.assets.append(newAsset)
            AudioManager.shared.playSoundEffect(sound: .cashRegister)
        } else {
            showLoanSheet = true
        }
        
        showOpportunityCard = false
        updatePublishedProperties()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.showController = true
        }
    }
    
    func passOpportunity() {
        showOpportunityCard = false
        showController = true
    }
    
    func takeLoan() {
        currentPlayer.cashOnHand += 4000
        showLoanSheet = false
        updatePublishedProperties()
    }
    
    private func updatePublishedProperties() {
        self.passiveIncome = currentPlayer.passiveIncome
        self.totalExpenses = currentPlayer.totalExpenses
        self.cashOnHand = currentPlayer.cashOnHand
        self.allPlayers = gameEngine.players
    }
}

