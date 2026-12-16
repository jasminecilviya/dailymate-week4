# DailyMate

A calm daily task planner for Android, built with Flutter. Add what has to
happen, see how much of the day is done, and get a nudge before a task is due.

This is the Week 3 build of the DailyMate project: the Week 2 Figma
specification turned into a working app with real screens, real storage and a
downloadable APK.

| | |
| --- | --- |
| **Install the app** | [dailymate-1.0.0.apk](https://github.com/jasminecilviya/dailymate/releases/latest) |
| **Try it in a browser** | https://jasminecilviya.github.io/dailymate/ |
| **Design and write-up** | [docs/DailyMate-Week3-Report.pdf](docs/DailyMate-Week3-Report.pdf) |

## Screens

| Home | Tasks | Add task | Settings | About |
| --- | --- | --- | --- | --- |
| Greeting, day, progress ring, today's open tasks | All tasks with All/Pending/Completed filters | Title, description, due date and time, category | Notifications, theme, name, week start | Version, developer, policies |

Screenshots of every screen live in [docs/screenshots](docs/screenshots).

## What it does

- **Tasks that behave like tasks.** Each task has a title, an optional
  description, a due date and time, and one of five categories (Study, Work,
  Personal, Health, Errands). Tap a task to edit it, tick the circle to finish
  it, swipe left to delete it, undo from the snackbar.
- **A dashboard that answers "how is today going?".** The progress ring, the
  completed count and the encouragement line all come from today's tasks. Only
  work that is still open is previewed, and "View all" jumps to the full list.
- **Everything survives closing the app.** Tasks and settings are stored on the
  device with `SharedPreferences` (the Flutter equivalent of TinyDB or
  SharedPreferences in Android Studio), so the app reopens exactly as it was
  left. There is no account and no backend.
- **Reminders.** Turning on task reminders asks Android for notification
  permission, then schedules one notification ten minutes before each pending
  task is due. The daily summary fires at the time chosen in Settings.
  Completing a task cancels its reminder.
- **Light and dark themes**, plus a System option that follows the phone.

## How the code is organised

```
lib/
  main.dart                 reads stored state, then starts the app
  app_info.dart             name, version, developer, contact
  models/                   Task, TaskCategory, TaskFilter, AppSettings
  data/                     TaskRepository, SettingsRepository, demo day
  state/                    AppState (the single source of truth), AppScope
  services/                 reminder service (Android) + no-op for web/tests
  screens/                  Home, Tasks, Add/Edit, Settings, About, shell
  widgets/                  task tile, progress ring, filter pills, settings rows
  theme/                    colour palette and Material 3 theme
  utils/                    date and time wording
test/                       unit and widget tests
```

`AppState` is the only place that writes data. Screens read from it and call
one mutation method; the mutation updates the in-memory list, notifies the UI,
writes to storage, and keeps the notification schedule in sync. Widgets get the
store through an `InheritedNotifier` (`AppScope`), so no state-management
package is needed for an app of this size.

## Running and building

The build happens in GitHub Actions, so no Android Studio is needed.

```bash
flutter pub get
flutter test
flutter run                     # with a phone plugged in over USB
flutter build apk --release     # needs the Android SDK
```

Locally the app also builds for the web (`flutter build web`), which is how the
screenshots in the report were taken and what runs on the Pages link.

### Continuous integration

`.github/workflows/build.yml` runs on every push and pull request:

1. `verify` — formatting, `flutter analyze`, and the test suite.
2. `apk` — `flutter build apk --release` on a clean Ubuntu runner, uploaded as
   the `dailymate-apk` artifact. On a `v*` tag it is attached to the release.
3. `web` — builds the web bundle and publishes it to GitHub Pages.

Pushing a tag is all it takes to ship:

```bash
git tag v1.0.0
git push origin v1.0.0
```

### With Nix

`flake.nix` provides the same Flutter SDK and JDK the CI uses:

```bash
nix develop
flutter test
```

## Tests

```bash
flutter test
```

- `test/dates_test.dart` — greeting and due-date wording.
- `test/app_state_test.dart` — the sample day, saving, completing, deleting and
  undoing, filters, and settings surviving a restart.
- `test/widget_test.dart` — the real screens: greeting and progress, adding a
  task end to end, rejecting a task without a title, completing from the
  dashboard, and switching to the dark theme.

## Notes

- The release APK is signed with Flutter's debug keystore, which is enough to
  install and run it on a phone. A Play Store release would need its own
  signing key.
- Reminders are inexact alarms (`inexactAllowWhileIdle`), which Android may
  deliver a few minutes late on a battery-saver profile. That avoids asking
  for the special exact-alarm permission for a study app.
