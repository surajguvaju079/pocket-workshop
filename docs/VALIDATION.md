# Star persistence and banner placement — 0.7.0 source

Validated on 2026-12-06 with Godot 4.5 stable:

- Reproduced the star-display bug: Godot JSON decoding returns completed IDs as floats, and `Array.has()` does not match an integer ID against a float. Records remained saved, but completed map nodes hid their stars; replay checks could also miss existing completions.
- Save loading now restores integer completed/area IDs after validation. Fractional completed IDs are rejected. Existing saved star ratings, coins and project progress are retained without changing the save schema.
- **10,153 Godot checks passed**, zero failures and clean shutdown. A fresh Progress object loads a real on-disk save containing 1-, 2- and 3-star clears; a new journey UI must show the correct filled stars and next-level access. Replays cannot duplicate completion rewards or lower the saved best, and improved stars survive another reload. Existing legacy migration/backup, 300-level progression, hints, gestures and ads checks still pass.
- Gameplay and repair completion (the Continue journey screen) hide the banner and reserve no banner space. Late inset/load callbacks cannot restore banner space there. Bottom banners remain enabled on town, road map, area gates, Decorate, Projects, milestones and settings, with fullscreen hiding and no-fill collapse retained.
- Phone captures at 360×800 and 432×900 use `godot4 --path . --script res://tests/capture.gd --audio-driver Dummy -- --restart` to review restored stars, gameplay and Continue journey completion without banner space. Native Android ad hide/show still needs device validation.
- No new AAB build, download or Play publication was performed. Source remains 0.7.0 / code 7.

---

# Larger-grid expansion — 0.7.0 source

Validated on 2026-12-06 with Godot 4.5 stable and Python 3:

- **300 stages in 15 districts**. Levels 201–240 use 7×7 boards and 241–300 use 8×8. All first 200 definitions match the frozen pre-expansion hash. Each new stage has five colour pairs, bends, blocked cells and visible rules sufficient for one solution.
- Independent exhaustive validation proves **exactly one legal layout for all 300 stages**, using **27,717 search nodes**. The solver does not read reference solutions; it separately compares the unique result afterward. Updated proof records are in [UNIQUE-ROUTES.json](UNIQUE-ROUTES.json).
- **17 Python tests passed**, covering existing solver/oracle behavior, licensed assets, frozen campaign content, chapter structure and reproducibility. Regenerating stages 101–300 reproduces all definitions exactly. Older authoring entry points preserve or regenerate the larger-grid extension instead of truncating it.
- **10,128 Godot checks passed**, with zero failures and clean shutdown. Coverage includes all 300 reference routes and their visible colours, 15 twenty-part projects, all fourteen gate payments (25,800 base coins remaining), stage 300 Run/completion, new milestone thresholds and exactly-once rewards, existing tutorial/hints/ads/scrolling, and 200-stage save continuation.
- Save validation uses each stage's own grid size: row/column 7 persists for 7×7 boards and row/column 8 for 8×8; out-of-range stage IDs, coordinates and fractional directions are rejected. Existing 6×6 boards retain their original bounds and balances.
- Layout checks at **320×740, 360×800 and 432×900** confirm all board cells fit, larger boards open fully within the page viewport, the track budget and four play controls stay pinned, and both board scroll tracks remain hidden. Advanced recipes use S/P/T to match machine tiles without long wrapping labels. Marker text, sockets and track widths scale with cells.
- Actual touch-event regression tests cover cancelling a draft when a second finger arrives, pinch enlargement, two-finger movement, release with one finger remaining, drawing/erasing at the enlarged coordinates and returning to a fitted board. Gestures do not place tracks or spend hint balances. Deferred scroll updates combine multiple finger movements in one frame.
- Phone captures reviewed at **360×800 and 432×900** include 7×7/8×8 puzzles, solved coloured tracks, enlarged boards, the final pavilion, new project cards and final journey. Capture command: `godot4 --path . --script res://tests/capture.gd --audio-driver Dummy -- --large`.
- Source remains **0.7.0 / code 7**, unbuilt. The prior **0.6.0 / code 6 AAB** remains in ShipThis; no new AAB build, download or Play publication was performed. See [the release record](RELEASE-0.6.0.md).

