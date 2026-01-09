import XCTest
@testable import ACTV

final class AchievementEngineTests: XCTestCase {

    var mockAPIService: MockAPIService!
    var achievementEngine: AchievementEngine!

    override func setUp() {
        super.setUp()
        mockAPIService = MockAPIService()
        achievementEngine = AchievementEngine(apiService: mockAPIService)
    }

    func testFirstWorkoutAchievement() async throws {
        let userId = "user1"
        let groupId = "group1"

        // Create first workout
        let workout = Workout(
            userId: userId,
            groupId: groupId,
            type: .strength,
            durationMinutes: 30
        )

        // First workout achievement
        let firstWorkoutDef = AchievementDefinition(
            id: "first",
            title: "First Workout",
            description: "Log your first workout",
            iconName: "star.fill",
            tier: .common,
            metricType: .workoutCount,
            threshold: 1,
            isWeekly: false
        )

        let newAchievements = try await achievementEngine.checkAndAwardAchievements(
            userId: userId,
            groupId: groupId,
            workouts: [workout],
            existingAchievements: [],
            definitions: [firstWorkoutDef]
        )

        XCTAssertEqual(newAchievements.count, 1)
        XCTAssertEqual(newAchievements.first?.id, "first")
        XCTAssertEqual(mockAPIService.savedAchievements.count, 1)
    }

    func testWeeklyChampAchievement() async throws {
        let userId = "user1"
        let groupId = "group1"
        let weekStart = DateUtilities.weekStartDate()

        // Create 5 workouts this week
        let workouts = (0..<5).map { i in
            Workout(
                userId: userId,
                groupId: groupId,
                type: .strength,
                durationMinutes: 30,
                createdAt: Calendar.current.date(byAdding: .hour, value: i, to: weekStart)!
            )
        }

        let weeklyChampDef = AchievementDefinition(
            id: "weekly-champ",
            title: "Weekly Champ",
            description: "Complete 5 workouts this week",
            iconName: "trophy.fill",
            tier: .rare,
            metricType: .workoutCount,
            threshold: 5,
            isWeekly: true
        )

        let newAchievements = try await achievementEngine.checkAndAwardAchievements(
            userId: userId,
            groupId: groupId,
            workouts: workouts,
            existingAchievements: [],
            definitions: [weeklyChampDef]
        )

        XCTAssertEqual(newAchievements.count, 1)
        XCTAssertEqual(newAchievements.first?.title, "Weekly Champ")

        let savedAchievement = mockAPIService.savedAchievements.first!
        XCTAssertTrue(savedAchievement.isWeekly)
        XCTAssertNotNil(savedAchievement.weekStartDate)
    }

    func testCardioKingAchievement() async throws {
        let userId = "user1"
        let groupId = "group1"
        let weekStart = DateUtilities.weekStartDate()

        // Create workouts with 160 total cardio minutes
        let cardioWorkouts = [
            Workout(userId: userId, groupId: groupId, type: .cardio, durationMinutes: 60, createdAt: weekStart),
            Workout(userId: userId, groupId: groupId, type: .cardio, durationMinutes: 50, createdAt: weekStart),
            Workout(userId: userId, groupId: groupId, type: .cardio, durationMinutes: 50, createdAt: weekStart),
            Workout(userId: userId, groupId: groupId, type: .strength, durationMinutes: 30, createdAt: weekStart) // Not cardio
        ]

        let cardioKingDef = AchievementDefinition(
            id: "cardio-king",
            title: "Cardio King",
            description: "Log 150+ cardio minutes this week",
            iconName: "heart.fill",
            tier: .rare,
            metricType: .cardioMinutes,
            threshold: 150,
            isWeekly: true
        )

        let newAchievements = try await achievementEngine.checkAndAwardAchievements(
            userId: userId,
            groupId: groupId,
            workouts: cardioWorkouts,
            existingAchievements: [],
            definitions: [cardioKingDef]
        )

        XCTAssertEqual(newAchievements.count, 1)
        XCTAssertEqual(newAchievements.first?.title, "Cardio King")
    }

