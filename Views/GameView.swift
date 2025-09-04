import SwiftUI

struct GameView: View {
    // GameViewModel
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.presentationMode) var presentationMode 

    var body: some View {
        ZStack {
            // MARK: - Adaptive Themed Background
            Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
            LinearGradient(colors: [Color.accentColor.opacity(0.2), .clear], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // MARK: - Custom Header with Back Button
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss() // This action goes back to the menu
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("CASHFLOW")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // Placeholder to keep the title perfectly centered
                    Image(systemName: "chevron.left.circle.fill").opacity(0)
                }
                .padding(.horizontal)

                // MARK: - 2D Game Board
                GameBoardView(
                    board: viewModel.catalog.board.ratRace,
                    player: viewModel.player
                )
                
                // MARK: - Financial Statement HUD
                FinancialStatementHUD(player: viewModel.player, profession: viewModel.profession)
                
                Spacer()
                
                // MARK: - Player Action Controls
                PlayerActionView()
                    .padding(.bottom)
            }
            
        }
        .environmentObject(viewModel)
        .sheet(item: $viewModel.pendingCard) { card in
            OpportunityView(card: card)
                .environmentObject(viewModel)
        }
        .onAppear {
            AudioManager.shared.playMusic(fileName: .game)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Game Board
struct GameBoardView: View {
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
            RoundedRectangle(cornerRadius: 20)
                .fill(.regularMaterial) // Adaptive material
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary.opacity(0.2), lineWidth: 1))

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
                .foregroundColor(.blue) // Player color can be added later
                .background(Circle().fill(Color(UIColor.systemBackground))) // Adaptive background
                .clipShape(Circle())
                .shadow(radius: 3)
                .position(position(for: player.positionIndex))
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: player.positionIndex)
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
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.secondary) // Adaptive color
            
            FinancialBarRow(icon: "arrow.down", title: "Income", value: profession?.salary ?? 0)
            FinancialBarRow(icon: "arrow.up", title: "Expenses", value: player.fixedExpenses)
            FinancialBarRow(icon: "arrow.left.arrow.right", title: "Cashflow", value: (profession?.salary ?? 0) - player.fixedExpenses)
            FinancialBarRow(icon: "dollarsign", title: "Cash", value: player.cash)
        }
        .font(.subheadline.weight(.semibold))
        .padding()
        .background(.thinMaterial) // Adaptive material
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
        .foregroundColor(.primary) // Adaptive color
    }
}

// MARK: - Player Action Controls
struct PlayerActionView: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        VStack {
            switch viewModel.engine.phase {
            case .idle:
                Button("Roll Dice") { viewModel.rollMoveResolve() }
                    .buttonStyle(GameActionButtonStyle(color: .green))
            case .resolved:
                Button("End Turn") { viewModel.endTurn() }
                    .buttonStyle(GameActionButtonStyle(color: .gray))
            case .awaitingDecision:
                Text("Make your decision on the card...")
                    .font(.headline)
                    .foregroundColor(.secondary)
            default:
                Text("Rolling...")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .disabled(true)
            }
        }
        .padding()
    }
}

// MARK: - Custom Button Style
struct GameActionButtonStyle: ButtonStyle {
    var color: Color = .blue
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .fontWeight(.bold)
            .padding()
            .frame(maxWidth: .infinity)
            .foregroundColor(.white)
            .background(color)
            .cornerRadius(15)
            .shadow(color: color.opacity(0.5), radius: 10, y: 5)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}


struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView()
    }
}

