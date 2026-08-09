# MagicSort

A native iPhone puzzle game built with **SwiftUI**. Pour colored sections between bottles until each bottle holds a single color. Hidden sections add extra challenge — they reveal when they reach the top.

## Requirements

- macOS with **Xcode 15+** (from the Mac App Store)
- iOS 17+ Simulator or physical iPhone for device testing

## Quick Start (Mac + Simulator)

1. Install Xcode from the App Store.
2. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) (optional but recommended):
   ```bash
   brew install xcodegen
   ```
3. Generate the Xcode project:
   ```bash
   cd MagicSort
   xcodegen generate
   ```
4. Open the project:
   ```bash
   open MagicSort.xcodeproj
   ```
5. Select an **iPhone simulator** (e.g. iPhone 15) and press **Run** (⌘R).

### Without XcodeGen

Create a new iOS App project in Xcode named `MagicSort`, then drag the `MagicSort/` and `MagicSortTests/` source folders into the project.

## How to Play

1. **Tap to lift** a bottle that has liquid (empty bottles cannot be picked up).
2. **Tap another bottle** to pour the top color block into it.
3. Pour only when the destination is **empty** or the **top colors match**.
4. **Same-color sections** on top pour together in one move.
5. **Hidden (`?`) sections** reveal when they reach the top.
6. **Win** when every bottle is empty or full with a single color — no mixed bottles.
7. **Stuck?** Use **Undo** or **Restart** if no valid moves remain.

See [GAME_RULES.md](GAME_RULES.md) for the complete rule set in simple language (useful for development).

## Features (MVP)

- 30 procedurally generated levels with increasing difficulty
- Hidden color sections
- Undo, move counter, restart
- Level progress saved locally
- Haptic feedback (on device)

## Project Structure

```
MagicSort/
├── MagicSort/           # App source
│   ├── Models/          # Section, Bottle, GameState
│   ├── Engine/          # Pour rules, level generator
│   ├── ViewModels/      # Game and level select logic
│   ├── Views/           # SwiftUI screens
│   └── Services/        # Progress persistence, haptics
├── MagicSortTests/      # Unit tests
└── project.yml          # XcodeGen config
```

## Running Tests

In Xcode: **Product → Test** (⌘U)

Tests cover pour rules, win detection, level generation, and undo.

## Ship to App Store (later)

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/).
2. Connect an iPhone for signing (or use automatic signing).
3. **Product → Archive** → **Distribute App → App Store Connect**.
4. Add screenshots and metadata in App Store Connect, then submit for review.

## License

Private — all rights reserved.