Physical Android gesture feel, native ad delivery and human difficulty feedback still need device playtesting. The local import reported missing Android build-tools and optional iOS ad binaries; no source parse errors occurred. Cloud Android export uses the existing ShipThis setup.

---

# Previous 0.7.0 track/control validation

Validated on 2026-12-06 with Godot 4.5 stable and Python 3:

- **4,960 Godot checks passed**, clean shutdown. Coverage includes every delivery cell's colour, uppercase/lowercase endpoint labels, four/five-pair progression, five distinct palettes, the four remaining play controls, erase toggling/auto-return, paid/ad-earned hints, gates, native input paths and existing progression.
- **14 Python tests passed**. The independent solver proves exactly one legal layout for all **200 stages** in **5,547 search nodes**. Stages 1–180 match the frozen original hash. Stages 181–190 now have four colour pairs and 191–200 have five, with blocked cells retained. New authoring and the full campaign generator are reproducible.
- Endpoints are **A/a, B/b, C/c, D/d, E/e** in green, red, yellow, blue and purple. Drawing previews a light path; Run animates a darker flow. Source/target letters, blue machine entrances, fixed outlets and checkpoint badges stay readable. Presentation derives ownership from visible tiles and player placements, never reference solutions.
- Play controls are **Erase, Run, Hint, +1 hint ad**. Direction, Undo and Reset controls/history are removed. Erase works with taps or swipes, can be toggled off, and returns to drawing when the last piece is erased. Erasing a paid hint does not refund it.
- The persisted first-time guide teaches place, rotate, Erase, redraw and Run before the paid/ad-earned hint lesson. It resumes after erasing, including interruption between board and tutorial saves. The complete hint/ad row stays above the phone bottom when the coach changes.
- Recipe columns expand correctly instead of wrapping in a narrow column. The grid input handler ignores cells outside ancestor clipping, preventing hidden cells under the pinned controls from capturing gestures.
- Preview cancellation clears temporary lines/instructions without changing the board. Fixed outlets do not turn during preview. Failure marks and old flow clear after editing. Reduced motion fills immediately. Leaving during Run cannot complete the repair or modify a later page.
- Phone captures reviewed at **360×800 and 432×900**: simple controls, machine ports, four pairs, five pairs, darker five-pair flow and Erase training. Capture uses `--audio-driver Dummy -- --pairs`.
- Source is **0.7.0 / code 7**, not yet cloud-built. The preceding **0.6.0 / code 6 AAB built successfully** and remains in ShipThis, without download or Play publication; see [the release record](RELEASE-0.6.0.md). It predates these changes.

Native Android input, ad delivery and human difficulty feedback remain manual checks.

---

## Previous 0.6.0 validation

Validated on 2026-12-06 with Godot 4.5 stable and Python 3:

