/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Nguyen Ngoc Minh Thu
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 09/09/2025
  Acknowledgement: Based on Cashflow game rules
*/
import SwiftUI
import PhotosUI

struct GameSettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    // Using @AppStorage to save settings automatically
    @AppStorage("playerName") private var playerName: String = "Player 1"
    @AppStorage("gameDifficulty") private var selectedDifficulty: String = "Medium"
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("appLanguage") private var selectedLanguage: String = "English"
    @AppStorage("isMusicMuted") private var isMusicMuted: Bool = false  // New property
    
    // State for avatar selection
    @State private var avatarItem: PhotosPickerItem? = nil
    @State private var avatarImage: Image? = nil

    let difficultyLevels = ["Easy", "Medium", "Hard"]
    let languages = ["English", "Tiếng Việt"]

    var difficultyDescription: String {
        switch selectedDifficulty {
        case "Easy":
            return "A relaxed pace. You'll start with more cash and encounter more positive opportunities. Perfect for learning the ropes!"
        case "Medium":
            return "The standard experience. A balanced mix of challenges and opportunities, just like the real world."
        case "Hard":
            return "For seasoned players! You'll start with less cash and face tougher financial hurdles. A true test of your strategy."
        default: return ""
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.1, green: 0.2, blue: 0.3),
                                    Color(red: 0.3, green: 0.1, blue: 0.4)],
                           startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 15) {
                // Header
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    Text("SETTINGS")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Spacer()

                    Button("Save") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.headline)
                    .foregroundColor(.accentColor)
                }
                .padding()

                ScrollView {
                    VStack(spacing: 20) {
                        // Player Profile
                        SettingsCardView(title: "Player Profile", icon: "person.fill") {
                            HStack(spacing: 20) {
                                PhotosPicker(selection: $avatarItem, matching: .images) {
                                    VStack {
                                        if let avatarImage {
                                            avatarImage
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 80, height: 80)
                                                .clipShape(Circle())
                                        } else {
                                            Image(systemName: "person.circle.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 80, height: 80)
                                                .foregroundColor(.gray)
                                        }
                                        Text("Change")
                                            .font(.caption)
                                    }
                                }
                                .onChange(of: avatarItem) { _, newItem in
                                    Task {
                                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                                           let uiImage = UIImage(data: data) {
                                            avatarImage = Image(uiImage: uiImage)
                                        }
                                    }
                                }

                                TextField("Player Name", text: $playerName)
                                    .padding()
                                    .background(.black.opacity(0.2))
                                    .cornerRadius(10)
                                    .colorScheme(.dark)
                            }
                        }

                        // Game Settings
                        SettingsCardView(title: "Game", icon: "gamecontroller.fill") {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Difficulty")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                HStack(spacing: 10) {
                                    ForEach(difficultyLevels, id: \.self) { level in
                                        DifficultyButton(level: level, selectedLevel: $selectedDifficulty)
                                    }
                                }

                                Text(difficultyDescription)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.top, 5)
                            }
                        }

                        // Language
                        SettingsCardView(title: "Language", icon: "globe") {
                            Picker("Language", selection: $selectedLanguage) {
                                ForEach(languages, id: \.self) { lang in
                                    Text(lang).tag(lang)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }

                        // Appearance
                        SettingsCardView(title: "Appearance", icon: "sparkles") {
                            Toggle(isOn: $isDarkMode) {
                                Text("Enable Dark Mode")
                            }
                            .tint(.accentColor)
                        }

                        // Music Control
                        SettingsCardView(title: "Audio", icon: "speaker.wave.2.fill") {
                            Toggle(isOn: $isMusicMuted) {
                                Text("Mute Background Music")
                            }
                            .tint(.accentColor)
                            .onChange(of: isMusicMuted) { muted in
                                if muted {
                                    AudioManager.shared.stopMusic()
                                } else {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        AudioManager.shared.playMusic(fileName: "bgm")


                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

// Difficulty Button
struct DifficultyButton: View {
    let level: String
    @Binding var selectedLevel: String

    private var isSelected: Bool { level == selectedLevel }

    private var color: Color {
        switch level {
        case "Easy": return .green
        case "Medium": return .orange
        case "Hard": return .red
        default: return .gray
        }
    }

    var body: some View {
        Button(action: { selectedLevel = level }) {
            VStack {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                Text(level)
                    .font(.headline)
                    .fontWeight(.bold)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .foregroundColor(isSelected ? .white : .secondary)
            .background(isSelected ? color.opacity(0.8) : Color.black.opacity(0.2))
            .cornerRadius(15)
            .animation(.spring(), value: isSelected)
        }
    }
}

// Settings Card Helper
struct SettingsCardView<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.headline)
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
            }
            .foregroundColor(.secondary)

            content
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(20)
    }
}

struct GameSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        GameSettingsView()
    }
}

