# Pocket Workshop

A portrait Godot 4.5 puzzle game: route materials, repair objects, and restore a small town. This is a separate project; Tiny Factory is untouched.

## Play

Import `project.godot` in Godot 4.5 and press F6 on `scenes/main.tscn`, or run:

```sh
godot4 --path /home/suraj/projects/games/pocket-workshop
```

Choose an arrow and tap empty cells to place conveyors. Tap an existing conveyor to rotate it. Erase, Undo, Reset, and retries are free. Source arrows and machine arrows are fixed. S = saw, P = polish. Follow the recipe at the top and deliver to the matching numbered bench. Press Run to animate the route.

200 stages span ten workshop districts, with 100 new layouts after the original campaign. Precision Workshop, Bookbinders Alley, Clocktower Square, Market Lane and Glasshouse Gardens add longer routes, mixed recipes and three-material deliveries. Every stage has exactly one legal layout under its visible belt count, checkpoint, obstacle, recipe and entrance rules. The first 100 stage definitions are unchanged. Nine decorations, daily replays after repair 10, mastery stars, ten claimable milestones and a project gallery extend progression. Human difficulty testing remains necessary.

First-time players open directly into level 1 with a skippable, saved walkthrough: place, rotate, Undo, drag, Run, then learn hints on level 2. The normal 100-coin first-clear reward funds the optional 50-coin hint lesson. Every hint requires 50 earned game coins or one credit from a completed rewarded ad, including the first hint and the tutorial. Coins cannot be purchased with real money. An unavailable or cancelled ad grants nothing; completed ads add saved hint credits. Watching never spends the credit automatically: tap Hint when you want to use one.

Drag across neighboring cells to build a route with automatic turns. One Undo removes the entire stroke. Tap to place/rotate individual belts; tap fixed tiles to inspect them. T = tint, S = saw, P = polish. Place belts on numbered checks and visit them in order. In paired deliveries, a badge such as `1:2` means material 1, checkpoint 2. Every belt must be used in a delivery route. Blue machine edges mark required entrances; exit arrows stay fixed. The district picker opens a winding journey for each workshop: completed green nodes, a gold next stop, locked grey nodes, and mastery stars. Continuing after a repair returns to the next stop, with a short travel animation. The map header stays visible while the road scrolls.

Each district restores one shared object over 20 first-time stage completions: a chair, bicycle, street lamp, radio, fountain, worktable, bookcase, pendulum clock, bench, or glasshouse. The complete object stays visible as a faint outline while unfinished parts fill in. The first chair stage restores half a leg; later stages add the remaining legs, seat and backrest. Each new part briefly highlights gold, and the guide disappears when the project is complete. Reduced motion shows the final fill immediately. Replays and daily rewards do not add object parts. Earned mastery stars are solid gold; unearned stars remain outlines. Project progress is derived from existing completed-stage saves.

Mastery is optional: one star for a clear, two without hints, three on the first Run without hints in the current visit. Replays keep the highest personal best and never repeat the base completion reward. Milestones pay once when explicitly claimed. Existing saves keep their completed levels and balances; older saves keep every area that was already reachable, including stage 101 for a completed 100-stage save, without paying retroactive fees or replaying the tutorial. Opening an older board removes placements on newly blocked tiles and keeps its remaining pieces.

New saves cross an area gate after each set of 20 repairs. Opening the next workshop costs **300 game coins**, or qualifies with **30 mastery stars from the previous workshop**. Stars are not spent. The choice is explicit and saved once; insufficient funds, skipped areas and duplicate payments are rejected. Replays can improve mastery, so players can open a gate without watching ads or waiting for daily coins. Each 20-stage area earns 2,000 base coins before optional hint/decor spending. Nine coin gates cost 2,700 across the full campaign.

Kenney CC0 building, landscape and UI assets now appear in the town, journey map, area gates and mastery stars. They ship locally with original licenses and checksums; see [asset provenance](docs/ASSETS.md).

