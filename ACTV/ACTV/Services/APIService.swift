import Foundation

protocol APIServiceProtocol {
    func createGroup(name: String, userId: String) async throws -> Group
    func joinGroup(inviteCode: String, userId: String) async throws -> Group
    func getGroups(for userId: String) async throws -> [Group]
    func getGroupMembers(groupId: String) async throws -> [User]

    func logWorkout(_ workout: Workout) async throws -> Workout
    func getWorkouts(groupId: String, userId: String?) async throws -> [Workout]

    func getAchievementDefinitions() async throws -> [AchievementDefinition]
    func getUserAchievements(userId: String, groupId: String) async throws -> [UserAchievement]

    func getWeeklyLeaderboard(groupId: String, weekStartDate: Date) async throws -> [LeaderboardEntry]
    func getAllTimeLeaderboard(groupId: String) async throws -> [LeaderboardEntry]
}

struct LeaderboardEntry: Identifiable, Equatable {
    let id: String
    let userId: String
    let userName: String
    let avatarURL: String?
    let achievementCount: Int
    let workoutCount: Int
    let totalMinutes: Int
    var rank: Int = 0
}

final class APIService: APIServiceProtocol {
    static let shared = APIService()

    private let client = SupabaseClient.shared

    private init() {}

    // MARK: - Groups

    func createGroup(name: String, userId: String) async throws -> Group {
        let group = Group(name: name, createdBy: userId)

        // Insert group
        struct GroupInsert: Encodable {
            let id: String
            let name: String
            let created_by: String
            let invite_code: String
        }

        let insert = GroupInsert(
            id: group.id,
            name: group.name,
            created_by: group.createdBy,
            invite_code: group.inviteCode
        )

        let _: [Group] = try await client.insert(table: "groups", data: insert)

        // Add creator as admin member
        let member = GroupMember(groupId: group.id, userId: userId, role: .admin)
        let _: [GroupMember] = try await client.insert(table: "group_members", data: member)

        return group
    }

    func joinGroup(inviteCode: String, userId: String) async throws -> Group {
        // Find group by invite code
        let groups: [Group] = try await client.query(
            table: "groups",
            filters: ["invite_code": inviteCode]
        )

        guard let group = groups.first else {
            throw APIError.groupNotFound
        }

        // Add user as member
        let member = GroupMember(groupId: group.id, userId: userId, role: .member)
        let _: [GroupMember] = try await client.insert(table: "group_members", data: member)

        return group
    }

    func getGroups(for userId: String) async throws -> [Group] {
        // In production, use a JOIN or RPC call
        // For now, get group_members then fetch groups
        let members: [GroupMember] = try await client.query(
            table: "group_members",
            filters: ["user_id": userId]
        )

        var groups: [Group] = []
        for member in members {
            let groupList: [Group] = try await client.query(
                table: "groups",
                filters: ["id": member.groupId]
            )
            if let group = groupList.first {
                groups.append(group)
            }
        }

        return groups
    }

    func getGroupMembers(groupId: String) async throws -> [User] {
        // Get member records
        let members: [GroupMember] = try await client.query(
            table: "group_members",
            filters: ["group_id": groupId]
        )

        // Fetch user details
        var users: [User] = []
        for member in members {
            let userList: [User] = try await client.query(
                table: "users",
                filters: ["id": member.userId]
            )
            if let user = userList.first {
                users.append(user)
            }
        }

        return users
    }

    // MARK: - Workouts

    func logWorkout(_ workout: Workout) async throws -> Workout {
        let workouts: [Workout] = try await client.insert(table: "workouts", data: workout)
        guard let saved = workouts.first else {
            throw APIError.insertFailed
        }
        return saved
    }

    func getWorkouts(groupId: String, userId: String? = nil) async throws -> [Workout] {
        var filters: [String: Any] = ["group_id": groupId]
        if let userId = userId {
            filters["user_id"] = userId
        }

        return try await client.query(
            table: "workouts",
            filters: filters,
            order: "created_at.desc"
        )
    }

    // MARK: - Achievements

    func getAchievementDefinitions() async throws -> [AchievementDefinition] {
        return try await client.query(table: "achievement_definitions")
    }

