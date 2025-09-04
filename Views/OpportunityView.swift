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
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.presentationMode) var presentationMode
    
    // The view now receives a 'Card' object from the new backend
    let card: Card

    var body: some View {
        VStack(spacing: 20) {
            // MARK: - Card Details
            Text(card.title.en) // Using the new LocalizedText model
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(card.desc.en)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Divider()
            
            // MARK: - Financial Info
            VStack(spacing: 10) {
                HStack {
                    Text("Cost:")
                    Spacer()
                    Text("$\(card.cost)")
                }
                .font(.title2)
                
                // Displaying the first effect of the card (e.g., passive income)
                if let effect = card.effects.first {
                    HStack {
                        Text("\(effect.kind.rawValue.capitalized):")
                        Spacer()
                        Text("$\(effect.delta)")
                    }
                    .font(.headline)
                }
            }
            
            Spacer()
            
            // MARK: - Action Buttons
            HStack(spacing: 30) {
                Button("Buy") {
                    viewModel.buyPending() // Calls the new ViewModel function
                    presentationMode.wrappedValue.dismiss() // Closes the sheet
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                
                Button("Pass") {
                    viewModel.passPending() // Calls the new ViewModel function
                    presentationMode.wrappedValue.dismiss() // Closes the sheet
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(30)
    }
}

// The preview needs to be updated to use a sample 'Card'
struct OpportunityView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleCard = Card(id: "PREVIEW_CARD", type: .smallDeal,
                              title: .init(en: "Sample Deal", vi: ""),
                              desc: .init(en: "This is a sample description.", vi: ""),
                              cost: 1000,
                              effects: [CardEffect(kind: .passive, delta: 100, tag: nil)],
                              tags: [], weight: 1)
        
        OpportunityView(card: sampleCard)
            // Provide a temporary GameViewModel for the preview
            .environmentObject(GameViewModel())
    }
}
