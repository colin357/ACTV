import SwiftUI

struct AICoachView: View {
    @StateObject private var purchaseService = PurchaseService.shared

    var body: some View {
        NavigationStack {
            ZStack {
                if purchaseService.isPremium {
                    premiumContent
                } else {
                    paywallView
                }
            }
            .background(DesignTokens.Colors.background)
            .navigationTitle("AI Coach")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var premiumContent: some View {
        ScrollView {
            VStack(spacing: DesignTokens.Spacing.lg) {
                // AI Workout Planner Card
                AIFeatureCard(
                    icon: "brain.head.profile",
                    title: "AI Workout Planner",
                    description: "Get personalized workout plans based on your goals and equipment",
                    actionTitle: "Generate Plan"
                ) {
                    // Navigate to planner
                }

                // Form Feedback Card
                AIFeatureCard(
                    icon: "video.fill",
                    title: "Form Feedback",
                    description: "Upload workout videos and get AI-powered form analysis",
                    actionTitle: "Upload Video"
                ) {
                    // Navigate to form feedback
                }

                Text("Premium Active ✓")
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(DesignTokens.Colors.success)
                    .padding(.top, DesignTokens.Spacing.md)
            }
            .padding(DesignTokens.Spacing.md)
        }
    }

    private var paywallView: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            VStack(spacing: DesignTokens.Spacing.lg) {
                Image(systemName: "sparkles")
                    .font(.system(size: 80))
                    .foregroundColor(DesignTokens.Colors.accent)

                VStack(spacing: DesignTokens.Spacing.sm) {
                    Text("Unlock AI Coach")
                        .font(DesignTokens.Typography.title1)
                        .fontWeight(.bold)

                    Text("Get personalized workout plans and form feedback")
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(DesignTokens.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    FeatureRow(icon: "brain.head.profile", text: "AI-powered workout plans")
                    FeatureRow(icon: "video.fill", text: "Form feedback & analysis")
                    FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Advanced progress tracking")
                }
                .padding(DesignTokens.Spacing.lg)
                .cardStyle()
            }

            Spacer()

            VStack(spacing: DesignTokens.Spacing.md) {
                Button {
                    Task {
                        await subscribeToPremium()
                    }
                } label: {
                    VStack(spacing: DesignTokens.Spacing.xs) {
                        Text("Start Premium")
                            .font(DesignTokens.Typography.headline)

                        Text("$9.99/month")
                            .font(DesignTokens.Typography.caption)
                            .opacity(0.8)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignTokens.Spacing.md)
                    .background(DesignTokens.Colors.accent)
                    .cornerRadius(DesignTokens.CornerRadius.md)
                }

                Button {
                    Task {
                        try? await purchaseService.restorePurchases()
                    }
                } label: {
                    Text("Restore Purchases")
                        .font(DesignTokens.Typography.subheadline)
                        .foregroundColor(DesignTokens.Colors.primary)
                }

                #if DEBUG
                Button {
                    purchaseService.togglePremiumForDev()
                } label: {
                    Text("Toggle Premium (Dev Only)")
                        .font(DesignTokens.Typography.caption)
                        .foregroundColor(.orange)
                }
                #endif
            }
            .padding(.horizontal, DesignTokens.Spacing.xl)
        }
        .padding(DesignTokens.Spacing.xl)
    }

    private func subscribeToPremium() async {
        do {
            let products = try await purchaseService.loadProducts()
            if let product = products.first {
                _ = try await purchaseService.purchase(product)
            }
        } catch {
            print("Purchase failed: \(error)")
        }
    }
}

// MARK: - AI Feature Card
struct AIFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(DesignTokens.Colors.accent)

                Spacer()
            }

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(title)
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.text)

                Text(description)
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            Button {
                action()
            } label: {
                Text(actionTitle)
                    .font(DesignTokens.Typography.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignTokens.Spacing.sm)
                    .background(DesignTokens.Colors.accent)
                    .cornerRadius(DesignTokens.CornerRadius.sm)
            }
        }
        .padding(DesignTokens.Spacing.md)
        .cardStyle()
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(DesignTokens.Colors.accent)
                .frame(width: 28)

            Text(text)
                .font(DesignTokens.Typography.subheadline)
                .foregroundColor(DesignTokens.Colors.text)

            Spacer()

            Image(systemName: "checkmark")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(DesignTokens.Colors.success)
        }
    }
}
