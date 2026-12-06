# Android integrations — 0.6.0 release configuration

Follow [closed-test handoff](CLOSED-TEST.md) and [ShipThis build steps](BUILD.md).

The bundled Poing AdMob addon supplies rewarded, adaptive banner, interstitial and rewarded interstitial APIs. The Android app ID and all four unit IDs in `project.godot` are the owner's live values for the requested release build. See [Google test ads](https://developers.google.com/admob/android/test-ads).

UMP refreshes at startup and ads initialize only for obtained/not-required consent. The wrapper does not expose `canRequestAds`; this conservative gate must be tested on Android. Settings exposes advertising privacy choices when required. Changing privacy invalidates loaded ads and pending load generations. Network/no-fill errors never block puzzles.

Rewarded video placements remain optional: one hint credit or temporary flower preview. Each hint costs 50 in-game coins or one ad-earned credit; there are no complimentary hints. The fixed hint row always shows the price or saved credit count and the rewarded ad’s ready/loading/unavailable state. An earned ad credit is banked until the player taps Hint. The guided hint lesson uses the ordinary level-1 completion reward and offers Skip. Diagnostic rewarded views pay no currency.

One adaptive banner sits at the top during puzzles (including level 1) and moves to the bottom on the road map, town, shop, projects, area gates, repair completion, milestones and settings, starting immediately. The UI reserves the measured native height and safe-area space. It defers layout movement while drawing. Failed/no-fill banners collapse their space; resizing and context changes preserve generation guards. All banners hide under full-screen ads.

Rewarded interstitial unit `ca-app-pub-7927951223693447/7570744429` powers an optional +100-coin offer after new campaign repairs beyond level 5. The player sees the reward and a Skip choice before choosing Watch. It requires a loaded ad and at least 60 seconds since the last full-screen view, pays once per repair through the earned callback, and suppresses an ordinary interstitial on that completion. Dismissal/failure without earning pays nothing. Tokens and saved transactions reject stale and duplicate rewards.

Ordinary interstitials occur only on eligible Next repair transitions: beyond level five, first completion, three eligible repairs since last impression, three-minute full-screen cooldown and three per session maximum. Rewarded on the current completion suppresses that interstitial.

Firebase is excluded from this build. `android-analytics/` remains optional source for a future integration; do not enable the exporter or analytics UI without a separate validated opt-in implementation.

Settings → Test ads & diagnostics can be enabled via `gameplay/ads/test_tools`. It displays native plugin/initialization/readiness state and configured IDs and offers load/show controls. It is disabled in the current production configuration. Desktop does not fake successful ad views. Test on actual enrolled Android devices and record the matrix in CLOSED-TEST.md.

Live IDs and ShipThis signing are configured; publication remains a separate owner action. Do not infer readiness from desktop test passes.

Bottom banners use the same existing banner unit and ad view; no extra unit ID is needed. Internal diagnostics and capture-only contexts do not show a banner automatically. Full-screen ads still hide the banner, and load failures collapse the reserved inset. On the road, resizing preserves a visible active node without snapping players away from an offscreen part of the map they are browsing.
