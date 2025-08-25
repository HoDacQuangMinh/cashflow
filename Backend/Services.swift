//MOCK
import Foundation
import UIKit

// MARK: - Mock Firebase Service
// This class pretends to be Firebase so the app can run for testing.
class FirebaseService {
    static let shared = FirebaseService()
    
    func logIn(email: String, password: String, completion: @escaping (Error?) -> Void) {
        print("MockService: Pretending to log in...")
        completion(nil) // Pretend login was successful
    }
    
    func signUp(email: String, password: String, completion: @escaping (Error?) -> Void) {
        print("MockService: Pretending to sign up...")
        completion(nil) // Pretend sign up was successful
    }
    
    func logOut() {
        print("MockService: Logging out.")
    }
    
    func getCurrentUserID() -> String? {
        return "mockUserID" // Return a fake user ID
    }
    
    func fetchUserProfile(completion: @escaping ([String: Any]?) -> Void) {
        print("MockService: Fetching mock user profile.")
        completion(["bio": "This is a test bio."]) // Return fake data
    }
    
    func saveUserProfile(bio: String, avatarURL: String?, completion: @escaping (Error?) -> Void) {
        print("MockService: Pretending to save profile.")
        completion(nil)
    }
    
    func uploadProfileImage(_ image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        print("MockService: Pretending to upload image.")
        if let url = URL(string: "https://fakeurl.com/fakeimage.jpg") {
            completion(.success(url)) // Return a fake URL
        }
    }
    
    func fetchLeaderboard(completion: @escaping ([LeaderboardEntry]) -> Void) {
        print("MockService: Fetching mock leaderboard.")
        // Return sample data for the leaderboard to display
        let mockEntries = [
            LeaderboardEntry(rank: 1, username: "TestPlayer1", score: 1000, achievements: [Achievement(name: "Tester", imageName: "star.fill", description: "A test achievement")])
        ]
        completion(mockEntries)
    }
    
    func fetchPlayerStats(completion: @escaping ([PlayerStat]) -> Void) {
        print("MockService: Fetching mock player stats.")
        let mockStats = [PlayerStat(month: "Aug", gamesPlayed: 5)]
        completion(mockStats)
    }
}

// Mock Audio Manager
// This class prevents crashes if don't have audio files yet.
class AudioManager {
    static let shared = AudioManager()
    enum Music: String { case menu, game }
    enum SoundEffect: String { case buttonClick, diceRoll, cashRegister, gameWin, gameLose }
    
    func playMusic(fileName: Music) {
        print("AudioManager: Pretending to play music - \(fileName.rawValue)")
    }
    
    func stopMusic() {
        print("AudioManager: Pretending to stop music.")
    }
    
    func playSoundEffect(sound: SoundEffect) {
        print("AudioManager: Pretending to play sound effect - \(sound.rawValue)")
    }
}
