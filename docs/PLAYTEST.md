# Playtest and acceptance

First invite 10–15 adult casual puzzle players to try levels 1–12. Observe without coaching after the tutorial. Record whether they can explain source → conveyor → bench, understand fixed arrows, place/rotate/remove pieces, and use Undo. Record difficulty, boredom, accidental taps, and whether they voluntarily start another level. Do not describe cognitive benefits as proven.

The full content is implemented so progression can be tested, but revise later levels based on this first observation round before launch. District two adds machine order; district three introduces separate deliveries; district four introduces tint; district five combines different recipes across two routes. Test stages 61–65, 71–75, 81–85 and 96–100 with players who know the original mechanics. Explain that an unmarked machine accepts any entry, while a blue edge requires entry from that side; exit arrows remain fixed. Numbered checkpoints are placeable belt tiles.

The 100 new layouts (101–200) are generated deterministically by `tools/extend_campaign.py`; all first 100 definitions remain unchanged. `tools/expand_campaign.py` regenerates the full campaign and `tools/harden_campaign.py` proves the visible constraints. Run `python tools/validate_campaign.py` after any content change. Reference validity is not a measurement of perceived difficulty. Confirm that later routes feel tricky without relying on unclear controls. The validator must prove a unique route layout. Players should be able to explain why alternatives fail using the visible checkpoint order, belt count, obstacles, recipes and machine entrances.

Device acceptance:
- Complete every reference solution; also try skipped/reversed/other-material checkpoints, incorrect blue-edge entries, loops, missing pieces, wrong benches, reversed machine order, and unused padding belts. The exact count must be met entirely by delivery routes.
- Confirm the shared object gains one part per first-time campaign completion, fills completely after 20 district stages, and stays unchanged on replay/daily. Check the first chair stage colors only half a leg, with a faint outline showing the remaining chair. The guide must disappear at 20 parts. New-part highlights must stop quickly; reduced motion must show a stable result immediately. Earned stars should be solid gold, unearned stars hollow.
- Verify each first completion pays 100 once, replay pays zero, daily pays once per UTC date, and the next level unlocks through stage 300.
- Test drag drawing with slow and fast swipes, reversing direction, releasing outside the board, cancellation, and tapping fixed tiles. A whole stroke must Undo at once. Over-budget strokes must leave the board unchanged.
- Check optional mastery: one star for a clear, two without hints, three for a first-Run unaided clear in a visit. Replay cannot lower the best; milestones can be claimed only once.
- Complete a rewarded video: the level total becomes 200 once; hint placement receives one credit; cosmetic preview lasts until app restart. Cancel, fail, repeat callbacks, or interrupt the app and confirm no duplicate reward.
- Buy each decoration and confirm its visible change and persistence. Retry with insufficient coins.
- Suspend or kill the app on the puzzle screen, relaunch, and inspect board and balance. A malformed primary save should fall back to the backup.
- Test 360px-equivalent phones, notches, gesture bars, long text, haptics off, sounds off, offline startup, and no ad fill. Essential puzzle controls should remain reachable.
- Confirm Firebase is absent, analytics controls are hidden, and only local debug diagnostics are emitted.
- Exercise banner/interstitial placement, caps, privacy changes and native callbacks using the full matrix in CLOSED-TEST.md.

Soft-launch targets are hypotheses: D1 ≥30%, D7 ≥10%, based on at least 300 players with matured observation windows. Inspect recruitment source and per-level abandonment. Low retention should trigger gameplay revision before raising ad frequency. Ad revenue = impressions / 1,000 × achieved eCPM. Do not assume paid acquisition is viable until observed lifetime value exceeds acquisition cost.

## 0.5.0 observations to collect

- Install fresh: confirm guided level 1 starts immediately, each real tap/Undo/drag advances the lesson, restart resumes, and Skip works without changing coins. The hint lesson on level 2 costs 50 of the ordinary 100 first-clear coins or an earned ad credit; offline players can skip it. No hint should ever appear without payment.
- Restore a 100-stage save: confirm stage 101 unlocks, balances/boards/records remain intact, and the first-run guide is not forced on an existing player.
- Test stages 101, 120, 121, 140, 141, 160, 161–165, 180, 181–185 and 196–200. Three deliveries start at 161. Check that recipes, lane numbers and checkpoints stay understandable.
- On 360×800 and 432×900 devices with notches and gesture navigation, verify gameplay and the Continue journey completion screen have no banner or blank banner space. Navigate from a menu with a loaded banner and test a late load/resize callback. Confirm all four bottom actions remain reachable and horizontal/vertical scroll tracks stay hidden.
- Test the rewarded interstitial explanation, Skip, earning, early dismissal, failure and process interruption using an enrolled AdMob test device. Verify +100 once, no ordinary interstitial immediately afterward, and no live-ad clicking during QA.
- Visit Projects after partial, full and final districts. Each of the fifteen objects should reveal 20 parts, with an unfinished outline and filled gold mastery stars.

