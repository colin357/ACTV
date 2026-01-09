import SwiftUI

struct ContentView: View {
    @StateObject private var authService = AuthService.shared
    @State private var isOnboardingComplete = false

    var body: some View {
        Group {
            if isOnboardingComplete || authService.isAuthenticated {
                MainTabView()
            } else {
                OnboardingView(isOnboardingComplete: $isOnboardingComplete)
            }
        }
        .onAppear {
            // Check if user already has a group
            if authService.isAuthenticated {
                Task {
                    await checkUserHasGroup()
                }
            }
        }
    }

    private func checkUserHasGroup() async {
        guard let user = authService.currentUser else { return }

        do {
            let groups = try await APIService.shared.getGroups(for: user.id)
            isOnboardingComplete = !groups.isEmpty
        } catch {
            print("Error checking group: \(error)")
            isOnboardingComplete = false
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            LeaderboardView()
                .tabItem {
                    Label("Leaderboard", systemImage: "chart.bar.fill")
                }
                .tag(1)

            WorkoutsView()
                .tabItem {
                    Label("Workouts", systemImage: "figure.run")
                }
                .tag(2)

            AICoachView()
                .tabItem {
                    Label("AI Coach", systemImage: "sparkles")
                }
                .tag(3)
        }
        .accentColor(DesignTokens.Colors.primary)
    }
}

#Preview {
    ContentView()
}