The interface uses consistent vector icons, grouped cards and a fixed bottom tray for labelled Undo, Reset, Hint and Run controls. The tray stays visible while recipes and the board can scroll. The fixed hint row always shows either the 50-coin price or the saved credit count, plus a separate ad button that retains “+1 hint” in every state: Watch ad, Ad loading or Ad unavailable. A native adaptive banner sits above gameplay with reserved space; the same banner moves to the bottom of the road map, town, Decorate, Projects, area gates, repair completion, milestones and settings, including for new players. Banner layout changes wait until an active drawing gesture ends. Scrollbar tracks are hidden; longer screens still support vertical touch scrolling. Card backgrounds and buttons pass swipe input to the scroll container, so dragging over artwork, headings or actions scrolls Decorate and Projects. A swipe cancels the button tap. Shop purchases and visibility changes keep your position in the collection.

Local progress uses an atomic JSON save and backup in Godot's `user://workshop.json`. No account or server is required. Ads and analytics are unavailable on desktop; buttons do not simulate successful ad views. Debug event logs stay on the device. Firebase is excluded from this closed-test build.

## Checks

```sh
python tools/validate_campaign.py
python -m unittest discover -s tests -p 'test_*.py'
godot4 --headless --path . --editor --import --quit
godot4 --headless --path . --script res://tests/suite.gd
```

Level rule fields: `exact_inventory` requires the full belt budget with every belt on a delivery route. `deliveries[].checkpoints` is an ordered list of placeable cells belonging to that material. Machine `entry_dir` is the travel direction into the tile (0 up, 1 right, 2 down, 3 left); the UI marks the corresponding entrance edge blue. `solution` supplies hints and reference tests; simulation uses the visible rules. The route counter assumes deterministic exits and separate numbered benches, so revisit its model before adding forks or switches.

Run these commands from this directory. The suite restores existing local save data after exercising the game. Use a disposable Godot user-data directory for CI. `tools/harden_campaign.py` adds visible constraints and rechecks uniqueness; `tools/expand_campaign.py` regenerates all 200 stages; `tools/extend_campaign.py` regenerates stages 101–200 while preserving the first 100. Both were verified byte for byte. Search limits fail validation rather than being treated as proof. See `docs/UNIQUE-ROUTES.json` for the per-stage proof summary. The capture script `tests/capture.gd` creates town, puzzle, and repair PNGs under `build/` with a graphical display. `tests/promo.gd` records three real gameplay hooks via Godot Movie Maker (see launch document).

## Advertising

All four formats use the owner’s live AdMob unit IDs. Rewarded video earns a hint credit or session decoration preview. After a first-time repair beyond level 5, an optional rewarded interstitial offer explains “watch to earn 100 extra coins” and provides Skip before showing the ad. Only its earned callback grants coins, once per repair. A 60-second full-screen cooldown limits this offer. Ordinary between-repair interstitials remain capped at three per session, three eligible clears, and three minutes between full-screen ads; a rewarded view on that completion suppresses them. Gameplay banners are top anchored, menu and completion banners bottom anchored, and all banners hide during full-screen ads. Consent is required before any native ad load. Desktop tests use fakes and never request live ads.

## Android status

ShipThis is configured for signed Android AAB builds. The current release source uses the owner's live AdMob app/unit IDs and hides test diagnostics; Firebase remains excluded. Build with `shipthis game ship --platform android --follow --skipPublish` to retain the AAB in ShipThis without downloading or publishing it. See [build setup](docs/BUILD.md) and [Android integrations](docs/ANDROID.md). Native ad/consent behavior and physical-device validation remain separate checks.

See [closed-test readiness](docs/CLOSED-TEST.md), [playtesting](docs/PLAYTEST.md) and [launch materials](docs/LAUNCH.md). Publishing and recruitment have not been performed.
