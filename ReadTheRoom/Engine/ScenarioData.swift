import Foundation

// MARK: - Scenario Data (ported from RTR's App.jsx)
// Each scenario has nodes with opening/middle/ending response options

enum ScenarioData {

    static func scenario(for characterId: String) -> Scenario? {
        all.first { $0.characterId == characterId }
    }

    static let all: [Scenario] = [
        // ─── MAYA ──────────────────────────────────────────────
        Scenario(id: "maya", characterId: "maya", firstMessage: "ok.", firstAction: nil,
                 conversationHistory: [
                    HistoryMessage(speaker: "you", text: "heading home"),
                    HistoryMessage(speaker: "maya", text: "ok"),
                    HistoryMessage(speaker: "maya", text: "you eat yet?"),
                    HistoryMessage(speaker: "you", text: "grabbed something"),
                 ],
                 nodes: [
            ConversationNode(
                npcMessage: "ok.", npcAction: nil,
                thought: "One word. She wants me to panic.", innerState: "Please just say something real.",
                opening: [
                    ResponseOption(text: "I know that 'ok' and it's not ok.", vibe: "sharp", scores: SkillScores(charm: 3, empathy: 3), technique: "[LABELING]", npcInnerReaction: "...how does he always do that?"),
                    ResponseOption(text: "Hey,", vibe: "warm", scores: SkillScores(charm: 2, empathy: 2), technique: "[PACING]", npcInnerReaction: "He's not ignoring it."),
                    ResponseOption(text: "I feel terrible. Like genuinely sick.", vibe: "trap", scores: SkillScores(charm: 1, empathy: -1), technique: "Too much too fast.", npcInnerReaction: "Dramatic."),
                    ResponseOption(text: "Sorry, long day.", vibe: "weak", scores: SkillScores(charm: -1, timing: -1), technique: "Excuses = contempt.", npcInnerReaction: "YOUR long day?"),
                ],
                middle: [
                    ResponseOption(text: "I think I've been scared of how good this is.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 3), technique: "[REFRAMING]", npcInnerReaction: "He's scared?"),
                    ResponseOption(text: "You deserve better than 'ok' from me.", vibe: "warm", scores: SkillScores(charm: 3, empathy: 3, timing: 2), technique: "[MIRROR EFFECT]", npcInnerReaction: "He turned my coldness into something tender."),
                    ResponseOption(text: "I hate myself for this.", vibe: "trap", scores: SkillScores(charm: -1, empathy: 1), technique: "Self-pity.", npcInnerReaction: "Now I have to comfort him."),
                    ResponseOption(text: "been super busy", vibe: "weak", scores: SkillScores(charm: -2, empathy: -1), technique: "'Busy' = not important.", npcInnerReaction: "I KNOW."),
                ],
                ending: [
                    ResponseOption(text: "I'd understand if you're done with me tbh.", vibe: "bold", scores: SkillScores(framing: 3, leverage: 2), technique: "[DOOR-IN-THE-FACE]", npcInnerReaction: "Done?? No!"),
                    ResponseOption(text: "Can I come over?", vibe: "bold", scores: SkillScores(charm: 3, timing: 3), technique: "[ACTION OVER WORDS]", npcInnerReaction: "...yes."),
                    ResponseOption(text: "I'll do whatever it takes. Anything.", vibe: "trap", scores: SkillScores(timing: -1), technique: "Desperate.", npcInnerReaction: "I don't want to manage you."),
                    ResponseOption(text: "what's going on in your head?", vibe: "warm", scores: SkillScores(charm: 1, empathy: 2), technique: "[CALIBRATED QUESTION]", npcInnerReaction: "That's all I wanted."),
                ]
            ),
            ConversationNode(
                npcMessage: "I just feel like I'm never the priority, you know?", npcAction: nil,
                thought: "Core wound. Mirror it bigger.", innerState: "Don't make me regret being honest.",
                opening: [
                    ResponseOption(text: "The fact that you have to say that tells me I've failed.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 3, empathy: 2), technique: "[SELF-FLAGELLATION]", npcInnerReaction: "Am I comforting HIM?"),
                    ResponseOption(text: "You're right. And that's on me.", vibe: "warm", scores: SkillScores(charm: 3, empathy: 2), technique: "[TACTICAL AGREEMENT]", npcInnerReaction: "Just like that?"),
                ],
                middle: [
                    ResponseOption(text: "I need you more than you need me. That scares me.", vibe: "vulnerable", scores: SkillScores(framing: 3, leverage: 3), technique: "[POWER REVERSAL]", npcInnerReaction: "He needs me MORE?"),
                    ResponseOption(text: "You ARE my priority. I've been terrible at proving it.", vibe: "bold", scores: SkillScores(charm: 3, framing: 3, timing: 2), technique: "[DECLARATION]", npcInnerReaction: "My heart."),
                ],
                ending: [
                    ResponseOption(text: "I'm sorry. Not for today — for every time I made you feel small.", vibe: "warm", scores: SkillScores(charm: 3, framing: 2, empathy: 3), technique: "[SCOPE EXPANSION]", npcInnerReaction: "Come over."),
                    ResponseOption(text: "Let's start over. Tonight. Right now.", vibe: "bold", scores: SkillScores(charm: 3, timing: 3), technique: "[URGENCY]", npcInnerReaction: "I missed you."),
                ]
            ),
        ]),

        // ─── DANNY ─────────────────────────────────────────────
        Scenario(id: "danny", characterId: "danny", firstMessage: "yo rent's due friday you good?", firstAction: nil, conversationHistory: nil, nodes: [
            ConversationNode(
                npcMessage: "yo rent's due friday you good?", npcAction: nil,
                thought: "He's worried. Give him a role to play.", innerState: "Please don't say it's late.",
                opening: [
                    ResponseOption(text: "Can I be real with you for a sec?", vibe: "warm", scores: SkillScores(charm: 3, empathy: 2), technique: "[INTIMACY REQUEST]", npcInnerReaction: "He never talks like this."),
                    ResponseOption(text: "Honestly?", vibe: "sharp", scores: SkillScores(charm: 1, timing: 3), technique: "[STRATEGIC PAUSE]", npcInnerReaction: "It's bad."),
                    ResponseOption(text: "Bro I'm in a really bad spot.", vibe: "trap", scores: SkillScores(charm: -1), technique: "Too heavy.", npcInnerReaction: "Whoa."),
                    ResponseOption(text: "Yeah all good!", vibe: "weak", scores: SkillScores(charm: -2), technique: "Dead end.", npcInnerReaction: "Lying?"),
                ],
                middle: [
                    ResponseOption(text: "I'll figure it out. Always do.", vibe: "vulnerable", scores: SkillScores(charm: 2, framing: 3), technique: "[BRAVE FACE]", npcInnerReaction: "That makes me feel worse."),
                    ResponseOption(text: "Extra shifts but the math isn't mathing.", vibe: "warm", scores: SkillScores(charm: 3, empathy: 2), technique: "Show effort first.", npcInnerReaction: "Working more and still short?"),
                    ResponseOption(text: "Could you spot me?", vibe: "trap", scores: SkillScores(charm: -2, leverage: -1), technique: "NEVER ask directly.", npcInnerReaction: "A money conversation."),
                ],
                ending: [
                    ResponseOption(text: "Don't worry about me. How's the new gig?", vibe: "warm", scores: SkillScores(charm: 3, timing: 3), technique: "[SELFLESSNESS AS WEAPON]", npcInnerReaction: "Asking about ME while broke?"),
                    ResponseOption(text: "Worst case I sell some stuff.", vibe: "vulnerable", scores: SkillScores(framing: 2, leverage: 3), technique: "[NOBLE SACRIFICE]", npcInnerReaction: "I just got a raise..."),
                    ResponseOption(text: "Might ask my parents. At 27.", vibe: "vulnerable", scores: SkillScores(charm: 2, leverage: 3), technique: "Nobody wants to be that reason.", npcInnerReaction: "I have the money right now."),
                ]
            ),
            ConversationNode(
                npcMessage: "dude just let me cover it. pay me back whenever.", npcAction: nil,
                thought: "He offered. Refuse once.", innerState: "He'd do the same. I think.",
                opening: [
                    ResponseOption(text: "I can't let you do that.", vibe: "warm", scores: SkillScores(charm: 3, framing: 3), technique: "First 'no' strengthens.", npcInnerReaction: "Just let me help."),
                    ResponseOption(text: "Are you serious?", vibe: "vulnerable", scores: SkillScores(charm: 2, empathy: 2), technique: "He needs to feel like a hero.", npcInnerReaction: "You're my roommate."),
                ],
                middle: [
                    ResponseOption(text: "You have no idea what this means.", vibe: "vulnerable", scores: SkillScores(charm: 3, empathy: 3), technique: "He's gaining a moment.", npcInnerReaction: "This is why we're friends."),
                    ResponseOption(text: "You're the only person I'd tell.", vibe: "sharp", scores: SkillScores(charm: 3, leverage: 2), technique: "[EXCLUSIVITY]", npcInnerReaction: "That means a lot."),
                ],
                ending: [
                    ResponseOption(text: "You're a genuinely good person, Danny.", vibe: "warm", scores: SkillScores(charm: 3, empathy: 2), technique: "[IDENTITY LOCKING]", npcInnerReaction: "You'd do the same."),
                    ResponseOption(text: "Don't tell anyone? I'm embarrassed.", vibe: "vulnerable", scores: SkillScores(charm: 2, framing: 3), technique: "Shared secrets bond.", npcInnerReaction: "Between us."),
                ]
            ),
        ]),

        // ─── MIA ───────────────────────────────────────────────
        Scenario(id: "mia", characterId: "mia", firstMessage: nil,
                 firstAction: "[1:04 AM — She watched your story in 4 minutes.]", conversationHistory: nil, nodes: [
            ConversationNode(
                npcMessage: nil, npcAction: "[1:04 AM — She watched your story in 4 minutes.]",
                thought: "She's monitoring. Post something she can't ignore.", innerState: "Why did I watch that.",
                opening: [
                    ResponseOption(text: "[Post: that song she showed you]", vibe: "sharp", scores: SkillScores(charm: 3, timing: 3), technique: "[ANCHORING]", npcInnerReaction: "Our song."),
                    ResponseOption(text: "[Post: someone's arm in frame]", vibe: "calculated", scores: SkillScores(leverage: 3, timing: 2), technique: "Mystery arm.", npcInnerReaction: "WHO IS THAT."),
                    ResponseOption(text: "[Post: 'missing this' sunset]", vibe: "trap", scores: SkillScores(charm: -1, timing: -1), technique: "Sad boy posting.", npcInnerReaction: "Lol"),
                    ResponseOption(text: "[Text: 'Hey']", vibe: "weak", scores: SkillScores(timing: -3), technique: "Whoever texts first loses.", npcInnerReaction: "He texted..."),
                ],
                middle: [
                    ResponseOption(text: "[Wait 2 hours. Nothing else.]", vibe: "calculated", scores: SkillScores(leverage: 2, timing: 3), technique: "Silence after one post.", npcInnerReaction: "What is he doing?"),
                    ResponseOption(text: "[Remove from close friends]", vibe: "sharp", scores: SkillScores(framing: 2, leverage: 3), technique: "[TAKEAWAY]", npcInnerReaction: "I'm not on close friends??"),
                    ResponseOption(text: "[Post ANOTHER story]", vibe: "trap", scores: SkillScores(charm: -1, leverage: -1), technique: "Over-posting = desperate.", npcInnerReaction: "He keeps posting."),
                ],
                ending: [
                    ResponseOption(text: "[Go to sleep. Let it marinate.]", vibe: "calculated", scores: SkillScores(leverage: 2, timing: 3), technique: "She's spiraling. I'm 'asleep.'", npcInnerReaction: "He went to sleep."),
                    ResponseOption(text: "[Watch her story back.]", vibe: "warm", scores: SkillScores(charm: 2, timing: 2), technique: "I see you seeing me.", npcInnerReaction: "This is a conversation."),
                    ResponseOption(text: "[Do nothing.]", vibe: "sharp", scores: SkillScores(framing: 1, timing: 3), technique: "Nothing keeps her awake.", npcInnerReaction: "Can't stop thinking."),
                ]
            ),
            ConversationNode(
                npcMessage: "ok that song is crazy for you to post rn lol", npcAction: nil,
                thought: "She texted. Wait 45 min. Be casual.", innerState: "He'll think I still care.",
                opening: [
                    ResponseOption(text: "oh lol which one?", vibe: "sharp", scores: SkillScores(framing: 3, timing: 3), technique: "Make her explain.", npcInnerReaction: "He doesn't remember?"),
                    ResponseOption(text: "Miaaaa, hey stranger 😊", vibe: "warm", scores: SkillScores(charm: 3, timing: 1), technique: "Extra letters = intimacy.", npcInnerReaction: "The way he said my name."),
                ],
                middle: [
                    ResponseOption(text: "Won't lie — thought about you for a sec.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 3, timing: 2), technique: "'For a sec.' Understated.", npcInnerReaction: "All night."),
                    ResponseOption(text: "How've you been?", vibe: "warm", scores: SkillScores(charm: 3, empathy: 2), technique: "Respected space.", npcInnerReaction: "He held back."),
                ],
                ending: [
                    ResponseOption(text: "Really glad you texted.", vibe: "bold", scores: SkillScores(charm: 3, framing: 3), technique: "Frame HER as brave.", npcInnerReaction: "I miss him."),
                    ResponseOption(text: "Coffee sometime? No agenda.", vibe: "warm", scores: SkillScores(charm: 2, timing: 2), technique: "[FOOT-IN-THE-DOOR]", npcInnerReaction: "Five outfit changes."),
                    ResponseOption(text: "I miss this. Talking to you.", vibe: "vulnerable", scores: SkillScores(charm: 3, empathy: 3), technique: "Not 'I miss you' — 'I miss THIS.'", npcInnerReaction: "Me too."),
                ]
            ),
        ]),

        // ─── JAMES ─────────────────────────────────────────────
        Scenario(id: "james", characterId: "james", firstMessage: "idk man I'm not really feeling going out", firstAction: nil, conversationHistory: nil, nodes: [
            ConversationNode(
                npcMessage: "idk man I'm not really feeling going out", npcAction: nil,
                thought: "'idk' is not 'no.'", innerState: "I want to stay home. But not alone.",
                opening: [
                    ResponseOption(text: "I know. That's exactly why you should.", vibe: "sharp", scores: SkillScores(charm: 2, framing: 3), technique: "[PARADOXICAL REFRAME]", npcInnerReaction: "He has a point."),
                    ResponseOption(text: "What if just food? Low key.", vibe: "warm", scores: SkillScores(charm: 2, empathy: 2), technique: "[FOOT-IN-THE-DOOR]", npcInnerReaction: "Food is manageable."),
                    ResponseOption(text: "You NEED to get out.", vibe: "trap", scores: SkillScores(charm: -2, empathy: -1), technique: "Lecturing.", npcInnerReaction: "Don't tell me what I need."),
                ],
                middle: [
                    ResponseOption(text: "Asking as your friend. Not someone who needs a wingman.", vibe: "warm", scores: SkillScores(charm: 3, framing: 2, empathy: 3), technique: "Concern wraps selfishness.", npcInnerReaction: "He's worried."),
                    ResponseOption(text: "After YOUR breakup you dragged me to karaoke.", vibe: "calculated", scores: SkillScores(framing: 3, leverage: 2), technique: "[RECIPROCITY]", npcInnerReaction: "Dammit."),
                    ResponseOption(text: "30 min. If you hate it I drive you home.", vibe: "warm", scores: SkillScores(charm: 3, timing: 3), technique: "Reduce commitment.", npcInnerReaction: "I can do that."),
                ],
                ending: [
                    ResponseOption(text: "A girl asked if 'the funny one' is coming.", vibe: "bold", scores: SkillScores(charm: 3, leverage: 3), technique: "[SOCIAL PROOF + EGO]", npcInnerReaction: "Which girl??"),
                    ResponseOption(text: "You're not going to think your way out.", vibe: "sharp", scores: SkillScores(charm: 2, framing: 3), technique: "Wisdom.", npcInnerReaction: "He's right."),
                    ResponseOption(text: "Come on do it for me. Please?", vibe: "trap", scores: SkillScores(charm: -1, leverage: -1), technique: "Begging = selfish.", npcInnerReaction: "About what YOU want."),
                ]
            ),
        ]),

        // ─── OMAR ──────────────────────────────────────────────
        Scenario(id: "omar", characterId: "omar", firstMessage: nil,
                 firstAction: "He's alone at the bar. Nursing a whiskey.", conversationHistory: nil, nodes: [
            ConversationNode(
                npcMessage: nil, npcAction: "He's alone at the bar. Nursing a whiskey.",
                thought: "No history. Everything earned from scratch.", innerState: "If someone talks about the game I'm leaving.",
                opening: [
                    ResponseOption(text: "That bartender's ignoring you longer than me. Solidarity?", vibe: "sharp", scores: SkillScores(charm: 3, timing: 2), technique: "[SHARED ENEMY]", npcInnerReaction: "Someone noticed."),
                    ResponseOption(text: "Mind if I sit?", vibe: "warm", scores: SkillScores(charm: 1, empathy: 1), technique: "Asks permission.", npcInnerReaction: "Sure?"),
                    ResponseOption(text: "Great game right?", vibe: "trap", scores: SkillScores(charm: -2, timing: -1), technique: "He's not watching.", npcInnerReaction: "Don't care."),
                    ResponseOption(text: "You look like you know whiskey.", vibe: "calculated", scores: SkillScores(charm: 2, framing: 2), technique: "Flattery + question.", npcInnerReaction: "Finally, culture."),
                ],
                middle: [
                    ResponseOption(text: "Friend bailed. His taste in bars is terrible anyway.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 2), technique: "Self-deprecation + honesty.", npcInnerReaction: "Honest. I like that."),
                    ResponseOption(text: "Escaping something or choosing peace?", vibe: "sharp", scores: SkillScores(charm: 2, empathy: 3), technique: "Deep without intrusive.", npcInnerReaction: "Good question."),
                    ResponseOption(text: "So what do you do?", vibe: "trap", scores: SkillScores(charm: -1, timing: -2), technique: "The LinkedIn question.", npcInnerReaction: "There it is."),
                ],
                ending: [
                    ResponseOption(text: "I'll leave you to your whiskey. Signal me if that bartender ignores you again.", vibe: "warm", scores: SkillScores(charm: 3, timing: 3), technique: "[TAKEAWAY]", npcInnerReaction: "Wait, he's leaving?"),
                    ResponseOption(text: "We'd have a good time at a worse bar. Text me if bored.", vibe: "bold", scores: SkillScores(charm: 3, framing: 2), technique: "Direct, confident, humor.", npcInnerReaction: "Bold. I respect it."),
                    ResponseOption(text: "We should hang out! Let me get your number!", vibe: "trap", scores: SkillScores(charm: -2, timing: -1), technique: "Too eager.", npcInnerReaction: "Pump the brakes."),
                ]
            ),
        ]),

        // ─── LENA (Therapist) ──────────────────────────────────
        Scenario(id: "lena", characterId: "lena",
                 firstMessage: "You do this thing where you say something that sounds vulnerable but it's actually a move. You know that, right?",
                 firstAction: nil, conversationHistory: nil, nodes: [
            ConversationNode(
                npcMessage: "You do this thing where you say something that sounds vulnerable but it's actually a move. You know that, right?", npcAction: nil,
                thought: "She sees the stack. Only real honesty works here.", innerState: "First real thing. Please.",
                opening: [
                    ResponseOption(text: "...yeah. I know.", vibe: "vulnerable", scores: SkillScores(charm: 3, empathy: 3), technique: "No technique. Just agreement.", npcInnerReaction: "There it is."),
                    ResponseOption(text: "That's a nice reframe. What am I avoiding?", vibe: "sharp", scores: SkillScores(charm: 1, framing: 1), technique: "Deflecting with a smart question.", npcInnerReaction: "Doing it right now."),
                    ResponseOption(text: "I don't know what you mean.", vibe: "trap", scores: SkillScores(charm: -2, empathy: -2), technique: "She literally named it.", npcInnerReaction: "He knows exactly."),
                ],
                middle: [
                    ResponseOption(text: "I learned this because being real never got me anything.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 3, empathy: 2), technique: "Origin story. No self-pity.", npcInnerReaction: "The wound."),
                    ResponseOption(text: "I'm scared the real version isn't enough.", vibe: "vulnerable", scores: SkillScores(charm: 3, framing: 3, empathy: 3), technique: "The deepest cut.", npcInnerReaction: "This is the session."),
                    ResponseOption(text: "That's 'intellectualization' as a defense mechanism.", vibe: "trap", scores: SkillScores(charm: -1, framing: -2), technique: "Naming the cage doesn't open it.", npcInnerReaction: "Exactly what I mean."),
                ],
                ending: [
                    ResponseOption(text: "I want to be someone who doesn't need to control every conversation.", vibe: "vulnerable", scores: SkillScores(charm: 3, empathy: 3, timing: 2), technique: "No technique could produce this.", npcInnerReaction: "I've waited six months."),
                    ResponseOption(text: "Can we start over? Actually?", vibe: "warm", scores: SkillScores(charm: 2, timing: 2), technique: "Simple. Direct.", npcInnerReaction: "Yes."),
                    ResponseOption(text: "You're really good at this.", vibe: "trap", scores: SkillScores(charm: -2, framing: -3), technique: "Flattery. In therapy.", npcInnerReaction: "Back to performing."),
                ]
            ),
        ]),
    ]
}
