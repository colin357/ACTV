import Foundation
import SwiftUI

@MainActor
final class WorkoutsViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthServiceProtocol
    private let apiService: APIServiceProtocol

    var currentUser: User? {
        authService.currentUser
    }

    var groupedWorkouts: [(date: String, workouts: [Workout])] {
        let grouped = Dictionary(grouping: workouts) { workout in
            DateUtilities.relativeDate(workout.createdAt)
        }

        return grouped
            .sorted { lhs, rhs in
                // Sort by latest first
                guard let lhsWorkout = lhs.value.first,
                      let rhsWorkout = rhs.value.first else {
                    return false
                }
                return lhsWorkout.createdAt > rhsWorkout.createdAt
            }
            .map { (date: $0.key, workouts: $0.value.sorted { $0.createdAt > $1.createdAt }) }
    }

    init(authService: AuthServiceProtocol = AuthService.shared,
         apiService: APIServiceProtocol = APIService.shared) {
        self.authService = authService
        self.apiService = apiService
    }

    func loadWorkouts() async {
        guard let user = currentUser else { return }

        isLoading = true
        errorMessage = nil

        do {
            // Get user's group
            let groups = try await apiService.getGroups(for: user.id)
            guard let group = groups.first else {
                errorMessage = "No group found"
                isLoading = false
                return
            }

            // Load all group workouts (for context) but can filter to user's later
            workouts = try await apiService.getWorkouts(groupId: group.id)

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
