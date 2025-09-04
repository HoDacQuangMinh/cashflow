import Foundation

// This struct is needed for the score trend chart
struct ScoreTrend: Identifiable {
    let id = UUID()
    let month: String
    let score: Double
}

// Represents a single achievement a user can earn.
struct Achievement: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let imageName: String // The SF Symbol name for the badge
    let description: String
}

// Represents a single player's score entry on the leaderboard.
struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let rank: Int
    let username: String
    let score: Int
    let achievements: [Achievement]
}

// Represents a player's statistics for the interactive charts.
struct PlayerStat: Identifiable {
    let id = UUID()
    let month: String
    let gamesPlayed: Int
}

