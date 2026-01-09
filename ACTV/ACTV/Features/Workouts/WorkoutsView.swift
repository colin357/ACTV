import SwiftUI

struct WorkoutsView: View {
    @StateObject private var viewModel = WorkoutsViewModel()
    @State private var showLogWorkout = false

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.workouts.isEmpty && !viewModel.isLoading {
                    emptyStateView
                } else {
                    workoutsList
                }
            }
            .background(DesignTokens.Colors.background)
            .navigationTitle("Workouts")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showLogWorkout = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(DesignTokens.Colors.primary)
                    }
                }
            }
            .sheet(isPresented: $showLogWorkout) {
                LogWorkoutView(isPresented: $showLogWorkout) {
                    Task {
                        await viewModel.loadWorkouts()
                    }
                }
            }
            .task {
                await viewModel.loadWorkouts()
            }
            .refreshable {
                await viewModel.loadWorkouts()
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            Image(systemName: "figure.run")
                .font(.system(size: 80))
                .foregroundColor(DesignTokens.Colors.secondaryText)

            VStack(spacing: DesignTokens.Spacing.sm) {
                Text("No Workouts Yet")
                    .font(DesignTokens.Typography.title2)
                    .fontWeight(.semibold)

                Text("Log your first workout to start earning achievements!")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Button {
                showLogWorkout = true
            } label: {
                Text("Log Workout")
                    .primaryButtonStyle()
            }
            .padding(.horizontal, DesignTokens.Spacing.xl)
        }
        .padding(DesignTokens.Spacing.xl)
    }

    private var workoutsList: some View {
        ScrollView {
            LazyVStack(spacing: DesignTokens.Spacing.lg) {
                ForEach(viewModel.groupedWorkouts, id: \.date) { group in
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                        Text(group.date)
                            .font(DesignTokens.Typography.headline)
                            .foregroundColor(DesignTokens.Colors.text)
                            .padding(.horizontal, DesignTokens.Spacing.md)

                        ForEach(group.workouts) { workout in
                            WorkoutRowView(workout: workout)
                                .padding(.horizontal, DesignTokens.Spacing.md)
                        }
                    }
                }
            }
            .padding(.vertical, DesignTokens.Spacing.md)
        }
    }
}

// MARK: - Workout Row View
struct WorkoutRowView: View {
    let workout: Workout

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            Image(systemName: workout.type.iconName)
                .font(.system(size: 24))
                .foregroundColor(DesignTokens.Colors.primary)
                .frame(width: 44, height: 44)
                .background(DesignTokens.Colors.primary.opacity(0.1))
                .cornerRadius(DesignTokens.CornerRadius.sm)

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(workout.type.rawValue)
                    .font(DesignTokens.Typography.headline)

                HStack(spacing: DesignTokens.Spacing.sm) {
                    Label("\(workout.durationMinutes) min", systemImage: "clock")

                    if let steps = workout.steps {
                        Label("\(steps) steps", systemImage: "figure.walk")
                    }

                    if let calories = workout.calories {
                        Label("\(calories) cal", systemImage: "flame")
                    }
                }
                .font(DesignTokens.Typography.caption)
                .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            Spacer()

            Text(DateUtilities.formatTime(workout.createdAt))
                .font(DesignTokens.Typography.caption)
                .foregroundColor(DesignTokens.Colors.tertiaryText)
        }
        .padding(DesignTokens.Spacing.md)
        .cardStyle()
    }
}
