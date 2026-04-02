# Read the Room Audio Asset Manifest

Drop bundled files into the app target with exactly these names. The current audio director will no-op cleanly if an asset is missing, but the intended pressure-channel mix depends on this catalog staying stable.

## Music Beds

| File | Scene | Duration Target | Loop | Mix Note |
| --- | --- | --- | --- | --- |
| `inbox_hum_loop_v1.m4a` | Inbox | 28-45s | Seamless | Midnight HVAC hum, faint packet chatter, almost no melody |
| `chat_tension_loop_v1.m4a` | Chat | 20-32s | Seamless | Tighter pulse, muted sub pressure, sharper glass grain |
| `chapter_clear_release_v1.m4a` | Results | 1.5-2.5s | No | Brief decompression chord, expensive not triumphant |

## One-Shot Effects

| File | Trigger | Duration Target | Mix Note |
| --- | --- | --- | --- |
| `launch_shimmer_01.caf` | App cold open | 0.8-1.2s | Thin crystalline wake-up, no sparkle-pop |
| `thread_open_01.caf` | Enter chat thread | 0.25-0.45s | Inhale swell with a hard-edged digital hinge |
| `thread_close_01.caf` | Return to inbox | 0.2-0.35s | Quick pressure seal, slightly downward |
| `message_reveal_01.caf` | New message appended | 0.08-0.18s | Dry glass tick, no faux-iMessage chirp |
| `fragment_select_01.caf` | Option touched | 0.04-0.12s | Crisp fingertip click with almost no tail |
| `fragment_commit_open_01.caf` | Opening fragment locked | 0.12-0.22s | Low-friction verbal ignition |
| `fragment_commit_build_01.caf` | Middle fragment locked | 0.12-0.22s | Slightly tenser version of open |
| `fragment_commit_close_01.caf` | Ending fragment locked | 0.14-0.24s | Short terminal snap with finality |
| `score_tick_01.caf` | Score register | 0.08-0.16s | Neutral, surgical meter tick |
| `combo_gain_01.caf` | Combo increase | 0.18-0.35s | Taut percussive lift, restrained swagger |
| `xp_gain_01.caf` | XP awarded | 0.3-0.5s | Soft upward smear, not arcade loot |
| `scenario_win_01.caf` | Positive outcome | 0.7-1.2s | Controlled release chord, socially victorious |
| `scenario_loss_soft_01.caf` | Negative outcome | 0.7-1.2s | Velvet descent, bruised not comic |

## Technical Rules

- Prefer `m4a` for beds and `caf` for one-shots.
- Keep peak levels conservative. This mix should feel submerged under text, not perched on top of it.
- Leave at least 80-120 ms of silence trimming discipline on one-shots so taps feel immediate.
- Avoid obvious notification clichés, fake chat pings, and glossy mobile-game risers.
- If you revise a sound materially, increment the suffix: `thread_open_02.caf`.

## Placement

- Keep source-of-truth assets in `ReadTheRoom/Audio/`.
- Ensure each file is added to the `ReadTheRoom` app target in Xcode.
- The runtime lookup uses `Bundle.main.url(forResource:withExtension:)`, so the basename and extension must match this manifest exactly.
