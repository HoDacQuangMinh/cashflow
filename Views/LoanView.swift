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

struct LoanView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var repaymentAmount: String = ""
    
    // Number formatter for currency
    private let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.1, green: 0.1, blue: 0.2).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                // MARK: - Title
                Text("Bank Loan")
                    .font(.largeTitle).fontWeight(.bold)
                    .foregroundColor(.white)
                
                // MARK: - Current Status
                VStack(spacing: 15) {
                    StatusRow(title: "Current Cash:", value: viewModel.player.cash)
                    StatusRow(title: "Current Debt:", value: viewModel.player.bankLoan)
                }
                
                // MARK: - Borrow Section
                VStack {
                    Text("Borrow Money")
                        .font(.title2).fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text("Loans are in increments of $1,000 and add $100 to your monthly expenses.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button("Borrow $1,000") {
                        viewModel.takeLoan(amount: 1000)
                    }
                    .buttonStyle(GameCenterButtonStyle(color: .blue))
                }
                
                // MARK: - Repay Section
                VStack {
                    Text("Repay Debt")
                        .font(.title2).fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    HStack {
                        TextField("Amount", text: $repaymentAmount)
                            .padding()
                            .background(.black.opacity(0.2))
                            .cornerRadius(10)
                            .keyboardType(.numberPad)
                            .foregroundColor(.white)
                        
                        Button("Repay") {
                            if let amount = Int(repaymentAmount) {
                                viewModel.repayLoan(amount: amount)
                                repaymentAmount = "" // Clear field
                            }
                        }
                        .buttonStyle(GameCenterButtonStyle(color: .green))
                    }
                }
                
                Spacer()
                
                // MARK: - Done Button
                Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .buttonStyle(GameCenterButtonStyle(color: .gray))

            }
            .padding()
        }
    }
}


struct StatusRow: View {
    let title: String
    let value: Int
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text("$\(value)")
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .font(.headline)
    }
}


struct LoanView_Previews: PreviewProvider {
    static var previews: some View {
        LoanView()
            .environmentObject(GameViewModel()) // For preview
    }
}

