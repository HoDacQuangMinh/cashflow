import SwiftUI

@main
struct CashflowApp: App {
    // 1. Read the user's theme setting here
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                // 2. Apply the theme to the entire app window
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
