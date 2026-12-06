# Production build — 0.6.0 (6)

The signed Android release build completed in ShipThis on 2026-12-06.

- Package: `com.pocketworkshop.game`
- Source commit: `699c468` (`add:journey`)
- Version: `0.6.0`, Android version code `6`
- ShipThis project: `18a6f97e-59cf-47a3-af49-6955a538e088`
- Job: `fbcbe966-8a90-406a-b606-61fc0448b711`
- AAB build: `727c2caa-da1e-44ef-a7d7-508ba09f05f0`
- AAB size: **35,533,774 bytes** (35.53 MB)
- Signing: configured production upload credentials; demo credentials disabled
- Result: `Export successful`, exit code 0, AAB upload succeeded, `✅ shipped`
- Publication: skipped with `--skipPublish`
- Downloads: none; the AAB remains in ShipThis

Command:

```sh
shipthis game ship --platform android --follow --skipPublish
```

Local build log: `build/shipthis-release-060.log` (excluded from source uploads).

This artifact includes the 200-stage campaign, guided introduction, paid/ad-earned hints, web artwork, journey map, area gates and expanded banner placements. It precedes the coloured track/dark-flow visual changes in the 0.7.0 source. Binary inspection and native Android ad/consent/device testing have not been performed locally because the artifact was not downloaded.
