import SwiftUI

// MARK: - The table: everyone's bowl

struct InboxView: View {
    @Environment(RTRAudioDirector.self) private var audioDirector
    let xp: Int
    let completedScenarios: Set<String>
    let bestScore: (String) -> Int
    let onSelect: (String, Int) -> Void
    @State private var replaying: Character?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Text("\(xp) point\(xp == 1 ? "" : "s")")
                        .font(.system(.headline, design: .rounded, weight: .bold)).foregroundStyle(.white)
                        .padding(.leading, 6)
                    Spacer()
                    SoundButtons()
                }
                SoupBowl(words: "READ THE ROOM", settled: 11, plate: true)
                    .frame(maxWidth: 330).aspectRatio(1.34, contentMode: .fit)
                    .accessibilityLabel("Read the Room")
                    .accessibilityAddTraits(.isHeader)
                Text("The noodles spell what they won't say. Answer well and the letters settle.")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.bottom, 6)
                ForEach(CharacterData.all) { row($0) }
            }
            .padding(.horizontal, 14).padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .overlay(alignment: .top) { Color(hex: "14C25A").ignoresSafeArea(edges: .top).frame(height: 0) }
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
            Text("Beating your best score earns the difference in points.")
        }
        .onAppear { audioDirector.transition(to: .inbox, fadeDuration: 0.45, inboxLift: xp > 0 ? 0.25 : 0) }
    }

    private func row(_ character: Character) -> some View {
        let locked = character.requireXP > xp
        let scenarios = ScenarioData.scenarios(for: character.id)
        let done = scenarios.filter { completedScenarios.contains($0.id) }
        let allDone = done.count == scenarios.count
        return Button {
            // Everything here is finished, so ask which chapter to play again.
            if allDone && scenarios.count > 1 { replaying = character }
            else { onSelect(character.id, min(done.count, scenarios.count - 1)) }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                SoupBowl(words: character.avatarInitial, settled: 1, soup: Kitchen.soup(for: character.id))
                    .frame(width: 70, height: 58)
                    .saturation(locked ? 0.25 : 1)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(character.name)
                        .font(.system(.headline, design: .rounded, weight: .bold)).foregroundStyle(Kitchen.ink)
                    Text(locked ? "Opens at \(character.requireXP) points" : character.goal)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold)).foregroundStyle(locked ? Kitchen.soft : Kitchen.red)
                    if !locked {
                        Text(scenarios.count > 1 ? "\(character.subtitle). \(done.count) of \(scenarios.count) chapters" : character.subtitle)
                            .font(.system(.footnote, design: .rounded, weight: .medium)).foregroundStyle(Kitchen.soft)
                    }
                    ForEach(done) { s in found(s) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if locked { Image(systemName: "lock.fill").foregroundStyle(Kitchen.soft).accessibilityHidden(true) }
            }
            .padding(.horizontal, 12).padding(.vertical, 11)
            .background(RoundedRectangle(cornerRadius: 20).fill(locked ? Color(hex: "D6E6C9") : Kitchen.paper))
            .contentShape(Rectangle())
        }
        .buttonStyle(Press())
        .disabled(locked)
    }

    /// What you've read so far, with a gap for each letter still loose.
    private func found(_ scenario: Scenario) -> some View {
        let n = scenario.lettersLanded(for: bestScore(scenario.id))
        return Text(SoupBowl.spelled(scenario.unsaid, settled: n))
            .font(.system(.callout, design: .rounded, weight: .heavy)).tracking(2)
            .foregroundStyle(Kitchen.ink)
            .padding(.horizontal, 9).padding(.vertical, 3)
            .background(Capsule().fill(Color(hex: "FBE7A6")))
            .padding(.top, 3)
            .accessibilityLabel(SoupBowl.spoken(scenario.unsaid, settled: n))
    }
}

private struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.5), value: configuration.isPressed)
    }
}

struct SoundButtons: View {
    @Environment(RTRAudioDirector.self) private var audio
    var tint: Color = .white

    var body: some View {
        HStack(spacing: 0) {
            button(audio.musicEnabled ? "music.note" : "music.note.slash", "Music", audio.musicEnabled) { audio.toggleMusic() }
            button(audio.sfxEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill", "Sounds", audio.sfxEnabled) { audio.toggleSFX() }
        }
    }

    private func button(_ icon: String, _ name: String, _ on: Bool, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(tint)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(name).accessibilityValue(on ? "On" : "Off")
    }
}
