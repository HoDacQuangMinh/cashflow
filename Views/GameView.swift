//
//  GameView.swift
//  cashflow
//
//  Created by Minh Quang on 20/8/25.
//
import SwiftUI

struct GameView: View {
    @StateObject private var viewModel: GameViewModel

    init(isContinuing: Bool = false) {
        _viewModel = StateObject(wrappedValue: GameViewModel(isContinuing: isContinuing))
    }

    var body: some View {
        ZStack {
            // Using the same adaptive gradient as the menu for consistency
            LinearGradient(colors: [Color.blue.opacity(0.3), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // MARK: - Title
                Text("CASHFLOW")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.primary) // Adaptive text color
                    .padding(.top)

                // MARK: - 2D Game Board
                GameBoardView(players: viewModel.allPlayers)
                
                // MARK: - Financial Statement Bar
                FinancialStatementBar(viewModel: viewModel)
                
                Spacer()
            }
            
            // MARK: - Pop-up Overlays
            if viewModel.showController {
                ControllerView()
                    .transition(.scale.animation(.spring()))
            }
            
            if viewModel.showOpportunityCard {
                if let opportunity = viewModel.currentOpportunity {
                    OpportunityView(opportunity: opportunity)
                        .transition(.scale.animation(.spring()))
                }
            }
        }
        .environmentObject(viewModel)
        .sheet(isPresented: $viewModel.showFinancialStatement) {
            FinancialStatementView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $viewModel.showLoanSheet) {
            TakeOutLoanView()
                .environmentObject(viewModel)
        }
        .onAppear {
            AudioManager.shared.playMusic(fileName: .game)
        }
    }
}

// MARK: - Rectangular Game Board View
struct GameBoardView: View {
    let players: [Player]
    private let boardSpaces = GameSpace.ratRaceBoard
    
    // Board layout configuration
    private let horizontalSpaces = 7
    private let verticalSpaces = 5
    private let totalSpaces: Int
    private let squareSize: CGFloat = 40
    private let boardPadding: CGFloat = 10
    
    init(players: [Player]) {
        self.players = players
        self.totalSpaces = (horizontalSpaces * 2) + (verticalSpaces * 2) - 4
    }
    
    var body: some View {
        ZStack {
            // Board background
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial) // Use adaptive material

            // Central control area
            VStack {
                Text("VISITING\nYour Business")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary) // Adaptive text color
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(.thinMaterial) // Use adaptive material
                    .cornerRadius(10)
            }
            
            // Draw board spaces
            ForEach(0..<totalSpaces, id: \.self) { index in
                let spaceIndex = index % boardSpaces.count
                RoundedRectangle(cornerRadius: 5)
                    .fill(spaceColor(for: boardSpaces[spaceIndex]))
                    .frame(width: squareSize, height: squareSize)
                    .position(position(for: index))
            }
            
            // Draw player pieces
            ForEach(players) { player in
                PlayerPiece(player: player)
                    .position(position(for: player.currentBoardPosition))
                    .animation(.spring(response: 0.6, dampingFraction: 0.6), value: player.currentBoardPosition)
            }
        }
        .frame(width: CGFloat(horizontalSpaces) * squareSize + (boardPadding * 2),
               height: CGFloat(verticalSpaces) * squareSize + (boardPadding * 2))
    }
    
    // Calculates the X,Y position for a space on the rectangular board
    private func position(for index: Int) -> CGPoint {
        let halfSquare = squareSize / 2
        let width = CGFloat(horizontalSpaces) * squareSize
        let height = CGFloat(verticalSpaces) * squareSize
        
        let topEdgeEnd = horizontalSpaces - 1
        let rightEdgeEnd = topEdgeEnd + verticalSpaces - 1
        let bottomEdgeEnd = rightEdgeEnd + horizontalSpaces - 1

        var x: CGFloat = 0
        var y: CGFloat = 0

        if index <= topEdgeEnd { // Top edge
            x = CGFloat(index) * squareSize
            y = 0
        } else if index <= rightEdgeEnd { // Right edge
            x = width
            y = CGFloat(index - topEdgeEnd) * squareSize
        } else if index <= bottomEdgeEnd { // Bottom edge
            x = width - (CGFloat(index - rightEdgeEnd) * squareSize)
            y = height
        } else { // Left edge
            x = 0
            y = height - (CGFloat(index - bottomEdgeEnd) * squareSize)
        }
        
        return CGPoint(x: x + halfSquare + boardPadding, y: y + halfSquare + boardPadding)
    }
    
    private func spaceColor(for space: GameSpace) -> Color {
        switch space {
        case .paycheck: return .green
        case .opportunity: return .blue
        case .doodad: return .orange
        case .market: return .purple
        }
    }
}

// MARK: - Player Piece
struct PlayerPiece: View {
    let player: Player
    
    var body: some View {
        Image(systemName: "figure.walk.circle.fill")
            .font(.system(size: 30))
            .foregroundColor(player.color)
            .background(Circle().fill(Color.white))
            .shadow(radius: 3)
    }
}

// MARK: - Financial Statement Bar
struct FinancialStatementBar: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 8) {
            Text("FINANCIAL STATEMENT")
                .font(.headline)
                .foregroundColor(.secondary) // Adaptive text color
            
            FinancialBarRow(icon: "arrow.down", title: "INCOME", value: Int(viewModel.currentPlayer.profession.salary))
            FinancialBarRow(icon: "arrow.up", title: "EXPENSES", value: Int(viewModel.totalExpenses))
            FinancialBarRow(icon: "arrow.left.arrow.right", title: "CASHFLOW", value: Int(viewModel.currentPlayer.profession.salary - viewModel.totalExpenses))
            FinancialBarRow(icon: "dollarsign", title: "NET WORTH", value: Int(viewModel.cashOnHand))
        }
        .padding()
        .background(.thinMaterial) // Use adaptive material
        .cornerRadius(15)
        .padding(.horizontal)
    }
}

struct FinancialBarRow: View {
    let icon: String
    let title: String
    let value: Int
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
            Spacer()
            Text("$\(value)")
        }
        .font(.subheadline)
        .fontWeight(.semibold)
        .foregroundColor(.primary) // Adaptive text color
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView()
    }
}

