import Foundation

struct AchievementDefinition: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var description: String
    var iconName: String
    var tier: AchievementTier
    var metricType: MetricType
    var threshold: Int
    var isWeekly: Bool

    enum AchievementTier: String, Codable {
        case common
        case rare
        case legendary
    }

    enum MetricType: String, Codable {
        case workoutCount
        case totalSteps
        case cardioMinutes
        case strengthWorkouts
        case uniqueDays
        case totalMinutes
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case iconName = "icon_name"
        case tier
        case metricType = "metric_type"
        case threshold
        case isWeekly = "is_weekly"
    }

    init(id: String = UUID().uuidString,
         title: String,
         description: String,
         iconName: String,
         tier: AchievementTier,
         metricType: MetricType,
         threshold: Int,
         isWeekly: Bool) {
        self.id = id
        self.title = title
        self.description = description
        self.iconName = iconName
        self.tier = tier
        self.metricType = metricType
        self.threshold = threshold
        self.isWeekly = isWeekly
    }

    static let defaultAchievements: [AchievementDefinition] = [
        // Weekly achievements
        AchievementDefinition(
            title: "Weekly Champ",
            description: "Complete 5 workouts this week",
            iconName: "trophy.fill",
            tier: .rare,
            metricType: .workoutCount,
            threshold: 5,
            isWeekly: true
        ),
        AchievementDefinition(
            title: "Step Master",
            description: "Reach 50,000 steps this week",
            iconName: "figure.walk",
            tier: .rare,
            metricType: .totalSteps,
            threshold: 50000,
            isWeekly: true
        ),
        AchievementDefinition(
            title: "Cardio King",
            description: "Log 150+ cardio minutes this week",
            iconName: "heart.fill",
            tier: .rare,
            metricType: .cardioMinutes,
            threshold: 150,
            isWeekly: true
        ),
        AchievementDefinition(
            title: "Gym Hero",
            description: "Complete 3 strength workouts this week",
            iconName: "dumbbell.fill",
            tier: .rare,
            metricType: .strengthWorkouts,
            threshold: 3,
            isWeekly: true
        ),
        AchievementDefinition(
            title: "Consistency",
            description: "Workout on 4 different days this week",
            iconName: "calendar.badge.clock",
            tier: .rare,
            metricType: .uniqueDays,
            threshold: 4,
            isWeekly: true
        ),
        // Lifetime achievements
        AchievementDefinition(
            title: "First Workout",
            description: "Log your first workout",
            iconName: "star.fill",
            tier: .common,
            metricType: .workoutCount,
            threshold: 1,
            isWeekly: false
        ),
        AchievementDefinition(
            title: "25 Workouts",
            description: "Complete 25 total workouts",
            iconName: "flame.fill",
            tier: .rare,
            metricType: .workoutCount,
            threshold: 25,
            isWeekly: false
        ),
        AchievementDefinition(
            title: "1000 Minutes",
            description: "Log 1000 total minutes of activity",
            iconName: "clock.badge.checkmark.fill",
            tier: .legendary,
            metricType: .totalMinutes,
            threshold: 1000,
            isWeekly: false
        )
    ]
}

struct UserAchievement: Identifiable, Codable, Equatable {
    let id: String
    let userId: String
    let groupId: String
    let achievementId: String
    var earnedAt: Date
    var weekStartDate: Date?
    var isWeekly: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case groupId = "group_id"
        case achievementId = "achievement_id"
        case earnedAt = "earned_at"
        case weekStartDate = "week_start_date"
        case isWeekly = "is_weekly"
    }

    init(id: String = UUID().uuidString,
         userId: String,
         groupId: String,
         achievementId: String,
         earnedAt: Date = Date(),
         weekStartDate: Date? = nil,
         isWeekly: Bool) {
        self.id = id
        self.userId = userId
        self.groupId = groupId
        self.achievementId = achievementId
        self.earnedAt = earnedAt
        self.weekStartDate = weekStartDate
        self.isWeekly = isWeekly
    }
}
