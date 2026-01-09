import SwiftUI

struct LeaderboardView: View {
    @StateObject private var viewModel = LeaderboardViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter toggle
                CustomSegmentedControl(
                    options: ["This Week", "All-Time"],
                    selectedIndex: Binding(
                        get: { viewModel.timeFilter == .thisWeek ? 0 : 1 },
                        set: { viewModel.switchFilter($0 == 0 ? .thisWeek : .allTime) }
                    )
                )
                .padding(DesignTokens.Spacing.md)

                // Leaderboard list
                if viewModel.leaderboard.isEmpty && !viewModel.isLoading {
                    emptyStateView
                } else {
                    leaderboardList
                }

                // My stats card
                if let myStats = viewModel.myStats {
                    myStatsCard(myStats)
                }
            }
            .background(DesignTokens.Colors.background)
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.loadLeaderboard()
            }
            .refreshable {
                await viewModel.loadLeaderboard()
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            Image(systemName: "chart.bar")
                .font(.system(size: 80))
                .foregroundColor(DesignTokens.Colors.secondaryText)

            Text("No data yet")
                .font(DesignTokens.Typography.title2)
                .fontWeight(.semibold)

            Text("Start logging workouts to see your ranking!")
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(DesignTokens.Spacing.xl)
        .frame(maxHeight: .infinity)
    }

    private var leaderboardList: some View {
        ScrollView {
            LazyVStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(viewModel.leaderboard) { entry in
                    LeaderboardRowView(
                        entry: entry,
                        isCurrentUser: entry.userId == viewModel.currentUser?.id
                    )
                }
            }
            .padding(DesignTokens.Spacing.md)
            .padding(.bottom, 100) // Space for my stats card
        }
    }

    private func myStatsCard(_ stats: LeaderboardEntry) -> some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: DesignTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text("My Ranking")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(DesignTokens.Colors.secondaryText)

                    HStack(spacing: DesignTokens.Spacing.sm) {
                        Text("#\(stats.rank)")
                            .font(DesignTokens.Typography.title2)
                            .fontWeight(.bold)
                            .foregroundColor(DesignTokens.Colors.primary)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(stats.achievementCount) achievements")
                                .font(DesignTokens.Typography.caption)

                            Text("\(stats.workoutCount) workouts")
                                .font(DesignTokens.Typography.caption)
                        }
                        .foregroundColor(DesignTokens.Colors.secondaryText)
                    }
                }

                Spacer()

                Image(systemName: rankIcon(stats.rank))
                    .font(.system(size: 32))
                    .foregroundColor(rankColor(stats.rank))
            }
            .padding(DesignTokens.Spacing.md)
            .background(DesignTokens.Colors.secondaryBackground)
        }
    }

    private func rankIcon(_ rank: Int) -> String {
        switch rank {
        case 1: return "trophy.fill"
        case 2: return "medal.fill"
        case 3: return "medal.fill"
        default: return "number.circle.fill"
        }
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return DesignTokens.Colors.tierLegendary
        case 2: return Color(hex: "C0C0C0") // Silver
        case 3: return Color(hex: "CD7F32") // Bronze
        default: return DesignTokens.Colors.secondaryText
        }
    }
}

// MARK: - Leaderboard Row View
struct LeaderboardRowView: View {
    let entry: LeaderboardEntry
    let isCurrentUser: Bool

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            // Rank
            Text("\(entry.rank)")
                .font(DesignTokens.Typography.title3)
                .fontWeight(.bold)
                .foregroundColor(rankColor)
                .frame(width: 40)

            // Avatar
            AvatarView(avatarURL: entry.avatarURL, name: entry.userName, size: 44)

            // User info
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(entry.userName)
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.text)

                HStack(spacing: DesignTokens.Spacing.sm) {
                    Label("\(entry.achievementCount)", systemImage: "star.fill")
                    Label("\(entry.workoutCount)", systemImage: "flame.fill")
                }
                .font(DesignTokens.Typography.caption)
                .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            Spacer()

            // Trend indicator (mock)
            if entry.rank <= 3 {
                Image(systemName: rankIcon)
                    .font(.system(size: 24))
                    .foregroundColor(rankColor)
            }
        }
        .padding(DesignTokens.Spacing.md)
        .background(
            isCurrentUser ?
            DesignTokens.Colors.primary.opacity(0.1) :
            DesignTokens.Colors.secondaryBackground
        )
        .cornerRadius(DesignTokens.CornerRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.md)
                .stroke(
                    isCurrentUser ? DesignTokens.Colors.primary : Color.clear,
                    lineWidth: 2
                )
        )
    }

    private var rankColor: Color {
        switch entry.rank {
        case 1: return DesignTokens.Colors.tierLegendary
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return DesignTokens.Colors.secondaryText
        }
    }

    private var rankIcon: String {
        switch entry.rank {
        case 1: return "trophy.fill"
        case 2: return "medal.fill"
        case 3: return "medal.fill"
        default: return ""
        }
    }
}
