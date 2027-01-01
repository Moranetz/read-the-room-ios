# Read the Room

<img src="docs/call-mom.jpg" width="440" alt="A bowl of tomato alphabet soup. The noodles spell CALL MOM.">

You get someone's messages, work out what they mean, and build a reply from three pieces. At the top is a bowl of alphabet soup. Its letters start scattered, and they settle into what that person isn't saying as you answer well. Danny's spell LET ME HELP.

There are 16 characters. One is a friend whose big day you missed. Another is a roommate who just got a raise, and your goal is to make him offer to cover your rent without being asked. The game doesn't pretend those are the same kind of goal, and it scores you on both.

Then you reach Lena, your therapist, who has watched you do this for six months. Her best answers are labelled "No technique." They still earn points, which is a problem the game can't get out of.

One conversation works differently. The last texts from your mother are about soup on Sunday, and she was last active two years ago. Every reply to her scores the same.

<img src="docs/soup.png" width="720" alt="Three screens: everyone's bowls on a green table, Maya's soup with its letters scattered, and the same soup at the end of the chat, with most of the letters in place.">

I wrote all 1,670 lines and set the points, so a high score means you chose what I would have. It hasn't been tried against real conversations.

## How scoring works

There are 23 conversations. Each line carries points for charm, framing, leverage, empathy and timing. The replies come in a new order each time, because I had written the best one first so often that always tapping the top line earned 84% of the points.

In six of them you also see, once you've sent a message, what they thought and didn't say. Text "Sorry, long day" and Maya thinks "YOUR long day?"

A cold message gets a colder answer in ten of the conversations. In the other thirteen the story goes on as written, because the replies that follow only make sense after one line.

Four fifths of the best score puts every letter in place. The letters only move once a message is sent, so you can't try a line and undo it to see whether it was right.

Your progress is saved on the phone. Replaying a conversation only earns points if you beat your best score.

## Run it

Open `ReadTheRoom.xcodeproj` in Xcode, pick a simulator with iOS 17 or later, and run. There's no account and nothing to set up.

## Where things are

| Path | What's in it |
|---|---|
| `ReadTheRoom/Engine/ScenarioData.swift` | Every conversation, one constant each |
| `ReadTheRoom/Engine/CharacterData.swift` | The characters and what they respond to |
| `ReadTheRoom/Engine/GameEngine.swift` | Turns and scoring |
| `ReadTheRoom/Models/Scenario.swift` | What each bowl spells |
| `ReadTheRoom/Components/` | The bowls and the noodle letters, drawn in code |
| `ReadTheRoom/Views/` | The table of bowls and the conversation screen |
| `ReadTheRoom/Data/scenarios/` | Older JSON copies that the app doesn't read |
| `scripts/test.sh` | Plays every conversation on a Mac and checks the soup |
| `android-app/` | An Android version, still with the old look and no soup |

If you add a conversation, give it its own constant, and give its bowl some words in `Scenario.swift`. All 23 used to sit in one 2,600-line list, and compiling it took more memory than my Mac had.

## License

All rights reserved. See [LICENSE](LICENSE).
