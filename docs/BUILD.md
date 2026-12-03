# Android AAB build with ShipThis

ShipThis can build this Godot 4.5 project in the cloud. The app package is `com.pocketworkshop.game`; the Godot export preset targets AAB, arm64-v8a, and Android API 36. No local Android SDK is needed for ShipThis builds.

Google test AdMob IDs are intentional for development and closed testing. Keep them until closed testing passes; configure production AdMob IDs only before the later production release.

1. Authenticate with ShipThis and run its Android setup wizard from the project directory:

   ```sh
   cd /home/suraj/projects/games/pocket-workshop
   shipthis login
   shipthis game wizard android
   ```

   The wizard sets up the Android upload keystore and Google Play connection. Use your own Play Console account when prompted. Keep test ads configured and do not use demo signing credentials for an AAB intended for Google Play.
2. Before uploading project files, inspect the ShipThis file selection. The project currently has no `shipthis.json`; use the CLI dry run after the wizard and review its file list:

   ```sh
   shipthis game ship --platform android --dryRun
   ```

   Do not include private keys, passwords, or other credentials in the project. The Firebase config in this checkout is currently unconfigured.
3. Build and download the AAB without publishing it:

   ```sh
   shipthis game ship --platform android --follow --skipPublish --download build/pocket-workshop.aab
   ```

   `--skipPublish` prevents an automatic Play upload. Verify the result:

   ```sh
   ls -lh build/pocket-workshop.aab
   file build/pocket-workshop.aab
   ```

4. Create the app in Play Console with package `com.pocketworkshop.game` if it does not exist, then upload the AAB to the intended closed-testing track. Complete the required Play Console setup and tester enrollment there. Keep the current Google test app ID and all ad units during closed testing.
5. After closed testing passes, configure the production AdMob app ID and all ad units. For future ShipThis runs, verify the destination track and publish settings before omitting `--skipPublish`.

The ShipThis CLI, account authentication, Android wizard, and Google Play access are required. See the [ShipThis Android setup](https://shipth.is/docs/android/) and [`game ship` command reference](https://shipth.is/docs/reference/game/ship/).

For the current build status, version, artwork, disclosure checklist and device gates, use [CLOSED-TEST.md](CLOSED-TEST.md).
