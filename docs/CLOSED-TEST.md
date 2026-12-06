# Pocket Workshop 0.7.0 source — device acceptance

Status: this is the device acceptance checklist. The current owner-requested release build uses live ad IDs and real ShipThis signing, with automatic publication disabled. Device validation remains pending.

## Build configuration

- Package: `com.pocketworkshop.game` — owner must confirm ownership before first upload.
- Current source: `0.7.0`, version code `7`, not yet built. The last cloud AAB is `0.6.0 / code 6`; see [the build record](RELEASE-0.6.0.md). Confirm the next ShipThis version/code before creating another AAB.
- Godot 4.5, Android API 36, arm64, signed AAB export.
- Owner-supplied live app/unit IDs for rewarded, adaptive banner and interstitial formats; diagnostics disabled.
- Firebase editor/export plugin disabled; bridge source retained but excluded from export.
- Developer documents, test scripts, build captures and tooling excluded from exported game resources.

## Build and upload gates

1. Run the independent unique-route validator, Python solver tests, Godot import and suite commands in README. Render `tests/capture.gd`; inspect both 432×900 and 360×800 captures. Generate artwork with `python tools/store_assets.py` (requires Pillow).
2. Configure the owner ShipThis game via `shipthis game wizard android`, including upload signing. Keep credentials outside this repository. Review `shipthis game ship --platform android --dryRun` before uploading files: Godot export exclusions do not control ShipThis's source upload list.
3. Build without publishing: `shipthis game ship --platform android --follow --skipPublish`. Never use demo signing for Play uploads.
4. Inspect signed bundle/package/version/permissions and SDK dependencies. Confirm Firebase absent and all three ad formats use the supplied production units. Verify native libraries and generated APKs support 16 KB pages, including runtime testing on a 16 KB device/emulator. Confirm current Play API requirements before upload.
5. Privacy policy is published at https://surajguvaju.com.np/pocket-workshop/privacy-policy and configured in `gameplay/privacy_policy_url`. Developer contact and effective date are included. Owner confirms the policy matches the submitted build and declared target audience; do not mark it child-directed without reviewing SDK/consent configuration.
6. Complete Play app access (no login), ads declaration (yes), content rating, target audience and Data safety. Include actual AdMob/UMP collection/sharing, not merely local game saves; Firebase is absent. Review packaged SDK behavior before answering forms.
7. Upload to closed testing, enroll testers, install through Play, run the device matrix below, inspect the pre-launch report, and record build fingerprint/version and results. Do not publish production from this workflow.

Google's current [target API policy](https://developer.android.com/google/play/requirements/target-sdk) specifies API 36 for new mobile submissions. [16 KB compatibility](https://developer.android.com/guide/practices/page-sizes) must be verified in the produced native bundle. [Applicable personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465) require 12 continuously opted-in testers for 14 days before requesting production access.

## Device matrix — pending

Record device, Android version, build, result, and evidence for each:

- Consent required/not required, form dismissal/failure, offline startup, privacy options change. No requests before allowed consent; no stale ads after privacy change.
- Rewarded double coins, hint credit, preview and diagnostic placement. Earned pays once; cancel/failure/background/stale callback pays nothing; diagnostics never pays.
- Bottom adaptive banners on town/map/gate/shop/Projects/milestones/settings from the first session. No banner or reserved space in gameplay or completion; verify navigation/resize, late callbacks and full-screen dismissal.
- Interstitial: only Next after a new repair beyond level five, three eligible completions, three-minute cooldown, maximum three per session. Suppress after rewarded on that completion; unavailable or failed ads continue immediately; duplicate callbacks never navigate twice.
- Validate mouse/touch drawing, fast straight strokes, cancellation, fixed-tile inspection, one-step Undo and over-budget rejection. Confirm mastery personal bests, optional milestone claims, and migration from a 60-stage save.
- Suspend/resume/kill during play and ads. Validate boards, balances, purchases, hidden decorations, Undo/Reset and all reference routes. Test sound/haptics off, reduced motion and contrast.
- Small/tall/notched phones and larger system font settings. Screen captures cover two logical sizes but cannot prove native text/inset behavior.
- Use test-device configuration for manual SDK checks. Desktop fakes do not validate Google callbacks or rendering.

