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

struct GameSettingsView: View {
    // @AppStorage saves the value to UserDefaults, so it persists across app launches.
    @AppStorage("gameDifficulty") private var gameDifficulty: String = "Medium"
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("language") private var language: String = "en"

    let difficulties = ["Easy", "Medium", "Hard"]
    let languages = ["en", "vi"] // English and Vietnamese

    var body: some View {
        NavigationView {
            Form {
                // MARK: - Difficulty Settings
                Section(header: Text("Game Difficulty")) {
                    Picker("Select Difficulty", selection: $gameDifficulty) {
                        ForEach(difficulties, id: \.self) {
                            Text($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Text(difficultyDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // MARK: - Appearance Settings
                Section(header: Text("Appearance")) {
                    Toggle("Enable Dark Theme", isOn: $isDarkMode)
                }
                
                // MARK: - Language Settings
                Section(header: Text("Language")) {
                    Picker("Select Language", selection: $language) {
                        ForEach(languages, id: \.self) { lang in
                            Text(lang == "en" ? "English" : "Tiếng Việt").tag(lang)
                        }
                    }
                    // Using .inline, but you could change to .menu for a dropdown style
                    .pickerStyle(.inline)
                }
            }
            .navigationTitle("Settings")
        }
        // This modifier applies the theme to the entire app window
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
    
    // Provides a description based on the selected difficulty
    var difficultyDescription: String {
        switch gameDifficulty {
        case "Easy":
            return "Start with more cash and face fewer challenging events. Great for learning."
        case "Medium":
            return "A balanced experience with standard starting cash and events."
        case "Hard":
            return "Start with less cash and face more frequent, costly events. A true challenge."
        default:
            return ""
        }
    }
}

struct GameSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        GameSettingsView()
    }
}
