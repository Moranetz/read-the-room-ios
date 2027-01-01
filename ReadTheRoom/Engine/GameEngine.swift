import SwiftUI

// MARK: - Game Engine (conversation flow + scoring)

@Observable
final class GameEngine {
    let character: Character
    let scenario: Scenario
    var state: GameState

    init(character: Character, scenario: Scenario) {
        self.character = character
        self.scenario = scenario.withShuffledReplies()
        self.state = GameState()
        seedMessages()
    }

    var currentNode: ConversationNode? {
        guard state.currentNodeIndex < scenario.nodes.count else { return nil }
        return scenario.nodes[state.currentNodeIndex]
    }

    var currentOptions: [ResponseOption] {
        guard let node = currentNode else { return [] }
        switch state.step {
        case .opening: return node.opening
        case .middle: return node.middle
        case .ending: return node.ending
        }
    }

    private func seedMessages() {
        scenario.conversationHistory?.forEach { message in
            let isPlayer = message.speaker.caseInsensitiveCompare("you") == .orderedSame
            state.messages.append(ChatMessage(text: message.text, isPlayer: isPlayer))
        }

        if let firstAction = scenario.firstAction {
            state.messages.append(ChatMessage(text: firstAction, isPlayer: false, isAction: true))
        }

        // Some histories already end on the opening line; don't say it twice.
        if let firstMessage = scenario.firstMessage, state.messages.last?.text != firstMessage {
            state.messages.append(ChatMessage(text: firstMessage, isPlayer: false))
        }
    }

    // MARK: - Pick an option

    /// The game as it was before each piece of the message being written.
    private var before: [GameState] = []

    /// Take back the last piece, with its points. Once a message is sent it stays sent.
    func takeBack() {
        if let last = before.popLast() { state = last }
    }

    func pick(_ option: ResponseOption) {
        before.append(state)
        state.picks[state.step.rawValue] = option

        // Add scores
        state.totalScores.charm += option.scores.charm
        state.totalScores.framing += option.scores.framing
        state.totalScores.leverage += option.scores.leverage
        state.totalScores.empathy += option.scores.empathy
        state.totalScores.timing += option.scores.timing

        // Check for combo
        if let combos = option.combosWith {
            let previousPicks = state.picks.compactMap { $0 }
            for prev in previousPicks {
                if combos.contains(prev.text) {
                    state.comboCount += 1
                }
            }
        }

        // Advance step or send
        if let next = state.step.next {
            state.step = next
        } else {
            sendMessage()
        }
    }

    /// Points from messages already sent. Picking a piece doesn't move the soup, so it can't be used to peek.
    private(set) var pointsSent = 0

    var lettersLanded: Int { scenario.lettersLanded(for: pointsSent) }

    // MARK: - Send composed message

    private func sendMessage() {
        before = []
        pointsSent = state.totalScores.total
        let picks = state.picks.compactMap(\.self)
        let composed = ResponseOption.message(from: picks)
        // Nobody grades what you say to Mom.
        let vibes = scenario.hasBestScore ? picks.map(\.vibe).reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } } : []
        let techniques = picks.compactMap(\.technique)
        // The latest piece that made them think something they won't say.
        let innerReaction = picks.last { $0.npcInnerReaction != nil }?.npcInnerReaction

        // Add player message
        state.messages.append(ChatMessage(
            text: composed,
            isPlayer: true,
            vibes: vibes,
            technique: techniques.first,
            innerReaction: innerReaction
        ))

        for pick in picks {
            if let note = pick.batemanNote { state.trapsSent.append(TrapSent(line: pick.text, note: note)) }
        }

        // Update dominant tone
        state.dominantTone = ResponseOption.tone(of: picks)

        // Advance to next node
        state.currentNodeIndex += 1
        state.resetPicks()

        // Add NPC response (with typing delay simulated by caller)
        if let nextNode = currentNode {
            if let action = nextNode.npcAction {
                state.messages.append(ChatMessage(text: action, isPlayer: false, isAction: true))
            }
            if let msg = nextNode.message(forTone: state.dominantTone) {
                state.messages.append(ChatMessage(
                    text: msg, isPlayer: false
                ))
            }
        } else {
            state.isComplete = true
        }
    }
}
