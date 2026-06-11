# CampusQuestBeta

A GVSU-themed, Pokemon Go-esque iOS game prototype built with SwiftUI and MapKit.

## Current Slice

Phase 7 adds fog of war, tile-based map discovery, and exploration progression:

- MapKit remains the main play field with an anchored player camera.
- Player location and debug movement are available for testing.
- Quests remain objective-based and require manual completion when in range.
- Discoveries unlock automatically when the player enters discovery radius.
- Campus exploration is tracked with a configurable local tile grid over the playable campus area.
- Entering an undiscovered tile reveals it, awards XP, persists progress, and triggers feedback.
- Tile discovery still powers exploration percentage, district progress, achievements, XP rewards, and persistence.
- Fog visuals are now driven by separate circular reveal points so the player appears to clear fog by walking.
- Reveal points persist locally and are stamped only after meaningful movement.
- Debug tools can clear reveal points, toggle fog visibility, and show the internal tile grid.
- The Explore screen shows overall campus completion, district completion, recent tile discoveries, and achievement placeholders.
- Unlocked discoveries can be revisited and surveyed once every 12 hours.
- Surveying awards Harbor Tokens and small persisted survey XP.
- Surveying also adds influence for the player's selected nautical team.
- Harbor Token balance persists locally and appears in the player HUD.
- Discovery detail sheets show survey eligibility, token rewards, and cooldown timers.
- Discovery detail sheets also show district ownership, influence rewards, and player team contribution.
- Kirkhof Center is represented as The Harbor with a special map marker.
- The Harbor opens when the player is nearby and includes the Command Center, shop, daily quest, and team/territory sections.
- A local cosmetic shop supports Starter Canoe, Blue Sailboat, and Great Lakes Freighter.
- Purchased cosmetics and selected vessel persist locally.
- Players can choose one of four local placeholder teams: Harbor Guard, Storm Chasers, Iron Fleet, or Deepwater Society.
- Campus discoveries are grouped into Harbor, Library, Athletics, Academic, and Arboretum districts.
- Districts track influence totals for every team and show the current controlling team.
- Districts also track exploration completion independently from team influence.
- Local territory event cards make the offline prototype feel like campus-wide competition.
- Profile now summarizes level, XP, Harbor Tokens, exploration progress, and exploration achievement placeholders.

## Debug Testing

Debug builds start in `Debug` location mode by default.

Use the developer panel to:

- Move the player north, south, east, or west in roughly 10-meter steps.
- Read the current simulated coordinates.
- Teleport directly to each quest marker.
- Switch between `Debug` and `Real GPS` modes.
- Reset the local test account, including quests, discoveries, exploration tiles, achievements, surveys, Harbor Tokens, cosmetics, team choice, and territory influence.

The debug movement panel is wrapped in `#if DEBUG` so it is excluded from non-debug builds.

## Architecture

The app uses a small MVVM structure:

- `Models`: quests, discoveries, categories, rarity, teams, districts, exploration tiles, fog reveal points, achievements, territory events, progress summaries, reward/unlock events, player progression, Harbor cosmetics/location.
- `Managers`: location, quest state, discovery state, exploration tiles, fog reveal visuals, achievements, currency, surveys, Harbor shop state, teams, territory influence, persistence.
- `ViewModels`: map-facing game state orchestration.
- `Views`: reusable game UI components, HUD, anchor menu, map fog layer, quest cards, discovery details/logs, exploration screens/feedback, team selection, command center, district cards, Harbor/shop screens, profile, reward screens.
- `Debug`: internal-only movement helpers and controls.

Quests, discoveries, exploration, achievements, surveys, currency, teams, territory influence, and Harbor shop state are intentionally separate systems so future seasonal events, team objectives, and campus-wide competitions can hook into each stream independently.

## Running

Open `CampusQuestBeta.xcodeproj` in Xcode and run the `CampusQuestBeta` scheme on an iOS simulator or device.

For simulator testing with real GPS mode, set a simulated location from Xcode after launch.
