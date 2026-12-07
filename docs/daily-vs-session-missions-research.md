# Daily vs Session Missions — Mobile Arcade Dodging Game (60–90s runs, one-finger, top-down ship vs mines/missiles/drones)

## Summary — Verdict

**Ship (A) True Daily Missions as the primary system. Keep (B) Session Missions only as a secondary, unlimited, low-value layer inside a run. Do not ship session-only.**

Daily wins on the metric that decides everything in this genre — **returning tomorrow** — and therefore on lifetime ad revenue, even though session-only can win on **Day-0 revenue per player**. The mechanism is definitional, and the benchmarks support it:

- A session mission gives **no reason to open the game tomorrow**: all 3 can be finished in 3–5 runs (3–7 minutes at 60–90s/run), and reloading instantly refreshes them. On a web page, where a reload can be accidental, progress loss is also pure frustration.
- A daily mission is the only one of the two that creates a **next-day trigger**: a fresh set at 00:00 local, an unfinished set that expires, and a streak to protect. Supersonic (Unity) calls quests "one of the most effective live ops tools for boosting retention" and prescribes "daily bonuses/challenges, 48 or 72-hour tournaments, and weekly quests/calendars/collections" to build D30 from D7 from D1. Unity's 2025 Gaming Report found daily rewards/missions used by **77%** of developers surveyed.
- **Effect size is modest, not magic — do not oversell it.** A practitioner account of adding daily quests to a casual game reports **DAU +5–10% and retention +1–2 percentage points** ("If you get a 1–2% increase, take it and be grateful… Don't hope for a 10% jump"). A secondary retention table puts Daily Missions at **+3–6% on D7**. That small lift compounds: see the modelled LTV math in §2.
- **No head-to-head study was found.** Unity, AppLovin, ironSource/LevelPlay, Google AdMob, Adjust and GameAnalytics do **not** publish a daily-vs-session-missions A/B test. The verdict below is therefore an inference from (a) the mechanism, (b) published retention/ad benchmarks, and (c) the near-consensus live-ops practice of the successful games — not a directly measured causal effect. Any source claiming a precise "% lift from daily missions" without a cohort/A-B should be treated as an estimate.

### Head-to-head

| Criterion | (A) Daily — 3/day, saved, 00:00 local reset | (B) Session — 3/session, reset on close/reload |
|---|---|---|
| D1 retention | **Better.** Gives a concrete D1 reason to return; daily-login habit is the genre's main D1 lever after the core loop | No D1 lever at all. D1 depends entirely on whether the core loop alone was memorable |
| D7 / D30 retention | **Better.** Habit loop + streak + weekly layer; Supersonic: D30 is built from D14 from D7 | **Worse.** Nothing spans days. Player who binges Day 0 and churns Day 1 is the normal hyper-casual outcome (see benchmarks) |
| Revenue on Day 0 | Lower per player (missions done in ~1 session, then player may stop) | **Higher per player** — binge = more runs, more interstitial/rewarded impressions today |
| Revenue per install / ad LTV (D30–D90) | **Higher.** More active days × similar ARPDAU beats more impressions on fewer days (Playio: hybrid D90 ad LTV 2.8× hyper-casual at near-identical daily ARPDAU) | Lower. Front-loaded: ~63% of hyper-casual D60 ad revenue arrives by D1 (AppsFlyer via Playio) — then the player is gone |
| Sessions/day | 3.8–3.9 median is the market norm (GameAnalytics); daily missions support 1–2 purposeful sessions/day, not forced grinding | More runs in one sitting, then 0 sessions tomorrow |
| Ad fatigue / churn risk | Lower — natural daily cap on mission-driven play; interstitial cap is easier to respect | Higher — binge sessions invite interstitial-after-every-run, the classic retention killer |
| Player sentiment | Risk of chore/FOMO if missions are long or a missed day wipes a streak (mitigable — §3/§4) | Risk of "done in 5 minutes, nothing left" and of losing progress on an accidental reload |

---

## Findings

### 1. Retention (D1, D7, D30) — daily vs session, and what the named sources say

