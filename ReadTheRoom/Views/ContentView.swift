import SwiftUI

struct ContentView: View {
    @State private var selectedCharacterId: String?
    @State private var selectedChapter: Int = 0
    @State private var xp: Int = 0
    @State private var completedScenarios: Set<String> = []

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
                        onBack: { selectedCharacterId = nil },
                        onComplete: { scores in
                            xp += scores.total
                            completedScenarios.insert(scenarios[chapter].id)
                            ReviewManager.recordCompletionAndRequestReviewIfNeeded(totalScore: scores.total)
                            selectedCharacterId = nil
                        }
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            } else {
                InboxView(
                    xp: xp,
                    completedScenarios: completedScenarios,
                    onSelect: { id, chapter in
                        selectedChapter = chapter
                        withAnimation(.spring(duration: 0.4)) {
                            selectedCharacterId = id
                        }
                    }
                )
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
    }
}
