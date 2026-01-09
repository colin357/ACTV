import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Binding var isOnboardingComplete: Bool

    var body: some View {
        ZStack {
            DesignTokens.Colors.background
                .ignoresSafeArea()

            switch viewModel.currentStep {
            case .welcome:
                WelcomeView(viewModel: viewModel)
            case .signIn:
                SignInView(viewModel: viewModel)
            case .groupSetup:
                GroupSetupView(viewModel: viewModel)
            case .complete:
                CompleteView(isOnboardingComplete: $isOnboardingComplete)
            }
        }
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            VStack(spacing: DesignTokens.Spacing.md) {
                Image(systemName: "figure.run.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(DesignTokens.Colors.primary)

                Text("ACTV")
                    .font(DesignTokens.Typography.largeTitle)
                    .fontWeight(.bold)

                Text("Compete with friends and family\nto reach your fitness goals")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                viewModel.nextStep()
            } label: {
                Text("Get Started")
                    .primaryButtonStyle()
            }
            .padding(.horizontal, DesignTokens.Spacing.xl)
        }
        .padding(DesignTokens.Spacing.xl)
    }
}

// MARK: - Sign In View
struct SignInView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            VStack(spacing: DesignTokens.Spacing.sm) {
                Text("Sign In")
                    .font(DesignTokens.Typography.title1)
                    .fontWeight(.bold)

                Text("Create your account to get started")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: DesignTokens.Spacing.md) {
                Button {
                    Task {
                        await viewModel.signInWithApple()
                    }
                } label: {
                    HStack {
                        Image(systemName: "applelogo")
                        Text("Continue with Apple")
                    }
                    .primaryButtonStyle()
                }

                // Optional email sign in
                Text("or")
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(DesignTokens.Colors.tertiaryText)

                Button {
                    // Mock sign in for development
                    Task {
                        await viewModel.signInWithApple()
                    }
                } label: {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text("Continue with Email")
                    }
                    .secondaryButtonStyle()
                }
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding(DesignTokens.Spacing.xl)
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
    }
}

// MARK: - Group Setup View
struct GroupSetupView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            VStack(spacing: DesignTokens.Spacing.sm) {
                Text("Join or Create")
                    .font(DesignTokens.Typography.title1)
                    .fontWeight(.bold)

                Text("Start competing with your group")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
            }

            CustomSegmentedControl(
                options: ["Create", "Join"],
                selectedIndex: Binding(
                    get: { viewModel.isCreatingGroup ? 0 : 1 },
                    set: { viewModel.isCreatingGroup = $0 == 0 }
                )
            )
            .padding(.horizontal, DesignTokens.Spacing.xl)

            if viewModel.isCreatingGroup {
                createGroupForm
            } else {
                joinGroupForm
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(DesignTokens.Typography.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding(DesignTokens.Spacing.xl)
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
    }

    private var createGroupForm: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Group Name")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundColor(DesignTokens.Colors.secondaryText)

                TextField("e.g., Smith Family Fitness", text: $viewModel.groupName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            Button {
                Task {
                    await viewModel.createGroup()
                }
            } label: {
                Text("Create Group")
                    .primaryButtonStyle()
            }
            .disabled(viewModel.groupName.isEmpty)
        }
        .padding(.top, DesignTokens.Spacing.lg)
    }

    private var joinGroupForm: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Invite Code")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundColor(DesignTokens.Colors.secondaryText)

                TextField("Enter 6-character code", text: $viewModel.inviteCode)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.allCharacters)
                    .autocorrectionDisabled()
            }

            Button {
                Task {
                    await viewModel.joinGroup()
                }
            } label: {
                Text("Join Group")
                    .primaryButtonStyle()
            }
            .disabled(viewModel.inviteCode.count != 6)
        }
        .padding(.top, DesignTokens.Spacing.lg)
    }
}

// MARK: - Complete View
struct CompleteView: View {
    @Binding var isOnboardingComplete: Bool

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            VStack(spacing: DesignTokens.Spacing.lg) {
                Text("✅")
                    .font(.system(size: 80))

                Text("You're All Set!")
                    .font(DesignTokens.Typography.title1)
                    .fontWeight(.bold)

                Text("Start logging workouts and earning achievements with your group")
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                withAnimation {
                    isOnboardingComplete = true
                }
            } label: {
                Text("Start Competing")
                    .primaryButtonStyle()
            }
            .padding(.horizontal, DesignTokens.Spacing.xl)
        }
        .padding(DesignTokens.Spacing.xl)
    }
}
