# ASD Care Companion 2.1

SE4192 Mobile Application Development, Flutter and Dart for Android.

A parent may set a practice goal at home while a therapist designs the exercise, a caretaker leads the activity and a physician reviews the record. A paper checklist loses the link between the original goal, the recorded attempts and the response. This app keeps that sequence visible on one shared demonstration device. Use fictional data only.

## Try the handoff

Choose a role and enter its case-sensitive classroom password.

| Profile | Demo password | Team practice responsibility |
| --- | --- | --- |
| Parent | Home4826 | Define a target and acknowledge the final response |
| Therapist | Play6194 | Write instructions and set the attempt count |
| Caretaker | Care5732 | Run the timer, classify attempts and submit an observation |
| Physician | View8275 | Compare outcomes with the target and return feedback |

Select **Team practice** on Home. Follow **Switch profile** after each handoff, then reopen **Team practice**. Start with the parent and end with the parent. A fresh launch requires a password. The existing session data stays on this device. The credentials are public test fixtures. There is no server authentication, encrypted clinical storage, diagnosis or prescribing.

## Build and verify

Use Flutter 3.29.3, JDK 17 and an Android SDK with a connected Android device or emulator. Open the folder containing pubspec.yaml. The submission ZIP includes the Android scaffold. For a fresh GitHub checkout, run `bash scripts/prepare_android.sh` first if the android folder is absent.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter run
```

The APK is under build/app/outputs/flutter-apk. On a disposable Android emulator, run flutter test with integration_test/persistence_test.dart and integration_test/app_flow_test.dart separately. The services test uses the network and notification permission. The CI screenshot script resets the disposable emulator's app data and display size. Do not run that script on a personal device.

## Project map

- lib/main.dart sets up Provider, Material 3 and the sign-in gate.
- lib/data/access.dart verifies the selected demo profile in a worker isolate.
- lib/data/round.dart models practice stages, counts and percentages.
- lib/data/store.dart validates changes, tracks roles and persists shared SQLite data.
- lib/ui/team.dart implements sign-in, timed practice, feedback and history.
- lib/ui/screens.dart contains the dashboard, daily plan, journal, seven-day chart, reading shelf and settings.
- lib/data/resources.dart issues a fixed Open Library search for autism caregivers. No user content is sent.
- lib/data/reminders.dart schedules one-time, inexact local Android reminders.
- docs/VIVA.md gives a demonstration script. docs/REQUIREMENTS.md maps the guidelines to evidence.

This semester app runs independently of the FYP and Data Science projects.

## Case review

This is a classroom adaptation of intake, therapist observation, physician review and family follow-up. See docs/ALIGNMENT.md for the scope. Open **Case review** from Home as Parent. Select **Allow review**, enter a fictional observation and submit. A snapshot links the last seven days of activity and journal counts and the most recent acknowledged practice rate to the intake. The therapist records assessment notes. The physician can return an incomplete assessment or release a family summary. The parent confirms the follow-up date. The caretaker sees no intake card.

The case and practice workflows are separate. Withdrawing permission clears only the case review, including its snapshot and follow-up. It does not delete practice or journal records. The date seven calendar days from release is a classroom example, not a booked appointment. No patient identity, clinic, health service or FYP endpoint is connected.
