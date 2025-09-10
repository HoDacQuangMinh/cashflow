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

struct EventPopUpView: View {
    @Binding var isPresented: Bool
    
    // Random ads data
    private let ads: [String] = [
        " Buy the new Vinfast 2025 – Save fuel, save money!",
        " Upgrade to the latest BPhone Pro Max today!",
        " Invest in real estate and watch your wealth grow!",
        " Please give us(Random group 11) HD",
        " I LOVE RMIT",
        " AINT NO CLASS LIKE A MR. TOM HUYNH'S CLASS",
        " Nothing beats a Jet2 holiday, and right now you can save of 50 pounds per person! That’s 200 pounds off for a family of 4!"
    ]
    
    // Pick a random ad each time popup is shown
    private var randomAd: String {
        ads.randomElement() ?? "Special Deal – Don’t miss out!"
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                }

            VStack(spacing: 20) {
                Text("Sponsored Ad")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Text(randomAd)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding()

                Button(action: {
                    isPresented = false
                }) {
                    Text("Close")
                        .font(.headline)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

            }
            .padding()
            .background(.regularMaterial)
            .cornerRadius(20)
            .frame(maxWidth: 300)
        }
    }
}

struct EventPopUpView_Previews: PreviewProvider {
    static var previews: some View {
        EventPopUpView(isPresented: .constant(true))
    }
}

