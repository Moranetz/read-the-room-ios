import SwiftUI

// MARK: - A conversation: their soup, the messages, and your reply in three pieces

struct ChatView: View {
    @Environment(RTRAudioDirector.self) private var audioDirector
    let character: Character
    let scenario: Scenario
    let onBack: () -> Void
    let previousBest: Int?
    let onComplete: (SkillScores) -> Void
    let onRetry: (SkillScores) -> Void

    @State private var engine: GameEngine
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.dynamicTypeSize) private var textSize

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
        GeometryReader { geo in
            VStack(spacing: 0) {
                navBar
                SoupBowl(words: scenario.unsaid, settled: engine.lettersLanded, soup: Kitchen.soup(for: character.id))
                    .frame(maxWidth: 420)
                    .frame(height: min(180, geo.size.height * (engine.state.isComplete ? 0.24 : textSize.isAccessibilitySize ? 0.14 : 0.19)))
                    .padding(.horizontal, 10)
                    .animation(still ? nil : .spring(duration: 1.1, bounce: 0.3), value: engine.lettersLanded)
                    .padding(.bottom, 10)
                VStack(spacing: 0) {
                    messageList
                    if engine.state.isComplete {
                        ScrollView { results }.scrollBounceBehavior(.basedOnSize).frame(maxHeight: geo.size.height * 0.46).fixedSize(horizontal: false, vertical: true)
                            .background(Color(hex: "FBE7A6"))
                    } else {
                        builder(tallest: geo.size.height * (textSize.isAccessibilitySize ? 0.26 : 0.36))
                    }
                }
                .background(Kitchen.paper)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .background(alignment: .bottom) { Color(hex: "FBE7A6").frame(height: 60).ignoresSafeArea(edges: .bottom) }
        .onAppear {
            audioDirector.transition(to: .chat, fadeDuration: 0.45)
        }
        .onChange(of: engine.state.messages.count) { oldCount, newCount in
            guard newCount > oldCount else { return }
            audioDirector.duckMusicForReveal()
            audioDirector.play(.messageReveal)
        }
        .onChange(of: engine.lettersLanded) { old, new in
            if new > old { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        }
        .onChange(of: engine.state.isComplete) { _, isComplete in
            guard isComplete else { return }
            audioDirector.playResults(scores: engine.state.totalScores)
        }
    }

    // MARK: - Top

    private var navBar: some View {
        HStack(spacing: 4) {
            Button { onBack() } label: {
                Image(systemName: "chevron.left").font(.title3.weight(.bold)).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("Back to everyone")
            VStack(alignment: .leading, spacing: 0) {
                Text(character.name).font(.system(.headline, design: .rounded, weight: .bold))
                Text(character.subtitle).font(.system(.footnote, design: .rounded, weight: .semibold))
            }
            .lineLimit(1).minimumScaleFactor(0.8)
            .accessibilityElement(children: .combine)
            Spacer()
            SoundButtons()
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 6)
    }

    // MARK: - Messages

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 8) {
                    VStack(spacing: 3) {
                        Text(character.goal).font(.system(.headline, design: .rounded, weight: .bold)).foregroundStyle(Kitchen.red)
                        Text(character.briefing).font(.system(.subheadline, design: .rounded, weight: .medium)).foregroundStyle(Kitchen.soft)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12).padding(.bottom, 6)
                    .accessibilityElement(children: .combine)
                    ForEach(engine.state.messages) { MessageBubble(message: $0).id($0.id) }
                }
                .padding(.horizontal, 14).padding(.top, 14).padding(.bottom, 10)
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
                    withAnimation(.spring(duration: 0.3)) { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
        }
    }

    // MARK: - Your reply, in three pieces

    private func builder(tallest: CGFloat) -> some View {
        let picks = engine.state.picks.compactMap { $0 }
        return VStack(alignment: .leading, spacing: 9) {
            if picks.isEmpty, let thought = engine.currentNode?.thought {
                Text(thought).font(.system(.subheadline, design: .rounded, weight: .medium)).italic()
                    .foregroundStyle(Kitchen.soft).fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(engine.state.step.prompt).font(.system(.headline, design: .rounded, weight: .bold)).foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                if !picks.isEmpty {
                    Button("Undo") { withAnimation(.spring(duration: 0.3)) { engine.takeBack() } }
                        .font(.system(.headline, design: .rounded, weight: .bold)).foregroundStyle(Kitchen.red)
                        .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()).padding(.vertical, -12)
                        .accessibilityLabel("Take back the last piece")
                }
            }
            if !picks.isEmpty {
                Text(ResponseOption.message(from: picks) + " …")   // exactly what will be sent, so far
                    .font(.system(.body, design: .rounded, weight: .medium)).foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(BubbleShape(isPlayer: true).fill(Kitchen.red))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            ViewThatFits(in: .vertical) {
                options
                ScrollView { options }
            }
            .frame(maxHeight: tallest)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 26)
        .background(Color(hex: "FBE7A6"))
    }

    private var options: some View {
        VStack(spacing: 8) {
            ForEach(engine.currentOptions) { option in
                Button { choose(option) } label: {
                    // No label here: "trap" would give the answer away. It shows once the message is sent.
                    Text(option.text)
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundStyle(Kitchen.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color(hex: "D9B45C"), lineWidth: 1.5))
                        .contentShape(Rectangle())
                }
            }
        }
    }

    private func choose(_ option: ResponseOption) {
        let currentStep = engine.state.step
        let priorComboCount = engine.state.comboCount
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        audioDirector.play(.fragmentSelect)
        withAnimation(.spring(duration: 0.3)) { engine.pick(option) }
        audioDirector.playCommit(for: currentStep)
        if engine.state.comboCount > priorComboCount { audioDirector.play(.comboGain) }
        if engine.state.isComplete { audioDirector.play(.scoreTick) }
    }

    // MARK: - The end

    private var results: some View {
        let loose = SoupBowl.letterCount(scenario.unsaid) - engine.lettersLanded
        let s = engine.state.totalScores
        return VStack(spacing: 12) {
            if scenario.hasBestScore {
                VStack(spacing: 4) {
                    Text(loose == 0 ? "You read it all." : "\(loose) letter\(loose == 1 ? "" : "s") still loose.")
                        .font(.system(.title2, design: .rounded, weight: .heavy)).foregroundStyle(Kitchen.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(totalLine).font(.system(.body, design: .rounded, weight: .semibold)).foregroundStyle(Kitchen.ink)
                    Text("Charm \(s.charm), framing \(s.framing), leverage \(s.leverage), empathy \(s.empathy), timing \(s.timing)")
                        .font(.system(.footnote, design: .rounded, weight: .medium)).foregroundStyle(Kitchen.soft)
                }
                .multilineTextAlignment(.center)
            }
            if !engine.state.trapsSent.isEmpty { trapNotes }
            Button(scenario.hasBestScore ? "Try again" : "Say something else") {
                audioDirector.play(.threadOpen)
                onRetry(engine.state.totalScores)
            }
            .buttonStyle(KitchenButton(filled: loose > 0))
            Button("Back to everyone") {
                audioDirector.play(.threadClose)
                onComplete(engine.state.totalScores)
            }
            .buttonStyle(KitchenButton(filled: loose == 0))
        }
        .padding(.horizontal, 18).padding(.top, 16).padding(.bottom, 28)
    }

    private var trapNotes: some View {
        let sent = engine.state.trapsSent
        return VStack(alignment: .leading, spacing: 8) {
            Text(sent.count > 3 ? "What 3 of your \(sent.count) trap lines were doing" : "What that was doing")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
            ForEach(sent.prefix(3)) { trap in
                VStack(alignment: .leading, spacing: 2) {
                    Text("“\(trap.line)”").italic()
                    Text(trap.note).fontWeight(.medium)
                }
                .font(.system(.subheadline, design: .rounded))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .foregroundStyle(Kitchen.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
    }

    private var totalLine: String {
        let total = engine.state.totalScores.total
        let points = "\(total) point\(total == 1 ? "" : "s")"
        guard let best = previousBest else { return points }
        return total > best ? "\(points), your best yet (was \(best))" : "\(points). Your best is \(best)"
    }
}
