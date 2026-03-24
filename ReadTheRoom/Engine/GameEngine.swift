import SwiftUI

// MARK: - Game Engine (conversation flow + scoring)

@Observable
class GameEngine {
    let character: Character
    let scenario: Scenario
    var state: GameState

    init(character: Character, scenario: Scenario) {
        self.character = character
        self.scenario = scenario
        self.state = GameState()

        // Add conversation history as initial messages
        if let history = scenario.conversationHistory {
            for msg in history {
                let isPlayer = msg.speaker == "you"
                state.messages.append(ChatMessage(text: msg.text, isPlayer: isPlayer))
            }
        }

        // Add first NPC message or action
        if let firstAction = scenario.firstAction {
            state.messages.append(ChatMessage(text: firstAction, isPlayer: false, isAction: true))
        }
        if let firstMsg = scenario.firstMessage {
            state.messages.append(ChatMessage(text: firstMsg, isPlayer: false))
        }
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

    // MARK: - Pick an option

    func pick(_ option: ResponseOption) {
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

    // MARK: - Send composed message

    private func sendMessage() {
        let picks = state.picks.compactMap { $0 }
        let composed = picks.map(\.text).joined(separator: " ")
        let vibes = picks.map(\.vibe)
        let techniques = picks.compactMap(\.technique)
        let innerReaction = picks.last?.npcInnerReaction

        // Add player message
        state.messages.append(ChatMessage(
            text: composed,
            isPlayer: true,
            vibes: vibes,
            technique: techniques.first
        ))

        // Update dominant tone
        let tones = picks.compactMap(\.tone)
        if !tones.isEmpty {
            let toneCounts = Dictionary(grouping: tones, by: { $0 }).mapValues(\.count)
            state.dominantTone = toneCounts.max(by: { $0.value < $1.value })?.key ?? "neutral"
        }

        // Advance to next node
        state.currentNodeIndex += 1
        state.resetPicks()

        // Add NPC response (with typing delay simulated by caller)
        if let nextNode = currentNode {
            if let action = nextNode.npcAction {
                state.messages.append(ChatMessage(text: action, isPlayer: false, isAction: true))
            }
            if let msg = nextNode.message(forTone: state.dominantTone) ?? nextNode.npcMessage {
                state.messages.append(ChatMessage(
                    text: msg, isPlayer: false,
                    innerReaction: innerReaction
                ))
            }
        } else {
            state.isComplete = true
        }
    }
}
