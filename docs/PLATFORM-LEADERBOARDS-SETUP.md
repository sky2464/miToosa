# Platform leaderboards setup (#87)

The code is in place but off by default. To turn it on:

## App Store Connect (Game Center)
1. App Store Connect, My Apps, miToosa, Services, Game Center: enable Game Center.
2. Create a classic leaderboard "Weekly XP": ID `com.chicademy.mitoosa.leaderboard.weekly_xp`,
   score format integer, sort high to low, submission type "best score".
3. In Xcode, Runner target, Signing & Capabilities: add the **Game Center** capability.
4. Add at least one localization and a 512x512 image if the board is to be released.

## Google Play Console (Play Games Services)
1. Play Console, Grow users, Play Games Services, Setup and management: create a project
   linked to `com.chicademy.mitoosa`.
2. Add the Android credential (upload and app signing SHA-1).
3. Create a leaderboard "Weekly XP" and copy its ID.
4. Add `<meta-data android:name="com.google.android.gms.games.APP_ID" android:value="@string/app_id"/>`
   to `android/app/src/main/AndroidManifest.xml` and define `app_id` (the numeric Play Games
   application ID) in `android/app/src/main/res/values/strings.xml`. The app does not
   include this yet because the ID does not exist; do it before enabling the flag on Android.
5. Add testers under Testing until the project is published.

## In the app
- Put the Play Games leaderboard ID in `lib/data/platform_leaderboard_config.dart`
  (`REPLACE_ME_PLAY_GAMES_LEADERBOARD_ID`). Change the iOS ID there if you used another.
- Build with `--dart-define=PLATFORM_LEADERBOARDS=true`.
- Scores are validated and the existing leaderboard opt-out is respected before submit.

## Notes
- This branch includes the weekly leagues work from #112 and the LeaderboardService seam.
