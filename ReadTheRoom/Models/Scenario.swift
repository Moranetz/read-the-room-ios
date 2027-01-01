import Foundation

// MARK: - Scenario (merged RTR node tree + Charisma modular segments)
// RTR scenarios use o/m/e arrays (opening/middle/ending) per node
// Charisma scenarios use exchanges with segments dict

struct Scenario: Identifiable {
    let id: String
    let characterId: String
    let firstMessage: String?
    let firstAction: String?     // e.g. "[1:04 AM — She watched your story]"
    let conversationHistory: [HistoryMessage]?
    let nodes: [ConversationNode]

    /// Every reply to Mom scores the same, so there is no best to beat.
    var hasBestScore: Bool { characterId != "memory_mom" }

    // MARK: The soup

    /// What they mean and don't say, spelled by the noodles.
    var unsaid: String { Self.unsaidWords[id] ?? "HELLO" }

    /// Taken from, or close to, lines each of them says or thinks in the script.
    static let unsaidWords: [String: String] = [
        "maya": "COME OVER", "maya_ch2": "TALK TO ME",
        "danny": "LET ME HELP",
        "mia": "STILL CARE",
        "james": "NOT ALONE", "james_ch2": "GET ME OUT",
        "omar": "NOTICE ME",
        "lena": "BE REAL",
        "alex": "MAKE IT EASY",
        "apology": "IT MATTERED",
        "cameron": "JUST TALK", "cameron_ch2": "SEE ME", "cameron_ch3": "CAN I DO IT",
        "confrontation": "DO I MATTER",
        "dad": "MISS YOU", "dad_ch2": "SO PROUD",
        "dismissive_healing": "STAY",
        "girlschat": "DONT BE MAD",
        "interview": "WHY YOU",
        "memory_mom": "SUNDAY",
        "sarah": "WAS IT OK", "sarah_ch2": "MY IDEA", "sarah_ch3": "AM I READY",
    ]

    /// The most points this conversation can give.
    var bestTotal: Int {
        nodes.reduce(0) { sum, node in
            sum + [node.opening, node.middle, node.ending].reduce(0) { $0 + ($1.map(\.scores.total).max() ?? 0) }
        }
    }

    /// How many letters have landed for this many points. Four fifths of the best score spells it all.
    func lettersLanded(for points: Int) -> Int {
        let letters = unsaid.filter { $0 != " " }.count
        guard bestTotal > 0, points > 0 else { return 0 }
        return min(letters, points * letters * 5 / (bestTotal * 4))
    }
}

struct HistoryMessage {
    let speaker: String
    let text: String
}

// MARK: - Conversation Node (one NPC turn + player response segments)

struct ConversationNode: Identifiable {
    let id = UUID()
    let npcMessage: String?
    let npcAction: String?       // non-verbal action description
    let thought: String?         // player's internal monologue
    let innerState: String?      // NPC's hidden emotional state

    // Branching NPC messages (Charisma) — keyed by tone (warm/neutral/distant)
    let branchMessages: [String: String]?
    /// The tones whose line the replies below still make sense after. Every reply was written to
    /// answer `npcMessage`, so a cooler line that leaves them talking past each other isn't listed.
    let fits: Set<String>

    // Three-segment player response (opening / middle / ending)
    let opening: [ResponseOption]
    let middle: [ResponseOption]
    let ending: [ResponseOption]

    init(npcMessage: String?, npcAction: String?, thought: String?, innerState: String?,
         opening: [ResponseOption], middle: [ResponseOption], ending: [ResponseOption],
         branchMessages: [String: String]? = nil, fits: Set<String> = []) {
        self.npcMessage = npcMessage
        self.npcAction = npcAction
        self.thought = thought
        self.innerState = innerState
        self.opening = opening
        self.middle = middle
        self.ending = ending
        self.branchMessages = branchMessages
        self.fits = fits
    }

