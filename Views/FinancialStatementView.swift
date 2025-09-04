/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 18/08/2025 (e.g. 31/07/2023)
  Last modified: 23/08/2025 (e.g. 05/08/2023)
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct FinancialStatementView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            Form {
                let player = viewModel.player
                let profession = viewModel.profession
                
                // MARK: - Goal Section
                Section(header: Text("Goal: Escape the Rat Race")) {
                    VStack(alignment: .leading) {
                        Text("Passive Income: $\(player.passiveIncome)")
                        ProgressView(value: Double(player.passiveIncome), total: Double(player.fixedExpenses))
                        Text("Total Expenses: $\(player.fixedExpenses)")
                    }
                }
                
                // MARK: - Income Section
                Section(header: Text("Income")) {
                    HStack {
                        Text("Salary")
                        Spacer()
                        Text("$\(profession?.salary ?? 0)")
                    }
                    HStack {
                        Text("Passive Income")
                        Spacer()
                        Text("$\(player.passiveIncome)")
                    }
                    HStack {
                        Text("TOTAL INCOME")
                            .fontWeight(.bold)
                        Spacer()
                        Text("$\((profession?.salary ?? 0) + player.passiveIncome)")
                            .fontWeight(.bold)
                    }
                }
                
                // MARK: - Expenses Section
                Section(header: Text("Expenses")) {
                    HStack {
                        Text("Taxes, Rent, etc.")
                        Spacer()
                        Text("$\(player.fixedExpenses)")
                    }
                }
                
                // MARK: - Assets Section
                Section(header: Text("Assets (Owned Cards)")) {
                    if player.ownedAssets.isEmpty {
                        Text("No assets yet. Go buy some!")
                    } else {
                        ForEach(player.ownedAssets, id: \.self) { cardId in
                            if let card = viewModel.catalog.cardsById[cardId] {
                                Text(card.title.en)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Financial Statement")
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct FinancialStatementView_Previews: PreviewProvider {
    static var previews: some View {
        FinancialStatementView()
            .environmentObject(GameViewModel())
    }
}
