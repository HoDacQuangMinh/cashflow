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
import Charts

struct LeaderboardView: View {
    
    @StateObject private var viewModel = LeaderboardViewModel()
    @State private var searchText = ""
    @Environment(\.presentationMode) var presentationMode // For the back button

    // Filtered entries for the search functionality
    var filteredEntries: [LeaderboardEntry] {
        if searchText.isEmpty {
            return viewModel.leaderboardEntries
        } else {
            return viewModel.leaderboardEntries.filter { $0.username.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        ZStack {
            // Keeping the app's standard background theme
            LinearGradient(colors: [Color.blue.opacity(0.3), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 15) {
                // MARK: - Header with Back Button
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss() // This action goes back
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title)
                            .foregroundColor(.accentColor)
                    }
                    
                    Spacer()
                    
                    Text("LEADERBOARD")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // Placeholder to keep title centered
                    Image(systemName: "chevron.left.circle.fill").opacity(0)
                }
                .padding(.horizontal)

                // MARK: - Search and Filter Bar
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search players...", text: $searchText)
                            .colorScheme(.dark)
                    }
                    .padding(10)
                    .background(.thinMaterial)
                    .cornerRadius(12)
                    
                    Button {
                        // Add filter logic
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .font(.title)
                            .foregroundColor(.accentColor)
                    }
                }
                .padding(.horizontal)

                // MARK: - Main Content
                ScrollView {
                    VStack(spacing: 25) {
                        // Top Players List
                        VStack {
                            ForEach(filteredEntries) { entry in
                                LeaderboardRow(entry: entry)
                            }
                        }
                        
                        // Achievement Badges Section
                        VStack(alignment: .leading) {
                            Text("Your Badges")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
                                ForEach(viewModel.sampleAchievements) { achievement in
                                    AchievementBadge(achievement: achievement)
                                }
                            }
                        }
                        
                        // Player Statistics Section
                        VStack(alignment: .leading) {
                            Text("Player Statistics")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 15) {
                                StatChartView(title: "Games Played", data: viewModel.playerStats.map { ($0.month, Double($0.gamesPlayed)) }, isBarChart: true)
                                StatChartView(title: "Score Trends", data: viewModel.scoreTrends.map { ($0.month, $0.score) }, isBarChart: false)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            AudioManager.shared.playMusic(fileName: "bgm")



        }
    }
}

// MARK: - Subviews for Cleaner Code

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: "person.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.accentColor)
            
            Text(entry.username)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(entry.score)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(15)
    }
}

struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack {
            Image(systemName: achievement.imageName)
                .font(.largeTitle)
                .foregroundColor(.yellow)
            Text(achievement.name)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .frame(width: 90, height: 90)
        .background(.thinMaterial)
        .cornerRadius(15)
    }
}

struct StatChartView: View {
    let title: String
    let data: [(label: String, value: Double)]
    let isBarChart: Bool
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Chart {
                ForEach(data, id: \.label) { item in
                    if isBarChart {
                        BarMark(
                            x: .value("Month", item.label),
                            y: .value("Value", item.value)
                        )
                        .foregroundStyle(by: .value("Month", item.label))
                    } else {
                        LineMark(
                            x: .value("Month", item.label),
                            y: .value("Value", item.value)
                        )
                        .symbol(by: .value("Month", item.label))
                    }
                }
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartLegend(.hidden)
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(15)
    }
}


struct LeaderboardView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardView()
    }
}

