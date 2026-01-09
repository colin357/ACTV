import SwiftUI

struct CustomSegmentedControl: View {
    let options: [String]
    @Binding var selectedIndex: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                Button {
                    withAnimation(DesignTokens.Animation.quick) {
                        selectedIndex = index
                    }
                } label: {
                    Text(options[index])
                        .font(DesignTokens.Typography.subheadline)
                        .fontWeight(selectedIndex == index ? .semibold : .regular)
                        .foregroundColor(selectedIndex == index ? .white : DesignTokens.Colors.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignTokens.Spacing.sm)
                        .background(
                            selectedIndex == index ?
                            DesignTokens.Colors.primary :
                                Color.clear
                        )
                        .cornerRadius(DesignTokens.CornerRadius.sm)
                }
            }
        }
        .padding(DesignTokens.Spacing.xs)
        .background(DesignTokens.Colors.tertiaryBackground)
        .cornerRadius(DesignTokens.CornerRadius.sm)
    }
}