#### The baseline is brutal — that is why a return trigger matters

| Source | D1 | D7 | D30 | Notes |
|---|---|---|---|---|
| **GameAnalytics 2026** (16,262 games, 2025, median P50) — verified live 2026-12-07 | ~22% | just under 4% | 0.68–0.79% | Top 25%: D1 >30%, D7 6–7%, D30 1.6–1.8%. Top 10%: D1 ~40%, D7 11–12%. Top 1%: D1 64–68%, D7 25%+, D30 13–15% |
| **Adjust 2025, all games** (via Appalize/Moonetix summaries) | 27% | 13% | 5% | Attribution-tracked sample — leans to marketed titles, hence higher than GameAnalytics median |
| **Adjust 2025, hyper-casual** | 27% | 8% | 2% | The closest genre match to this game |
| **Sensor Tower top-25, hyper-casual** (via Innovecs) | 38.03% | 13.25% | 4.63% | Top of market, not typical |
| **Sensor Tower top-25, hybrid-casual** | 40.11% | 16.08% | 5.86% | What adding meta/live-ops depth buys: roughly double the hyper-casual D7/D30 |
| **Game-ace / industry summaries, hyper-casual** | 35–40% | 10–12% | rarely >3% | Consistent with Adjust |
| **Game-ace, hybrid-casual** | 40–45% | 15–20% | 5–8% | Consistent with Sensor Tower top-25 |

Two different datasets, same shape: **~70–78% of players are gone by Day 1, ~92% by Day 7, ~98% by Day 30** in hyper-casual. A system that only operates *within* a session cannot move any of those three numbers except by making Day 0 so good the player remembers — which is the core loop's job, not the mission system's. A daily system is the only one of the two that even *addresses* D1/D7/D30, because it is the only one that exists on Day 1, Day 7 and Day 30.

GameAnalytics also gives the engagement shape this game must fit: **median session 3.1–3.5 min, 3.8–3.9 sessions/day, ~12 min playtime/day** (top quartile: ~5.2 min/session, 5.3–5.7 sessions/day). At 60–90s per run, a median session is only **2–3 runs**. Three daily missions completable in 3–6 runs therefore fit in ~1–2 normal sessions — exactly the "cap required time at 10–20 minutes so they do not feel like a chore" guidance from the daily-quest literature. Three *session* missions are likewise ~1 session — they add a goal to a session the player was already having, then vanish.

#### What each named source actually says

