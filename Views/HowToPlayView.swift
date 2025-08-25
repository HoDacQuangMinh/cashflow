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
    
    // Create an instance of our ViewModel to get the tutorial content.
    @StateObject private var viewModel = HowToPlayViewModel()
    
    // State to manage the current page
    @State private var currentPage = 0
    
    // Used to dismiss the view when the user is done.
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            // A subtle background that matches your app's theme
            LinearGradient(colors: [Color.blue.opacity(0.2), .purple.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // The main swipeable tutorial area
                TabView(selection: $currentPage) {
                    ForEach(viewModel.tutorialSteps.indices, id: \.self) { index in
                        TutorialStepView(step: viewModel.tutorialSteps[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic)) // Creates the swipeable pages with dots
                
                // Navigation Buttons
                HStack {
                    // Skip button to exit the tutorial at any time
                    Button("Skip") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .padding()
                    .foregroundColor(.secondary)

                    Spacer()

                    // "Next" button that changes to "Finish" on the last page
                    Button(action: {
                        if currentPage < viewModel.tutorialSteps.count - 1 {
                            // Go to the next page with an animation
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            // Finish the tutorial
                            presentationMode.wrappedValue.dismiss()
                        }
                    }) {
                        Text(currentPage < viewModel.tutorialSteps.count - 1 ? "Next" : "Finish")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 50)
                            .background(Color.blue)
                            .cornerRadius(15)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            AudioManager.shared.playMusic(fileName: .menu)
        }
    }
}

// A separate view for a single tutorial page to keep the code clean.
struct TutorialStepView: View {
    let step: TutorialStep
    @State private var hasAnimated = false

    var body: some View {
        VStack(spacing: 30) {
            // Visual Aid: The animated icon
            Image(systemName: step.imageName)
                .font(.system(size: 100))
                .foregroundColor(.blue)
                .scaleEffect(hasAnimated ? 1.0 : 0.5)
                .opacity(hasAnimated ? 1.0 : 0.0)
            
            // Title Text
            Text(step.title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            // Description Text
            Text(step.description)
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Interactive Prompt
            Text(step.prompt)
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(Color.blue.opacity(0.8))
                .cornerRadius(10)
                .shadow(radius: 5)
            
            Spacer()
        }
        .padding(.top, 50)
        .opacity(hasAnimated ? 1.0 : 0.0)
        .onAppear {
            // Trigger the animation when the view appears
            withAnimation(.easeInOut(duration: 0.8)) {
                hasAnimated = true
            }
        }
    }
}

struct HowToPlayView_Previews: PreviewProvider {
    static var previews: some View {
        HowToPlayView()
    }
}
