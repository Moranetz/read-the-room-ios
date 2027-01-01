import Foundation

// MARK: - Game State

struct GameState {
    var currentNodeIndex: Int = 0
    var step: ResponseStep = .opening       // which segment the player is on
    var picks: [ResponseOption?] = [nil, nil, nil]  // opening, middle, ending selections
    var messages: [ChatMessage] = []
    var totalScores: SkillScores = .zero
    var dominantTone: String = "neutral"     // warm/neutral/distant
    var comboCount: Int = 0
    var isComplete: Bool = false
    var trapsSent: [TrapSent] = []           // explained once the conversation is over

    // Pressure system (from Charisma)
    var pressureLevel: Double = 0
    var pressureActive: Bool = false

    var composedMessage: String {
        ResponseOption.message(from: picks.compactMap { $0 })
    }

    mutating func resetPicks() {
        picks = [nil, nil, nil]
        step = .opening
    }
}

/// A line the player sent that works by pressure, and what it was doing.
struct TrapSent: Identifiable {
    let id = UUID()
    let line: String
    let note: String
}

enum ResponseStep: Int, CaseIterable {
    case opening = 0
    case middle = 1
    case ending = 2

    var prompt: String {
        switch self {
        case .opening: return "How do you start?"
        case .middle: return "Then what?"
        case .ending: return "How do you end it?"
        }
    }

    var next: ResponseStep? {
        switch self {
        case .opening: return .middle
        case .middle: return .ending
        case .ending: return nil
        }
    }
}

// MARK: - Chat Message (for display in iMessage UI)

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isPlayer: Bool
    let vibes: [String]          // vibe tags to display
    let technique: String?       // technique used
    let innerReaction: String?   // what they thought of this message and didn't say
    let isAction: Bool           // non-verbal action, not a message bubble

    init(text: String, isPlayer: Bool, vibes: [String] = [], technique: String? = nil,
         innerReaction: String? = nil, isAction: Bool = false) {
        self.text = text
        self.isPlayer = isPlayer
        self.vibes = vibes
        self.technique = technique
        self.innerReaction = innerReaction
        self.isAction = isAction
    }
}