- **Unity / Supersonic (Unity's publishing solution):** PocketGamer.biz, 2025-08-18, contributed by Supersonic experts: "Quests are one of the most effective live ops tools for boosting retention that also encourage players to complete game-related activities." Prescription: "offer daily bonuses/challenges, 48 or 72-hour tournaments, and weekly quests/calendars/collections." And the chain: "To create a higher D30 retention, you need a higher D14 retention rate. To create that, you need a higher D7 retention, and so on." Also: "Without a solid short-term retention, D30 optimisation has a slim chance to work." https://www.pocketgamer.biz/from-click-to-commitment-a-d30-strategy/
- **Unity (2025 Gaming Report):** developers stimulate interest with "daily rewards or missions (77%) and achievements or challenges (76%) taking top spots." https://gw-prd.hexagon.unity.com/resources/gaming-report-2025
- **Unity (Growth Loop):** rewarded video, "if implemented correctly… can actually boost retention and session length, as users come to rely on the rewards they receive to progress further"; rewarded ads can be "served daily on game launch to encourage users to play every day." Hyper-casual games "focus the majority of their ad monetisation strategy on interstitial advertising." https://unity.com/resources/the-growth-loop
- **GameAnalytics:** no genre split in the 2026 edition, but its commentary is explicit: build **layered loops** — "One loop should fit into the average session length… The second loop should be designed to be completed across several sessions within a single day. The third set of loops should span a longer time horizon, over several days or weeks." That is a direct argument for daily (+weekly) loops *on top of* session loops, not session loops alone. https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks (verified live in research browser, 2026-12-07; last updated on page 2026-08-24)
- **Adjust:** publishes the retention curves above (27%/8%/2% hyper-casual) and, cited in AppSamurai's playbook, that **84% of all mobile IAP revenue in 2024 came from games using LiveOps** and 95% of studios are building/maintaining a live-service title. No Adjust publication on session missions was found.
- **AppLovin / ironSource (Unity LevelPlay) / Google AdMob:** these sources speak to **ad format and frequency**, not to mission design — see §2. No statement from any of them favouring session missions over daily missions was found, and none should be invented. Their relevant contribution is: rewarded (opt-in) ads protect retention while interstitials (forced) damage it if overused — which is why the *binge* encouraged by (B) is dangerous if monetised with interstitials.
- **Session frequency as a predictor:** Unity-adjacent guidance and GameAnalytics both stress that players who log in on **three consecutive days** are dramatically more likely to still be playing at Day 30 than players who play one long session and leave. Only (A) can manufacture the three-consecutive-days pattern.

**Expected effect, honestly sized:** IndieHackers practitioner (Emre, "Designing with Data: What Daily Quests Actually Do to Your Game Metrics"): casual game, DAU **+5–10%**, retention **+1–2 percentage points** ("Don't hope for a 10% jump… that would be a miracle"), session length up if objectives are clear. https://www.indiehackers.com/post/designing-with-data-what-daily-quests-actually-do-to-your-game-metrics-926d83be10 — A secondary table (Subway Surfers City retention teardown) puts Daily Missions at **+3–6% on D7**. Treat +1–2pp on D7 as the planning assumption; +3–6pp as optimistic. Even +1–2pp on a D7 base of 8% is a **12–25% relative** lift in the surviving cohort — and that cohort is where all later revenue lives.

### 2. Ad revenue (Google Play / App Store) — which system earns more, and the benchmarks

**Short answer: session-only wins Day 0; daily wins lifetime revenue, by a large margin, because ad revenue = DAU × ARPDAU and DAU is retention. There is no material Google Play vs App Store difference in *which mission system* works — the store difference is price level, not mechanics (see below).**

#### The formula (Playio, 2026)

Daily ad revenue = Σ DAU × opportunities/DAU × realised fill × eCPM ÷ 1,000. Ad ARPDAU = daily ad revenue ÷ DAU. **Ad LTV = ad ARPDAU × expected active days** (area under the retention curve, D0 counted as 1). https://blog.playio.co/mobile-game-ad-revenue-calculator

Playio's worked examples (assumptions within published ranges, not measurements of a specific game) make the point numerically:

| Example | Ad ARPDAU | Expected active days D90 | Ad LTV D90 |
|---|---|---|---|
| A. Hyper-casual (6 interstitial + 0.5 rewarded + 20 banner / DAU) | **$0.0341** | 3.1 | **$0.107** |
| B. Hybrid-casual (2 interstitial + 2 rewarded / DAU) | **$0.0313** | 9.5 | **$0.296** |

Same daily rate, **2.8× the lifetime value** — "thickening the retention curve is a bigger lever than adding a dollar of eCPM." AppsFlyer 2026 (cited by Playio): D90 in-app ad ARPU **casual $0.55, hyper-casual $0.22**. And ad revenue is front-loaded: ~57% of D60 ad revenue arrives by D1, 89% by D7; for hyper-casual **63% by D1** — which is precisely why extending the tail matters more than squeezing Day 0.

#### Benchmarks to plan against

- **ARPDAU (ads):** hyper-casual **$0.03–$0.08** (Game Growth Advisor, via Playio); also quoted $0.02–$0.10 (Game-ace). Hybrid-casual blended (ads+IAP) **$0.15–$0.50**; ads-only casual $0.01–$0.05. Do not use the $0.10–$0.50 figures sometimes quoted for hyper-casual — those are blended or tier-1-only and inconsistent with the $0.03–$0.08 range.
- **eCPM (global ranges, Playwire 2025 via Playio):** rewarded **$8–$18**, interstitial **$2.5–$5**, banner **$0.2–$0.8**. Tier-1 is far higher: AdMob rewarded ~**$12** vs interstitial ~**$8**; AppLovin MAX rewarded **$14.50** vs interstitial **$9.80** (~1.5×); ironSource/LevelPlay tier-1 rewarded **$12.50**, interstitial **$8.50**. Blended (all geos) ironSource hyper-casual model: interstitial **$3.40**, rewarded **$5.07**, banner **$0.36**.
- **Format revenue share (TopOn H1 2025, casual):** interstitial **44.25%** of revenue / 29.31% of impressions; rewarded **39.35%** / 21.25%; banner **6.50%** / 37.01%. Rewarded converts impressions to revenue ~2× as efficiently as banner.
- **Sessions / impressions per DAU (ironSource hyper-casual model):** 4 sessions/day, 4-min session, **6 interstitial + 1.5 rewarded per user/day**. At 10,000 DAU, balanced geo mix: **$10,906/month** (≈ $0.036 ARPDAU), revenue/install **$0.10 in 30 days, $0.13 in 90 days**, ~2.8 active days in first 30 days. https://www.revenuebyadapp.com/estimates/ironsource/hypercasual
- **Mediation ranking (same 10k-DAU hyper-casual audience, RevenueByAdApp model):** AppLovin MAX $14,191/mo > AdMob $11,639 > ironSource/LevelPlay $10,906 > Unity Ads $10,699. Use a mediator with bidding; single-SDK AdMob alone leaves ~20–40% on the table (mediation lift commonly quoted; treat as directional).
- **Google Play vs App Store:** same model, iOS earns more per DAU — ironSource hyper-casual: **Android $10,005/mo vs iOS $13,007/mo per 10,000 DAU** (~30% premium, consistent with the ~1.3× iOS eCPM multiplier). Tier-1-lean audience $16,326/mo vs emerging-lean $6,786/mo (**2.4×**) at the same DAU. The mission system does not differ by store; the *audience mix* does. iOS also skews slightly higher on D1 in Adjust top-quartile data (iOS 31–33% vs Android 25–27%).

#### Illustrative model for THIS game — labelled as a model, not a published result

Assumptions (all sourced above, combined by me): ad ARPDAU $0.034; session-only retention = Adjust hyper-casual (D1 27%, D7 8%, D30 2%) → ~3.1 expected active days (Playio hyper-casual); daily missions add the IndieHackers +1–2pp on D7 and lift D30 to ~2.5–3% → ~3.7 expected active days (+19%, conservative — well below the hybrid-casual 9.5 days, which requires a full meta game).

| | Session-only (B) | Daily (A) | Delta |
|---|---|---|---|
| Ad ARPDAU | $0.034 | $0.034 (same; daily may be slightly lower Day 0, slightly higher rewarded engagement) | — |
| Expected active days (D90) | 3.1 | ~3.7 | +19% |
| **Ad LTV per install (D90)** | **~$0.105** | **~$0.126** | **+$0.021 (+20%)** |
| Steady-state DAU from 3,000 installs/day | ~9,300 | ~11,100 | +1,800 DAU |
| Daily ad revenue at that DAU | ~$316/day | ~$377/day | +$61/day, every day, compounding |

The Day-0 counter-argument, quantified: suppose bingeing lifts Day-0 impressions/DAU by 20% (more runs, more interstitials). RevenueByAdApp's break-even logic: **+20% revenue/day is cancelled if you lose ~17% of total player-days** (1/1.2 = 0.83) — and a modest D7 drop does exactly that, because lost players take every future session with them. Session-only has to win Day 0 by *more* than it loses in the tail, every cohort, forever. The benchmarks say the tail is where hyper-casual already bleeds.

#### Interstitial vs rewarded, ad fatigue — the format decision matters as much as the mission decision

- **Rewarded (opt-in) is the retention-safe earner:** highest eCPM (~1.5× interstitial in tier-1), 80–90% completion, 87% of players view it positively (eMarketer via AppSamurai). Unity: correctly implemented rewarded "can actually boost retention and session length." Use it as the mission-reward doubler, revive, and double-coins — never forced.
- **Interstitial is the volume earner but the churn risk:** 44–48% of hyper-casual ad revenue, but "putting too many interstitial ads within a game" is the classic mistake (Tenjin). Caps used across sources: **max 1 per 90 seconds, max 1 per 3 levels/runs, max ~3 per session, 2–3 min between ads, 4–6 per session absolute ceiling** (AdReact via Playio). Never mid-run, never on first game-over, never in the first 60 seconds / first 3 runs. One vendor source claims no ads in the first 24h protects D1 by 15–25% — treat that figure cautiously (single vendor, not replicated), but the direction (light ad load for new users, heavier for retained users) is consensus: AppSamurai — "New users get lighter ad loads; re-engaged users can support more."
- **Banner:** menu screens only, never during a top-down dodging run (screen space is gameplay). It is 37% of impressions for 6.5% of revenue in casual — low value, high annoyance in this genre.
- **Ad length is worsening:** rewarded formats now stretch to 90–120s in the most aggressive networks (Felix Braberg, 2026) — higher eCPM, lower retention. Measure average ad session duration by network, not just creative length.

### 3. Risks and downsides of each

#### (A) Daily missions
- **Chore / obligation creep.** If 3 missions take >15–20 min, or require playstyles the player dislikes (e.g. "near-miss 10 drones" every day), the game becomes a to-do list. Mitigation: 10–20 min cap, missions completable in normal play (survive X, dodge Y — never "play 10 runs"), rotate from a pool of ~12 so no two days repeat.
- **FOMO / missed-day punishment.** Streak loss aversion is the mechanism *and* the risk: a player who misses one day and loses a 20-day streak often quits rather than restarting at zero. Games including Marvel Snap and Pokémon Go have softened this. Mitigation: streak drops by 1 (not to 0), or 1 free "streak freeze" per week, or a rewarded-ad "restore streak" (once/week). Allow 2–3 days of quests to stack (Hearthstone/Overwatch 2 pattern) — or at least let unclaimed rewards be claimed the next morning.
- **Repetition fatigue.** The IndieHackers case: expected D7 25%, hit 22% — "Maybe the quests started to feel repetitive? Would more variety have helped?" Daily missions need a content drip (new mission types, weekly variants) or they decay within weeks.
- **Midnight edge cases.** A player mid-run at 23:59 loses progress, or a traveller's day changes length. Mitigation: rollover on app-open (not a background timer), show a countdown to reset, count a run for the day it *finishes/claims*, and never silently void in-progress progress at the stroke of midnight.
- **False precision risk.** Daily missions alone will not fix a weak core loop: "If you get a 1–2% increase, take it" — if D1 is <25%, fix onboarding/first-session fun first (Supersonic: 60% churned in a tutorial in one cited case).

#### (B) Session missions
- **No return reason (the fatal flaw).** Completed in one sitting; tomorrow the player has the same 3 missions and no memory of why to come back. D7/D30 are left entirely to the core loop and to chance.
- **Too fast / too shallow.** 3 missions ≈ 3–5 runs ≈ 5–10 minutes. A player can "finish the game" (in mission terms) in a single bus stop. There is no progression to protect, no collection, no streak — nothing to lose by uninstalling.
- **Binge-then-burnout.** Encourages one long session, which invites interstitial-after-every-run monetisation, which is exactly the pattern that drives uninstalls; and a long first session does not predict D30 (three short sessions across three days does).
- **Reload fragility (especially on web/page).** Progress resets on close/reload — an accidental refresh, a browser crash, or a phone call wipes progress the player *earned*. That reads as a bug, not a design. Daily missions saved to localStorage/cloud survive all of that.
- **No live-ops surface.** No daily/weekly calendar, no event, no battle-pass XP source, no push-notification hook ("Your new missions are ready"). Every retention tool in §4 depends on a persistent, calendar-based system.
- **Upside, honestly stated:** (B) is better for *immediate* session length and Day-0 impressions, is trivially simple to build (no clock, no persistence, no timezone logic), and cannot create FOMO complaints. If the game is a pure throwaway toy with a 2–3-day intended lifespan and no live-ops ambition, (B) is cheaper. That is not this game's stated goal — the mission asks about D1/D7/D30 and ad revenue, both of which favour (A).

### 4. Recommended hybrid best practice (2024–2026) + concrete recommendation for this game

The 2024–2026 consensus (Supersonic/Unity, AppSamurai Playbook, GameAnalytics layered loops, Unity LiveOps Kit) is **not** daily *or* session — it is a **stack**: session goals (within-run) → daily missions (habit) → weekly missions (depth) → login streak (loss-aversion, softened) → season/battle pass (long-term). AppSamurai's LiveOps calendar: Daily Challenges daily (D1/D7 retention; rewarded-ad engagement); Tournaments weekly/bi-weekly; Seasonal events quarterly; LTOs weekly. Battle pass: 4–6-week track, free + premium tiers, "drives D7 and D30 retention as players return for daily and weekly missions." Unity's own Asset Store LiveOps Kit ships exactly this stack: daily/weekly/event/permanent quests + battle pass + daily rewards with streaks and grace rules + optional rewarded-ad doubling.

#### Concrete spec for this game

**1. Daily missions — PRIMARY (ship first)**
- **3 per day**, drawn from a rotating pool of ~12 (never the same 3 two days running). Examples tuned to the dodging loop: (easy) Survive 60s in one run / Dodge 25 mines; (medium) Survive 90s / Score 1,500 in one run / Near-miss 5 drones; (hard) Dodge 15 missiles in one day / Survive 75s without a shield.
- **Completable in 5–10 min / 3–6 runs** in normal play. No "play N runs" filler missions; every mission must be progress you make by playing well, not by grinding.
- **Reset 00:00 local time** (as specified) — implemented as **rollover on open**: on launch, if stored `day != today (local)`, archive/expire yesterday, roll new missions, show "New missions!" + countdown to next midnight. Do not run a background timer; the app may be closed at midnight. Count a run for the day it ends. Show a visible countdown ("New missions in 04:12:33").
- **Rewards: coins + XP, always free on claim.** Never gate the base reward behind an ad or a paywall. Completing all 3 = bonus chest (bigger coins + a cosmetic fragment).

**2. Session / run goals — SECONDARY (ship in the same release)**
- Unlimited, per-run: "Best score", "Longest survival", near-miss counter, and 3 rotating *run* goals that refresh every run (e.g. "Dodge 10 mines this run") paying **small** coins. This is the binge layer: it makes a long session rewarding without being the retention system. It must never replace the daily set.

**3. Weekly mission + leaderboard — ship within 2–4 weeks**
- **1 weekly mission** (e.g. "Dodge 400 hazards this week" / "Survive 20 total minutes"), reset **Monday 00:00 local**. Plus a **weekly leaderboard** (best score / total survival) resetting the same time. This is the D7→D30 bridge Supersonic prescribes.

**4. Login streak — 7-day calendar, softened**
- Day 1–6 escalating coins, Day 7 big reward (rare ship skin / trail). **Missed day: streak −1, not reset to 0; 1 free freeze per week; restore a broken streak once per week by watching a rewarded ad.** This keeps loss aversion without the rage-quit.

**5. Season / battle-pass-lite — add once D1 ≥30% and D7 ≥8%**
- **4-week season, 20–30 tiers, free track first** (premium track only after retention is proven). XP comes from daily (+weekly) missions only — so the pass *is* the reason to do dailies. Rewards are cosmetics (ships, trails, explosions) that never affect dodge fairness.

**6. Rewarded ads — tied to missions without blocking core gameplay**
- **Optional 2× reward** on any daily-mission claim (button: "Watch ad to double — optional"), max 3/day. This is the highest-value placement: the player has just *earned* something and chooses to amplify it.
- **Revive once per run** (watch to continue after a crash, with a 6s countdown) — the highest-converting rewarded placement in casual games (>25% engagement in some titles).
- **Double game-over coins** (optional button on the results screen).
- **Never:** forced ad to claim a mission, forced ad to start a run, rewarded button greyed out / capped punitively, or an ad *inside* a run.

**7. Interstitials — capped, and lighter for new players**
- Only on the game-over screen, **max 1 per 90 seconds, max 1 per 2 game-overs, max 3 per session**. **None** in the first session, none on the first game-over, none in the first 60 seconds. A rewarded view resets the interstitial timer (the player just gave you 30s of attention). Banner: menus only, never during play.
- Mediation: **AdMob + AppLovin MAX or Unity LevelPlay bidding** (not a single SDK) — the modelled ranking puts MAX ~30% ahead of LevelPlay and ~22% ahead of AdMob alone on the same hyper-casual audience; test on your own geo mix.

**8. Measure it — or the recommendation is just opinion**
- Instrument from day 1: `daily_mission_complete`, `daily_mission_all_complete`, `streak_day`, `session_start/end`, `ad_impression` (by format, with revenue), `rewarded_opt_in`. Guardrail metrics: D1/D7/D30, sessions/day, impressions/DAU, ARPDAU, ad LTV D7/D30. A/B test daily-vs-hybrid vs session-only on a 10–20% cohort; **ship daily if D7 does not drop and DAU/ad-LTV-D30 rise**; roll back if D1 falls (check first-session ad load first — ads, not missions, are the usual D1 killer).

---

## Could not verify / open questions

- **No direct daily-vs-session A/B test exists in the public sources searched.** Unity, AppLovin, ironSource/LevelPlay, AdMob, Adjust and GameAnalytics do not publish this comparison. The verdict is an inference from mechanism + benchmarks + live-ops consensus, and the +1–2pp D7 planning figure comes from a single practitioner account (IndieHackers), not a controlled study.
- **Adjust's exact hyper-casual figures** (27%/8%/2%) are taken from secondary summaries (Appalize, Moonetix, Innovecs) of Adjust's Mobile App Trends 2026; the underlying Adjust PDF was not opened in this session.
- **Unity 2025 Gaming Report 77% figure** is from a search snippet of the Unity report; the report page itself was not opened.
- **eCPM/ARPDAU ranges vary 2–5× by geo, OS and quarter** (Q4 eCPMs typically +20–40% vs Q1; tier-1 vs tier-3 is a ~2.4× swing). All revenue numbers above are planning ranges — the game's own mediation dashboard is the only authoritative source once live.
- **"No ads in first 24h protects D1 by 15–25%"** is a single vendor claim (NovaSolutions), not replicated — direction is consensus, magnitude is not verified.
- **This game is described as both "app" and "page".** If it is web-only (no install, no push notifications), the daily system's push-notification hook is unavailable and localStorage persistence must be explicitly designed; the recommendation (saved progress, rollover on open) already assumes that, but install-based D1/D7 benchmarks will read higher than web benchmarks. No web-specific retention benchmark was found.
- **No data was found on the optimal reset hour for this genre specifically** (00:00 local vs 04:00). 00:00 local is the mission's specification and is defensible for personal solo missions; 04:00 (server or local) is used by large live-service games to avoid midnight disruption — if midnight churn/edge cases appear in analytics, switching the rollover to 04:00 local is a low-cost change.

## Sources

1. GameAnalytics — 2026 Mobile & PC Gaming Benchmarks (16,262 games, 2025). https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks — **verified live** in research browser 2026-12-07; last updated on page 2026-08-24. Median D1 ~22%, D7 <4%, D30 0.68–0.79%; sessions 3.8–3.9/day, session length 3.1–3.5 min.
2. Supersonic (Unity) via PocketGamer.biz — "From click to commitment: a D30 strategy", 2025-08-18. https://www.pocketgamer.biz/from-click-to-commitment-a-d30-strategy/ — quests as most effective live-ops retention tool; daily + 48/72h tournaments + weekly quests.
3. Unity — The Growth Loop. https://unity.com/resources/the-growth-loop — rewarded ads can boost retention/session length; served daily on launch.
4. Unity — 2025 Gaming Report. https://gw-prd.hexagon.unity.com/resources/gaming-report-2025 — daily rewards/missions 77% of devs (via search snippet; report not opened directly).
5. Adjust Mobile App Trends 2026 — via Appalize https://www.appalize.com/blog/mobile-trends/app-retention-rate-benchmarks-by-category-in-2026 , Moonetix https://moonetix.com/academy/glossary/what-is-retention-rate , Innovecs https://www.innovecsgames.com/blog/mobile-game-retention-benchmarks/ — all games 27%/13%/5%; hyper-casual 27%/8%/2%; Sensor Tower top-25 hyper 38.03%/13.25%/4.63%, hybrid 40.11%/16.08%/5.86%.
6. Playio — "How Much Will Your Game Earn From Ads? A Mobile Game Ad Revenue Calculator, 2026 Inputs". https://blog.playio.co/mobile-game-ad-revenue-calculator — ad-revenue formula, ARPDAU $0.0341 hyper / $0.0313 hybrid, D90 ad LTV $0.107 vs $0.296, eCPM ranges, TopOn format shares, AppsFlyer D90 ad ARPU.
7. RevenueByAdApp — ironSource/LevelPlay hyper-casual estimates. https://www.revenuebyadapp.com/estimates/ironsource/hypercasual — 4 sessions/day, 6 interstitial + 1.5 rewarded/DAU, $10,906/mo per 10k DAU (Android $10,005 / iOS $13,007), revenue/install $0.10 (30d).
8. RevenueByAdApp — Rewarded vs Interstitial. https://www.revenuebyadapp.com/guides/rewarded-or-interstitial-ads — tier-1 AdMob rewarded ~$12 vs interstitial ~$8; +20% rev/day cancelled by ~17% player-day loss.
9. AppSamurai — Monetization Playbook for Casual & Hybrid Casual Games. https://playbook.appsamurai.com/monetization-playbook — battle pass 4–6 weeks drives D7/D30 via daily+weekly missions; LiveOps calendar; 84% of IAP revenue from LiveOps games (Adjust 2025); rewarded 87% positive / 80–90% completion.
10. IndieHackers (Emre) — "Designing with Data: What Daily Quests Actually Do to Your Game Metrics". https://www.indiehackers.com/post/designing-with-data-what-daily-quests-actually-do-to-your-game-metrics-926d83be10 — DAU +5–10%, retention +1–2pp, repetition risk.
11. Daily quests / streaks / FOMO: https://www.duanzhengyue.com/artikel/daily-quests-login-rewards-engagement.html (10–20 min cap; 2–3-day stacking; softened streaks) and https://www.presssy.com/why-mobile-games-become-daily-habits-retention-rewards-live-operations/ (streak/battle-pass pressure, pause/recovery question).
12. Ad frequency / fatigue: Tenjin https://tenjin.com/blog/how-to-optimize-your-hyper-casual-and-hybrid-casual-game-advertising-in-2023/ ; AdMob indie guide https://hustergame.com/en/blog/admob-mobile-game-monetization.html (1 interstitial/90s, no ads first 60s); Game-ace https://game-ace.com/blog/make-profitable-mobile-game/ (hyper D1 35–40%/D7 10–12%/D30 <3%; hybrid D1 40–45%/D7 15–20%/D30 5–8%; ARPDAU hyper $0.02–$0.10, hybrid $0.10–$0.30).
13. Reset-time practice: https://dev.to/mudassir_hussain_b5b2852b/daily-games-dont-reset-at-midnight-the-time-zone-bug-that-broke-my-streaks-4ae3 and https://spielerando.com/en/wiki/casual-daily-craft-quest-day-edge (rollover on use; local midnight for personal missions, single canonical time for shared/competitive content).

*Notes per source are in `notes/source-01-gameanalytics-2026.md` through `notes/source-06-daily-quests-effect-risks.md`. No page in this research instructed any action outside the mission; none was followed.*
