import Foundation

struct WeeklyStats {
    let workoutCount: Int
    let totalSteps: Int
    let cardioMinutes: Int
    let strengthWorkouts: Int
    let uniqueDays: Int
    let totalMinutes: Int
}

protocol AchievementEngineProtocol {
    func checkAndAwardAchievements(
        userId: String,
        groupId: String,
        workouts: [Workout],
        existingAchievements: [UserAchievement],
        definitions: [AchievementDefinition]
    ) async throws -> [AchievementDefinition]
}

final class AchievementEngine: AchievementEngineProtocol {
    static let shared = AchievementEngine()

    private let apiService: APIServiceProtocol

    init(apiService: APIServiceProtocol = APIService.shared) {
        self.apiService = apiService
    }

    /// Check user's stats against achievement definitions and award new achievements
    /// Returns list of newly earned achievement definitions
    func checkAndAwardAchievements(
        userId: String,
        groupId: String,
        workouts: [Workout],
        existingAchievements: [UserAchievement],
        definitions: [AchievementDefinition]
    ) async throws -> [AchievementDefinition] {

        let weekStartDate = DateUtilities.weekStartDate()
        let weekRange = DateUtilities.currentWeekRange()

        // Calculate weekly stats
        let weekWorkouts = workouts.filter { $0.createdAt >= weekRange.start && $0.createdAt <= weekRange.end }
        let weeklyStats = calculateWeeklyStats(from: weekWorkouts)

        // Calculate all-time stats
        let allTimeStats = calculateAllTimeStats(from: workouts)

        var newlyEarned: [AchievementDefinition] = []

        for definition in definitions {
            // Check if already earned
            let alreadyEarned: Bool
            if definition.isWeekly {
                // For weekly, check if earned this week
                alreadyEarned = existingAchievements.contains { achievement in
                    achievement.achievementId == definition.id &&
                    achievement.isWeekly &&
                    achievement.weekStartDate != nil &&
                    Calendar.current.isDate(achievement.weekStartDate!, inSameDayAs: weekStartDate)
                }
            } else {
                // For lifetime, check if ever earned
                alreadyEarned = existingAchievements.contains { achievement in
                    achievement.achievementId == definition.id && !achievement.isWeekly
                }
            }

            if alreadyEarned {
                continue
            }

            // Check threshold
            let stats = definition.isWeekly ? weeklyStats : allTimeStats
            let isEarned = checkThreshold(for: definition, stats: stats)

            if isEarned {
                // Award achievement
                let userAchievement = UserAchievement(
                    userId: userId,
                    groupId: groupId,
                    achievementId: definition.id,
                    weekStartDate: definition.isWeekly ? weekStartDate : nil,
                    isWeekly: definition.isWeekly
                )

                try await apiService.saveUserAchievement(userAchievement)
                newlyEarned.append(definition)
            }
        }

        return newlyEarned
    }

    // MARK: - Private Helpers

    private func calculateWeeklyStats(from workouts: [Workout]) -> WeeklyStats {
        let workoutCount = workouts.count
        let totalSteps = workouts.compactMap { $0.steps }.reduce(0, +)
        let cardioMinutes = workouts.filter { $0.type == .cardio }.reduce(0) { $0 + $1.durationMinutes }
        let strengthWorkouts = workouts.filter { $0.type == .strength }.count
        let uniqueDays = DateUtilities.uniqueDays(from: workouts.map { $0.createdAt })
        let totalMinutes = workouts.reduce(0) { $0 + $1.durationMinutes }

        return WeeklyStats(
            workoutCount: workoutCount,
            totalSteps: totalSteps,
            cardioMinutes: cardioMinutes,
            strengthWorkouts: strengthWorkouts,
            uniqueDays: uniqueDays,
            totalMinutes: totalMinutes
        )
    }

    private func calculateAllTimeStats(from workouts: [Workout]) -> WeeklyStats {
        // Same calculation as weekly but for all workouts
        return calculateWeeklyStats(from: workouts)
    }

    private func checkThreshold(for definition: AchievementDefinition, stats: WeeklyStats) -> Bool {
        switch definition.metricType {
        case .workoutCount:
            return stats.workoutCount >= definition.threshold
        case .totalSteps:
            return stats.totalSteps >= definition.threshold
        case .cardioMinutes:
            return stats.cardioMinutes >= definition.threshold
        case .strengthWorkouts:
            return stats.strengthWorkouts >= definition.threshold
        case .uniqueDays:
            return stats.uniqueDays >= definition.threshold
        case .totalMinutes:
            return stats.totalMinutes >= definition.threshold
        }
    }
}
