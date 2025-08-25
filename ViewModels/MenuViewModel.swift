//
//  MenuViewModel.swift
//  cashflow
//
//  Created by Minh Quang on 20/8/25.
//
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
