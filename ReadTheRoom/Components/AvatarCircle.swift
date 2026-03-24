import SwiftUI

// MARK: - Avatar Circle (colored initial, replaces emoji avatars)

struct AvatarCircle: View {
    let initial: String
    let color: Color
    var size: CGFloat = 50

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            Text(initial)
                .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}
