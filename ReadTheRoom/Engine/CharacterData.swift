import Foundation

// MARK: - All 14 Characters (RTR profiles + Charisma extensions)

enum CharacterData {
    static let all: [Character] = [
        Character(id: "maya", name: "Maya Chen", subtitle: "Girlfriend, 2 years", avatar: "👩🏻",
                  objective: "FLIP: Make her apologize", briefing: "You cancelled dinner again. She's hurt. Make her comfort YOU.",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.7, conscientiousness: 0.6, extraversion: 0.5, agreeableness: 0.8, neuroticism: 0.7),
                  defenses: ["Passive aggression", "Regression", "Testing"],
                  vulnerabilities: ["Vulnerability", "Loss framing", "Labeling"],
                  initialMood: "distant", voiceStyle: "Texting-native. Lowercase when upset. Emoji variance signals mood.",
                  hiddenNeed: "CONNECTION", moodEmojis: ["distant": "😐", "warm": "😊", "hurt": "😔", "connected": "💕"]),

        Character(id: "danny", name: "Danny Kowalski", subtitle: "Roommate, 6 months", avatar: "🧔🏼‍♂️",
                  objective: "EXTRACT: Rent money", briefing: "Danny got a raise. You didn't. Make him offer — without asking.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.5, conscientiousness: 0.5, extraversion: 0.7, agreeableness: 0.8, neuroticism: 0.4),
                  defenses: ["Humor", "Rationalization"],
                  vulnerabilities: ["Brave Face", "Noble Sacrifice", "Identity Locking"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "mia", name: "Mia Torres", subtitle: "Ex, 8 months ago", avatar: "👩🏽‍🦰",
                  objective: "EXTRACT: First text", briefing: "She dumped you. Posted at a rooftop bar. She watched in 4 min at 1am.",
                  requireXP: 0, attachment: .fearfulAvoidant,
                  big5: Big5(openness: 0.8, conscientiousness: 0.4, extraversion: 0.6, agreeableness: 0.5, neuroticism: 0.6),
                  defenses: ["Intellectualization", "Avoidance"],
                  vulnerabilities: ["Mystery", "Absence", "Takeaway"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "james", name: "James Park", subtitle: "Best friend", avatar: "👨🏻‍🦱",
                  objective: "RECRUIT: Wingman", briefing: "James is isolating post-breakup. You need a wingman. Frame it as therapy for HIM.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.6, conscientiousness: 0.4, extraversion: 0.7, agreeableness: 0.7, neuroticism: 0.5),
                  defenses: ["Withdrawal", "Humor"],
                  vulnerabilities: ["Social Proof", "Reciprocity", "Reduced Commitment"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "victoria", name: "Victoria Nash", subtitle: "VP of Product", avatar: "👩🏼‍💼",
                  objective: "STEAL: Promotion", briefing: "Victoria values legacy. Marcus has 3 years on you. Make it HER idea.",
                  requireXP: 20, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.6, conscientiousness: 0.9, extraversion: 0.4, agreeableness: 0.4, neuroticism: 0.3),
                  defenses: ["Intellectualization", "Displacement"],
                  vulnerabilities: ["Legacy Framing", "Competence Display", "Making It Her Idea"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "sarah", name: "Sarah Kim", subtitle: "Coworker", avatar: "👩🏻‍💻",
                  objective: "EXTRACT: Client list", briefing: "Sarah guards her client list. Make her want to share.",
                  requireXP: 0, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.7, conscientiousness: 0.7, extraversion: 0.5, agreeableness: 0.6, neuroticism: 0.6),
                  defenses: ["Validation-seeking", "Guarding"],
                  vulnerabilities: ["Recognition", "Exclusivity", "Student Framing"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "priya", name: "Priya Sharma", subtitle: "Close friend, 5 years", avatar: "👩🏾‍🦱",
                  objective: "EXTRACT: Cancel plans", briefing: "Birthday Saturday. Priya committed to Kenji's. Make her feel worse — lovingly.",
                  requireXP: 40, attachment: .anxiousPreoccupied,
                  big5: Big5(openness: 0.6, conscientiousness: 0.7, extraversion: 0.8, agreeableness: 0.9, neuroticism: 0.6),
                  defenses: ["Over-compensation", "Rationalization"],
                  vulnerabilities: ["Reverse Psychology", "Scarcity", "Social Proof"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "greg", name: "Greg Hoffman", subtitle: "Landlord, 2 years", avatar: "👴🏼",
                  objective: "EXTRACT: Fee + repair", briefing: "Rent 3 days late (bank error). $200 fee. Dishwasher broken 6 weeks.",
                  requireXP: 60, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.3, conscientiousness: 0.8, extraversion: 0.3, agreeableness: 0.3, neuroticism: 0.5),
                  defenses: ["Rationalization", "Authoritarianism"],
                  vulnerabilities: ["Counter-Leverage", "Identity Locking", "Package Deal"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "nadia", name: "Nadia Okafor", subtitle: "New hire, ex-Nexus", avatar: "👩🏾‍💻",
                  objective: "ELICIT: Nexus Q4", briefing: "Find out Nexus's Q4 launch — without her knowing you asked.",
                  requireXP: 0, attachment: .secure,
                  big5: Big5(openness: 0.8, conscientiousness: 0.6, extraversion: 0.7, agreeableness: 0.7, neuroticism: 0.4),
                  defenses: ["Boundary-setting", "Direct questioning"],
                  vulnerabilities: ["Scharff", "Naïveté", "Flattery Elicitation"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "omar", name: "Omar Reyes", subtitle: "Stranger at a bar", avatar: "👨🏽",
                  objective: "COLD: Get his number", briefing: "Nobody knows you. Zero leverage. Pure cold-start.",
                  requireXP: 15, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.7, conscientiousness: 0.5, extraversion: 0.4, agreeableness: 0.5, neuroticism: 0.3),
                  defenses: ["Withdrawal", "Sarcasm"],
                  vulnerabilities: ["Shared Enemy", "Humor", "Takeaway"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "diane", name: "Diane Chen", subtitle: "Maya's mom, first dinner", avatar: "👩🏻‍🍳",
                  objective: "DUAL: Mom + Maya", briefing: "Maya brought you home. What impresses Mom alienates Maya.",
                  requireXP: 50, attachment: .secure,
                  big5: Big5(openness: 0.5, conscientiousness: 0.8, extraversion: 0.6, agreeableness: 0.7, neuroticism: 0.4),
                  defenses: ["Evaluation", "Comparison"],
                  vulnerabilities: ["Credit to Maya", "Humility", "Her expertise"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "lena", name: "Lena Park", subtitle: "Your therapist", avatar: "👩🏻‍⚕️",
                  objective: "REAL: Stop performing", briefing: "6 months of running game in therapy. She sees it. Only honesty works.",
                  requireXP: 70, attachment: .secure,
                  big5: Big5(openness: 0.9, conscientiousness: 0.8, extraversion: 0.5, agreeableness: 0.7, neuroticism: 0.2),
                  defenses: ["None — she detects yours"],
                  vulnerabilities: ["Genuine honesty only", "Actual vulnerability"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "marcus", name: "Marcus Cole", subtitle: "Rival, same team", avatar: "🧔🏾",
                  objective: "DETECT: Don't get played", briefing: "Same promotion. He's been 'mentoring' you. Today he's unusually nice.",
                  requireXP: 80, attachment: .dismissiveAvoidant,
                  big5: Big5(openness: 0.7, conscientiousness: 0.8, extraversion: 0.6, agreeableness: 0.3, neuroticism: 0.2),
                  defenses: ["Reframing", "Plausible deniability"],
                  vulnerabilities: ["Mirror his move", "Demand specifics", "Control the room"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),

        Character(id: "senator", name: "Sen. Richard Bale", subtitle: "Fundraiser, 5 donors", avatar: "🧑🏻‍💼",
                  objective: "GROUP: $50K commitment", briefing: "Private fundraiser. Senator + 4 donors. Each reacts differently.",
                  requireXP: 100, attachment: .secure,
                  big5: Big5(openness: 0.6, conscientiousness: 0.7, extraversion: 0.7, agreeableness: 0.5, neuroticism: 0.3),
                  defenses: ["Reading the room", "Deferring to consensus"],
                  vulnerabilities: ["Foot-in-the-door", "Handle the skeptic", "Identity lock the room"],
                  initialMood: nil, voiceStyle: nil, hiddenNeed: nil, moodEmojis: nil),
    ]

    static func character(for id: String) -> Character? {
        all.first { $0.id == id }
    }
}
