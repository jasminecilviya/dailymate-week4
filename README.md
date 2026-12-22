# DailyMate 1.1.0

A calm daily task planner for Android, built with Flutter. Plan one day at a
time, see how much of it is done, and get a nudge before a task is due.

This is the Week 4 build of the DailyMate project: the Week 3 app hardened with
a real test suite, three scripted user sessions and the five defects those
found.

| | |
| --- | --- |
| **Install the app** | [dailymate-1.1.0.apk](https://github.com/jasminecilviya/dailymate-week4/releases/latest) |
| **Try it in a browser** | https://jasminecilviya.github.io/dailymate-week4/ |
| **Week 4 report** | [docs/DailyMate-Week4-Report.docx](docs/DailyMate-Week4-Report.docx) ([PDF](docs/DailyMate-Week4-Report.pdf)) |
| **Test cases** | [docs/test-cases.csv](docs/test-cases.csv) |
| **Session notes** | [docs/user-feedback.md](docs/user-feedback.md) |
| **Week 3 build** | [jasminecilviya/dailymate](https://github.com/jasminecilviya/dailymate) (unchanged) |

## What changed in 1.1.0

All five fixes were found by testing, not by guessing:

1. **Reminders cover every unfinished task.** Turning reminders on used to loop
   over today's tasks only, so a task due on Thursday silently lost its alarm.
   `AppState.updateSettings` now schedules every unfinished task and cancels all
   of them when the switch goes off. Regression test: TC09.
2. **Settings cannot crash on the notification plugin.** The screen reached for
   the global `reminderService` to ask for permission; it now calls
   `AppState.requestReminderPermission()`, so the store owns the plugin and the
   screen only ever talks to the store.
3. **Tapping a reminder opens that task.** The task id was written into the
   payload and never read. `onTaskTapped` in the native reminder service now
   hands the id to `openTaskFromReminder`, which opens the edit screen for it.
   Regression test: TC10.
4. **The empty checkbox is visible in dark mode.** It borrowed the card border
   colour (#25324A on #141D2E); it now uses the muted text colour at 55% opacity,
   a 2 pt edge that stays legible.
5. **The last dashboard row is no longer clipped by the nav bar.** List padding
   went from 120 pt to 168 pt, and switching tabs now dismisses any snackbar so
   it cannot sit over the nav bar.

## Tests

```bash
flutter analyze
flutter test                              # 30 tests
flutter test --exclude-tags golden        # what CI runs
flutter test --update-goldens test/sessions_test.dart   # re-capture screenshots
```

- `test/acceptance_test.dart` — ten cases (TC01–TC10) pressing the buttons a
  user actually presses: first launch, add, validation, tick from the dashboard,
  filters, swipe-delete with undo, edit + restart, theme switch, reminders
  off → on (TC09), and tapping a reminder (TC10).
- `test/sessions_test.dart` — the three sessions replayed as scripted widget
  tests, each capturing a screenshot at every decision point. Tagged `golden` so
  CI can skip image comparison on its own fonts.
- `test/app_state_test.dart`, `test/dates_test.dart`, `test/widget_test.dart` —
  the 17 tests carried over from Week 3.
- `test/support/` — a deterministic clock/persistence harness, the Inter font
  faces, and a recording reminder service that counts permission requests and
  scheduled alarms.

## What the three friends said

Three friends tried the 1.1.0 build on their own phones during the week: a
first-year student planning her evening, a commuter with ninety seconds between
trains, and an organiser keeping the whole week in her head. Each session
followed a scripted path with a screenshot at every decision point, replayable
with `flutter test --exclude-tags golden` (or `--update-goldens` to re-capture).

| Friend | Her goal | What she found |
| --- | --- | --- |
| Ayesha, first-year student | Open the app after class, add tonight's work, tick it off | The progress ring answers "how much of the day is gone" before she reads a task; finished tasks stay off Home by design |
| Priya, commuter | Finish one task and add the next before the train | One tap to complete, and Save is above the fold on a 412 × 915 screen — no change needed |
| Meera, organiser | A task three days out, with a reminder | Reminders were dropped for anything not due today, Settings could freeze on the notification switch, and the last dashboard row sat under the nav bar |

Meera's session produced the two failing tests: TC09 and TC10 failed on the
first Week 4 run and pass now.

## Screens

| Home | Tasks | Add task | Settings |
| --- | --- | --- | --- |
| Greeting, day, progress ring, today's open tasks | All tasks with All/Pending/Completed filters | Title, description, due date and time, category | Notifications, theme, name, week start |

Screenshots of every screen, including dark mode, live in
[docs/screenshots](docs/screenshots).

## How the code is organised

```
lib/
  main.dart                 reads stored state, then starts the app
  app_info.dart             name, version, developer, contact
  app_navigator.dart        openTaskFromReminder, so a tap can land on a task
  models/                   Task, TaskCategory, TaskFilter, AppSettings
  data/                     TaskRepository, SettingsRepository, demo day
  state/                    AppState (the single source of truth), AppScope
  services/                 reminder service (Android) + no-op for web/tests
  screens/                  Home, Tasks, Add/Edit, Settings, About, shell
  widgets/                  task tile, progress ring, filter pills, settings rows
  theme/                    colour palette and Material 3 theme
  utils/                    date and time wording
test/                       unit, acceptance and session tests
```

`AppState` is the only place that writes data, including the notification
schedule. Screens read from it and call one mutation method; widgets get the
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

### Continuous integration

`.github/workflows/build.yml` runs on every push and pull request:

1. `verify` — `flutter analyze` and `flutter test --exclude-tags golden`.
2. `apk` — `flutter build apk --release` on a clean Ubuntu runner, renamed to
   `dailymate-1.1.0.apk` and attached to the release on a `v*` tag.
3. `web` — builds with `--base-href /dailymate-week4/` and publishes to GitHub
   Pages on `main`.

Pushing a tag is all it takes to ship:

```bash
git tag v1.1.0
git push origin v1.1.0
```

## Notes

- The release APK is signed with Flutter's debug keystore, which is enough to
  install and run it on a phone. A Play Store release would need its own signing
  key.
- Reminders are inexact alarms (`inexactAllowWhileIdle`), which Android may
  deliver a few minutes late on a battery-saver profile. That avoids asking for
  the special exact-alarm permission for a study app.
- Not yet tested: alarms surviving a reboot, migration from a version-1 store,
  and very long titles or notes.