    func testConsistencyAchievement() async throws {
        let userId = "user1"
        let groupId = "group1"
        let weekStart = DateUtilities.weekStartDate()

        // Create workouts on 4 different days
        let workouts = [
            Workout(userId: userId, groupId: groupId, type: .strength, durationMinutes: 30,
                   createdAt: Calendar.current.date(byAdding: .day, value: 0, to: weekStart)!),
            Workout(userId: userId, groupId: groupId, type: .cardio, durationMinutes: 30,
                   createdAt: Calendar.current.date(byAdding: .day, value: 1, to: weekStart)!),
            Workout(userId: userId, groupId: groupId, type: .strength, durationMinutes: 30,
                   createdAt: Calendar.current.date(byAdding: .day, value: 2, to: weekStart)!),
            Workout(userId: userId, groupId: groupId, type: .cardio, durationMinutes: 30,
                   createdAt: Calendar.current.date(byAdding: .day, value: 2, to: weekStart)!), // Same day as previous
            Workout(userId: userId, groupId: groupId, type: .strength, durationMinutes: 30,
                   createdAt: Calendar.current.date(byAdding: .day, value: 3, to: weekStart)!)
        ]

        let consistencyDef = AchievementDefinition(
            id: "consistency",
            title: "Consistency",
            description: "Workout on 4 different days this week",
            iconName: "calendar.badge.clock",
            tier: .rare,
            metricType: .uniqueDays,
            threshold: 4,
            isWeekly: true
        )

        let newAchievements = try await achievementEngine.checkAndAwardAchievements(
            userId: userId,
            groupId: groupId,
            workouts: workouts,
            existingAchievements: [],
            definitions: [consistencyDef]
        )

        XCTAssertEqual(newAchievements.count, 1)
        XCTAssertEqual(newAchievements.first?.title, "Consistency")
    }

    func testDoesNotAwardDuplicateAchievements() async throws {
        let userId = "user1"
        let groupId = "group1"

        let workout = Workout(userId: userId, groupId: groupId, type: .strength, durationMinutes: 30)

        let firstWorkoutDef = AchievementDefinition(
            id: "first",
            title: "First Workout",
            description: "Log your first workout",
            iconName: "star.fill",
            tier: .common,
            metricType: .workoutCount,
            threshold: 1,
            isWeekly: false
        )

        // Already earned
        let existingAchievement = UserAchievement(
            userId: userId,
            groupId: groupId,
            achievementId: "first",
            isWeekly: false
        )

        let newAchievements = try await achievementEngine.checkAndAwardAchievements(
            userId: userId,
            groupId: groupId,
            workouts: [workout],
            existingAchievements: [existingAchievement],
            definitions: [firstWorkoutDef]
        )

        // Should not award again
        XCTAssertEqual(newAchievements.count, 0)
    }
}

// MARK: - Mock API Service
class MockAPIService: APIServiceProtocol {
    var savedAchievements: [UserAchievement] = []

    func saveUserAchievement(_ achievement: UserAchievement) async throws {
        savedAchievements.append(achievement)
    }

    // Stub implementations for other required methods
    func createGroup(name: String, userId: String) async throws -> Group {
        fatalError("Not implemented")
    }

    func joinGroup(inviteCode: String, userId: String) async throws -> Group {
        fatalError("Not implemented")
    }

    func getGroups(for userId: String) async throws -> [Group] {
        fatalError("Not implemented")
    }

    func getGroupMembers(groupId: String) async throws -> [User] {
        fatalError("Not implemented")
    }

    func logWorkout(_ workout: Workout) async throws -> Workout {
        fatalError("Not implemented")
    }

    func getWorkouts(groupId: String, userId: String?) async throws -> [Workout] {
        fatalError("Not implemented")
    }

    func getAchievementDefinitions() async throws -> [AchievementDefinition] {
        fatalError("Not implemented")
    }

    func getUserAchievements(userId: String, groupId: String) async throws -> [UserAchievement] {
        fatalError("Not implemented")
    }

    func getWeeklyLeaderboard(groupId: String, weekStartDate: Date) async throws -> [LeaderboardEntry] {
        fatalError("Not implemented")
    }

    func getAllTimeLeaderboard(groupId: String) async throws -> [LeaderboardEntry] {
        fatalError("Not implemented")
    }
}
