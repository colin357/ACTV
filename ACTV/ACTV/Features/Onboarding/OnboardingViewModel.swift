import Foundation
import SwiftUI

@MainActor
final class OnboardingViewModel: ObservableObject {
    enum OnboardingStep {
        case welcome
        case signIn
        case groupSetup
        case complete
    }

    @Published var currentStep: OnboardingStep = .welcome
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var groupName = ""
    @Published var inviteCode = ""
    @Published var isCreatingGroup = true

    private let authService: AuthServiceProtocol
    private let apiService: APIServiceProtocol

    var currentUser: User?

    init(authService: AuthServiceProtocol = AuthService.shared,
         apiService: APIServiceProtocol = APIService.shared) {
        self.authService = authService
        self.apiService = apiService
    }

    func nextStep() {
        withAnimation {
            switch currentStep {
            case .welcome:
                currentStep = .signIn
            case .signIn:
                currentStep = .groupSetup
            case .groupSetup:
                currentStep = .complete
            case .complete:
                break
            }
        }
    }

    func signInWithApple() async {
        isLoading = true
        errorMessage = nil

        do {
            let user = try await authService.signInWithApple()
            currentUser = user

            // Create user record in database
            try await createUserIfNeeded(user)

            nextStep()
        } catch {
            errorMessage = "Sign in failed: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func createGroup() async {
        guard !groupName.isEmpty, let user = currentUser else { return }

        isLoading = true
        errorMessage = nil

        do {
            let group = try await apiService.createGroup(name: groupName, userId: user.id)
            print("Created group with invite code: \(group.inviteCode)")
            nextStep()
        } catch {
            errorMessage = "Failed to create group: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func joinGroup() async {
        guard !inviteCode.isEmpty, let user = currentUser else { return }

        isLoading = true
        errorMessage = nil

        do {
            _ = try await apiService.joinGroup(inviteCode: inviteCode.uppercased(), userId: user.id)
            nextStep()
        } catch {
            errorMessage = "Failed to join group: \(error.localizedDescription)"
        }

        isLoading = false
    }

    private func createUserIfNeeded(_ user: User) async throws {
        // In production, check if user exists first
        // For now, we'll let the database handle duplicate inserts via RLS
    }
}
