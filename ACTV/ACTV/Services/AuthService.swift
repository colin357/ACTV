import Foundation
import AuthenticationServices

protocol AuthServiceProtocol {
    var currentUser: User? { get }
    var isAuthenticated: Bool { get }
    func signInWithApple() async throws -> User
    func signInWithEmail(_ email: String) async throws
    func signOut() async throws
}

final class AuthService: AuthServiceProtocol {
    static let shared = AuthService()

    @Published private(set) var currentUser: User?

    var isAuthenticated: Bool {
        currentUser != nil
    }

    private init() {
        // Load saved user if exists
        loadSavedUser()
    }

    func signInWithApple() async throws -> User {
        // TODO: Implement full Apple Sign In with ASAuthorizationController
        // For now, create a mock user for development
        let mockUser = User(
            id: UUID().uuidString,
            name: "Test User",
            avatarURL: nil
        )

        currentUser = mockUser
        saveUser(mockUser)

        // In production, exchange Apple ID token with Supabase
        // and get the JWT token for authenticated requests
        SupabaseClient.shared.setAuthToken("mock-auth-token")

        return mockUser
    }

    func signInWithEmail(_ email: String) async throws {
        // TODO: Implement magic link email sign in via Supabase Auth
        // For now, create a mock user
        let mockUser = User(
            id: UUID().uuidString,
            name: email.components(separatedBy: "@").first ?? "User",
            avatarURL: nil
        )

        currentUser = mockUser
        saveUser(mockUser)
        SupabaseClient.shared.setAuthToken("mock-auth-token")
    }

    func signOut() async throws {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: "saved_user")
        SupabaseClient.shared.setAuthToken(nil)
    }

    // MARK: - Private

    private func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: "saved_user")
        }
    }

    private func loadSavedUser() {
        if let data = UserDefaults.standard.data(forKey: "saved_user"),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            SupabaseClient.shared.setAuthToken("mock-auth-token")
        }
    }
}
