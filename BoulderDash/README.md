# Boulder Dash (iOS)

A SwiftUI clone of the Commodore 64 classic *Boulder Dash*, built for iPhone.

## Gameplay

- Dig through dirt, push boulders, and collect diamonds in a 20x24 cave.
- Collect the required number of diamonds (12) to open the exit.
- Avoid fireflies — they roam the cave and kill you on contact.
- Boulders and diamonds fall when the space beneath them is empty, and roll
  off other boulders/diamonds diagonally. A falling boulder crushes you (or
  a firefly, turning it into a diamond) if it lands on you.
- A countdown timer adds pressure — run out of time and it's game over.

## Controls

- Swipe on the cave to move.
- Or use the on-screen directional pad below the cave.

## Project structure

- `BoulderDash.xcodeproj` — Xcode project (iOS 16+, SwiftUI).
- `BoulderDash/TileType.swift` — tile, point, and direction primitives.
- `BoulderDash/Level.swift` — the cave layout and level constants.
- `BoulderDash/GameEngine.swift` — game state, gravity, enemy AI, and rules.
- `BoulderDash/GameView.swift` — grid rendering, HUD, and controls.
- `BoulderDash/ContentView.swift` / `BoulderDashApp.swift` — app entry point.

## Building

Open `BoulderDash.xcodeproj` in Xcode 15+, select an iPhone simulator or
device, and run.
