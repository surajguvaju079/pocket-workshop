# Pocket Workshop

A portrait Godot 4.5 puzzle game: route materials, repair objects, and restore a small town. This is a separate project; Tiny Factory is untouched.

## Play

Import `project.godot` in Godot 4.5 and press F6 on `scenes/main.tscn`, or run:

```sh
godot4 --path /home/suraj/projects/games/pocket-workshop
```

Choose an arrow and tap empty cells to place conveyors. Tap an existing conveyor to rotate it. Erase, Undo, Reset, and retries are free. Source arrows and machine arrows are fixed. S = saw, P = polish. Follow the recipe at the top and deliver to the matching numbered bench. Press Run to animate the route.

60 authored layouts use 20 base route designs, mirrored processing challenges in district two, and paired deliveries in district three. There are three workshop themes, nine decorations, a daily replay after unlocking level 10, first-completion coins, and optional rewarded ads after the first five levels, light town/shop banners, and capped between-repair interstitials. All reference solutions are validated; alternate valid routes are accepted. The content still needs human difficulty testing.

The interface uses consistent vector icons, grouped cards and compact puzzle controls. Scrollbar tracks are hidden; longer screens still support vertical touch scrolling. Shop purchases and visibility changes keep your position in the collection.

Local progress uses an atomic JSON save and backup in Godot's `user://workshop.json`. No account or server is required. Ads and analytics are unavailable on desktop; buttons do not simulate successful ad views. Debug event logs stay on the device. Firebase is excluded from this closed-test build.

## Checks

```sh
godot4 --headless --path . --editor --import --quit
godot4 --headless --path . --script res://tests/suite.gd
```

Run these commands from this directory. The suite restores existing local save data after exercising the game. Use a disposable Godot user-data directory for CI. The capture script `tests/capture.gd` creates town, puzzle, and repair PNGs under `build/` with a graphical display. `tests/promo.gd` records three real gameplay hooks via Godot Movie Maker (see launch document).

## Android status

ShipThis is the cloud build path for the Android AAB; the Godot Android export preset is also configured for AAB. Google test ad IDs are intentional for development and closed testing. See [ShipThis AAB setup](docs/BUILD.md) and [Android integrations](docs/ANDROID.md). Production AdMob IDs will be configured after closed testing passes. The Firebase bridge source is provided but its AAR requires the owner's Firebase values. No signed AAB or device validation has been produced in this environment.

See [closed-test readiness](docs/CLOSED-TEST.md), [playtesting](docs/PLAYTEST.md) and [launch materials](docs/LAUNCH.md). Publishing and recruitment have not been performed.
