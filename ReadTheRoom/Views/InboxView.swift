import SwiftUI

// MARK: - Inbox (iMessage-style conversation list)

struct InboxView: View {
    let xp: Int
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Messages")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 56)
            .padding(.bottom, 12)

            // Conversation list
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(CharacterData.all) { character in
                        let locked = character.requireXP > xp
                        Button {
                            if !locked { onSelect(character.id) }
                        } label: {
                            conversationRow(character: character, locked: locked)
                        }
                        .disabled(locked)

                        Divider()
                            .background(.white.opacity(0.06))
                            .padding(.leading, 76)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Row

    private func conversationRow(character: Character, locked: Bool) -> some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(.white.opacity(0.08))
                    .frame(width: 50, height: 50)
                Text(character.avatar)
                    .font(.system(size: 26))

                if locked {
                    Circle()
                        .fill(.black.opacity(0.6))
                        .frame(width: 50, height: 50)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.4))
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(character.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(locked ? .white.opacity(0.3) : .white)
                    Spacer()
                    if locked {
                        Text("\(character.requireXP) XP")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white.opacity(0.25))
                    }
                }

                Text(character.objective)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(locked ? .white.opacity(0.15) : RTRColors.purple.opacity(0.7))
                    .lineLimit(1)

                Text(character.briefing)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.white.opacity(locked ? 0.15 : 0.4))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}
