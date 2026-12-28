# Clash Royale Deck Optimizer

SwiftUI iOS app for player-specific Clash Royale deck analysis.

## Implemented
- Each player enters their own player tag; no personal tag is hardcoded.
- Secure backend proxy calls RoyaleAPI with a server-side token.
- Player profile, trophies, unlocked card names, levels and available elixir costs are loaded.
- Deck screen recommends an 8-card deck using unlocked cards, levels, role coverage and selected play style.
- Upgrade screen ranks cards with remaining level potential.
- Clash Royale-inspired dark arena, gold, blue and card-panel visual style.

## Current limitations
- Deck scoring is a transparent heuristic, not a verified live-meta model.
- Card-role classification is name-based and should be refined with verified card metadata.
- Meta rankings, matchup statistics, card evolution state, and deck win-rate evidence are not yet integrated.
- The API response depends on the configured RoyaleAPI proxy credential and upstream data availability.

## Backend
Deploy the `backend` directory on Railway. Keep `CLASH_ROYALE_API_KEY` or `SUPERCELL_API_TOKEN` as a private Railway variable. Never commit the token.

## Build
The iOS project uses XcodeGen (`project.yml`). On a Mac:
```sh
brew install xcodegen
xcodegen generate
xcodebuild -project ClashRoyaleDeckOptimizer.xcodeproj -scheme ClashRoyaleDeckOptimizer -destination 'generic/platform=iOS Simulator' build
```

GitHub Actions also builds the iOS Simulator target on pushes to `main`.
