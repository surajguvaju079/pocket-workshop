# Pocket Workshop

A portrait Godot 4.5 puzzle game: route materials, repair objects, and restore a small town. This is a separate project; Tiny Factory is untouched.

## Play

Import `project.godot` in Godot 4.5 and press F6 on `scenes/main.tscn`, or run:

```sh
godot4 --path /home/suraj/projects/games/pocket-workshop
```

Choose an arrow and tap empty cells to place conveyors. Tap an existing conveyor to rotate it. Erase, Undo, Reset, and retries are free. Source arrows and machine arrows are fixed. S = saw, P = polish. Follow the recipe at the top and deliver to the matching numbered bench. Press Run to animate the route.

100 stages span five workshop districts. Color Studio and Rooftop Gardens add tinting and mixed-recipe deliveries. All stages now use visible constraints that yield exactly one route layout: exact belt counts, ordered checkpoints from stage 4, and marked machine entrances from stage 26. Existing stage IDs and reference routes remain valid; checkpoints and a small number of targeted walls remove alternate solutions. Nine decorations, daily replays after unlocking level 10, first-completion coins, optional mastery stars and seven claimable milestones extend progression. Rewarded ads remain optional after the first five levels, alongside light town/shop banners and capped between-repair interstitials. All reference solutions are validated, and an independent counter proves exactly one legal layout per stage. Runtime acceptance evaluates the visible rules, without comparing player boards to reference solutions. New content still needs human difficulty testing.

Drag across neighboring cells to build a route with automatic turns. One Undo removes the entire stroke. Tap to place/rotate individual belts; tap fixed tiles to inspect them. T = tint, S = saw, P = polish. Place belts on numbered checks and visit them in order. In paired deliveries, a badge such as `1:2` means material 1, checkpoint 2. Every belt must be used in a delivery route. Blue machine edges mark required entrances; exit arrows stay fixed. The district picker keeps the stage map compact.

Each district restores one shared object over 20 first-time stage completions: a chair, bicycle, street lamp, radio, or fountain. The complete object stays visible as a faint outline while unfinished parts fill in. The first chair stage restores half a leg; later stages add the remaining legs, seat and backrest. Each new part briefly highlights gold, and the guide disappears when the project is complete. Reduced motion shows the final fill immediately. Replays and daily rewards do not add object parts. Earned mastery stars are solid gold; unearned stars remain outlines. Project progress is derived from existing completed-stage saves.

Mastery is optional: one star for a clear, two without hints, three on the first Run without hints in the current visit. Replays keep the highest personal best and never repeat the base completion reward. Milestones pay once when explicitly claimed. Existing saves keep their completed levels and balances; a 60-stage completion unlocks stage 61. Opening an older board removes placements on newly blocked tiles and keeps its remaining pieces.

The interface uses consistent vector icons, grouped cards and compact puzzle controls. Scrollbar tracks are hidden; longer screens still support vertical touch scrolling. Shop purchases and visibility changes keep your position in the collection.

Local progress uses an atomic JSON save and backup in Godot's `user://workshop.json`. No account or server is required. Ads and analytics are unavailable on desktop; buttons do not simulate successful ad views. Debug event logs stay on the device. Firebase is excluded from this closed-test build.

## Checks

```sh
python tools/validate_campaign.py
python -m unittest discover -s tests -p 'test_*.py'
godot4 --headless --path . --editor --import --quit
godot4 --headless --path . --script res://tests/suite.gd
```

Level rule fields: `exact_inventory` requires the full belt budget with every belt on a delivery route. `deliveries[].checkpoints` is an ordered list of placeable cells belonging to that material. Machine `entry_dir` is the travel direction into the tile (0 up, 1 right, 2 down, 3 left); the UI marks the corresponding entrance edge blue. `solution` supplies hints and reference tests; simulation uses the visible rules. The route counter assumes deterministic exits and separate numbered benches, so revisit its model before adding forks or switches.

Run these commands from this directory. The suite restores existing local save data after exercising the game. Use a disposable Godot user-data directory for CI. `tools/harden_campaign.py` adds visible constraints and rechecks uniqueness; `tools/expand_campaign.py` regenerates the expansion with the same hardening. Search limits fail validation rather than being treated as proof. See `docs/UNIQUE-ROUTES.json` for the per-stage proof summary. The capture script `tests/capture.gd` creates town, puzzle, and repair PNGs under `build/` with a graphical display. `tests/promo.gd` records three real gameplay hooks via Godot Movie Maker (see launch document).

## Android status

ShipThis is the cloud build path for the Android AAB; the Godot Android export preset is also configured for AAB. Google test ad IDs are intentional for development and closed testing. See [ShipThis AAB setup](docs/BUILD.md) and [Android integrations](docs/ANDROID.md). Production AdMob IDs will be configured after closed testing passes. The Firebase bridge source is provided but its AAR requires the owner's Firebase values. No signed AAB or device validation has been produced in this environment.

See [closed-test readiness](docs/CLOSED-TEST.md), [playtesting](docs/PLAYTEST.md) and [launch materials](docs/LAUNCH.md). Publishing and recruitment have not been performed.
