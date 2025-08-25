//
//  MenuView.swift
//  cashflow
//
//  Created by Minh Quang on 21/8/25.
//
import SwiftUI

struct MenuView: View {
    // This ViewModel will manage the logic for this view, like checking for a saved game.
    @StateObject private var menuViewModel = MenuViewModel()
    
    // This will be passed down from your ContentView to check the user's login status.
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                LinearGradient(colors: [Color.blue.opacity(0.3), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                    .edgesIgnoringSafeArea(.all)

                VStack(spacing: 20) {
                    Spacer()
                    
                    // MARK: - Title
                    Text("Cashflow")
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(radius: 10)
                    
                    Text("Escape the Rat Race")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))

                    Spacer()

                    // MARK: - Navigation Buttons
                    VStack(spacing: 15) {
                        NavigationLink(destination: GameView()) {
                            MenuButton(title: "Start New Game", icon: "play.circle.fill")
                        }
                        
                        NavigationLink(destination: GameView(isContinuing: true)) {
                            MenuButton(title: "Continue", icon: "arrow.right.circle.fill", disabled: !menuViewModel.hasSavedGame)
                        }
                        .disabled(!menuViewModel.hasSavedGame)
                        
                        NavigationLink(destination: LeaderboardView()) {
                            MenuButton(title: "Leaderboard", icon: "star.fill")
                        }
                        
                        NavigationLink(destination: HowToPlayView()) {
                            MenuButton(title: "How To Play", icon: "questionmark.circle.fill")
                        }
                        
                        NavigationLink(destination: GameSettingsView()) {
                            MenuButton(title: "Settings", icon: "gearshape.fill")
                        }
                    }
                    .padding()

                    Spacer()
                    
                    // MARK: - User Profile / Login Status
                    HStack {
                        if authViewModel.userIsLoggedIn {
                            NavigationLink(destination: ProfileView()) {
                                HStack {
                                    Image(systemName: "person.crop.circle.fill")
                                    Text("My Profile")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                            }
                        } else {
                            // This part is shown if the user is not logged in.
                           
                            Text("Not Logged In")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        if authViewModel.userIsLoggedIn {
                            Button("Logout") {
                                // This calls the logout function from your AuthViewModel
                                authViewModel.logout()
                            }
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(30)
                }
            }
            .onAppear {
                AudioManager.shared.playMusic(fileName: .menu)
            }
        }
    }
}

// MARK: - Custom Button Style
struct MenuButton: View {
    let title: String
    let icon: String
    var disabled: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
                .fontWeight(.semibold)
        }
        .font(.title2)
        .frame(maxWidth: .infinity)
        .padding()
        .foregroundColor(.white)
        .background(disabled ? Color.gray.opacity(0.5) : Color.blue.opacity(0.8))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
    }
}

struct MenuView_Previews: PreviewProvider {
    static var previews: some View {
        // This makes the preview work by giving it a temporary AuthViewModel
        MenuView()
            .environmentObject(AuthViewModel())
    }
}
