import SwiftUI

struct StatsCard: View {
    let title: String
    let stats: [StatItem]

    struct StatItem {
        let label: String
        let value: String
        let icon: String
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text(title)
                .font(DesignTokens.Typography.headline)
                .foregroundColor(DesignTokens.Colors.text)

            VStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(stats.indices, id: \.self) { index in
                    HStack {
                        Image(systemName: stats[index].icon)
                            .foregroundColor(DesignTokens.Colors.primary)
                            .frame(width: 24)

                        Text(stats[index].label)
                            .font(DesignTokens.Typography.subheadline)
                            .foregroundColor(DesignTokens.Colors.secondaryText)

                        Spacer()

                        Text(stats[index].value)
                            .font(DesignTokens.Typography.headline)
                            .foregroundColor(DesignTokens.Colors.text)
                    }

                    if index < stats.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .padding(DesignTokens.Spacing.md)
        .cardStyle()
    }
}
