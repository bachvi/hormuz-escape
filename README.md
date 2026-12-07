# Hormuz Escape

Neutral top-down mobile arcade game: steer a merchant ship through the strait, dodging mines, missiles, drone boats, patrol ships and aircraft. No country is shown as enemy or ally.

- One-finger steering, 60–90 second runs, 7 stages, 4,200 m total
- 5 hazards, each dodged a different way, all telegraphed before they hit
- Near-miss combos, rescue pickups, cargo containers
- 4 ships to unlock and upgrade: fishing boat, container ship, oil tanker, LNG carrier
- Retention stack: true daily missions (primary), session goals (secondary), weekly mission + leaderboard, 7-day streak, season / battle-pass-lite

## Files

- `HORMUZ_ESCAPE_DESIGN.md` — full design reference (gameplay, hazards, stages, retention, ads, assets, prototype status)
- `docs/daily-vs-session-missions-research.md` — research: true daily missions vs session missions for retention and ad revenue on Google Play / App Store
- `assets/` — full pack of 12 game assets (PNG). See the design doc for the list and the note that the originals have a sea background and are not transparent-cut yet.

## Prototype

Playable mobile-first web prototype (artifact slug `hormuz-escape` in Muse). It is not in this repo yet — the prototype's source lives in the Muse artifact, not as local files.

Known prototype gap (2026-12-07): the panel says “Nhiệm vụ hôm nay” but the missions are actually session-based — no date, no localStorage, reloading resets progress. Completing all 3 does not lock play. Fix to true daily missions (localStorage keyed by local date, reset 00:00, rollover on open) or rename to “Nhiệm vụ phiên chơi”.

## Status

Design and assets finished 2026-12-07. Prototype playable. Daily-mission system decision pending: ship true daily missions as primary, session missions only as a secondary layer.
