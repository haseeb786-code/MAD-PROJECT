# ASD Care Companion

SE4192 — Mobile Application Development standalone semester project

Care Companion helps caregivers organize daily routines and therapy activities, record descriptive observations, and review completion. Approved topic as confirmed by the project owner. Use synthetic data only; not a clinical, diagnostic or treatment tool. No FYP or DS dependencies.

## App features
- Demo caregiver profile, dashboard, date-filtered activity planning and completion
- Behavior journal, seven-day calculated progress and local SQLite persistence
- Provider state management, validated forms and navigation
- Live Open Library book search, loading and offline fallback
- Android local reminders with permission, scheduling and cancellation

## Build and verification
Flutter 3.29.3, Dart, Android SDK, Provider, sqflite, HTTP and local notifications. CI generates the Android scaffold, resolves dependencies, runs strict Flutter analysis (zero issues), executes unit/widget tests, builds an Android debug APK and archives the complete Flutter project.

- Latest APK and full project source archive: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102617
- Initial Android integration tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49842382456
- Live API and local notification test: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102735
- Expanded Android flow tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102917
- Standalone app launch and eight genuine screenshots: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102617

To build locally with Flutter and Android SDK: run bash scripts/prepare_android.sh, flutter pub get, flutter analyze, flutter test and flutter build apk --debug. The downloadable project ZIP already includes the generated Android folder. The app is an academic demo, not production-ready clinical software.

## Submission
See docs/REQUIREMENTS.md for instructor traceability, docs/SUBMISSION.md for the submission checklist, and docs/VIVA.md for demo preparation. The required report is supplied separately, and the two confirmed students must personally participate in the live demonstration. Group-size exception approval is pending.