    func getUserAchievements(userId: String, groupId: String) async throws -> [UserAchievement] {
        return try await client.query(
            table: "user_achievements",
            filters: ["user_id": userId, "group_id": groupId],
            order: "earned_at.desc"
        )
    }

    func saveUserAchievement(_ achievement: UserAchievement) async throws {
        let _: [UserAchievement] = try await client.insert(
            table: "user_achievements",
            data: achievement
        )
    }

    // MARK: - Leaderboards

    func getWeeklyLeaderboard(groupId: String, weekStartDate: Date) async throws -> [LeaderboardEntry] {
        // Get all members
        let members = try await getGroupMembers(groupId: groupId)

        // Get achievements for this week
        let allAchievements: [UserAchievement] = try await client.query(
            table: "user_achievements",
            filters: ["group_id": groupId]
        )

        let weekAchievements = allAchievements.filter { achievement in
            guard let weekStart = achievement.weekStartDate else { return false }
            return Calendar.current.isDate(weekStart, inSameDayAs: weekStartDate)
        }

        // Get workouts for this week
        let allWorkouts = try await getWorkouts(groupId: groupId)
        let weekRange = DateUtilities.currentWeekRange()
        let weekWorkouts = allWorkouts.filter { $0.createdAt >= weekRange.start && $0.createdAt <= weekRange.end }

        // Build leaderboard entries
        var entries: [LeaderboardEntry] = []

        for member in members {
            let userAchievements = weekAchievements.filter { $0.userId == member.id }
            let userWorkouts = weekWorkouts.filter { $0.userId == member.id }

            let entry = LeaderboardEntry(
                id: member.id,
                userId: member.id,
                userName: member.name,
                avatarURL: member.avatarURL,
                achievementCount: userAchievements.count,
                workoutCount: userWorkouts.count,
                totalMinutes: userWorkouts.reduce(0) { $0 + $1.durationMinutes }
            )
            entries.append(entry)
        }

        // Sort: achievements desc, then workouts desc, then minutes desc
        entries.sort { lhs, rhs in
            if lhs.achievementCount != rhs.achievementCount {
                return lhs.achievementCount > rhs.achievementCount
            }
            if lhs.workoutCount != rhs.workoutCount {
                return lhs.workoutCount > rhs.workoutCount
            }
            return lhs.totalMinutes > rhs.totalMinutes
        }

        // Assign ranks
        for (index, _) in entries.enumerated() {
            entries[index].rank = index + 1
        }

        return entries
    }

    func getAllTimeLeaderboard(groupId: String) async throws -> [LeaderboardEntry] {
        let members = try await getGroupMembers(groupId: groupId)

        let allAchievements: [UserAchievement] = try await client.query(
            table: "user_achievements",
            filters: ["group_id": groupId]
        )

        let allWorkouts = try await getWorkouts(groupId: groupId)

        var entries: [LeaderboardEntry] = []

        for member in members {
            let userAchievements = allAchievements.filter { $0.userId == member.id }
            let userWorkouts = allWorkouts.filter { $0.userId == member.id }

            let entry = LeaderboardEntry(
                id: member.id,
                userId: member.id,
                userName: member.name,
                avatarURL: member.avatarURL,
                achievementCount: userAchievements.count,
                workoutCount: userWorkouts.count,
                totalMinutes: userWorkouts.reduce(0) { $0 + $1.durationMinutes }
            )
            entries.append(entry)
        }

        entries.sort { lhs, rhs in
            if lhs.achievementCount != rhs.achievementCount {
                return lhs.achievementCount > rhs.achievementCount
            }
            if lhs.workoutCount != rhs.workoutCount {
                return lhs.workoutCount > rhs.workoutCount
            }
            return lhs.totalMinutes > rhs.totalMinutes
        }

        for (index, _) in entries.enumerated() {
            entries[index].rank = index + 1
        }

        return entries
    }
}

enum APIError: LocalizedError {
    case groupNotFound
    case insertFailed
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .groupNotFound:
            return "Group not found with that invite code"
        case .insertFailed:
            return "Failed to save data"
        case .networkError(let error):
            return error.localizedDescription
        }
    }
}
