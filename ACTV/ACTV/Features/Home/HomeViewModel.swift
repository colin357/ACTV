import Foundation
import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var group: Group?
    @Published var workouts: [Workout] = []
    @Published var achievements: [AchievementDefinition] = []
    @Published var userAchievements: [UserAchievement] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthServiceProtocol
    private let apiService: APIServiceProtocol
    private let achievementEngine: AchievementEngineProtocol

    var currentUser: User? {
        authService.currentUser
    }

    init(authService: AuthServiceProtocol = AuthService.shared,
         apiService: APIServiceProtocol = APIService.shared,
         achievementEngine: AchievementEngineProtocol = AchievementEngine.shared) {
        self.authService = authService
        self.apiService = apiService
        self.achievementEngine = achievementEngine
    }

    func loadData() async {
        guard let user = currentUser else { return }

        isLoading = true
        errorMessage = nil

        do {
            // Load group
            let groups = try await apiService.getGroups(for: user.id)
            group = groups.first

            guard let group = group else {
                errorMessage = "No group found"
                isLoading = false
                return
            }

            // Load workouts
            workouts = try await apiService.getWorkouts(groupId: group.id, userId: user.id)

            // Load achievements
            achievements = try await apiService.getAchievementDefinitions()
            userAchievements = try await apiService.getUserAchievements(userId: user.id, groupId: group.id)

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Stats Calculations

    var weeklyStats: WeeklyStats {
        guard let user = currentUser else {
            return WeeklyStats(workoutCount: 0, totalSteps: 0, cardioMinutes: 0,
                               strengthWorkouts: 0, uniqueDays: 0, totalMinutes: 0)
        }

        let weekRange = DateUtilities.currentWeekRange()
        let weekWorkouts = workouts.filter { $0.createdAt >= weekRange.start && $0.createdAt <= weekRange.end }

        let workoutCount = weekWorkouts.count
        let totalSteps = weekWorkouts.compactMap { $0.steps }.reduce(0, +)
        let cardioMinutes = weekWorkouts.filter { $0.type == .cardio }.reduce(0) { $0 + $1.durationMinutes }
        let strengthWorkouts = weekWorkouts.filter { $0.type == .strength }.count
        let uniqueDays = DateUtilities.uniqueDays(from: weekWorkouts.map { $0.createdAt })
        let totalMinutes = weekWorkouts.reduce(0) { $0 + $1.durationMinutes }

        return WeeklyStats(
            workoutCount: workoutCount,
            totalSteps: totalSteps,
            cardioMinutes: cardioMinutes,
            strengthWorkouts: strengthWorkouts,
            uniqueDays: uniqueDays,
            totalMinutes: totalMinutes
        )
    }

    var weeklyAchievementCount: Int {
        guard let user = currentUser else { return 0 }

        let weekStartDate = DateUtilities.weekStartDate()
        return userAchievements.filter { achievement in
            achievement.isWeekly &&
            achievement.weekStartDate != nil &&
            Calendar.current.isDate(achievement.weekStartDate!, inSameDayAs: weekStartDate)
        }.count
    }

    var achievementsWithProgress: [(achievement: AchievementDefinition, isEarned: Bool, progress: Double)] {
        guard let user = currentUser else { return [] }

        let weekStartDate = DateUtilities.weekStartDate()
        let stats = weeklyStats

        return achievements.map { definition in
            let isEarned: Bool
            if definition.isWeekly {
                isEarned = userAchievements.contains { ua in
                    ua.achievementId == definition.id &&
                    ua.isWeekly &&
                    ua.weekStartDate != nil &&
                    Calendar.current.isDate(ua.weekStartDate!, inSameDayAs: weekStartDate)
                }
            } else {
                isEarned = userAchievements.contains { ua in
                    ua.achievementId == definition.id && !ua.isWeekly
                }
            }

            let currentValue: Int
            switch definition.metricType {
            case .workoutCount:
                currentValue = stats.workoutCount
            case .totalSteps:
                currentValue = stats.totalSteps
            case .cardioMinutes:
                currentValue = stats.cardioMinutes
            case .strengthWorkouts:
                currentValue = stats.strengthWorkouts
            case .uniqueDays:
                currentValue = stats.uniqueDays
            case .totalMinutes:
                currentValue = stats.totalMinutes
            }

            let progress = min(Double(currentValue) / Double(definition.threshold), 1.0)

            return (definition, isEarned, progress)
        }
    }
}
