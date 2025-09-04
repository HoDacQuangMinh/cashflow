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
import SwiftUI

struct ContentView: View {
    // This creates and holds the instance of your AuthViewModel.
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        // Check the ViewModel's property to see if a user is logged in.
        if authViewModel.userIsLoggedIn {
            // If logged in, show the main menu.
            // pass the viewModel down so the menu can perform logout.
            MenuView()
                .environmentObject(authViewModel)
        } else {
            // If not logged in, show the login screen.
            // pass the viewModel down so the login view can perform login/signup.
            LoginView()
                .environmentObject(authViewModel)
            
            
        }
    }
}
