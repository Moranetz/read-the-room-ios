import SwiftUI

// MARK: - Inbox (iMessage-style conversation list)

struct InboxView: View {
    @Environment(RTRAudioDirector.self) private var audioDirector
    let xp: Int
    let completedScenarios: Set<String>
    let bestScore: (String) -> Int
    let onSelect: (String, Int) -> Void
    @State private var auraPulse = false
    @State private var replaying: Character?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Messages")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    audioDirector.toggleMusic()
                } label: {
                    Image(systemName: audioDirector.musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(audioDirector.musicEnabled ? RTRColors.blue : .white.opacity(0.45))
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(.white.opacity(0.06))
                                .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 0.5))
                        )
                }
                .buttonStyle(.plain)

                Button {
                    audioDirector.toggleSFX()
                } label: {
                    Image(systemName: audioDirector.sfxEnabled ? "waveform.circle.fill" : "waveform.circle")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(audioDirector.sfxEnabled ? RTRColors.teal : .white.opacity(0.45))
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(.white.opacity(0.06))
                                .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 0.5))
                        )
                }
                .buttonStyle(.plain)

                Text("\(xp) XP")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(RTRColors.goal)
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
                            guard !locked else { return }
                            // Everything here is finished, so ask which chapter to play again.
                            if allDone && scenarios.count > 1 {
                                replaying = character
                            } else {
                                onSelect(character.id, nextChapter)
                            }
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
        .confirmationDialog(
            "Play a chapter again",
            isPresented: Binding(get: { replaying != nil }, set: { if !$0 { replaying = nil } }),
            titleVisibility: .visible,
            presenting: replaying
        ) { character in
            ForEach(Array(ScenarioData.scenarios(for: character.id).enumerated()), id: \.element.id) { index, scenario in
                Button("Chapter \(index + 1), best \(bestScore(scenario.id))") { onSelect(character.id, index) }
            }
        } message: { _ in
            Text("Beating your best score earns the difference in XP.")
        }
        .onAppear {
            audioDirector.transition(to: .inbox, fadeDuration: 0.45, inboxLift: xp > 0 ? 0.25 : 0)
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                auraPulse = true
            }
        }
    }

    // MARK: - Row

    private func conversationRow(character: Character, locked: Bool, chapterCount: Int, completedCount: Int, allDone: Bool) -> some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                AvatarCircle(initial: character.avatarInitial, color: character.avatarColor, size: 50)
                    .overlay {
                        if locked {
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            character.avatarColor.opacity(auraPulse ? 0.65 : 0.25),
                                            RTRColors.purple.opacity(0.15),
                                            .clear
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                                .frame(width: 62, height: 62)
                                .blur(radius: auraPulse ? 0.8 : 2.8)
                        }
                    }

                if locked {
                    Circle()
                        .fill(.black.opacity(0.6))
                        .frame(width: 50, height: 50)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.65))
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
                        .foregroundStyle(locked ? .white.opacity(0.5) : .white)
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
                    .foregroundStyle(locked ? .white.opacity(0.4) : RTRColors.goal)
                    .lineLimit(1)

                if locked {
                    HStack(spacing: 6) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(character.avatarColor.opacity(auraPulse ? 0.8 : 0.35))

                        Text("Tone signature forming behind the lock")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.white.opacity(0.5))
                            .lineLimit(1)
                    }
                } else {
                    Text(character.briefing)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(alignment: .leading) {
            if locked {
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        LinearGradient(
                            colors: [
                                character.avatarColor.opacity(auraPulse ? 0.12 : 0.04),
                                RTRColors.purple.opacity(0.05),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
            }
        }
        .contentShape(Rectangle())
    }
}
