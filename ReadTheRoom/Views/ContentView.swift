import SwiftUI

struct ContentView: View {
    @State private var selectedCharacterId: String?
    @State private var xp: Int = 0

    var body: some View {
        ZStack {
            AuroraBackground()

            if let charId = selectedCharacterId,
               let character = CharacterData.character(for: charId),
               let scenario = ScenarioData.scenario(for: charId) {
                ChatView(
                    character: character,
                    scenario: scenario,
                    onBack: { selectedCharacterId = nil },
                    onComplete: { scores in
                        xp += scores.total
                        selectedCharacterId = nil
                    }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                InboxView(xp: xp, onSelect: { id in
                    withAnimation(.spring(duration: 0.4)) {
                        selectedCharacterId = id
                    }
                })
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
    }
}
