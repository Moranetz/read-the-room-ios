import SwiftUI

// MARK: - Character (merged RTR profiles + Charisma NPC config)

struct Character: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let avatarInitial: String    // first letter of name
    let avatarColor: Color       // distinct color per character
    let objective: String        // "FLIP: Make her apologize"
    let briefing: String
    let requireXP: Int

    // RTR psychological profile
    let attachment: AttachmentStyle
    let big5: Big5
    let defenses: [String]
    let vulnerabilities: [String]   // technique keys that work on this NPC

    // Charisma NPC config
    let initialMood: String?
    let voiceStyle: String?
    let hiddenNeed: String?
    let moodIcons: [String: String]?  // SF Symbol names keyed by mood

    /// "FLIP: Make her apologize" without the code word in front.
    var goal: String { objective.split(separator: ":", maxSplits: 1).last.map { $0.trimmingCharacters(in: .whitespaces) } ?? objective }

    // Computed
    var accentColor: Color {
        switch attachment {
        case .secure: return Color(hex: "43e97b")
        case .anxiousPreoccupied: return Color(hex: "FF9F0A")
        case .dismissiveAvoidant: return Color(hex: "BF5AF2")
        case .fearfulAvoidant: return Color(hex: "FF453A")
        }
    }
}

enum AttachmentStyle: String, Codable {
    case secure = "Secure"
    case anxiousPreoccupied = "Anxious-Preoccupied"
    case dismissiveAvoidant = "Dismissive-Avoidant"
    case fearfulAvoidant = "Fearful-Avoidant"

    var label: String { rawValue }
    var icon: String {
        switch self {
        case .secure: return "shield.checkered"
        case .anxiousPreoccupied: return "heart.text.square"
        case .dismissiveAvoidant: return "arrow.uturn.backward"
        case .fearfulAvoidant: return "exclamationmark.triangle"
        }
    }
}

struct Big5 {
    let openness: Double
    let conscientiousness: Double
    let extraversion: Double
    let agreeableness: Double
    let neuroticism: Double
}
