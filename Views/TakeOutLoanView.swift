/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 19/08/2025 
  Last modified: 20/08/2025
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct TakeOutLoanView: View {
    var body: some View {
        ZStack {
            Color(.purple)
                .opacity(0.5)
                .frame(width: 350, height: 500)
                .cornerRadius(20)

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 16) {
                    // MARK: - Image
                    HStack {
                        Spacer()
                        Image(systemName: "banknote")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundStyle(.purple)
                        Spacer()
                    }
                    
                    
                    // MARK: - Title
                    Text("TAKE OUT A LOAN")
                        .textCase(.uppercase)
                        .foregroundColor(.purple)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    // MARK: - Description
                    Text("Not enough funds.")
                        .font(.caption)
                        .fontWeight(.bold)
                    
                    Text("Take a loan of $4,000 with a Monthly Payment of $400.")
                        .fontWeight(.bold)
                
                }
                .padding()
                .frame(width: 350, height: 400)
                .background(Color.white.opacity(0.8))
                .cornerRadius(16)

                HStack {
                    Button { } label: {
                        Text("YES")
                            .foregroundStyle(.purple)
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 110, height: 60)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding()
                    
                    Spacer()
                    
                    Button { } label: {
                        Text("NO")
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

#Preview {
    TakeOutLoanView()
}

