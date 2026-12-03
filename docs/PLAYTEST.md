# Playtest and acceptance

First invite 10–15 adult casual puzzle players to try levels 1–12. Observe without coaching after the tutorial. Record whether they can explain source → conveyor → bench, understand fixed arrows, place/rotate/remove pieces, and use Undo. Record difficulty, boredom, accidental taps, and whether they voluntarily start another level. Do not describe cognitive benefits as proven.

The full content is implemented so progression can be tested, but revise later levels based on this first observation round before launch. District two adds machine order; district three introduces separate deliveries; district four introduces tint; district five combines different recipes across two routes. Test stages 61–65, 71–75, 81–85 and 96–100 with players who know the original mechanics. Highlight that a route can enter a machine from any adjacent cell and leaves along its fixed arrow.

The 40 new layouts are generated deterministically by `tools/expand_campaign.py`; the original 60 are preserved. Reference validity is not a measurement of perceived difficulty. Confirm that later routes feel tricky without relying on unclear controls. Allow alternate solutions.

Device acceptance:
- Complete every reference solution; also try alternate routes, loops, missing pieces, wrong benches, reversed machine order, and insufficient inventory.
- Confirm the shared object gains one part per first-time campaign completion, fills completely after 20 district stages, and stays unchanged on replay/daily. Check the first chair stage colors only half a leg, with a faint outline showing the remaining chair. The guide must disappear at 20 parts. New-part highlights must stop quickly; reduced motion must show a stable result immediately. Earned stars should be solid gold, unearned stars hollow.
- Verify each first completion pays 100 once, replay pays zero, daily pays once per UTC date, and the next level unlocks through stage 100.
- Test drag drawing with slow and fast swipes, reversing direction, releasing outside the board, cancellation, and tapping fixed tiles. A whole stroke must Undo at once. Over-budget strokes must leave the board unchanged.
- Check optional mastery: one star for a clear, two without hints, three for a first-Run unaided clear in a visit. Replay cannot lower the best; milestones can be claimed only once.
- Complete a rewarded video: the level total becomes 200 once; hint placement receives one credit; cosmetic preview lasts until app restart. Cancel, fail, repeat callbacks, or interrupt the app and confirm no duplicate reward.
- Buy each decoration and confirm its visible change and persistence. Retry with insufficient coins.
- Suspend or kill the app on the puzzle screen, relaunch, and inspect board and balance. A malformed primary save should fall back to the backup.
- Test 360px-equivalent phones, notches, gesture bars, long text, haptics off, sounds off, offline startup, and no ad fill. Essential puzzle controls should remain reachable.
- Confirm Firebase is absent, analytics controls are hidden, and only local debug diagnostics are emitted.
- Exercise banner/interstitial placement, caps, privacy changes and native callbacks using the full matrix in CLOSED-TEST.md.

Soft-launch targets are hypotheses: D1 ≥30%, D7 ≥10%, based on at least 300 players with matured observation windows. Inspect recruitment source and per-level abandonment. Low retention should trigger gameplay revision before raising ad frequency. Ad revenue = impressions / 1,000 × achieved eCPM. Do not assume paid acquisition is viable until observed lifetime value exceeds acquisition cost.
