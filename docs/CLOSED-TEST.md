# Pocket Workshop 0.4.0 — closed-test handoff

Status: source and store artwork prepared; signed Android bundle and native device validation pending. Do not describe this checkout as upload-ready until the gates below pass.

## Build configuration

- Package: `com.pocketworkshop.game` — owner must confirm ownership before first upload.
- Version: `0.4.0`, version code `4`. Increase the code if Play already has code 4 or greater.
- Godot 4.5, Android API 36, arm64, signed AAB export.
- Google demo app/unit IDs for rewarded, adaptive banner and interstitial formats; diagnostics enabled for this test only.
- Firebase editor/export plugin disabled; bridge source retained but excluded from export.
- Developer documents, test scripts, build captures and tooling excluded from exported game resources.

## Build and upload gates

1. Run the independent unique-route validator, Python solver tests, Godot import and suite commands in README. Render `tests/capture.gd`; inspect both 432×900 and 360×800 captures. Generate artwork with `python tools/store_assets.py` (requires Pillow).
2. Configure the owner ShipThis game via `shipthis game wizard android`, including upload signing. Keep credentials outside this repository. Review `shipthis game ship --platform android --dryRun` before uploading files: Godot export exclusions do not control ShipThis's source upload list.
3. Build without publishing: `shipthis game ship --platform android --follow --skipPublish --download build/pocket-workshop.aab`. Never use demo signing for Play uploads.
4. Inspect signed bundle/package/version/permissions and SDK dependencies. Confirm Firebase absent and all three ad formats use demo units. Verify native libraries and generated APKs support 16 KB pages, including runtime testing on a 16 KB device/emulator. Confirm current Play API requirements before upload.
5. Privacy policy is published at https://surajguvaju.com.np/pocket-workshop/privacy-policy and configured in `gameplay/privacy_policy_url`. Developer contact and effective date are included. Owner confirms the policy matches the submitted build and declared target audience; do not mark it child-directed without reviewing SDK/consent configuration.
6. Complete Play app access (no login), ads declaration (yes), content rating, target audience and Data safety. Include actual AdMob/UMP collection/sharing, not merely local game saves; Firebase is absent. Review packaged SDK behavior before answering forms.
7. Upload to closed testing, enroll testers, install through Play, run the device matrix below, inspect the pre-launch report, and record build fingerprint/version and results. Do not publish production from this workflow.

Google's current [target API policy](https://developer.android.com/google/play/requirements/target-sdk) specifies API 36 for new mobile submissions. [16 KB compatibility](https://developer.android.com/guide/practices/page-sizes) must be verified in the produced native bundle. [Applicable personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465) require 12 continuously opted-in testers for 14 days before requesting production access.

## Device matrix — pending

Record device, Android version, build, result, and evidence for each:

- Consent required/not required, form dismissal/failure, offline startup, privacy options change. No requests before allowed consent; no stale ads after privacy change.
- Rewarded double coins, hint credit, preview and diagnostic placement. Earned pays once; cancel/failure/background/stale callback pays nothing; diagnostics never pays.
- Adaptive banner after five completed repairs: town/shop only, no overlap with gestures or controls; correct space after navigation/resize and full-screen dismissal.
- Interstitial: only Next after a new repair beyond level five, three eligible completions, three-minute cooldown, maximum three per session. Suppress after rewarded on that completion; unavailable or failed ads continue immediately; duplicate callbacks never navigate twice.
- Validate mouse/touch drawing, fast straight strokes, cancellation, fixed-tile inspection, one-step Undo and over-budget rejection. Confirm mastery personal bests, optional milestone claims, and migration from a 60-stage save.
- Suspend/resume/kill during play and ads. Validate boards, balances, purchases, hidden decorations, Undo/Reset and all reference routes. Test sound/haptics off, reduced motion and contrast.
- Small/tall/notched phones and larger system font settings. Screen captures cover two logical sizes but cannot prove native text/inset behavior.
- Verify Test Ad labels on all formats. Desktop fakes do not validate Google callbacks or rendering.

## Store materials

- `docs/store/icon-512.png`: opaque 512×512 icon.
- `docs/store/feature-1024x500.png`: feature graphic with genuine gameplay.
- `build/*-432x900.png` and `build/*-360x800.png`: actual screen captures; choose gameplay/town/completion for the listing after review.
- Store text and recruitment draft: LAUNCH.md. Published privacy-policy details: PRIVACY-DRAFT.md.

Release notes: 100 unique-solution stages with ordered checkpoints, exact belt counts and marked machine entrances. Shared projects restore piece by piece over a faint outline. Drag-to-build controls, solid gold mastery stars and milestone rewards remain available.

## Current blockers

The ShipThis dry run on 2026-12-03 reports no game configured for this directory. The connected account lists only the separate Tiny Factory game, which was left untouched. The local Godot import reports unavailable Android build tools, and no local export templates were found in the checked standard locations. No signed AAB was generated. Owner signing/account setup, Play forms and Android test devices remain required. Privacy policy hosting/contact information is complete. No upload, publishing or tester outreach was performed.
