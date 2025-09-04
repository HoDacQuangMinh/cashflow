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

struct MenuView: View {
    @StateObject private var menuViewModel = MenuViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    // State for animations
    @State private var isAnimating = false

    var body: some View {
        NavigationView {
            ZStack {
                // MARK: - Adaptive Background
                // This now uses the standard system background which adapts to light/dark mode
                Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                // A subtle gradient that works in both light and dark mode
                LinearGradient(colors: [Color.accentColor.opacity(0.2), .clear], startPoint: .top, endPoint: .bottom)
                    .edgesIgnoringSafeArea(.all)
                
                // The faint bar chart icons from your design, now adaptive
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 250))
                    .foregroundColor(.primary.opacity(0.05))
                    .offset(x: -120, y: -280)

                VStack(spacing: 20) {
                    Spacer()
                    
                    // MARK: - Title
                    VStack {
                        Text("CASHFLOW")
                            .font(.system(size: 50, weight: .heavy, design: .rounded))
                            .foregroundColor(.primary) // Adaptive color
                        Text("Your journey to financial freedom starts now!")
                            .font(.subheadline)
                            .foregroundColor(.secondary) // Adaptive color
                    }
                    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                    
                    Spacer()

                    // MARK: - Stylized Menu Buttons
                    VStack(spacing: 15) {
                        NavigationLink(destination: GameView()) {
                            FunMenuButton(title: "Start New Game", icon: "play.circle.fill", color: .green)
                        }
                        
                        NavigationLink(destination: GameView()) {
                            FunMenuButton(title: "Continue", icon: "arrow.right.circle.fill", color: .blue, disabled: !menuViewModel.hasSavedGame)
                        }
                        .disabled(!menuViewModel.hasSavedGame)
                        
                        NavigationLink(destination: LeaderboardView()) {
                            FunMenuButton(title: "Leaderboard", icon: "star.fill", color: .yellow)
                        }
                        
                        NavigationLink(destination: HowToPlayView()) {
                            FunMenuButton(title: "How To Play", icon: "questionmark.circle.fill", color: .orange)
                        }
                        
                        NavigationLink(destination: GameSettingsView()) {
                            FunMenuButton(title: "Settings", icon: "gearshape.fill", color: .gray)
                        }
                    }
                    .padding()
                    .scaleEffect(isAnimating ? 1.0 : 0.9)
                    .opacity(isAnimating ? 1.0 : 0.0)

                    Spacer()
                    
                    // MARK: - User Profile / Login Status
                    HStack {
                        if authViewModel.userIsLoggedIn {
                            NavigationLink(destination: ProfileView()) {
                                HStack {
                                    Image(systemName: "person.crop.circle.fill")
                                    Text("My Profile")
                                }
                            }
                        }
                        
                        Spacer()
                        
                        if authViewModel.userIsLoggedIn {
                            Button("Logout") {
                                authViewModel.logout()
                            }
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.primary.opacity(0.8)) // Adaptive color
                    .padding(30)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                AudioManager.shared.playMusic(fileName: .menu)
                withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {
                    isAnimating = true
                }
            }
        }
    }
}

// MARK: - Fun Custom Button Style
struct FunMenuButton: View {
    let title: String
    let icon: String
    let color: Color
    var disabled: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            Spacer()
        }
        .padding()
        .foregroundColor(.white)
        .background(
            (disabled ? Color.gray.opacity(0.5) : color)
        )
        .cornerRadius(15)
        .shadow(color: color.opacity(0.3), radius: 5, y: 3)
    }
}

struct MenuView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AuthViewModel())
    }
}

