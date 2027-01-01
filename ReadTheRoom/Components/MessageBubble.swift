import SwiftUI

// MARK: - One message

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        if message.isAction {
            Text(message.text.trimmingCharacters(in: CharacterSet(charactersIn: "[]")))
                .font(.system(.subheadline, design: .rounded)).italic()
                .foregroundStyle(Kitchen.soft)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                bubble
                if let thought = message.innerReaction { thoughtLine(thought) }
            }
        }
    }

    private var bubble: some View {
        HStack {
            if message.isPlayer { Spacer(minLength: 48) }
            VStack(alignment: .trailing, spacing: 4) {
                Text(message.text)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundStyle(message.isPlayer ? .white : Kitchen.ink)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(BubbleShape(isPlayer: message.isPlayer).fill(message.isPlayer ? Kitchen.red : .white))
                    .overlay(BubbleShape(isPlayer: message.isPlayer).stroke(Color(hex: "E3D3B0"), lineWidth: message.isPlayer ? 0 : 1))
                if !message.vibes.isEmpty {
                    Text(message.vibes.joined(separator: ", "))
                        .font(.system(.footnote, design: .rounded, weight: .semibold))
                        .foregroundStyle(Kitchen.soft)
                        .accessibilityLabel("How it came across: \(message.vibes.joined(separator: ", "))")
                }
            }
            if !message.isPlayer { Spacer(minLength: 48) }
        }
        .frame(maxWidth: .infinity, alignment: message.isPlayer ? .trailing : .leading)
    }

    // What they thought and didn't say.
    private func thoughtLine(_ thought: String) -> some View {
        Text("They think: \(Text(thought).italic().foregroundStyle(Kitchen.ink))")
            .font(.system(.subheadline, design: .rounded, weight: .medium))
            .foregroundStyle(Kitchen.soft)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "FBE7A6")))
            .padding(.trailing, 48)
    }
}

struct BubbleShape: Shape {
    let isPlayer: Bool

    func path(in rect: CGRect) -> Path {
        UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: isPlayer ? 18 : 4,
                               bottomTrailingRadius: isPlayer ? 4 : 18, topTrailingRadius: 18).path(in: rect)
    }
}
