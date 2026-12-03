# Playtest and acceptance

First invite 10–15 adult casual puzzle players to try levels 1–12. Observe without coaching after the tutorial. Record whether they can explain source → conveyor → bench, understand fixed arrows, place/rotate/remove pieces, and use Undo. Record difficulty, boredom, accidental taps, and whether they voluntarily start another level. Do not describe cognitive benefits as proven.

The full content is implemented so progression can be tested, but revise later levels based on this first observation round before launch. District two adds machine order; district three introduces separate deliveries. Highlight that a route can enter a machine from any adjacent cell and leaves along its fixed arrow.

Device acceptance:
- Complete every reference solution; also try alternate routes, loops, missing pieces, wrong benches, reversed machine order, and insufficient inventory.
- Verify each first completion pays 100 once, replay pays zero, daily pays once per UTC date, and the next level unlocks.
- Complete a rewarded video: the level total becomes 200 once; hint placement receives one credit; cosmetic preview lasts until app restart. Cancel, fail, repeat callbacks, or interrupt the app and confirm no duplicate reward.
- Buy each decoration and confirm its visible change and persistence. Retry with insufficient coins.
- Suspend or kill the app on the puzzle screen, relaunch, and inspect board and balance. A malformed primary save should fall back to the backup.
- Test 360px-equivalent phones, notches, gesture bars, long text, haptics off, sounds off, offline startup, and no ad fill. Essential puzzle controls should remain reachable.
- Confirm Firebase is absent, analytics controls are hidden, and only local debug diagnostics are emitted.
- Exercise banner/interstitial placement, caps, privacy changes and native callbacks using the full matrix in CLOSED-TEST.md.

Soft-launch targets are hypotheses: D1 ≥30%, D7 ≥10%, based on at least 300 players with matured observation windows. Inspect recruitment source and per-level abandonment. Low retention should trigger gameplay revision before raising ad frequency. Ad revenue = impressions / 1,000 × achieved eCPM. Do not assume paid acquisition is viable until observed lifetime value exceeds acquisition cost.
