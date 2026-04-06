# Read the Room

[![iOS CI](https://github.com/melmarion/read-the-room-ios/actions/workflows/ios-ci.yml/badge.svg)](https://github.com/melmarion/read-the-room-ios/actions/workflows/ios-ci.yml)
[![Status](https://img.shields.io/badge/status-native%20prototype-0f172a)](https://github.com/melmarion/read-the-room-ios)

Native iOS 17 SwiftUI persuasion simulator for practicing social judgment, tension management, and influence under pressure.

## At a Glance

- **Problem modeled:** how people read tension, sequence replies, and gain or lose leverage inside emotionally loaded conversations
- **Interesting mechanism:** a sentence-builder conversation loop feeds a behavioral scoring engine instead of relying on open text or opaque AI chat
- **Technically real:** native Xcode project, SwiftUI app surface, CI build workflow, persistent local progression, and local scoring logic
- **Look here first:** `ReadTheRoom/Views/ChatView.swift`, `ReadTheRoom/Views/InboxView.swift`, `ReadTheRoom/Engine/GameEngine.swift`, and `ReadTheRoom/Data/scenarios/`

`Read the Room` turns emotionally loaded text-message scenarios into a playable behavioral lab. The player reads the interpersonal context, assembles a response from structured fragments, and gets scored on five influence dimensions: charm, framing, leverage, empathy, and timing.

## Why This Repo Matters

This is not a chat wrapper with decorative AI on top. The interesting part is the influence model:

- `InboxView` presents the game as an iMessage-style roster of relationships instead of a level picker.
- `ChatView` uses a three-step sentence builder so persuasion is constructed deliberately, not typed freeform.
- `GameEngine` scores each move across multiple behavioral axes and tracks combo effects between influence tactics.
- Scenario JSON files let the content system scale without hard-coding every conversation path into Swift.

The result is an app-shaped persuasion system: part social simulator, part communication training tool, part scoring engine.

## Product Surface

- Native SwiftUI interface with dark-mode-first visual treatment
- 14 relationship-driven characters with unlock thresholds
- Multi-chapter scenario chains
- Structured response composition: open, build, close
- Technique-aware scoring with cumulative XP progression
- Replay-safe local progression that only rewards improved scenario performance
- Bundled scenario JSON source files for future ingestion alongside the current curated Swift snapshot
- Privacy manifest included

## Proof Signals

- native Xcode project checked in at [ReadTheRoom.xcodeproj](/Users/infiniteupside/read-the-room-ios/ReadTheRoom.xcodeproj)
- GitHub Actions build workflow at [.github/workflows/ios-ci.yml](/Users/infiniteupside/read-the-room-ios/.github/workflows/ios-ci.yml)
- app icon and native assets checked into [Assets.xcassets](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Assets.xcassets)

## Architecture Diagram

```mermaid
flowchart LR
    A["Scenario JSON"] --> B["Scenario Loader"]
    B --> C["GameEngine"]
    C --> D["Behavioral Scoring"]
    D --> E["XP / Unlock State"]
    C --> F["Sentence Builder"]
    F --> G["ChatView"]
    E --> H["Inbox Progression"]
```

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
| `ReadTheRoom/Engine/` | Scenario registry and gameplay logic |
| `ReadTheRoom/Models/` | Characters, scenarios, techniques, score models |
| `ReadTheRoom/Data/scenarios/` | Bundled scenario source files not yet wired into the runtime |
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

If you are evaluating this repo for product or hiring signal, the interesting question is not "can this render a chat screen?" It is "can this mechanize emotional nuance, social leverage, and reply timing into a repeatable influence system?" That is the core move this project makes.

## Current Architecture Note

The checked-in JSON scenario bundle is a source archive for future ingestion. The live iOS runtime currently reads from the curated Swift scenario snapshot in [`ScenarioData.swift`](/Users/infiniteupside/read-the-room-ios/ReadTheRoom/Engine/ScenarioData.swift), while progression and unlock state now persist locally across launches.
