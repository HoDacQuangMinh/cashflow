/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Ho Dac Quang Minh
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 09/09/2025
  Acknowledgement: Based on Cashflow game rules
*/
import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            // MARK: - Adaptive Background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.18),
                    Color(red: 0.15, green: 0.15, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // MARK: - Header
                    HStack {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white.opacity(0.8))
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 44, height: 44)
                                )
                        }
                        
                        Spacer()
                        
                        Text("CASHFLOW")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .tracking(2)
                        
                        Spacer()
                        
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // MARK: - Game Board
                    GameBoardView(
                        board: viewModel.catalog.board.ratRace,
                        player: viewModel.player
                    )
                    .padding(.horizontal, 16)
                    
                    // MARK: - Financial Statement
                    FinancialStatementPanel(
                        player: viewModel.player,
                        profession: viewModel.profession
                    )
                    .padding(.horizontal, 16)
                    
                    Spacer(minLength: 20)
                }
            }
            
            // MARK: - Dice Roll Overlay
            if let result = viewModel.diceRollResult {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        ForEach(result, id: \.self) { die in
                            Text("🎲 \(die)")
                                .font(.system(size: 28, weight: .bold))
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.black.opacity(0.7))
                                )
                                .foregroundColor(.white)
                                .shadow(radius: 5)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    Spacer()
                }
                .animation(.spring(), value: result)
            }
            
            // MARK: - Player Actions Overlay
            VStack {
                Spacer()
                PlayerActionView()
                    .padding(.bottom, 50)
            }
        }
        .environmentObject(viewModel)
        .sheet(item: $viewModel.pendingCard) { card in
            ZStack {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                OpportunityView(card: card)
                    .environmentObject(viewModel)
                    .frame(maxWidth: 350)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(radius: 10)
                    .padding()
            }
        }

        .sheet(isPresented: $viewModel.showLoanSheet) {
            LoanView()
                .environmentObject(viewModel)
        }
        .sheet(item: $viewModel.pendingEvent) { event in
            EventPopUpView(isPresented: Binding(
                get: { viewModel.pendingEvent != nil },
                set: { newValue in
                    if !newValue {
                        viewModel.pendingEvent = nil
                    }
                }
            ))
            .environmentObject(viewModel)
        }


        .onAppear {
            // Play game BGM if not muted
            if !UserDefaults.standard.bool(forKey: "isMusicMuted") {
                AudioManager.shared.playMusic(fileName: "bgm")


            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Player Action View
struct PlayerActionView: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 12) {
            switch viewModel.engine.phase {
            case .idle:
                Text("Ready to Roll!")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                HStack(spacing: 10) {
                    Button("Repay") {
                        viewModel.showLoanSheet = true
                    }
                    .buttonStyle(GameCenterButtonStyle(color: .orange, isCompact: true))
                    
                    Button("Borrow") {
                        viewModel.showLoanSheet = true
                    }
                    .buttonStyle(GameCenterButtonStyle(color: .blue, isCompact: true))
                }
                
                Button("Roll Dice") {
                    viewModel.rollMoveResolve()
                }
                .buttonStyle(GameCenterButtonStyle(color: .green, isCompact: false))

            case .resolved:
                Button("End Turn") {
                    viewModel.endTurn()
                }
                .buttonStyle(GameCenterButtonStyle(color: .gray, isCompact: false))
            
            case .awaitingDecision:
                Text("Make a decision...")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            
            default:
                Text("Rolling...")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding()
        .background(Color.black.opacity(0.25))
        .cornerRadius(16)
    }
}

// MARK: - Game Board View
struct GameBoardView: View {
    @EnvironmentObject var viewModel: GameViewModel
    let board: BoardLoop
    let player: PlayerState
    
    private let horizontalSpaces = 7
    private let verticalSpaces = 5
    private let totalSpaces: Int
    private let squareSize: CGFloat = 42
    
    @State private var pieceScale: CGFloat = 1.0
    
    init(board: BoardLoop, player: PlayerState) {
        self.board = board
        self.player = player
        self.totalSpaces = (horizontalSpaces * 2) + (verticalSpaces * 2) - 4
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
            
            ForEach(0..<totalSpaces, id: \.self) { index in
                let spaceIndex = index % board.spaces.count
                RoundedRectangle(cornerRadius: 6)
                    .fill(spaceColor(for: board.spaces[spaceIndex].type))
                    .frame(width: squareSize, height: squareSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    .position(position(for: index))
            }
            
            // Player Piece
            Image(systemName: "figure.walk.circle.fill")
                .font(.system(size: 32))
                .foregroundColor(Color.accentColor)
                .background(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 36, height: 36)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
                .scaleEffect(pieceScale)
                .position(position(for: player.positionIndex))
                .animation(.spring(response: 0.6, dampingFraction: 0.7),
                           value: player.positionIndex)
                .onChange(of: player.positionIndex) { _ in
                    withAnimation(.easeInOut(duration: 0.2)) { pieceScale = 1.2 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        withAnimation(.easeOut(duration: 0.2)) { pieceScale = 1.0 }
                    }
                }
        }
        .frame(width: CGFloat(horizontalSpaces) * squareSize + 24,
               height: CGFloat(verticalSpaces) * squareSize + 24)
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
        
        return CGPoint(x: x + halfSquare + 12, y: y + halfSquare + 12)
    }
    
    private func spaceColor(for type: SpaceType) -> Color {
        switch type {
        case .paycheck, .payday: return Color.green.opacity(0.9)
        case .smallDeal, .bigDeal, .dream: return Color.blue.opacity(0.9)
        case .doodad, .expense: return Color.orange.opacity(0.9)
        case .market: return Color.purple.opacity(0.9)
        default: return Color.gray.opacity(0.7)
        }
    }
}

// MARK: - Financial Statement Panel
struct FinancialStatementPanel: View {
    let player: PlayerState
    let profession: Profession?

    var body: some View {
        VStack(spacing: 16) {
            Text("FINANCIAL STATEMENT")
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .tracking(1.5)
            
            VStack(spacing: 12) {
                FinancialBarRow(icon: "arrow.down.circle.fill", title: "Income", value: profession?.salary ?? 0, isPositive: true)
                FinancialBarRow(icon: "arrow.up.circle.fill", title: "Expenses", value: player.fixedExpenses, isPositive: false)
                FinancialBarRow(icon: "arrow.left.arrow.right.circle.fill", title: "Cashflow", value: (profession?.salary ?? 0) - player.fixedExpenses, isPositive: ((profession?.salary ?? 0) - player.fixedExpenses) >= 0)
                FinancialBarRow(icon: "creditcard.circle.fill", title: "Debt", value: player.bankLoan, isPositive: false)
                FinancialBarRow(icon: "dollarsign.circle.fill", title: "Cash", value: player.cash, isPositive: true)
            }
        }
        .font(.system(size: 16, weight: .semibold))
        .padding(20)
        .background(
            LinearGradient(colors: [Color(red: 1.0, green: 0.76, blue: 0.15),
                                    Color(red: 0.96, green: 0.62, blue: 0.04)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct FinancialBarRow: View {
    let icon: String
    let title: String
    let value: Int
    let isPositive: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(isPositive ? .green : .red)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.primary)
                .font(.system(size: 16, weight: .medium))
            
            Spacer()
            
            Text("$\(formattedValue(value))")
                .foregroundColor(isPositive ? .green : .red)
                .font(.system(size: 16, weight: .bold))
        }
        .padding(.vertical, 2)
    }
    
    private func formattedValue(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

// MARK: - Custom Button Style
struct GameCenterButtonStyle: ButtonStyle {
    var color: Color = .blue
    var isCompact: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: isCompact ? 14 : 16, weight: .bold))
            .padding(.vertical, isCompact ? 8 : 12)
            .padding(.horizontal, isCompact ? 12 : 16)
            .frame(maxWidth: isCompact ? nil : .infinity)
            .foregroundColor(.white)
            .background(
                LinearGradient(colors: [color, color.opacity(0.8)], startPoint: .top, endPoint: .bottom)
            )
            .cornerRadius(isCompact ? 8 : 12)
            .shadow(color: color.opacity(0.4), radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView()
    }
}