## Store materials

- `docs/store/icon-512.png`: opaque 512×512 icon.
- `docs/store/feature-1024x500.png`: feature graphic with genuine gameplay.
- `build/*-432x900.png` and `build/*-360x800.png`: actual screen captures; choose gameplay/town/completion for the listing after review.
- Store text and recruitment draft: LAUNCH.md. Published privacy-policy details: PRIVACY-DRAFT.md.

Release notes: 300 unique-solution stages in fifteen districts, up to five colour pairs and 7×7/8×8 boards with pinch zoom. A saved first-run walkthrough teaches real moves and paid/ad-earned hints. Fixed play controls, banner-free gameplay and completion, an optional rewarded interstitial bonus, fifteen shared projects, a project gallery and new milestones complete this update.

## Current blockers

ShipThis signing, API credentials and the Pocket Workshop package are configured and verified. The owner requested a signed release build with live ads, retained in ShipThis without download or publication. Local Android tooling is not used for that cloud build. Device validation, bundle inspection and Play Console forms remain separate release gates.

### New 0.5.0 device checks

Exercise banner-free gameplay and completion from level 1, including consent denial, no-fill, safe areas and a menu banner finishing its load after navigation. Verify the ordinary rewarded hint, rewarded interstitial +100 bonus (unit ending 7570744429), bottom town banner and capped ordinary interstitial on an enrolled test device. The rewarded interstitial explanation must show its reward and Skip before the ad. Callback fakes pass on desktop; native delivery and consent presentation are still pending. This source update has not been built or uploaded to Play.

### 0.6.0 journey and gates

New saves open regions after each 20-repair project using 300 coins or 30 mastery stars from the preceding region. Stars remain owned. Verify payment once, restart persistence, insufficient funds/stars, and the mastery route for a player who spent their coins. Existing saves retain previously reachable areas. Continue journey must return to the next road node; completed stars, node locks, fixed map header and touch scrolling must remain correct. Review Kenney artwork offline and +1 hint labels in every ad state.

### Bottom banners across the journey

Using an enrolled Android test device, confirm the same banner unit appears at the bottom of the road map, town, shop, Projects, area gates, milestones and settings from a new save. Gameplay and the Continue journey completion screen must hide the banner and reserve no banner space. Check measured safe-area spacing, active-node visibility during banner loading/resizing, collection-end scrolling, full-screen ad hiding/restoration, and no-fill collapse. Native delivery is not simulated by desktop layout captures.

### 0.7.0 track presentation

Verify pale green/red/yellow tracks during drawing and a darker flow during Run. Source/bench numbers, checkpoint labels, fixed outlet sockets and blue entrances must stay clear. Try corners, reversed pieces, Undo, erase, hints, gesture cancellation and leaving during Run. Reduced motion must fill without a moving bead. Existing saved boards should render immediately under the same puzzle rules. The 0.6.0 AAB in ShipThis predates these visuals.

### Letter pairs and simpler editing

Check A/a–E/e matching in five distinct colours. Four-pair stages start at 181 and five-pair stages at 191; previous 180 layouts stay intact. Verify only Erase, Run, Hint and +1 hint ad remain in the play controls, and the guide teaches Erase instead of Undo. Confirm a saved mid-guide board resumes, and last-segment erasing returns to drawing. Both recipe columns and the complete hint/ad row must fit on a small phone.


### Stars after reopening

Earn different star counts on several levels, fully close/reopen the app, then return to the journey. Completed nodes, filled stars, area mastery and total stars must match the saved results. Replay a completed level after restarting: the best star rating must stay intact, an improved result must persist across a second restart, and the base reward/completion count must not repeat. Repeat with a legacy save and backup recovery. JSON-decoded numeric IDs must be normalized to integers before membership checks.
