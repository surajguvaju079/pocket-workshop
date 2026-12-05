# Android integrations — 0.4.0 release configuration

Follow [closed-test handoff](CLOSED-TEST.md) and [ShipThis build steps](BUILD.md).

The bundled Poing AdMob addon supplies rewarded, adaptive bottom-banner and interstitial APIs. The Android app ID and all three unit IDs in `project.godot` are the owner's live values for the requested release build. See [Google test ads](https://developers.google.com/admob/android/test-ads).

UMP refreshes at startup and ads initialize only for obtained/not-required consent. The wrapper does not expose `canRequestAds`; this conservative gate must be tested on Android. Settings exposes advertising privacy choices when required. Changing privacy invalidates loaded ads and pending load generations. Network/no-fill errors never block puzzles.

Rewarded placements remain optional: double first-completion coins, hint credit, temporary flower preview. Diagnostic rewarded views pay no currency. Banners appear on town/shop after five repairs, with reserved bottom space. Interstitials occur only on eligible Next repair transitions: beyond level five, first completion, three eligible repairs since last impression, three-minute full-screen cooldown and three per session maximum. Rewarded on the current completion suppresses that interstitial.

Firebase is excluded from this build. `android-analytics/` remains optional source for a future integration; do not enable the exporter or analytics UI without a separate validated opt-in implementation.

Settings → Test ads & diagnostics can be enabled via `gameplay/ads/test_tools`. It displays native plugin/initialization/readiness state and configured IDs and offers load/show controls. It is disabled in the current production configuration. Desktop does not fake successful ad views. Test on actual enrolled Android devices and record the matrix in CLOSED-TEST.md.

Live IDs and ShipThis signing are configured; publication remains a separate owner action. Do not infer readiness from desktop test passes.
