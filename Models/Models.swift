//
//  Models.swift
//  cashflow
//
//  Created by Minh Quang on 20/8/25.
//
import Foundation
import Combine
import SwiftUI

// MARK: - Financial & Player Models
struct Asset: Identifiable, Codable { let id = UUID(); let name: String; let cost: Double; let cashFlow: Double }
struct Liability: Identifiable, Codable { let id = UUID(); let name: String; let amount: Double }
struct Profession: Codable {
    let name: String; let salary: Double; let expenses: Double; var assets: [Asset]; var liabilities: [Liability]
    static let doctor = Profession(name: "Doctor", salary: 13200, expenses: 7500, assets: [], liabilities: [])
    static let teacher = Profession(name: "Teacher", salary: 2500, expenses: 1500, assets: [], liabilities: [])
}
class Player: ObservableObject, Identifiable {
    let id = UUID()
    @Published var name: String
    @Published var profession: Profession
    @Published var cashOnHand: Double
    @Published var currentBoardPosition: Int = 0
    let color: Color // Added for the player's piece color

    var passiveIncome: Double { profession.assets.reduce(0) { $0 + $1.cashFlow } }
    var totalExpenses: Double { profession.expenses }
    var hasEscapedRatRace: Bool { passiveIncome > totalExpenses }

    init(name: String, profession: Profession, color: Color) { // Updated initializer
        self.name = name
        self.profession = profession
        self.cashOnHand = profession.salary - profession.expenses
        self.color = color // Assign color
    }
}

// MARK: - Game Board Models
struct Opportunity: Codable, Identifiable { let id = UUID(); let name: String; let description: String; let cost: Double; let cashFlow: Double }
enum GameSpace {
    case opportunity(Opportunity)
    case doodad(description: String, cost: Double)
    case paycheck
    case market(description: String)
    
    // A more complete board for better testing
    static let ratRaceBoard: [GameSpace] = [
        .paycheck,
        .opportunity(Opportunity(name: "Condo for Sale", description: "Parents selling 2/1 condo...", cost: 40000, cashFlow: 140)),
        .doodad(description: "New TV", cost: 500),
        .market(description: "Real estate market is booming!"),
        .paycheck,
        .opportunity(Opportunity(name: "Stock Split", description: "Your stocks have split.", cost: 0, cashFlow: 100)),
        .doodad(description: "Car Repair", cost: 1000),
        .paycheck,
        .opportunity(Opportunity(name: "Franchise", description: "Buy a fast food franchise.", cost: 75000, cashFlow: 1500)),
        .market(description: "Interest rates are down."),
        .paycheck,
        .doodad(description: "Boat Trip", cost: 800)
    ]
}

// MARK: - Leaderboard Models
struct Achievement: Identifiable, Hashable { let id = UUID(); let name: String; let imageName: String; let description: String }
struct LeaderboardEntry: Identifiable { let id = UUID(); let rank: Int; let username: String; let score: Int; let achievements: [Achievement] }
struct PlayerStat: Identifiable { let id = UUID(); let month: String; let gamesPlayed: Int }

