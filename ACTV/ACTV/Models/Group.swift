import Foundation

struct Group: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    let createdBy: String
    var createdAt: Date
    var inviteCode: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case createdBy = "created_by"
        case createdAt = "created_at"
        case inviteCode = "invite_code"
    }

    init(id: String = UUID().uuidString,
         name: String,
         createdBy: String,
         createdAt: Date = Date(),
         inviteCode: String = "") {
        self.id = id
        self.name = name
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.inviteCode = inviteCode.isEmpty ? Group.generateInviteCode() : inviteCode
    }

    static func generateInviteCode() -> String {
        let letters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<6).map { _ in letters.randomElement()! })
    }
}

struct GroupMember: Identifiable, Codable, Equatable {
    var id: String { "\(groupId)-\(userId)" }
    let groupId: String
    let userId: String
    var role: MemberRole
    var joinedAt: Date

    enum MemberRole: String, Codable {
        case admin
        case member
    }

    enum CodingKeys: String, CodingKey {
        case groupId = "group_id"
        case userId = "user_id"
        case role
        case joinedAt = "joined_at"
    }

    init(groupId: String, userId: String, role: MemberRole = .member, joinedAt: Date = Date()) {
        self.groupId = groupId
        self.userId = userId
        self.role = role
        self.joinedAt = joinedAt
    }
}
