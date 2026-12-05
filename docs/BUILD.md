# Android release AAB build with ShipThis

Pocket Workshop is connected to ShipThis project `18a6f97e-59cf-47a3-af49-6955a538e088`, package `com.pocketworkshop.game`. The Android export targets AAB, arm64-v8a and API 36. Real upload-signing credentials are configured in ShipThis; demo signing is disabled.

The current source uses the owner's live AdMob app ID and rewarded, banner and interstitial units. Test diagnostics are disabled. Firebase remains excluded. The public privacy-policy URL is configured in Settings.

Run the release checks from README, review the ShipThis source selection with `shipthis game ship --platform android --dryRun`, and confirm the release version/build counter in `shipthis game details` before creating a job. Signing credentials stay in ShipThis. Source upload exclusions omit local credentials, caches, developer documents, tests, tooling and captures.

## Build in the cloud without downloading or publishing

```sh
shipthis game ship --platform android --follow --skipPublish
```

The artifact stays in ShipThis. This is the owner's requested workflow; omit all download flags. `--skipPublish` prevents automatic Play publication. The cloud build is a signed release export, independent of which Play track the owner later chooses.

Use `shipthis game job list` or `shipthis game job status JOB_ID` to inspect results. The current run's local log is `build/shipthis-release.log`, which is excluded from uploads. Version and live-ad setup are recorded in the release handoff after the job completes.

The source preflight validates all 100 unique stage solutions, 9 Python solver tests and 621 Godot checks. Desktop fakes do not establish native Android ad delivery or consent behavior. Signed-bundle binary inspection and physical-device validation must be recorded separately; this workflow does not download the AAB.

See [ShipThis Android setup](https://shipth.is/docs/android) and the [closed-test/device checklist](CLOSED-TEST.md).
