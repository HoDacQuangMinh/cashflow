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
//MOCK
import Foundation
import Combine
// import FirebaseAuth

@MainActor
class AuthViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage: String?
    
    // This property now controls the login state for testing.
    // Change this to 'true' to test the app as a logged-in user.
    @Published var userIsLoggedIn = false
    
    private let firebaseService = FirebaseService.shared
    
    // MARK: - Initialization
    
    init() {
        // authStateHandler = Auth.auth().addStateDidChangeListener { ... }
    }
    
    // MARK: - Mock User Actions
    
    // These functions now just pretend to work and toggle the login state.
    func login() {
        print("Mock Auth: Pretending to log in...")
        if email.isEmpty || password.isEmpty {
            errorMessage = "Please enter an email and password."
        } else {
            errorMessage = nil
            userIsLoggedIn = true // Simulate a successful login
        }
    }
    
    func signUp() {
        print("Mock Auth: Pretending to sign up...")
        if email.isEmpty || password.isEmpty {
            errorMessage = "Please enter an email and password to sign up."
        } else {
            errorMessage = nil
            userIsLoggedIn = true // Simulate a successful sign-up
        }
    }
    
    func logout() {
        print("Mock Auth: Logging out.")
        userIsLoggedIn = false
    }
}
