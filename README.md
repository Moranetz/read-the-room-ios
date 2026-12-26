# Read the Room

An iPhone game about reading people over text. You get someone's messages, work out what they're really saying, and build a reply from three pieces: an opening, a middle and an ending.

There are 16 characters and 23 conversations, with 1,670 lines to choose from. Some are easy to want to get right, like apologizing to a friend whose big day you missed. Others hand you a selfish goal, like getting a coworker to give up her client list. The last character is your therapist, who has watched you do this for six months.

## How scoring works

Each line carries points for charm, framing, leverage, empathy and timing. I wrote the lines and set the points myself, so a high score means you picked what I'd have picked. It hasn't been tested on real conversations.

Your progress is saved on the phone. Replaying a conversation only earns points if you beat your best score.

## Run it

Open `ReadTheRoom.xcodeproj` in Xcode, pick a simulator with iOS 17 or later, and run. There's no account and nothing to set up.

## Where things are

| Path | What's in it |
|---|---|
| `ReadTheRoom/Engine/ScenarioData.swift` | Every conversation, one constant each |
| `ReadTheRoom/Engine/CharacterData.swift` | The characters and what they respond to |
| `ReadTheRoom/Engine/GameEngine.swift` | Turns and scoring |
| `ReadTheRoom/Views/` | The inbox and chat screens |
| `ReadTheRoom/Data/scenarios/` | Older JSON copies that the app doesn't read |
| `android-app/` | An Android version |

If you add a conversation, give it its own constant. All 23 used to sit in one 2,600-line list, and compiling it took more memory than my Mac had.

## License

All rights reserved. See [LICENSE](LICENSE).
