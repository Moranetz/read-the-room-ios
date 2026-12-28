import SwiftUI

// MARK: - iMessage-Style Message Bubble

struct MessageBubble: View {
    let message: ChatMessage
    let avatarInitial: String?
    let avatarColor: Color?

    var body: some View {
        if message.isAction {
            actionView
        } else {
            VStack(spacing: 8) {
                bubbleView
                if let thought = message.innerReaction { thoughtView(thought) }
            }
        }
    }

    // MARK: - Action (non-verbal event)

    private var actionView: some View {
        Text(message.text)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.white.opacity(0.75))
            .multilineTextAlignment(.center)
            .italic()
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
    }

    // MARK: - What they thought and didn't say

    private func thoughtView(_ thought: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "ellipsis.bubble")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.7))
                .accessibilityHidden(true)
            Text(thought)
                .font(.system(size: 13))
                .italic()
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 40)
        }
        .padding(.leading, 40)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("They think: \(thought)")
    }

    // MARK: - Message Bubble

    private var bubbleView: some View {
        HStack(alignment: .bottom, spacing: 6) {
            if !message.isPlayer {
                // NPC avatar
                if let initial = avatarInitial, let color = avatarColor {
                    AvatarCircle(initial: initial, color: color, size: 28)
                }
            }

            VStack(alignment: message.isPlayer ? .trailing : .leading, spacing: 3) {
                // Bubble
                Text(message.text)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(.white.opacity(0.95))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(
                        message.isPlayer
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [Color(hex: "764ba2"), Color(hex: "667eea")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        : AnyShapeStyle(
                            LinearGradient(
                                colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    )
                    .clipShape(BubbleShape(isPlayer: message.isPlayer))
                    .overlay(
                        BubbleShape(isPlayer: message.isPlayer)
                            .stroke(.white.opacity(0.12), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)

                // Vibe tags
                if !message.vibes.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(message.vibes, id: \.self) { vibe in
                            Text(vibe.uppercased())
                                .font(.system(size: 9, weight: .heavy))
                                .tracking(0.3)
                                .foregroundStyle(VibeColor.color(for: vibe))
                        }
                    }
                }
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: message.isPlayer ? .trailing : .leading)

            if message.isPlayer {
                Spacer().frame(width: 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isPlayer ? .trailing : .leading)
    }
}

// MARK: - Bubble Shape (rounded with speech tail)

struct BubbleShape: Shape {
    let isPlayer: Bool

    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 18
        let tail: CGFloat = 4

        var path = Path()
        if isPlayer {
            // All corners rounded except bottom-right (small radius)
            path.addRoundedRect(in: rect, cornerRadii: RectangleCornerRadii(
                topLeading: r, bottomLeading: r, bottomTrailing: tail, topTrailing: r
            ))
        } else {
            path.addRoundedRect(in: rect, cornerRadii: RectangleCornerRadii(
                topLeading: r, bottomLeading: tail, bottomTrailing: r, topTrailing: r
            ))
        }
        return path
    }
}