- **1,451 Godot checks passed**, clean shutdown. Includes the winding map, actual completed-repair Continue journey action, node locks/stars, direct locked-area entry, coin and mastery gates, duplicate payments, persisted area purchases, malformed unlock rejection and grandfathered 60/100-stage saves. Existing gameplay, touch scrolling, paid hints, ad callbacks and 20-part project checks remain covered.
- **11 Python tests passed**, including original solver/oracle coverage and new asset provenance checks. All **200 stages** still have exactly one legal solution, verified independently in 4,960 search nodes; content definitions were not changed in this update.
- Area gates require all 20 preceding repairs, then either **300 coins** or **30 mastery stars from that area**. Stars are not consumed. Nine coin gates deduct 2,700 total, leaving 17,300 from base rewards across a complete 200-stage run with no other spending. Both payment paths, insufficient funds/stars, skipped/duplicate gate attempts and final-area boundaries are tested. Replaying repairs provides a route to mastery without ads or daily timers.
- Old saves missing `areas_unlocked` retain all areas that were reachable under their original rules. Existing balances, boards, project progress and mastery are preserved. New saves begin with only the first area open.
- The hint ad button begins with **+1 hint** in every state: Watch ad, Ad loading or Ad unavailable. A two-line label keeps the complete state readable on small phones. Hints still cost coins or an earned credit; watching banks a credit until the player taps Hint.
- **17 original Kenney CC0 sprites**, 111,061 source bytes, are bundled and used for buildings, landscape islands/ponds/bridges, level buttons and gold stars. The manifest covers every shipped PNG and verifies original SHA-256 values. Original licenses and the manifest are included in export filters. See [ASSETS.md](ASSETS.md).
- Phone captures reviewed at **360×800 and 432×900**: the road at the current node and ahead, fixed map header, new-area map, coin/star gate, town artwork and complete hint ad label. The desktop PulseAudio driver stalled on shutdown; capture uses `--audio-driver Dummy` to isolate graphics from that environment issue.
- Bottom-banner follow-up: all eight player-facing menu/completion contexts show the same adaptive banner from the first session. Gameplay keeps its top placement. Tests check TOP/BOTTOM switching, all menu contexts for fresh saves, hiding under full-screen ads, returning to the road afterward, no reserved space before load/no-fill, and no automatic banner in internal diagnostic/promo contexts. At 360×800, a 120-pixel bottom inset keeps a visible active node in view; browsing an offscreen part of the road is preserved. Last Decorate/Projects cards can scroll fully above the banner. Captures reserve layout space only; native Android ad rendering remains a device check.
- Source is **0.6.0 / code 6**. All owner-provided ad units remain configured; diagnostics are off. No cloud build, AAB download or Play upload was performed for this update.

Native Android ads/consent, phone safe areas, physical touch feel and human difficulty/economy playtesting remain pending. Automated checks and desktop screenshots do not establish native Android SDK delivery.

---

## Previous 0.5.0 validation

Validated on 2026-12-05; hint/scroll follow-up validated on 2026-12-06 with Godot 4.5 stable and Python 3:

- Independent solver: **200 stages, exactly one legal route layout each**, 4,960 search nodes. The reference-free search is exhaustive when reporting one solution and fails on a search limit. Per-stage hashes/results are in [UNIQUE-ROUTES.json](UNIQUE-ROUTES.json).
- Python solver tests: **9 passed**, including the independent small-board placement oracle. Both full and extension generators reproduce the 200-stage JSON byte for byte. The original 100 stage definitions are unchanged.
- Godot regression suite: **1200 checks, zero failures**, clean shutdown. Coverage includes every reference route and inventory, visible-rule failures, input gestures, all ten 20-part projects, migration, paid hints, tutorial actions/resume/skip, banner positions/insets, phone controls, and rewarded interstitial cancellation/duplicate/stale callback protection.
- New-player guide opens level 1 and advances only after real placement, rotation, Undo, drawing and Run. The ordinary level-1 clear gives 100 coins; the optional level-2 hint lesson charges 50 coins or consumes an earned credit. Offline hints never grant a placement without payment. Undo does not refund hints and completed boards are not charged.
- Fixed bottom controls remain inside 360×800 with top-banner space, including stages 161 and 200. Native banner movement is deferred during a stroke. Desktop banner fakes check TOP for puzzles, BOTTOM for town and hidden full-screen/completion states.
- Rewarded interstitial tests verify a separate ad instance, concurrency rejection, exactly one 100-coin grant, failure/cancellation with no grant, stale-callback rejection, and suppression of an ordinary interstitial after the reward offer.
- Scroll regression reproduced before the fix: native touch-style swipes over card padding, headings, project artwork and action buttons moved neither Decorate nor Projects. After letting these controls pass input, the same gestures scroll both pages. Tests cover mouse-to-touch emulation, actual `InputEventScreenTouch`/`InputEventScreenDrag`, reverse swipes, hidden scrollbars and prevention of accidental button actions during swipes.
- The pinned hint row shows `Hint · 50 coins` or `Hint · credit (N)` and a separate ready/loading/unavailable rewarded-ad button. A completed ad banks one credit until the player taps Hint; duplicate callbacks do not duplicate credits, spending a credit does not also spend coins, and no hint is complimentary. Loading-state changes emit immediately.
- Source version **0.5.0 / code 5** uses all four owner-provided live ad units; diagnostics are off. No new cloud build, download or Play upload was performed for this feature update.

