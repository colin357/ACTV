import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var avatarURL: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case avatarURL = "avatar_url"
        case createdAt = "created_at"
    }

    init(id: String, name: String, avatarURL: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.avatarURL = avatarURL
        self.createdAt = createdAt
    }
}
