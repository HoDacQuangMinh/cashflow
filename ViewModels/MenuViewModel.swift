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

@MainActor
class MenuViewModel: ObservableObject {
    
    // This property will be observed by the MenuView to enable/disable the "Continue" button.
    @Published var hasSavedGame = false
    
    private let firebaseService = FirebaseService.shared
    
    init() {
        // When the menu appears, check if the current user has a saved game.
        checkForSavedGame()
    }
    
    func checkForSavedGame() {
        // This assumes we have a function in your FirebaseService to check for the existence of a saved game document.
        
        // For now, we'll simulate this check. To test, we can change this value to true or false.
        
        
        // Simulating that a saved game is found.
        self.hasSavedGame = true
    }
}