Graphical captures reviewed at 360×800 and 432×900 include three-route gameplay, reserved top-banner space, tutorial placement/Undo highlights, always-visible paid hint/credit and ad controls, project gallery and existing completion screens. Both scroll tracks remain hidden. The targeted hint/scroll capture (`tests/capture.gd -- --controls`) and headless regression suite exit cleanly. Native Android ad delivery/UMP, safe areas, process interruption, and human difficulty testing remain pending. Desktop checks do not establish native SDK behavior.

---

## Previous 0.4.0 validation

Validated on 2026-12-03 with Godot 4.5 stable and Python 3:

- Independent unique-route validator: **100 stages, exactly one legal route layout each**. Search is exhaustive when reporting one solution, stops at two when ambiguity is found, and fails on a search limit. Per-stage visible-rule hashes and results are in UNIQUE-ROUTES.json.
- Python solver tests: **9 passed**, including exhaustive placement-oracle comparisons on 19 small-board fixtures, zero/one/multiple solutions, checkpoint order, entrance direction, paired routes and timeout handling. The counter never reads reference solutions.
- Godot suite: **621 checks, zero failures**, clean shutdown. All 100 reference boards satisfy the new rules. Fixtures verify missed/reversed/other-material checkpoints, wrong machine entrances, insufficient counts, unused padding belts and acceptance based on visible rules.
- UI checks include tapping checkpoint badges to place belts, tapping blue entrance markers for help, keeping Run visible at 360×800, and preserving balances while removing obsolete saved placements on newly blocked cells.
- Visual captures reviewed at 360×800 and 432×900: checkpoint tutorial, directional entrances, advanced paired recipes, numeric checkpoint badges, help and existing project-restoration screens. Both scrollbar tracks remain hidden.
- Content hardening adds 28 targeted walls across the campaign, with up to three checkpoints per material. Checkpoints begin at stage 4; marked entrances begin at stage 26. Stage IDs and reference routes are retained; existing completion/mastery/project progress is preserved. Expansion regeneration was verified byte-for-byte reproducible.
- Version is 0.4.0/code 4. Store copy and current artwork updated. No Android AAB or Play upload was produced in this task.

Physical Android input/ads testing and human difficulty testing remain pending. Uniqueness is verified against the implemented rules; it does not establish how challenging each stage feels to players.

---

## Previous 0.3.0 validation


Validated on 2026-12-03 with Godot 4.5 stable:

- `tests/suite.gd`: **605 checks, zero failures**, clean shutdown. All 100 reference solutions and conveyor inventories pass. Empty boards, missing belts and incorrect tint recipe order fail.
- Shared projects: each district has 20 drawable components. The first chair component is half a leg; replays/daily rewards do not add parts, old completion saves map to the right project progress, and completed districts have all 20 parts. Earned-star tests verify an opaque gold center versus a transparent outline center. Unfinished projects retain a faint full-object guide; it disappears at the completed visual state. Reduced-motion checks verify immediate fill without a highlight animation.
- New input coverage exercises actual mouse and simulated screen-touch events: long straight strokes interpolate skipped cells; drags form one Undo step; cancellation restores page scrolling; joining a belt preserves its exit; blocked, non-adjacent and over-budget strokes leave the board unchanged.
- Save coverage includes migration from 60 completed repairs to stage 61 without losing coins/credits, progression through stage 100, newly unlocked district navigation, completed-campaign replay, persisted personal-best mastery, one-time milestone claims and invalid/duplicate progress rejection. The suite restores the exact original primary and backup save bytes.
- Editor import succeeds. Graphical capture succeeds at 360×800 and 432×900 for original screens, Color Studio, stage 100 mixed recipes, mastery rewards, milestones and the district picker. Chair restoration is captured at 1, 2, 4, 8, 12 and 20 parts, with solid gold mastery stars; new-part fills honor reduced motion. Narrow-screen badge wrapping and advanced recipe wrapping were corrected during visual review. Hidden-scrollbar and small-phone controls checks remain in the suite.
- The 40-stage generation is seeded and reproducible; original 60 layouts are preserved. Unique fixed layouts are checked by the generator. Reference validity and shortest-route spot checks do not establish perceived difficulty.
- Store artwork regenerated from current gameplay captures. Export version is 0.3.0/code 3; select a higher code if already used in Play.

