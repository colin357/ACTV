import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showLogWorkout = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignTokens.Spacing.lg) {
                    // Group header
                    if let group = viewModel.group {
                        GroupHeaderView(group: group)
                    }

                    // This week progress
                    weekProgressSection

                    // This week's challenge (mock for now)
                    weekChallengeSection

                    // Achievements preview
                    achievementsSection

                    // Log workout CTA
                    Button {
                        showLogWorkout = true
                    } label: {
                        Text("Log Workout")
                            .primaryButtonStyle()
                    }
                    .padding(.horizontal, DesignTokens.Spacing.md)
                    .padding(.bottom, DesignTokens.Spacing.xl)
                }
                .padding(.top, DesignTokens.Spacing.md)
            }
            .background(DesignTokens.Colors.background)
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showLogWorkout) {
                LogWorkoutView(isPresented: $showLogWorkout) {
                    Task {
                        await viewModel.loadData()
                    }
                }
            }
            .task {
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }

    private var weekProgressSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("This Week")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.bold)
                .padding(.horizontal, DesignTokens.Spacing.md)

            StatsCard(
                title: "Weekly Progress",
                stats: [
                    StatsCard.StatItem(
                        label: "Workouts",
                        value: "\(viewModel.weeklyStats.workoutCount)",
                        icon: "flame.fill"
                    ),
                    StatsCard.StatItem(
                        label: "Achievements",
                        value: "\(viewModel.weeklyAchievementCount)",
                        icon: "star.fill"
                    ),
                    StatsCard.StatItem(
                        label: "Total Minutes",
                        value: "\(viewModel.weeklyStats.totalMinutes)",
                        icon: "clock.fill"
                    ),
                    StatsCard.StatItem(
                        label: "Active Days",
                        value: "\(viewModel.weeklyStats.uniqueDays)",
                        icon: "calendar.badge.clock"
                    )
                ]
            )
            .padding(.horizontal, DesignTokens.Spacing.md)
        }
    }

    private var weekChallengeSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("This Week's Challenge")
                .font(DesignTokens.Typography.title3)
                .fontWeight(.semibold)
                .padding(.horizontal, DesignTokens.Spacing.md)

            ProgressCard(
                title: "Weekly Champ",
                subtitle: "\(viewModel.weeklyStats.workoutCount) / 5 workouts",
                progress: min(Double(viewModel.weeklyStats.workoutCount) / 5.0, 1.0),
                icon: "trophy.fill"
            )
            .padding(.horizontal, DesignTokens.Spacing.md)
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack {
                Text("Achievements")
                    .font(DesignTokens.Typography.title3)
                    .fontWeight(.semibold)

                Spacer()

                NavigationLink {
                    AllAchievementsView(viewModel: viewModel)
                } label: {
                    Text("See All")
                        .font(DesignTokens.Typography.subheadline)
                        .foregroundColor(DesignTokens.Colors.primary)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.md)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignTokens.Spacing.md) {
                    ForEach(Array(viewModel.achievementsWithProgress.prefix(6)), id: \.achievement.id) { item in
                        AchievementBadgeView(
                            achievement: item.achievement,
                            isLocked: !item.isEarned,
                            progress: item.isEarned ? nil : item.progress
                        )
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.md)
            }
        }
    }
}

// MARK: - Group Header View
struct GroupHeaderView: View {
    let group: Group

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(group.name)
                    .font(DesignTokens.Typography.title3)
                    .fontWeight(.semibold)

                Text("Invite Code: \(group.inviteCode)")
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            Spacer()

            Button {
                // Share invite code
                let text = "Join my ACTV group! Use invite code: \(group.inviteCode)"
                let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
                UIApplication.shared.windows.first?.rootViewController?.present(av, animated: true)
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20))
                    .foregroundColor(DesignTokens.Colors.primary)
                    .padding(DesignTokens.Spacing.sm)
                    .background(DesignTokens.Colors.tertiaryBackground)
                    .cornerRadius(DesignTokens.CornerRadius.sm)
            }
        }
        .padding(DesignTokens.Spacing.md)
        .cardStyle()
        .padding(.horizontal, DesignTokens.Spacing.md)
    }
}

// MARK: - All Achievements View
struct AllAchievementsView: View {
    @ObservedObject var viewModel: HomeViewModel

    var body: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: DesignTokens.Spacing.lg
            ) {
                ForEach(viewModel.achievementsWithProgress, id: \.achievement.id) { item in
                    AchievementBadgeView(
                        achievement: item.achievement,
                        isLocked: !item.isEarned,
                        progress: item.isEarned ? nil : item.progress
                    )
                }
            }
            .padding(DesignTokens.Spacing.md)
        }
        .background(DesignTokens.Colors.background)
        .navigationTitle("All Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}