    /// What they say next, given how your last message landed.
    func message(forTone tone: String) -> String? {
        guard fits.contains(tone), let line = branchMessages?[tone] else { return npcMessage }
        return line
    }
}

// MARK: - Response Option (a single word-choice in the sentence builder)

struct ResponseOption: Identifiable {
    let id = UUID()
    let text: String
    let vibe: String             // warm, sharp, vulnerable, bold, calculated, trap, weak
    let scores: SkillScores
    let technique: String?       // "[LABELING]", "[PACING]", etc.
    let npcInnerReaction: String? // How NPC feels about this choice
    let mayaInner: String?       // For dual-audience scenarios

    // Charisma extensions
    let isBateman: Bool
    let batemanNote: String?
    let combosWith: [String]?

    init(text: String, vibe: String, scores: SkillScores, technique: String? = nil,
         npcInnerReaction: String? = nil, mayaInner: String? = nil,
         isBateman: Bool = false, batemanNote: String? = nil,
         combosWith: [String]? = nil) {
        self.text = text
        self.vibe = vibe
        self.scores = scores
        self.technique = technique
        self.npcInnerReaction = npcInnerReaction
        self.mayaInner = mayaInner
        self.isBateman = isBateman
        self.batemanNote = batemanNote
        self.combosWith = combosWith
    }
}

extension ResponseOption {
    /// The pieces as one message. A piece that starts with a capital starts a sentence, so the one
    /// before it gets its full stop. So does a trap line, which is always a whole statement. Other
    /// lowercase pieces run on, the way people text.
    static func message(from picks: [ResponseOption]) -> String {
        var message = ""
        for (i, pick) in picks.enumerated() {
            guard let last = message.last else { message = pick.text; continue }
            let whole = pick.text.first?.isUppercase == true
                || (pick.text.first != "[" && (pick.vibe == "trap" || picks[i - 1].vibe == "trap"))
            message += (whole && (last.isLetter || last.isNumber) ? ". " : " ") + pick.text
        }
        return message
    }

    /// How a whole message lands. Two kind parts out of three make it warm. It takes a hurtful part
    /// beside another cool one, or three weak ones, to make it cold: fumbling isn't cruelty.
    static func tone(of picks: [ResponseOption]) -> String {
        let warm = picks.filter { ["warm", "vulnerable"].contains($0.vibe) }.count
        let hurtful = picks.filter { $0.vibe == "trap" }.count
        let cool = hurtful + picks.filter { $0.vibe == "weak" }.count
        if warm >= 2 { return "warm" }
        return cool == 3 || (hurtful >= 1 && cool >= 2) ? "distant" : "neutral"
    }
}

// MARK: - Skill Scores

struct SkillScores {
    var charm: Int
    var framing: Int
    var leverage: Int
    var empathy: Int
    var timing: Int

    var total: Int { charm + framing + leverage + empathy + timing }

    static let zero = SkillScores(charm: 0, framing: 0, leverage: 0, empathy: 0, timing: 0)

    init(charm: Int = 0, framing: Int = 0, leverage: Int = 0, empathy: Int = 0, timing: Int = 0) {
        self.charm = charm
        self.framing = framing
        self.leverage = leverage
        self.empathy = empathy
        self.timing = timing
    }
}

// MARK: - Reply order

extension Scenario {
    /// The strongest reply is usually written first in the data, so tapping the top one every time
    /// used to earn most of the points. Each conversation now shows its replies in a new order.
    func withShuffledReplies() -> Scenario {
        Scenario(id: id, characterId: characterId, firstMessage: firstMessage, firstAction: firstAction,
                 conversationHistory: conversationHistory,
                 nodes: nodes.map { node in
                    ConversationNode(npcMessage: node.npcMessage, npcAction: node.npcAction,
                                     thought: node.thought, innerState: node.innerState,
                                     opening: node.opening.shuffled(), middle: node.middle.shuffled(),
                                     ending: node.ending.shuffled(), branchMessages: node.branchMessages, fits: node.fits)
                 })
    }
}
