/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 19/08/2025 (e.g. 31/07/2023)
  Last modified: 20/08/2025 (e.g. 05/08/2023)
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct OpportunityView: View {
    let opportunity: Opportunity
    @EnvironmentObject var viewModel: GameViewModel
    
    // This property holds the specific opportunity to display
    //let opportunity: Opportunity

    var body: some View {
        ZStack {
            // Dimming background
            Color.black.opacity(0.3).edgesIgnoringSafeArea(.all)

            // Main pop-up card
            VStack(spacing: 0) {
                // Top section with details
                VStack(alignment: .leading, spacing: 16) {
                    // Image
                    HStack {
                        Spacer()
                        Image(systemName: "house")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundStyle(.purple)
                        Spacer()
                    }
                    
                    // Title (now uses dynamic data)
                    Text(opportunity.name)
                        .textCase(.uppercase)
                        .foregroundColor(.purple)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    // Description (now uses dynamic data)
                    Text(opportunity.description)
                        .fontWeight(.bold)
                
                    // Price Info (now uses dynamic data)
                    VStack(alignment: .leading) {
                        Text("Cost: $\(Int(opportunity.cost))")
                        Text("Cashflow: $\(Int(opportunity.cashFlow))")
                    }
                    .fontWeight(.bold)
                }
                .padding()
                .frame(width: 350, height: 400)
                .background(Color.white.opacity(0.9))
                .cornerRadius(16)
                .shadow(radius: 10)

                // Bottom section with action buttons
                HStack {
                    // BUY button
                    Button {
                        viewModel.buyOpportunity()
                    } label: {
                        Text("BUY")
                            .foregroundStyle(.purple)
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 110, height: 60)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding()
                    
                    Spacer()
                    
                    // PASS button
                    Button {
                        viewModel.passOpportunity()
                    } label: {
                        Text("PASS")
                            .foregroundStyle(.purple)
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 110, height: 60)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding()
                }
                .frame(width: 350, height: 100)
            }
        }
    }
}

// MARK: - Preview Provider
#Preview {
    // Create a sample opportunity just for the preview to work
    let sampleOpportunity = Opportunity(name: "Condo for sale - 2BR/1BA",
                                        description: "Parents selling 2/1 condo used by their child...",
                                        cost: 40000,
                                        cashFlow: 140)
    
    // Pass the sample data to the view
    OpportunityView(opportunity: sampleOpportunity)
        .environmentObject(GameViewModel()) // Also provide a mock ViewModel
}
