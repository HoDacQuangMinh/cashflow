//MOCK
import Foundation

// This is the TurnResult struct, including 'landedOn'
struct TurnResult {
    let playerName: String
    let diceRoll: Int
    let landedOn: GameSpace // This is the crucial addition
    let message: String
    let playerEscapedRatRace: Bool
}

class GameEngine {
    private(set) var players: [Player]
    private(set) var currentPlayerIndex: Int = 0
    private let gameBoard = GameSpace.ratRaceBoard
    var currentPlayer: Player { players[currentPlayerIndex] }

    init(players: [Player]) {
        self.players = players
    }

    func takeTurn() -> TurnResult {
        let roll = Int.random(in: 1...6)
        

        // It calculates the new position for the current player.
        currentPlayer.currentBoardPosition = (currentPlayer.currentBoardPosition + roll) % gameBoard.count
        
        // Get the actual space the player landed on
        let space = gameBoard[currentPlayer.currentBoardPosition]
        
        // Create a simple message for now. The ViewModel will handle the detailed logic.
        let message = "You rolled a \(roll)!"
        let didEscape = currentPlayer.hasEscapedRatRace

        // Create the result object, now including the 'landedOn' space
        let result = TurnResult(
            playerName: currentPlayer.name,
            diceRoll: roll,
            landedOn: space,
            message: message,
            playerEscapedRatRace: didEscape
        )

        nextPlayer()
        return result
    }
    
    private func nextPlayer() {
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }
}

