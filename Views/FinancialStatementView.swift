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
    var body: some View {
        ScrollView {
            LazyVStack {
                // MARK: -
                VStack(spacing: 12) {
                    Text("INCREASE PASSIVE INCOME TO ESCAPE THE RAT RACE")
                    
                    VStack(alignment: .leading) {
                        Text("TOTAL EXPENSES: $2,870")
                        // Bar
                        Text("PASSIVE INCOME: $0")
                    }
                    
                    
                    
                    // MARK: - FINANCE INFO
                    VStack {
                        HStack {
                            Text("CASH:")
                            Spacer()
                            Text("$400")
                        }
                        
                        HStack {
                            Text("CASH:")
                            Spacer()
                            Text("$400")
                        }
                        
                        HStack {
                            Text("CASH:")
                            Spacer()
                            Text("$400")
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("CASH:")
                            Spacer()
                            Text("$400")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    FinancialStatementView()
}

