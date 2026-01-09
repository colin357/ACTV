import SwiftUI

struct LogWorkoutView: View {
    @Binding var isPresented: Bool
    var onSave: () -> Void

    @StateObject private var viewModel = LogWorkoutViewModel()
    @State private var showAchievementUnlock = false
    @State private var newAchievements: [AchievementDefinition] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Workout Type") {
                    Picker("Type", selection: $viewModel.workoutType) {
                        ForEach(Workout.WorkoutType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.iconName)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Duration") {
                    HStack {
                        TextField("Minutes", value: $viewModel.durationMinutes, format: .number)
                            .keyboardType(.numberPad)

                        Text("minutes")
                            .foregroundColor(DesignTokens.Colors.secondaryText)
                    }
                }

                Section("Optional Details") {
                    HStack {
                        TextField("Steps", value: $viewModel.steps, format: .number)
                            .keyboardType(.numberPad)

                        Text("steps")
                            .foregroundColor(DesignTokens.Colors.secondaryText)
                    }

                    HStack {
                        TextField("Calories", value: $viewModel.calories, format: .number)
                            .keyboardType(.numberPad)

                        Text("calories")
                            .foregroundColor(DesignTokens.Colors.secondaryText)
                    }

                    TextField("Notes", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                            .font(DesignTokens.Typography.caption)
                    }
                }
            }
            .navigationTitle("Log Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            let achievements = await viewModel.saveWorkout()
                            if !achievements.isEmpty {
                                newAchievements = achievements
                                showAchievementUnlock = true
                            }

                            if viewModel.errorMessage == nil {
                                onSave()
                                isPresented = false
                            }
                        }
                    }
                    .disabled(viewModel.durationMinutes <= 0)
                    .fontWeight(.semibold)
                }
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                }
            }
        }
        .fullScreenCover(isPresented: $showAchievementUnlock) {
            AchievementUnlockView(achievements: newAchievements, isPresented: $showAchievementUnlock)
        }
    }
}

// MARK: - Log Workout ViewModel
@MainActor
final class LogWorkoutViewModel: ObservableObject {
    @Published var workoutType: Workout.WorkoutType = .strength
    @Published var durationMinutes: Int = 0
    @Published var steps: Int = 0
    @Published var calories: Int = 0
    @Published var notes: String = ""

    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthServiceProtocol
    private let apiService: APIServiceProtocol
    private let achievementEngine: AchievementEngineProtocol

    init(authService: AuthServiceProtocol = AuthService.shared,
         apiService: APIServiceProtocol = APIService.shared,
         achievementEngine: AchievementEngineProtocol = AchievementEngine.shared) {
        self.authService = authService
        self.apiService = apiService
        self.achievementEngine = achievementEngine
    }

    func saveWorkout() async -> [AchievementDefinition] {
        guard let user = authService.currentUser else {
            errorMessage = "Not logged in"
            return []
        }

        isLoading = true
        errorMessage = nil

        do {
            // Get user's group
            let groups = try await apiService.getGroups(for: user.id)
            guard let group = groups.first else {
                errorMessage = "No group found"
                isLoading = false
                return []
            }

            // Create workout
            let workout = Workout(
                userId: user.id,
                groupId: group.id,
                type: workoutType,
                durationMinutes: durationMinutes,
                calories: calories > 0 ? calories : nil,
                steps: steps > 0 ? steps : nil,
                notes: notes.isEmpty ? nil : notes
            )

            // Save workout
            _ = try await apiService.logWorkout(workout)

            // Check achievements
            let allWorkouts = try await apiService.getWorkouts(groupId: group.id, userId: user.id)
            let existingAchievements = try await apiService.getUserAchievements(userId: user.id, groupId: group.id)
            let definitions = try await apiService.getAchievementDefinitions()

            let newAchievements = try await achievementEngine.checkAndAwardAchievements(
                userId: user.id,
                groupId: group.id,
                workouts: allWorkouts,
                existingAchievements: existingAchievements,
                definitions: definitions
            )

            isLoading = false
            return newAchievements

        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return []
        }
    }
}
