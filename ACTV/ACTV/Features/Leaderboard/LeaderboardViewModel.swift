import Foundation
import SwiftUI

@MainActor
final class LeaderboardViewModel: ObservableObject {
    enum TimeFilter {
        case thisWeek
        case allTime
    }

    @Published var timeFilter: TimeFilter = .thisWeek
    @Published var leaderboard: [LeaderboardEntry] = []
    @Published var myStats: LeaderboardEntry?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthServiceProtocol
    private let apiService: APIServiceProtocol

    var currentUser: User? {
        authService.currentUser
    }

    init(authService: AuthServiceProtocol = AuthService.shared,
         apiService: APIServiceProtocol = APIService.shared) {
        self.authService = authService
        self.apiService = apiService
    }

    func loadLeaderboard() async {
        guard let user = currentUser else { return }

        isLoading = true
        errorMessage = nil

        do {
            // Get user's group
            let groups = try await apiService.getGroups(for: user.id)
            guard let group = groups.first else {
                errorMessage = "No group found"
                isLoading = false
                return
            }

            // Load leaderboard based on filter
            switch timeFilter {
            case .thisWeek:
                let weekStartDate = DateUtilities.weekStartDate()
                leaderboard = try await apiService.getWeeklyLeaderboard(
                    groupId: group.id,
                    weekStartDate: weekStartDate
                )
            case .allTime:
                leaderboard = try await apiService.getAllTimeLeaderboard(groupId: group.id)
            }

            // Find my stats
            myStats = leaderboard.first { $0.userId == user.id }

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func switchFilter(_ filter: TimeFilter) {
        timeFilter = filter
        Task {
            await loadLeaderboard()
        }
    }
}
