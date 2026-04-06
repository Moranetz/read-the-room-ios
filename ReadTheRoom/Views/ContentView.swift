import SwiftUI

struct ContentView: View {
    @Environment(RTRAudioDirector.self) private var audioDirector
    @State private var selectedCharacterId: String?
    @State private var selectedChapter: Int = 0
    @State private var progressStore = ProgressStore()

    var body: some View {
        ZStack {
            AuroraBackground()

            if let charId = selectedCharacterId,
               let character = CharacterData.character(for: charId) {
                let scenarios = ScenarioData.scenarios(for: charId)
                let chapter = min(selectedChapter, scenarios.count - 1)
                if chapter >= 0 && chapter < scenarios.count {
                    ChatView(
                        character: character,
                        scenario: scenarios[chapter],
                        onBack: {
                            audioDirector.play(.threadClose)
                            audioDirector.transition(to: .inbox, fadeDuration: 0.35, inboxLift: progressStore.totalXP > 0 ? 0.35 : 0)
                            selectedCharacterId = nil
                        },
                        onComplete: { scores in
                            let awardedXP = progressStore.recordCompletion(for: scenarios[chapter].id, scores: scores)
                            // Review managed by play-time tracker
                            if awardedXP > 0 {
                                audioDirector.play(.xpGain)
                            }
                            audioDirector.transition(to: .inbox, fadeDuration: 0.5, inboxLift: progressStore.totalXP > 0 ? 1 : 0.5)
                            selectedCharacterId = nil
                        }
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            } else {
                InboxView(
                    xp: progressStore.totalXP,
                    completedScenarios: progressStore.completedScenarios,
                    onSelect: { id, chapter in
                        selectedChapter = chapter
                        audioDirector.play(.threadOpen)
                        audioDirector.transition(to: .chat, fadeDuration: 0.45)
                        withAnimation(.spring(duration: 0.4)) {
                            selectedCharacterId = id
                        }
                    }
                )
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .onAppear {
            if selectedCharacterId == nil {
                audioDirector.transition(to: .inbox, fadeDuration: 0.6, inboxLift: progressStore.totalXP > 0 ? 0.2 : 0)
            }
        }
    }
}
