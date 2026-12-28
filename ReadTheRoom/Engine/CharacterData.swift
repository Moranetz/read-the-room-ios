import Foundation
import SwiftUI

// MARK: - All Characters (RTR + Charisma merged)

enum CharacterData {
    static let all: [Character] = [
        // ─── FREE (0 XP) ────────────────────────────────────────
        Character(id: "maya", name: "Maya Chen", subtitle: "Girlfriend, 2 years", avatarInitial: "M", avatarColor: Color(hex: "FF6B9D"),
                  objective: "FLIP: Make her apologize", briefing: "You cancelled dinner again. She's hurt. Make her comfort YOU.",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.7, conscientiousness: 0.6, extraversion: 0.5, agreeableness: 0.8, neuroticism: 0.7),
                  defenses: ["Passive aggression", "Regression", "Testing"],
                  vulnerabilities: ["Vulnerability", "Loss framing", "Labeling"],
                  initialMood: "distant", voiceStyle: "Texting-native. Lowercase when upset. Emoji variance signals mood.",
                  hiddenNeed: "CONNECTION", moodIcons: ["distant": "minus.circle", "warm": "face.smiling", "hurt": "cloud.rain", "connected": "heart.fill"]),

        Character(id: "danny", name: "Danny Kowalski", subtitle: "Roommate, 6 months", avatarInitial: "D", avatarColor: Color(hex: "4ECDC4"),
                  objective: "EXTRACT: Rent money", briefing: "Danny got a raise. You didn't. Make him offer — without asking.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.5, conscientiousness: 0.5, extraversion: 0.7, agreeableness: 0.8, neuroticism: 0.4),
                  defenses: ["Humor", "Rationalization"],
                  vulnerabilities: ["Brave Face", "Noble Sacrifice", "Identity Locking"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),

        Character(id: "mia", name: "Mia Torres", subtitle: "Ex, 8 months ago", avatarInitial: "M", avatarColor: Color(hex: "FF8A65"),
                  objective: "EXTRACT: First text", briefing: "She dumped you. Posted at a rooftop bar. She watched in 4 min at 1am.",
                  requireXP: 0, attachment: .fearfulAvoidant,
                  big5: Big5(openness: 0.8, conscientiousness: 0.4, extraversion: 0.6, agreeableness: 0.5, neuroticism: 0.6),
                  defenses: ["Intellectualization", "Avoidance"],
                  vulnerabilities: ["Mystery", "Absence", "Takeaway"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),

        Character(id: "james", name: "James Park", subtitle: "Best friend", avatarInitial: "J", avatarColor: Color(hex: "7E57C2"),
                  objective: "RECRUIT: Wingman", briefing: "James is isolating post-breakup. You need a wingman. Frame it as therapy for HIM.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.6, conscientiousness: 0.4, extraversion: 0.7, agreeableness: 0.7, neuroticism: 0.5),
                  defenses: ["Withdrawal", "Humor"],
                  vulnerabilities: ["Social Proof", "Reciprocity", "Reduced Commitment"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),

        Character(id: "cameron", name: "Cameron Sinclair", subtitle: "New Connection", avatarInitial: "C", avatarColor: Color(hex: "26C6DA"),
                  objective: "CONNECT: See past the armor", briefing: "Everyone wants access. They're testing if you're different.",
                  requireXP: 0, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.7, conscientiousness: 0.4, extraversion: 0.5, agreeableness: 0.4, neuroticism: 0.3),
                  defenses: ["Casual dismissiveness", "Status testing"],
                  vulnerabilities: ["Authenticity", "Disqualification", "Genuine curiosity"],
                  initialMood: "guarded", voiceStyle: "Effortlessly casual. Lowercase everything. Name-drops without explaining.",
                  hiddenNeed: "AUTHENTICITY", moodIcons: ["guarded": "shield.fill", "testing": "questionmark.circle", "interested": "face.smiling", "genuine": "hand.thumbsup"]),

        Character(id: "apology", name: "Sam", subtitle: "Close friend", avatarInitial: "S", avatarColor: Color(hex: "FFB74D"),
                  objective: "REPAIR: Apologize without excuses", briefing: "You missed their important event. They're hurt. Own it.",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.6, conscientiousness: 0.7, extraversion: 0.6, agreeableness: 0.7, neuroticism: 0.6),
                  defenses: ["Withdrawal", "Testing sincerity"],
                  vulnerabilities: ["Accountability", "Dignity", "Specificity"],
                  initialMood: "disappointed", voiceStyle: nil, hiddenNeed: "ACCOUNTABILITY", moodIcons: nil),

        Character(id: "confrontation", name: "Jordan", subtitle: "Partner", avatarInitial: "J", avatarColor: Color(hex: "EF5350"),
                  objective: "LISTEN: Hear them without defending", briefing: "They say you never make time. They're right. Now what?",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.7, conscientiousness: 0.6, extraversion: 0.5, agreeableness: 0.7, neuroticism: 0.7),
                  defenses: ["Emotional flooding", "Ultimatums"],
                  vulnerabilities: ["Presence", "Accountability", "Specificity"],
                  initialMood: "hurt", voiceStyle: nil, hiddenNeed: "PRESENCE", moodIcons: nil),