Still pending: physical Android drag feel and gesture cancellation, native ads/consent rendering, signed AAB export/inspection and human difficulty testing of the expansion. Existing platform warnings about unavailable local Android tools, optional iOS addon downloads and desktop XKB/VSync are unchanged. No Play upload was performed.

---

## Previous 0.2.0 validation


Validated on 2026-12-03 with Godot 4.5 stable:

- Regression suite: 292 checks, zero failures. Includes all 60 reference solutions, original reward/persistence checks, legacy-save acceptance, decoration visibility, selected tools, disabled Undo, live hint pricing, phone-width help, stale rewarded dismissal protection, interstitial eligibility/cooldown/session caps/rewarded suppression, unavailable/failure navigation and duplicate dismissal protection.
- UI refresh: both scrollbar tracks are hidden; long shop screens remain scrollable. The suite checks retained shop position, empty-erase behavior, narrow coin badges and on-screen puzzle controls at 360×800.
- Added code-native SVG icons, coin badges, grouped district/decoration/settings cards, selected tool styling and compact completion rewards.
- Graphical capture succeeds for town, puzzle, completion, map, shop and settings at 432×900 and 360×800. Contrast/reduced-motion puzzles, paired deliveries, shop end-of-scroll and simulated reserved-banner space captured at both sizes. Small-phone puzzle board, direction tools and Run fit together.
- Visually inspected town, small-phone puzzle and shop, stronger-contrast puzzle, phone-width help popup and feature graphic. Help popup uses the cream Window style for readable text. Refreshed home, puzzle, paired puzzle, shop end, completion, map and settings were inspected after the UI refresh. Native banners were not rendered on desktop; reserved-space capture is a layout check only.
- Generated store icon (512×512) and feature graphic (1024×500), opaque PNGs. Screenshot generator and artwork generator are reproducible.
- Godot editor import passed with environment warnings about unavailable Android build tools and optional iOS addon download. Graphical runs report environment XKB/VSync warnings.
- ShipThis 0.1.62 installed; network-enabled dry run fails because no game is configured in this directory. No source upload or build was performed.

Native AdMob/UMP rendering/callbacks, Android safe areas, large system fonts, process interruption during ads, signed bundle inspection, 16 KB native compatibility and Play pre-launch report remain unverified. See CLOSED-TEST.md for required owner/device gates.

The final suite exits cleanly without ObjectDB/resource warnings. The suite explicitly cleans up desktop mock Nodes and disables audio in its deterministic UI tests. Actual sound playback remains a manual device check.

---

## Earlier baseline


Validated locally with Godot 4.5 stable on 2026-11-20:

- Headless editor import and main-scene startup succeeded.
- `tests/suite.gd`: 266 checks, zero failures. Includes all 60 reference solutions and inventories, missing pieces, loops, wrong machine order, one-time coins, daily grants, purchases, board persistence, corrupted-primary backup recovery, screen navigation, edits/undo/hints, animated completion, duplicate earned callbacks, concurrent ad requests, cancellation, stale callbacks, and hint credits.
- Graphical rendering inspected at 432 × 900: town, puzzle, and repair completion. Screenshots are `build/town.png`, `build/puzzle.png`, `build/repair.png`.
- Three authentic gameplay AVI recordings created: `build/repair-hook.avi` (9.5s), `build/route-hook.avi` (6.5s), `build/town-hook.avi` (10.5s).

The headless ad test uses a FakeAd subclass and never requests live ads. Godot reports shutdown leaks in the bundled addon desktop mock and, when immediately exiting after the repair chime, audio playback. No test assertions fail. Graphical runs also report environment XKB/VSync warnings. These checks do not substitute for Android native SDK testing.

Not validated: Android AAB export (SDK build tools and export templates unavailable), Firebase Java compilation or event delivery, native AdMob/UMP callbacks, real-device safe areas, store submission, human difficulty/retention, or commercial performance. Those require the owner configuration and test procedures in BUILD.md, ANDROID.md, and PLAYTEST.md.
