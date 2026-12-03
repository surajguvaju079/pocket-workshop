# Validation record — 0.2.0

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
