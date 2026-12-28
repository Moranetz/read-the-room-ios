import SwiftUI

// MARK: - Chat View (iMessage UI + sentence builder)

struct ChatView: View {
    @Environment(RTRAudioDirector.self) private var audioDirector
    let character: Character
    let scenario: Scenario
    let onBack: () -> Void
    let previousBest: Int?
    let onComplete: (SkillScores) -> Void
    let onRetry: (SkillScores) -> Void

    @State private var engine: GameEngine

    init(character: Character, scenario: Scenario, previousBest: Int?, onBack: @escaping () -> Void,
         onComplete: @escaping (SkillScores) -> Void, onRetry: @escaping (SkillScores) -> Void) {
        self.character = character
        self.scenario = scenario
        self.onBack = onBack
        self.previousBest = previousBest
        self.onComplete = onComplete
        self.onRetry = onRetry
        self._engine = State(initialValue: GameEngine(character: character, scenario: scenario))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Nav bar
            navBar

            // Messages
            messageList

            // Thought bubble (player's inner monologue)
            if let thought = engine.currentNode?.thought, !engine.state.isComplete {
                thoughtBubble(thought)
            }

            // Sentence builder or results
            if engine.state.isComplete {
                resultsBar
            } else {
                sentenceBuilder
            }
        }
        .onAppear {
            audioDirector.transition(to: .chat, fadeDuration: 0.45)
        }
        .onChange(of: engine.state.messages.count) { oldCount, newCount in
            guard newCount > oldCount else { return }
            audioDirector.duckMusicForReveal()
            audioDirector.play(.messageReveal)
        }
        .onChange(of: engine.state.isComplete) { _, isComplete in
            guard isComplete else { return }
            audioDirector.playResults(scores: engine.state.totalScores)
        }
    }

    // MARK: - Nav Bar

    private var navBar: some View {
        HStack(spacing: 10) {
            Button { onBack() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(RTRColors.blue)
            }

            AvatarCircle(initial: character.avatarInitial, color: character.avatarColor, size: 30)

            VStack(alignment: .leading, spacing: 1) {
                Text(character.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(character.subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            Button {
                audioDirector.toggleMusic()
            } label: {
                Image(systemName: audioDirector.musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(audioDirector.musicEnabled ? RTRColors.blue : .white.opacity(0.65))
                    .frame(width: 30, height: 30)
                    .background(
                        Circle()
                            .fill(.white.opacity(0.05))
                            .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 0.5))
                    )
            }
            .buttonStyle(.plain)

            Button {
                audioDirector.toggleSFX()
            } label: {
                Image(systemName: audioDirector.sfxEnabled ? "waveform.circle.fill" : "waveform.circle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(audioDirector.sfxEnabled ? RTRColors.teal : .white.opacity(0.65))
                    .frame(width: 30, height: 30)
                    .background(
                        Circle()
                            .fill(.white.opacity(0.05))
                            .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 0.5))
                    )
            }
            .buttonStyle(.plain)

            // Objective badge
            Text(character.objective.components(separatedBy: ":").first ?? "")
                .font(.system(size: 10, weight: .heavy))
                .tracking(0.5)
                .foregroundStyle(RTRColors.goal)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(RTRColors.purple.opacity(0.12))
                        .overlay(Capsule().stroke(RTRColors.purple.opacity(0.2), lineWidth: 0.5))
                )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .padding(.top, 44)
        .background(.black.opacity(0.3))
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 6) {
                    ForEach(engine.state.messages) { msg in
                        MessageBubble(message: msg, avatarInitial: msg.isPlayer ? nil : character.avatarInitial, avatarColor: msg.isPlayer ? nil : character.avatarColor)
                            .padding(.horizontal, 12)
                            .padding(.bottom, msg.innerReaction == nil ? 0 : 8)
                            .id(msg.id)
                    }
                }
                .padding(.vertical, 12)
            }
            // Keep the line being answered in view when the chat opens and when the reply panel grows.
            .background(GeometryReader { area in
                Color.clear.onChange(of: area.size.height, initial: true) { _, _ in
                    guard let last = engine.state.messages.last else { return }
                    DispatchQueue.main.async { proxy.scrollTo(last.id, anchor: .bottom) }
                    // Again once the panel has finished growing; the first one can land too early.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        guard let newest = engine.state.messages.last else { return }
                        withAnimation(.easeOut(duration: 0.2)) { proxy.scrollTo(newest.id, anchor: .bottom) }
                    }
                }
            })
            .onChange(of: engine.state.messages.count) { _, _ in
                if let last = engine.state.messages.last {
                    withAnimation(.spring(duration: 0.3)) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Thought Bubble

    private func thoughtBubble(_ thought: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.6))
            Text(thought)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.65))
                .italic()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.2))
    }

    // MARK: - Sentence Builder

    private var sentenceBuilder: some View {
        VStack(spacing: 0) {
            // Step indicators (OPEN / BUILD / CLOSE)
            stepDots

            // Composed preview
            if !engine.state.picks.compactMap(\.self).isEmpty {
                composedPreview
            }

            // Options
            ScrollView(showsIndicators: false) {
                VStack(spacing: 6) {
                    ForEach(Array(engine.currentOptions.enumerated()), id: \.element.id) { i, option in
                        optionButton(option, index: i)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 200)
        }
        .background(.black.opacity(0.4))
    }

    // MARK: - Step Dots

    private var stepDots: some View {
        VStack(spacing: 3) {
            HStack(spacing: 5) {
                ForEach(ResponseStep.allCases, id: \.rawValue) { step in
                    let done = engine.state.picks[step.rawValue] != nil
                    let active = step == engine.state.step

                    HStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(done ? RTRColors.green.opacity(0.8) : active ? RTRColors.purple.opacity(0.8) : .white.opacity(0.1))
                            .frame(width: active ? 22 : 8, height: 6)
                            .animation(.spring(duration: 0.3), value: active)

                        if step != .ending {
                            Rectangle()
                                .fill(done ? RTRColors.green.opacity(0.15) : .white.opacity(0.06))
                                .frame(width: 12, height: 1)
                        }
                    }
                }
            }

            HStack(spacing: 0) {
                ForEach(ResponseStep.allCases, id: \.rawValue) { step in
                    let done = engine.state.picks[step.rawValue] != nil
                    let active = step == engine.state.step

                    Text(step.label)
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(0.8)
                        .foregroundStyle(done ? RTRColors.green : active ? RTRColors.goal : .white.opacity(0.5))
                        .frame(width: 55)
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Composed Preview

    private var composedPreview: some View {
        let picks = engine.state.picks.compactMap { $0 }
        return HStack(alignment: .top, spacing: 12) {
            Text(ResponseOption.message(from: picks))   // exactly what will be sent
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Undo") { withAnimation(.spring(duration: 0.3)) { engine.takeBack() } }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(RTRColors.goal)
                .accessibilityLabel("Take back the last piece")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.04))
    }

    // MARK: - Option Button

    private func optionButton(_ option: ResponseOption, index: Int) -> some View {
        Button {
            let currentStep = engine.state.step
            let priorComboCount = engine.state.comboCount
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            audioDirector.play(.fragmentSelect)
            withAnimation(.spring(duration: 0.3)) {
                engine.pick(option)
            }
            audioDirector.playCommit(for: currentStep)
            if engine.state.comboCount > priorComboCount {
                audioDirector.play(.comboGain)
            }
            if engine.state.isComplete {
                audioDirector.play(.scoreTick)
            }
        } label: {
            HStack(spacing: 10) {
                Text(option.text)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.leading)

                Spacer()
                // No label here: "trap" would give the answer away. It shows once the message is sent.
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(.white.opacity(0.08), lineWidth: 0.5)
                    )
            )
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .offset(y: 8)).animation(.easeOut(duration: 0.3).delay(Double(index) * 0.03)),
            removal: .opacity.animation(.easeIn(duration: 0.15))
        ))
    }

    // MARK: - Results

    private var resultsBar: some View {
        VStack(spacing: 12) {
            Text("CONVERSATION COMPLETE")
                .font(.system(size: 10, weight: .heavy))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.6))

            // Score summary
            HStack(spacing: 16) {
                scoreLabel("Charm", engine.state.totalScores.charm, RTRColors.gold)
                scoreLabel("Frame", engine.state.totalScores.framing, RTRColors.purple)
                scoreLabel("Lever", engine.state.totalScores.leverage, RTRColors.red)
                scoreLabel("Empath", engine.state.totalScores.empathy, RTRColors.teal)
                scoreLabel("Time", engine.state.totalScores.timing, RTRColors.blue)
            }

            if scenario.hasBestScore {
                Text(totalLine)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            }

            if !engine.state.trapsSent.isEmpty { trapNotes }

            Button {
                audioDirector.play(.threadOpen)
                onRetry(engine.state.totalScores)
            } label: {
                Text(scenario.hasBestScore ? "Try again" : "Say something else")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().stroke(.white.opacity(0.35), lineWidth: 1))
                    .contentShape(Capsule())
            }
            .padding(.horizontal, 20)

            Button {
                audioDirector.play(.threadClose)
                onComplete(engine.state.totalScores)
            } label: {
                Text("Back to Inbox")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(RTRColors.purple.opacity(0.4))
                            .overlay(Capsule().stroke(RTRColors.purple.opacity(0.3), lineWidth: 0.5))
                    )
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
        .background(.black.opacity(0.5))
    }

    private var trapNotes: some View {
        let sent = engine.state.trapsSent
        return VStack(alignment: .leading, spacing: 8) {
            Text(sent.count > 3 ? "What 3 of your \(sent.count) trap lines were doing" : "What that was doing")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.8))
            ForEach(sent.prefix(3)) { trap in
                VStack(alignment: .leading, spacing: 2) {
                    Text("“\(trap.line)”")
                        .font(.system(size: 12))
                        .italic()
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                    Text(trap.note)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }

    private var totalLine: String {
        let total = engine.state.totalScores.total
        guard let best = previousBest else { return "Total \(total)" }
        return total > best ? "Total \(total), your best yet (was \(best))" : "Total \(total). Your best is \(best)"
    }

    private func scoreLabel(_ label: String, _ value: Int, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(color)
                .monospacedDigit()
            Text(label)
                .font(.system(size: 10, weight: .heavy))
                .tracking(0.5)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}
