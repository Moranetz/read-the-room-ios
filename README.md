# Read the Room

Native iOS 17 SwiftUI conversation simulator for practicing social judgment under pressure.

`Read the Room` turns emotionally loaded text-message scenarios into a playable system. The player reads the interpersonal context, assembles a response from structured fragments, and gets scored on five behavioral dimensions: charm, framing, leverage, empathy, and timing.

## Why This Repo Matters

This is not a chat wrapper with decorative AI on top. The interesting part is the interaction model:

- `InboxView` presents the game as an iMessage-style roster of relationships instead of a level picker.
- `ChatView` uses a three-step sentence builder so persuasion is constructed deliberately, not typed freeform.
- `GameEngine` scores each move across multiple behavioral axes and tracks combo effects between tactics.
- Scenario JSON files let the content system scale without hard-coding every conversation path into Swift.

The result is an app-shaped behavioral system: part social simulator, part communication training tool, part scoring engine.

## Product Surface

- Native SwiftUI interface with dark-mode-first visual treatment
- 14 relationship-driven characters with unlock thresholds
- Multi-chapter scenario chains
- Structured response composition: open, build, close
- Technique-aware scoring with cumulative XP progression
- JSON-authored scenario content for rapid expansion
- Privacy manifest included

## Technical Stack

- Swift 5.9+
- SwiftUI
- iOS 17.0+
- `@Observable` state model
- Pure local content and logic, no backend required

## Project Structure

| Path | Purpose |
| --- | --- |
| `ReadTheRoom/Views/` | Main app surfaces including inbox and conversation flow |
| `ReadTheRoom/Engine/` | Scenario loading and gameplay logic |
| `ReadTheRoom/Models/` | Characters, scenarios, techniques, score models |
| `ReadTheRoom/Data/scenarios/` | JSON-authored narrative content |
| `ReadTheRoom/Components/` | Shared visual primitives |

## Running Locally

1. Open [ReadTheRoom.xcodeproj](/Users/infiniteupside/read-the-room-ios/ReadTheRoom.xcodeproj).
2. Select an iPhone simulator running iOS 17 or later.
3. Build and run in Xcode 15+.

No package install or backend setup is required.

## What To Look At First

- [ContentView.swift](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Views/ContentView.swift)
- [InboxView.swift](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Views/InboxView.swift)
- [ChatView.swift](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Views/ChatView.swift)
- [GameEngine.swift](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Engine/GameEngine.swift)

## Positioning

If you are evaluating this repo for product or hiring signal, the interesting question is not "can this render a chat screen?" It is "can this turn emotional nuance into a system with rules, feedback loops, progression, and extensible content?" That is the core move this project makes.
