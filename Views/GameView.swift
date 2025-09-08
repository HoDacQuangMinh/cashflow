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

struct GameView: View {
    // This now uses your new, advanced GameViewModel
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            // MARK: - Adaptive Themed Background
            Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
            LinearGradient(colors: [Color.accentColor.opacity(0.2), .clear], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // MARK: - Header
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("CASHFLOW")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    Spacer()
                    // Placeholder for alignment
                    Image(systemName: "chevron.left.circle.fill").opacity(0)
                }
                .padding()

                // MARK: - Game Board
                GameBoardView(
                    board: viewModel.catalog.board.ratRace,
                    player: viewModel.player
                )
                
                // MARK: - Financial Statement HUD
                FinancialStatementHUD(player: viewModel.player, profession: viewModel.profession)
                
                Spacer()
            }
        }
        .environmentObject(viewModel)
        .sheet(item: $viewModel.pendingCard) { card in
            OpportunityView(card: card)
                .environmentObject(viewModel) // Pass the environment object to the sheet
        }
        .sheet(isPresented: $viewModel.showLoanSheet) {
            LoanView()
                .environmentObject(viewModel) // Pass the environment object to the sheet
        }
        .onAppear {
            AudioManager.shared.playMusic(fileName: .game)
        }
        .navigationBarHidden(true)
    }
}


// MARK: - Game Board and Player Piece Views
struct GameBoardView: View {
    @EnvironmentObject var viewModel: GameViewModel
    let board: BoardLoop
    let player: PlayerState
    
    // Board layout configuration
    private let horizontalSpaces = 7
    private let verticalSpaces = 5
    private let totalSpaces: Int
    private let squareSize: CGFloat = 45
    
    init(board: BoardLoop, player: PlayerState) {
        self.board = board
        self.player = player
        self.totalSpaces = (horizontalSpaces * 2) + (verticalSpaces * 2) - 4
    }
    
    var body: some View {
        ZStack {
            // Board background
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.secondary.opacity(0.3), lineWidth: 1))
                .shadow(radius: 5)

            // Draw board spaces
            ForEach(0..<totalSpaces, id: \.self) { index in
                let spaceIndex = index % board.spaces.count
                RoundedRectangle(cornerRadius: 5)
                    .fill(spaceColor(for: board.spaces[spaceIndex].type))
                    .frame(width: squareSize, height: squareSize)
                    .position(position(for: index))
            }
            
            // Draw player piece
            Image(systemName: "figure.walk.circle.fill")
                .font(.system(size: 35))
                .foregroundColor(.accentColor)
                .background(Circle().fill(.white))
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
                .position(position(for: player.positionIndex))
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: player.positionIndex)
            
            // Central Player Action Controls
            PlayerActionView()
                 // Use padding to ensure controls fit inside the board's empty center
                .padding(squareSize + 15)
        }
        .frame(width: CGFloat(horizontalSpaces) * squareSize + 20,
               height: CGFloat(verticalSpaces) * squareSize + 20)
    }
    
    private func position(for index: Int) -> CGPoint {
        let halfSquare = squareSize / 2
        let width = CGFloat(horizontalSpaces) * squareSize
        let height = CGFloat(verticalSpaces) * squareSize
        let topEnd = horizontalSpaces - 1
        let rightEnd = topEnd + verticalSpaces - 1
        let bottomEnd = rightEnd + horizontalSpaces - 1
        var x: CGFloat = 0, y: CGFloat = 0
        
        if index <= topEnd { x = CGFloat(index) * squareSize; y = 0 }
        else if index <= rightEnd { x = width; y = CGFloat(index - topEnd) * squareSize }
        else if index <= bottomEnd { x = width - (CGFloat(index - rightEnd) * squareSize); y = height }
        else { x = 0; y = height - (CGFloat(index - bottomEnd) * squareSize) }
        
        return CGPoint(x: x + halfSquare + 10, y: y + halfSquare + 10)
    }
    
    private func spaceColor(for type: SpaceType) -> Color {
        switch type {
        case .paycheck, .payday: return .green
        case .smallDeal, .bigDeal, .dream: return .blue
        case .doodad, .expense: return .orange
        case .market: return .purple
        default: return .gray
        }
    }
}


// MARK: - Financial HUD
struct FinancialStatementHUD: View {
    let player: PlayerState
    let profession: Profession?
    
    var body: some View {
        VStack(spacing: 8) {
            Text("FINANCIAL STATEMENT")
                .font(.headline).fontWeight(.bold)
                .foregroundColor(.secondary)
            
            FinancialBarRow(icon: "arrow.down", title: "Income", value: profession?.salary ?? 0)
            FinancialBarRow(icon: "arrow.up", title: "Expenses", value: player.fixedExpenses)
            FinancialBarRow(icon: "arrow.left.arrow.right", title: "Cashflow", value: (profession?.salary ?? 0) - player.fixedExpenses)
            FinancialBarRow(icon: "banknote", title: "Debt", value: player.bankLoan)
            FinancialBarRow(icon: "dollarsign", title: "Cash", value: player.cash)
        }
        .font(.subheadline.weight(.semibold))
        .padding()
        .background(.regularMaterial)
        .cornerRadius(20)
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
        .foregroundColor(.primary)
    }
}

// MARK: - Player Action Controls
struct PlayerActionView: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        VStack {
            switch viewModel.engine.phase {
            case .idle:
                Text("Ready to Roll!")
                    .font(.headline).fontWeight(.bold).foregroundColor(.primary)
                
                HStack {
                    Button("Repay") { viewModel.showLoanSheet = true }
                        .buttonStyle(GameCenterButtonStyle(color: .orange))
                    
                    Button("Borrow") { viewModel.showLoanSheet = true }
                        .buttonStyle(GameCenterButtonStyle(color: .blue))
                }
                
                Button("Roll Dice") { viewModel.rollMoveResolve() }
                    .buttonStyle(GameCenterButtonStyle(color: .green))

            case .resolved:
                Button("End Turn") { viewModel.endTurn() }
                    .buttonStyle(GameCenterButtonStyle(color: .gray))
            
            case .awaitingDecision:
                Text("Make a decision...")
                    .font(.headline).foregroundColor(.secondary)
            
            default:
                Text("Rolling...")
                    .font(.headline).foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Custom Button Style
struct GameCenterButtonStyle: ButtonStyle {
    var color: Color = .blue
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline).fontWeight(.bold)
            .padding(10)
            .frame(maxWidth: .infinity)
            .foregroundColor(.white)
            .background(color)
            .cornerRadius(10)
            .shadow(color: color.opacity(0.4), radius: 3, y: 2)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}


struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView()
    }
}


