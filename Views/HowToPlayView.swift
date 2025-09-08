/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s394127
  Created  date: 19/08/2025
  Last modified: 23/08/2025
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct HowToPlayView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var searchText = ""

    // UPDATED: Rules are now more fun and thematic
    private let rules = [
        (icon: "dice.fill", text: "Roll the dice! Let fate (and a little luck) guide your journey."),
        (icon: "creditcard.fill", text: "Get that sweet, sweet Paycheck. The corporate machine thanks you for your service."),
        (icon: "house.fill", text: "Spot a deal? Snag assets like stocks and real estate. Make your money work for you!"),
        (icon: "banknote.fill", text: "Sometimes you need cash. Take out loans, but watch out for those monthly payments!"),
        (icon: "figure.run.circle.fill", text: "The grand escape! Win by making your passive income bigger than your boring expenses.")
    ]
    
    var filteredRules: [(icon: String, text: String)] {
        if searchText.isEmpty {
            return rules
        } else {
            return rules.filter { $0.text.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        ZStack {
            // Using the app's standard background theme
            LinearGradient(colors: [Color.blue.opacity(0.3), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 15) {
                // MARK: - Custom Header
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    Text("HOW TO PLAY")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "xmark.circle.fill").opacity(0) // Placeholder for alignment
                }
                .padding(.horizontal)

                ScrollView {
                    VStack(spacing: 20) {
                        // MARK: - Game Objective Card
                        // This now uses the simple initializer for String content
                        InfoCardView(
                            title: "THE OBJECTIVE",
                            iconName: "target",
                            iconColor: .yellow,
                            content: "Your mission, should you choose to accept it: Escape the 9-to-5 grind! Buy assets, build your passive income, and tell your boss 'I quit!' when your money makes more than your job does."
                        )
                        
                        // MARK: - Game Rules Card
                        // This now uses the @ViewBuilder initializer for custom content
                        InfoCardView(
                            title: "THE RULES",
                            iconName: "list.bullet.rectangle.fill",
                            iconColor: .orange
                        ) {
                            VStack(alignment: .leading, spacing: 18) {
                                ForEach(filteredRules, id: \.text) { rule in
                                    HStack(spacing: 15) {
                                        Image(systemName: rule.icon)
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .frame(width: 30)
                                        Text(rule.text)
                                            .font(.callout)
                                            .foregroundColor(.white.opacity(0.9))
                                        Spacer()
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                
                // MARK: - Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.7))
                    TextField("Search rules...", text: $searchText)
                        .colorScheme(.dark)
                }
                .padding()
                .background(.black.opacity(0.2))
                .cornerRadius(15)
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                AudioManager.shared.playMusic(fileName: "bgm")


            }
        }
    }
}

// MARK: - Reusable Info Card View (UPDATED)
struct InfoCardView<Content: View>: View {
    let title: String
    let iconName: String
    let iconColor: Color
    let content: Content

    // Initializer for custom view content (@ViewBuilder)
    init(title: String, iconName: String, iconColor: Color, @ViewBuilder content: () -> Content) {
        self.title = title
        self.iconName = iconName
        self.iconColor = iconColor
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.title)
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            content
        }
        .padding()
        .background(.black.opacity(0.25))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
}

// Extension to add a second, simpler initializer for just a String
extension InfoCardView where Content == Text {
    init(title: String, iconName: String, iconColor: Color, content: String) {
        self.init(title: title, iconName: iconName, iconColor: iconColor) {
            Text(content)
                .font(.callout)
                .foregroundColor(.white.opacity(0.9))
        }
    }
}


struct HowToPlayView_Previews: PreviewProvider {
    static var previews: some View {
        HowToPlayView()
    }
}