## Hint and scrolling follow-up

During play, keep the hint price/credit count and the rewarded ad’s ready/loading/unavailable state visible without opening a dialog. Watch a completed test ad: the credit count must increase, the board must stay unchanged, and tapping Hint must spend exactly one credit without also spending coins. With no credits or 50 coins, the hint button stays disabled.

Swipe both ways in Decorate and Projects, starting on a card background, title, illustration and enabled button. Swiping must scroll without buying/hiding a decoration or navigating to a workshop. Confirm the last card can be reached, scrollbars stay hidden, and ordinary taps still work after a swipe. Desktop native touch emulation and raw touch event checks pass; repeat on an Android device.

## Journey and area gates — 0.6.0

- Start fresh and clear 20 repairs: the gate to Bicycle Lane must require 300 coins or 30 stars from The Woodshop. Test both choices, insufficient funds/stars, double taps, restart after paying, and trying to skip to a later region. Stars must stay intact after using the mastery route.
- Restore an older save with no area-unlock field: previously reachable workshops remain accessible, with coins, records and boards preserved. A 100-clear save must still reach stage 101.
- Continue after a repair: return to the road at the next unlocked node. Verify completed/locked/current states, stars, travel animation, reduced motion, node taps and swipe cancellation. The fixed map header must stay on screen.
- Inspect web artwork in town, road landmarks, gate cards and gold stars. Assets must load offline and preserve paid/ad-earned hints. All hint ad states must begin with “+1 hint”.

## Coloured tracks — 0.7.0

Try a fresh level 1 and stages 4, 26, 41 and 200. Green = material 1, red = 2, yellow = 3; source/bench letters and checkpoint labels remain visible. Draw pale tracks, release to commit, tap to turn an outlet, then Run and follow the darker flow. Check smooth corners, wrong turns, loops, unconnected pieces, hints and erasing. Fixed machine outlets must not turn with a preview gesture. Cancelled strokes must leave neither a preview nor stale drawing instructions.

Enable reduced motion: flow should fill immediately without a moving bead. Try stronger contrast and assess lane identification using the letters as well as colours. On a failed Run, inspect the darker stopped flow and the marked error, then edit the route and verify old flow/error marks clear. Scroll or leave the puzzle during an animation; it must not update a later page.

## Five letter pairs and simplified controls

Stages 1–180 retain their layouts. Stages 181–190 introduce four colour pairs and 191–200 five, with blocked tiles retained. Connect uppercase A–E to lowercase a–e. Every new layout has exactly one solution, and clues are added only when the independent solver needs them to prove uniqueness.

The only play buttons are Erase, Run, Hint and +1 hint ad. There are no direction, Undo or Reset controls. Check toggling Erase, tapping or swiping away segments, automatic drawing mode after the last segment is erased, and tapping a placed segment to rotate its outlet. Hint charges never refund when a revealed segment is erased. The first-time guide now teaches erasing and redrawing, including restart between those steps. Verify the complete board and all controls remain readable on a small phone.


## Larger-grid expansion — 0.7.0 source

Stages 201–240 use 7×7 boards; stages 241–300 use 8×8. All first 200 definitions remain unchanged. Test entry from a completed 200-stage save: the Riverside Works gate should require the existing 300 coins or 30 stars from Glasshouse Gardens, preserve balances/boards, and open stage 201 permanently after payment. Continue through all fifteen districts and confirm stage 300 ends the journey.

At 320×740, 360×800 and 432×900, check the fitted board, recipe letters, numbered checks, machine ports, pinned Erase/Run/Hint/ad controls and no reserved banner space. Pinch to enlarge, move with two fingers, then release one and both fingers: no tracks or hints should be placed. Draw and erase after zooming, including near clipped edges. Zoom out to the full board, rotate the phone window and resume a saved placement at row/column 7 or 8. Board and page scrollbars stay hidden.

Restore the canal footbridge, orchard cart, studio cabinet, clock kiosk and glass pavilion one part per first clear. Each has twenty parts and should finish at its area's twentieth stage. Check the new 250/300-clear and 450-star milestone rewards only pay once. Physical Android gesture feel, native ads and perceived difficulty still need device playtesting.
