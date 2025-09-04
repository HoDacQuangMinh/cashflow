/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 19/08/2025
  Last modified: 23/08/2025
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct LoginView: View {
    
    // The AuthViewModel will be passed down from the main app view.
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var isSigningUp = false
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            // MARK: - Eye-Catchy Background
            // A richer, darker gradient with a subtle pattern
            LinearGradient(colors: [Color(red: 0.1, green: 0.2, blue: 0.3), Color(red: 0.3, green: 0.1, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)
            
            // Subtle background icons for theme
            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 300)
                .offset(x: -150, y: -300)
            
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 200))
                .foregroundColor(.white.opacity(0.05))
                .offset(x: 150, y: 250)

            VStack(spacing: 20) {
                Spacer()
                
                // MARK: - Funny Title & Icon
                VStack {
                    Image(systemName: "figure.run.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    Text("Join the Race!")
                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                .scaleEffect(isAnimating ? 1.0 : 0.8)
                
                Text(isSigningUp ? "Create your account to start earning." : "Log in to manage your empire.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()

                // MARK: - Stylized Input Fields
                VStack(spacing: 15) {
                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundColor(.white.opacity(0.7))
                        TextField("Your Email Address", text: $authViewModel.email)
                            .padding(.leading, 5)
                            .colorScheme(.dark)
                    }
                    .padding()
                    .background(.black.opacity(0.2))
                    .cornerRadius(15)
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.white.opacity(0.7))
                        SecureField("Your Secret Password", text: $authViewModel.password)
                            .padding(.leading, 5)
                            .colorScheme(.dark)
                    }
                    .padding()
                    .background(.black.opacity(0.2))
                    .cornerRadius(15)
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.white.opacity(0.2), lineWidth: 1))
                }
                
                // MARK: - Error Message
                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.yellow)
                        .font(.caption)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                // MARK: - Eye-Catchy Action Button
                Button(action: {
                    if isSigningUp {
                        authViewModel.signUp()
                    } else {
                        authViewModel.login()
                    }
                }) {
                    Text(isSigningUp ? "Create Account" : "Let's Go!")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(colors: [.green, .blue], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(15)
                        .shadow(color: .green.opacity(0.5), radius: 10, y: 5)
                }
                
                Button(action: {
                    isSigningUp.toggle()
                    authViewModel.errorMessage = nil // Clear error on toggle
                }) {
                    Text(isSigningUp ? "Got an account? Login here!" : "First time here? Sign Up!")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.top, 10)
                }
                
                Spacer()
            }
            .padding(30)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) {
                isAnimating = true
            }
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthViewModel())
    }
}
