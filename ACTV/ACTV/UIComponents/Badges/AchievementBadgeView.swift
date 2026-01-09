import SwiftUI

struct AchievementBadgeView: View {
    let achievement: AchievementDefinition
    let isLocked: Bool
    let progress: Double? // 0.0 to 1.0, for locked achievements

    init(achievement: AchievementDefinition, isLocked: Bool = false, progress: Double? = nil) {
        self.achievement = achievement
        self.isLocked = isLocked
        self.progress = progress
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(tierColor.opacity(isLocked ? 0.3 : 1.0))
                    .frame(width: 72, height: 72)

                if isLocked, let progress = progress {
                    // Progress ring for locked achievements
                    Circle()
                        .stroke(tierColor.opacity(0.3), lineWidth: 4)
                        .frame(width: 72, height: 72)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(tierColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 72, height: 72)
                        .rotationEffect(.degrees(-90))
                }

                Image(systemName: achievement.iconName)
                    .font(.system(size: 32))
                    .foregroundColor(isLocked ? .gray : .white)

                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .offset(x: 20, y: 20)
                }
            }

            VStack(spacing: DesignTokens.Spacing.xs) {
                Text(achievement.title)
                    .font(DesignTokens.Typography.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(DesignTokens.Colors.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                if isLocked, let progress = progress {
                    Text("\(Int(progress * 100))%")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(DesignTokens.Colors.secondaryText)
                }
            }
        }
        .frame(width: 100)
    }

    private var tierColor: Color {
        switch achievement.tier {
        case .common:
            return DesignTokens.Colors.tierCommon
        case .rare:
            return DesignTokens.Colors.tierRare
        case .legendary:
            return DesignTokens.Colors.tierLegendary
        }
    }
}

// Achievement unlock modal
struct AchievementUnlockView: View {
    let achievements: [AchievementDefinition]
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: DesignTokens.Spacing.xl) {
                Text("🎉")
                    .font(.system(size: 80))

                VStack(spacing: DesignTokens.Spacing.md) {
                    Text(achievements.count == 1 ? "Achievement Unlocked!" : "Achievements Unlocked!")
                        .font(DesignTokens.Typography.title1)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    ForEach(achievements) { achievement in
                        VStack(spacing: DesignTokens.Spacing.sm) {
                            AchievementBadgeView(achievement: achievement, isLocked: false)

                            Text(achievement.description)
                                .font(DesignTokens.Typography.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                        }
                        .padding(DesignTokens.Spacing.md)
                    }
                }

                Button {
                    withAnimation {
                        isPresented = false
                    }
                } label: {
                    Text("Awesome!")
                        .primaryButtonStyle()
                }
                .padding(.horizontal, DesignTokens.Spacing.xl)
            }
            .padding(DesignTokens.Spacing.xl)
        }
    }
}
