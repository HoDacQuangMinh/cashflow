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

struct FinancialStatementView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.presentationMode) var presentationMode
    
    // Optional direct data
    var playerState: PlayerState?
    var professionData: Profession?
    
    // Resolve player and profession
    private var resolvedPlayer: PlayerState {
        playerState ?? viewModel.player
    }
    
    private var resolvedProfession: Profession? {
        professionData ?? viewModel.profession
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                let player = resolvedPlayer
                let profession = resolvedProfession
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    // MARK: - Goal Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🎯 Goal: Escape the Rat Race")
                            .font(.headline)
                        
                        ProgressView(value: Double(player.passiveIncome),
                                     total: Double(player.fixedExpenses))
                            .tint(.green)
                        
                        Text("Passive Income: $\(player.passiveIncome)")
                        Text("Total Expenses: $\(player.fixedExpenses)")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // MARK: - Income
                    SectionView(title: "Income") {
                        RowView(label: "Salary", value: profession?.salary ?? 0)
                        RowView(label: "Passive Income", value: player.passiveIncome)
                        Divider()
                        RowView(label: "TOTAL INCOME",
                                value: (profession?.salary ?? 0) + player.passiveIncome,
                                isBold: true)
                    }
                    
                    // MARK: - Expenses
                    SectionView(title: "Expenses") {
                        RowView(label: "Fixed Expenses", value: player.fixedExpenses)
                        if player.bankLoan > 0 {
                            RowView(label: "Bank Loan Payment", value: player.bankLoan)
                        }
                        Divider()
                        RowView(label: "TOTAL EXPENSES",
                                value: player.fixedExpenses + player.bankLoan,
                                isBold: true)
                    }
                    
                    // MARK: - Assets
                    SectionView(title: "Assets") {
                        if player.ownedAssets.isEmpty {
                            Text("No assets yet. Go buy some!")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(player.ownedAssets, id: \.self) { cardId in
                                if let card = viewModel.catalog.cardsById[cardId] {
                                    VStack(alignment: .leading) {
                                        Text(card.title.en)
                                            .fontWeight(.medium)
                                        if let fx = card.effects.first {
                                            Text("Cash Flow: $\(fx.delta)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                    
                    // MARK: - Net Cash Flow
                    SectionView(title: "Net Cash Flow") {
                        let totalIncome = (profession?.salary ?? 0) + player.passiveIncome
                        let totalExpenses = player.fixedExpenses + player.bankLoan
                        let net = totalIncome - totalExpenses
                        
                        RowView(label: "NET CASH FLOW",
                                value: net,
                                isBold: true,
                                highlight: net >= 0 ? .green : .red)
                    }
                }
                .padding()
            }
            .navigationTitle("Financial Statement")
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

// MARK: - Small Helper Views
struct SectionView<Content: View>: View {
    let title: String
    let content: () -> Content
    
    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            VStack(spacing: 4, content: content)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct RowView: View {
    let label: String
    let value: Int
    var isBold: Bool = false
    var highlight: Color? = nil
    
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text("$\(value)")
                .fontWeight(isBold ? .bold : .regular)
                .foregroundColor(highlight ?? .primary)
        }
    }
}

// MARK: - Preview
struct FinancialStatementView_Previews: PreviewProvider {
    static var previews: some View {
        FinancialStatementView()
            .environmentObject(GameViewModel())
    }
}

