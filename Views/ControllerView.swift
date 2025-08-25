/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 19/08/2025 (e.g. 31/07/2023)
  Last modified: 23/08/2025 (e.g. 05/08/2023)
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct ControllerView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    // State to control the dice animation
    @State private var showDice = false

    var body: some View {
        ZStack {
            // Dimming background overlay
            Color.black.opacity(0.4).edgesIgnoringSafeArea(.all)

            // Show the dice view if showDice is true
            if showDice {
                DiceView(diceRoll: viewModel.diceRoll)
                    .transition(.scale.animation(.spring()))
            } else {
                // Otherwise, show the main controller
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("\(viewModel.currentPlayer.name)'s turn.")
                            .foregroundColor(.purple)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("When you are ready, roll the dice and take your turn.")
                        
                        Text("Before you start your turn, review your financial statement. You may also use this time to repay liabilities or borrow money.")
                            .fontWeight(.bold)
                        
                        HStack {
                            Button {
                                viewModel.showFinancialStatement = true
                            } label: {
                                Text("Statement")
                                    .foregroundStyle(.white)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .frame(width: 110, height: 40)
                                    .background(.orange)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .padding()
                            }
                            
                            Spacer()
                            
                            Button {
                                viewModel.showLoanSheet = true
                            } label: {
                                Text("Borrow")
                                    .foregroundStyle(.white)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .frame(width: 110, height: 40)
                                    .background(.orange)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .padding()
                            }
                        }
                    }
                    .padding()
                    .frame(width: 350)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(16)
                    .shadow(radius: 10)

                    HStack {
                        Button {
                            // 1. Show the dice
                            withAnimation {
                                showDice = true
                            }
                            // 2. After a short delay, tell the ViewModel to take the turn
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                viewModel.takeTurn()
                            }
                        } label: {
                            Text("Roll")
                                .foregroundStyle(.purple)
                                .font(.title2)
                                .fontWeight(.bold)
                                .frame(width: 110, height: 60)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .padding()
                        
                        Spacer()
                    }
                    .frame(width: 350, height: 100)
                }
                .transition(.scale.animation(.spring()))
            }
        }
    }
}

// MARK: - Animated Dice View (UPDATED)
struct DiceView: View {
    let diceRoll: Int
    @State private var displayedRoll = 1
    @State private var isAnimating = false
    
    var body: some View {
        Image(systemName: "die.face.\(displayedRoll).fill")
            .font(.system(size: 100))
            .foregroundColor(.white)
            .shadow(radius: 10)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .onAppear {
                animateDice()
            }
    }
    
    // This function now handles the full roll animation
    private func animateDice() {
        isAnimating = true
        var rollCount = 0
        
        // Use a timer to rapidly change the dice face
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            displayedRoll = Int.random(in: 1...6)
            rollCount += 1
            
            // After 5 changes, stop the timer and show the final result
            if rollCount > 5 {
                timer.invalidate()
                withAnimation(.spring()) {
                    displayedRoll = diceRoll
                }
            }
        }
    }
}

#Preview {
    ControllerView()
        .environmentObject(GameViewModel())
}
