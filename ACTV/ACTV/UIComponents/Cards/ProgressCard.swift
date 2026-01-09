import SwiftUI

struct ProgressCard: View {
    let title: String
    let subtitle: String
    let progress: Double // 0.0 to 1.0
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(DesignTokens.Colors.accent)

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(DesignTokens.Typography.title3)
                    .fontWeight(.bold)
                    .foregroundColor(DesignTokens.Colors.text)
            }

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(title)
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.text)

                Text(subtitle)
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            ProgressView(value: progress)
                .tint(DesignTokens.Colors.accent)
        }
        .padding(DesignTokens.Spacing.md)
        .cardStyle()
    }
}
