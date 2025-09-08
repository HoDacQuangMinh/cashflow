/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Ho Dac Quang Minh
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 20/08/2025
  Acknowledgement: Acknowledge the resources that you use here.
*/
import Foundation


class LeaderboardViewModel: ObservableObject {
    
    // MARK: - Published Properties for the View
    
    @Published var leaderboardEntries: [LeaderboardEntry] = []
    @Published var playerStats: [PlayerStat] = []
    
    
    @Published var sampleAchievements: [Achievement] = []
    @Published var scoreTrends: [ScoreTrend] = [] 
    
    init() {
        // MARK: - Sample data.
        fetchLeaderboardData()
        fetchPlayerStats()
        fetchAchievements()
        fetchScoreTrends() // Fetch data for the new chart
    }
    
    func fetchLeaderboardData() {
        self.leaderboardEntries = [
            LeaderboardEntry(rank: 1, username: "Thu", score: 150000, achievements: []),
            LeaderboardEntry(rank: 2, username: "Nhan", score: 125000, achievements: []),
            LeaderboardEntry(rank: 3, username: "Minh", score: 98000, achievements: [])
        ]
    }
    
    func fetchPlayerStats() {
        self.playerStats = [
            PlayerStat(month: "Jan", gamesPlayed: 5),
            PlayerStat(month: "Feb", gamesPlayed: 8),
            PlayerStat(month: "Mar", gamesPlayed: 10)
        ]
    }
    
    func fetchAchievements() {
        self.sampleAchievements = [
            Achievement(name: "Book Badge", imageName: "book.fill", description: "Read 5 books."),
            Achievement(name: "Money Badge", imageName: "dollarsign.circle.fill", description: "Earned $10,000."),
            Achievement(name: "Trophy Badge", imageName: "trophy.fill", description: "Won a game.")
        ]
    }
    
    // This function provides data for the score trends chart
    func fetchScoreTrends() {
        self.scoreTrends = [
            ScoreTrend(month: "Jan", score: 80000),
            ScoreTrend(month: "Feb", score: 95000),
            ScoreTrend(month: "Mar", score: 125000)
        ]
    }
}
