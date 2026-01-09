import SwiftUI

struct AvatarView: View {
    let avatarURL: String?
    let name: String
    let size: CGFloat

    init(avatarURL: String?, name: String, size: CGFloat = 40) {
        self.avatarURL = avatarURL
        self.name = name
        self.size = size
    }

    var body: some View {
        if let avatarURL = avatarURL, let url = URL(string: avatarURL) {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                placeholderView
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
        } else {
            placeholderView
        }
    }

    private var placeholderView: some View {
        ZStack {
            Circle()
                .fill(DesignTokens.Colors.primary.opacity(0.2))

            Text(initials)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(DesignTokens.Colors.primary)
        }
        .frame(width: size, height: size)
    }

    private var initials: String {
        let components = name.components(separatedBy: " ")
        let first = components.first?.prefix(1).uppercased() ?? ""
        let last = components.count > 1 ? components.last?.prefix(1).uppercased() ?? "" : ""
        return first + last
    }
}