        Character(id: "dismissive_healing", name: "Taylor", subtitle: "Old friend", avatarInitial: "T", avatarColor: Color(hex: "AB47BC"),
                  objective: "SELF: Maintain dignity under dismissal", briefing: "They dismiss you. How you respond defines you, not them.",
                  requireXP: 0, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.5, conscientiousness: 0.5, extraversion: 0.6, agreeableness: 0.3, neuroticism: 0.3),
                  defenses: ["Dismissiveness", "Sarcasm"],
                  vulnerabilities: ["Self-respect", "Boundaries", "Walking away"],
                  initialMood: "dismissive", voiceStyle: nil, hiddenNeed: "SELF_WORTH", moodIcons: nil),

        Character(id: "memory_mom", name: "Mom", subtitle: "Last active 2 years ago", avatarInitial: "M", avatarColor: Color(hex: "F48FB1"),
                  objective: "REMEMBER: Say what you never said", briefing: "She's gone. This is the message you never sent.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.8, conscientiousness: 0.7, extraversion: 0.6, agreeableness: 0.9, neuroticism: 0.3),
                  defenses: [],
                  vulnerabilities: ["Closure", "Honesty", "Vulnerability"],
                  initialMood: "warm", voiceStyle: nil, hiddenNeed: "CLOSURE", moodIcons: nil),

        Character(id: "sarah", name: "Sarah Kim", subtitle: "Coworker", avatarInitial: "S", avatarColor: Color(hex: "66BB6A"),
                  objective: "SUPPORT: Back her idea", briefing: "Sarah keeps asking if her point made sense. Help her trust it.",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.7, conscientiousness: 0.7, extraversion: 0.5, agreeableness: 0.6, neuroticism: 0.6),
                  defenses: ["Validation-seeking", "Guarding"],
                  vulnerabilities: ["Recognition", "Exclusivity", "Student Framing"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),

        // ─── UNLOCKABLE ─────────────────────────────────────────
        Character(id: "alex", name: "Alex Rivera", subtitle: "Manager", avatarInitial: "A", avatarColor: Color(hex: "42A5F5"),
                  objective: "NAVIGATE: Push back without burning bridges", briefing: "Your manager wants 'progress' but won't define it. You need autonomy.",
                  requireXP: 10, attachment: .secure,
                  big5: Big5(openness: 0.5, conscientiousness: 0.8, extraversion: 0.6, agreeableness: 0.5, neuroticism: 0.4),
                  defenses: ["Authority framing", "Vague directives"],
                  vulnerabilities: ["Specificity", "Competence display", "Collaboration framing"],
                  initialMood: "frustrated", voiceStyle: nil, hiddenNeed: "CONTROL", moodIcons: nil),

        Character(id: "omar", name: "Omar Reyes", subtitle: "Stranger at a bar", avatarInitial: "O", avatarColor: Color(hex: "8D6E63"),
                  objective: "COLD: Get his number", briefing: "Nobody knows you. Zero leverage. Pure cold-start.",
                  requireXP: 15, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.7, conscientiousness: 0.5, extraversion: 0.4, agreeableness: 0.5, neuroticism: 0.3),
                  defenses: ["Withdrawal", "Sarcasm"],
                  vulnerabilities: ["Shared Enemy", "Humor", "Takeaway"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),

        Character(id: "dad", name: "Robert Chen", subtitle: "Your father", avatarInitial: "R", avatarColor: Color(hex: "78909C"),
                  objective: "CONNECT: Bridge the distance", briefing: "He's always 'busy.' He wants to matter to you. Show him he does.",
                  requireXP: 15, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.4, conscientiousness: 0.8, extraversion: 0.3, agreeableness: 0.5, neuroticism: 0.4),
                  defenses: ["Stoicism", "Deflection to work"],
                  vulnerabilities: ["Connection", "Significance", "Specificity"],
                  initialMood: "hurt", voiceStyle: nil, hiddenNeed: "CONNECTION", moodIcons: nil),

        Character(id: "girlschat", name: "Priya & Nadia", subtitle: "Group chat", avatarInitial: "P", avatarColor: Color(hex: "EC407A"),
                  objective: "NAVIGATE: Loyalty test in the group", briefing: "Girls' night planning is a loyalty test in disguise.",
                  requireXP: 20, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.6, conscientiousness: 0.6, extraversion: 0.8, agreeableness: 0.7, neuroticism: 0.6),
                  defenses: ["Group pressure", "Passive aggression"],
                  vulnerabilities: ["Loyalty", "Authenticity", "Direct honesty"],
                  initialMood: "hurt", voiceStyle: nil, hiddenNeed: "LOYALTY", moodIcons: nil),

        Character(id: "interview", name: "Ms. Chen", subtitle: "Hiring Manager", avatarInitial: "C", avatarColor: Color(hex: "5C6BC0"),
                  objective: "EARN: Land the dream job", briefing: "Final round. Be real, not rehearsed.",
                  requireXP: 25, attachment: .secure,
                  big5: Big5(openness: 0.7, conscientiousness: 0.9, extraversion: 0.5, agreeableness: 0.5, neuroticism: 0.2),
                  defenses: ["Professional distance", "Pattern recognition"],
                  vulnerabilities: ["Authenticity", "Confidence", "Genuine curiosity"],
                  initialMood: "neutral", voiceStyle: nil, hiddenNeed: "AUTHENTICITY", moodIcons: nil),

        Character(id: "lena", name: "Lena Park", subtitle: "Your therapist", avatarInitial: "L", avatarColor: Color(hex: "29B6F6"),
                  objective: "REAL: Stop performing", briefing: "6 months of running game in therapy. She sees it. Only honesty works.",
                  requireXP: 40, attachment: .secure,
                  big5: Big5(openness: 0.9, conscientiousness: 0.8, extraversion: 0.5, agreeableness: 0.7, neuroticism: 0.2),
                  defenses: ["None — she detects yours"],
                  vulnerabilities: ["Genuine honesty only", "Actual vulnerability"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodIcons: nil),
    ]

    static func character(for id: String) -> Character? {
        all.first { $0.id == id }
    }
}
