# Android release AAB build with ShipThis

Pocket Workshop is connected to ShipThis project `18a6f97e-59cf-47a3-af49-6955a538e088`, package `com.pocketworkshop.game`. The Android export targets AAB, arm64-v8a and API 36. Real upload-signing credentials are configured in ShipThis; demo signing is disabled.

The current source uses the owner's live AdMob app ID and rewarded, banner, interstitial and rewarded interstitial units. Test diagnostics are disabled. Firebase remains excluded. The public privacy-policy URL is configured in Settings.

Run the release checks from README, review the ShipThis source selection with `shipthis game ship --platform android --dryRun`, and confirm the release version/build counter in `shipthis game details` before creating a job. Signing credentials stay in ShipThis. Source upload exclusions omit local credentials, caches, developer documents, tests, tooling and captures.

## Build in the cloud without downloading or publishing

```sh
shipthis game ship --platform android --follow --skipPublish
```

The artifact stays in ShipThis. This is the owner's requested workflow; omit all download flags. `--skipPublish` prevents automatic Play publication. The cloud build is a signed release export, independent of which Play track the owner later chooses.

Use `shipthis game job list` or `shipthis game job status JOB_ID` to inspect results. The 0.6.0 run's local log is `build/shipthis-release-060.log`, which is excluded from uploads. Version and live-ad setup are recorded in the release handoff after the job completes.

The source preflight validates all 300 unique stage solutions, 17 Python solver/asset/campaign tests and the Godot regression suite (see VALIDATION.md). Desktop fakes do not establish native Android ad delivery or consent behavior. Signed-bundle binary inspection and physical-device validation must be recorded separately; this workflow does not download the AAB.

See [ShipThis Android setup](https://shipth.is/docs/android) and the [closed-test/device checklist](CLOSED-TEST.md).

Source release: **0.7.0 / code 7**. The coloured tracks, A/a–E/e connections, four/five-pair stages, simplified Erase controls, 100 additional stages, larger 7×7/8×8 boards, pinch zoom and five new projects are implemented in source and have not yet been built. Before the next build, set ShipThis’s semantic version to 0.7.0 and confirm its next build counter is 7.

The **0.6.0 / code 6** production job `fbcbe966-8a90-406a-b606-61fc0448b711` exported and uploaded AAB build `727c2caa-da1e-44ef-a7d7-508ba09f05f0` successfully (35,533,774 bytes). It remains in ShipThis, with no download or Play publication. See [the release handoff](RELEASE-0.6.0.md). This artifact precedes the new track visuals and 300-stage expansion.
