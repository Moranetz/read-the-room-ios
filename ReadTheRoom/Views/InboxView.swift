import SwiftUI

// MARK: - Inbox (iMessage-style conversation list)

struct InboxView: View {
    let xp: Int
    let completedScenarios: Set<String>
    let onSelect: (String, Int) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Messages")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(xp) XP")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(RTRColors.purple)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(RTRColors.purple.opacity(0.12))
                            .overlay(Capsule().stroke(RTRColors.purple.opacity(0.2), lineWidth: 0.5))
                    )
            }
            .padding(.horizontal, 20)
            .padding(.top, 56)
            .padding(.bottom, 12)

            // Conversation list
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(CharacterData.all) { character in
                        let locked = character.requireXP > xp
                        let scenarios = ScenarioData.scenarios(for: character.id)
                        let completedCount = scenarios.filter { completedScenarios.contains($0.id) }.count
                        let nextChapter = min(completedCount, scenarios.count - 1)
                        let allDone = completedCount == scenarios.count

                        Button {
                            if !locked { onSelect(character.id, nextChapter) }
                        } label: {
                            conversationRow(
                                character: character,
                                locked: locked,
                                chapterCount: scenarios.count,
                                completedCount: completedCount,
                                allDone: allDone
                            )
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

    private func conversationRow(character: Character, locked: Bool, chapterCount: Int, completedCount: Int, allDone: Bool) -> some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                AvatarCircle(initial: character.avatarInitial, color: character.avatarColor, size: 50)

                if locked {
                    Circle()
                        .fill(.black.opacity(0.6))
                        .frame(width: 50, height: 50)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.4))
                }

                // Completion badge
                if allDone && !locked {
                    Circle()
                        .fill(RTRColors.green)
                        .frame(width: 14, height: 14)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.system(size: 7, weight: .bold))
                                .foregroundStyle(.black)
                        )
                        .offset(x: 18, y: -18)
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
                    } else if chapterCount > 1 {
                        // Chapter progress
                        HStack(spacing: 3) {
                            ForEach(0..<chapterCount, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(i < completedCount ? RTRColors.green.opacity(0.7) : .white.opacity(0.15))
                                    .frame(width: 12, height: 4)
                            }
                        }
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
