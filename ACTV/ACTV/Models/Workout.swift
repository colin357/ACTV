import Foundation

struct Workout: Identifiable, Codable, Equatable {
    let id: String
    let userId: String
    let groupId: String
    var type: WorkoutType
    var durationMinutes: Int
    var calories: Int?
    var steps: Int?
    var notes: String?
    var createdAt: Date

    enum WorkoutType: String, Codable, CaseIterable {
        case strength = "Strength"
        case cardio = "Cardio"
        case sport = "Sport"
        case other = "Other"

        var iconName: String {
            switch self {
            case .strength: return "dumbbell.fill"
            case .cardio: return "figure.run"
            case .sport: return "sportscourt.fill"
            case .other: return "figure.walk"
            }
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case groupId = "group_id"
        case type
        case durationMinutes = "duration_minutes"
        case calories
        case steps
        case notes
        case createdAt = "created_at"
    }

    init(id: String = UUID().uuidString,
         userId: String,
         groupId: String,
         type: WorkoutType,
         durationMinutes: Int,
         calories: Int? = nil,
         steps: Int? = nil,
         notes: String? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.groupId = groupId
        self.type = type
        self.durationMinutes = durationMinutes
        self.calories = calories
        self.steps = steps
        self.notes = notes
        self.createdAt = createdAt
    }
}
