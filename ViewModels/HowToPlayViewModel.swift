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
import Foundation

// A struct to represent a single page/step in our interactive tutorial.
struct TutorialStep: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let imageName: String 
    let prompt: String
}

class HowToPlayViewModel: ObservableObject {
    
    // This array holds all the content for our tutorial pages.
    // It's marked as @Published so the view will update if it ever changes.
    @Published var tutorialSteps: [TutorialStep]
    
    init() {
        // When the ViewModel is created, we load our tutorial content.
        self.tutorialSteps = [
            TutorialStep(
                title: "The Goal: Escape the Rat Race",
                description: "Your main objective is to build up your Passive Income until it's higher than your Total Expenses.",
                imageName: "figure.run.circle",
                prompt: "Passive Income > Expenses = Freedom!"
            ),
            TutorialStep(
                title: "Understand Your Finances",
                description: "Keep an eye on your Financial Statement. It shows your income, expenses, assets (what pays you), and liabilities (what costs you).",
                imageName: "dollarsign.circle",
                prompt: "Grow your assets to increase passive income."
            ),
            TutorialStep(
                title: "Taking a Turn",
                description: "On your turn, roll the dice to move around the board. Each space you land on presents a different event or choice.",
                imageName: "dice",
                prompt: "Ready to roll?"
            ),
            TutorialStep(
                title: "Landing on Spaces",
                description: """
                • **Paycheck**: Collect your monthly salary.
                • **Opportunity**: Choose to buy assets like stocks or real estate.
                • **Doodad**: An unexpected expense you must pay.
                • **Market**: An event that can affect everyone.
                """,
                imageName: "squareshape.split.2x2",
                prompt: "Every space is a new event."
            ),
            TutorialStep(
                title: "The Power of Passive Income",
                description: "Assets generate passive income each month without you having to work. This is the key to winning the game.",
                imageName: "arrow.up.right.circle.fill",
                prompt: "Buy assets that give you cashflow!"
            ),
            TutorialStep(
                title: "You've Escaped!",
                description: "Once your passive income is greater than your expenses, you're out of the Rat Race and have won the first stage of the game!",
                imageName: "trophy.fill",
                prompt: "Let's get started!"
            )
        ]
    }
}

