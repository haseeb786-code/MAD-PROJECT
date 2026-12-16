# SE4192 instructor requirements and evidence

| Guideline requirement | Evidence | Status |
|---|---|---|
| Project group of 3, 10-week period | User confirmed two students; supervisor submitted a group-size exception request; deadline not supplied | Exception approval pending |
| Real-world problem, target users, proposed solution | README: caregiver daily activity organization and descriptive records | Defined; owner confirms topic approved |
| Flutter and Dart mobile app | lib/main.dart, lib/ui/screens.dart, pubspec.yaml, Android build | Passed build |
| UI components and multiple screens | Material 3, onboarding, dashboard, planning, journal, progress, resources, settings | Implemented |
| Navigation | NavigationBar, IndexedStack, Navigator routes | Widget and initial device tests passed |
| Forms and validation | Validated nickname, activity and observation editors | Required nickname widget tested; additional boundary cases not exhaustive |
| Dynamic data | Date filters, lists, editable records, calculated progress | Unit and Android flow tests passed |
| Local storage | SQLite repository with activities, observations and settings | Emulator persistence test passed |
| Async operations | Future, async/await, loading/error states | Implemented, tested repository and API operations |
| REST API | Open Library read-only book search; HTTP timeout, fallback and retry | Mock success/failure tests passed; live Android request returned 12 results |
| State management | Provider, ChangeNotifier, busy flags, reload and notifyListeners | Unit and widget tests passed |
| More than CRUD/static screens | Date selection, weekly completion analytics, notification scheduling, live catalog, offline persistence | Core features implemented |
| Device reminders | Android local notifications with permission, inexact scheduling, cancellation | Real emulator schedule, delivery, cancellation and notification posting passed |
| Complete source | Build archive contains generated Android scaffold, dependencies, source, tests and Gradle wrapper | Produced by run 49857102617 |
| Installable working APK | Android debug APK compiled; initial emulator install and integration tests passed | Latest build passed with zero analyzer issues; standalone launch and persisted dashboard verified in run 49857102617 |
| Final project report | Private editable report includes scope, technologies, architecture, data/API details, evidence, screenshots and limitations | Eight genuine Android screenshots verified; report delivered separately |
| Live demonstration covering flows | docs/VIVA.md | Guide prepared; students must perform demo |
| Individual contribution | Confirmed students listed privately; no invented contributions | Actual personal review and contributions must be accurately recorded |
| Conclusion and future enhancements | Report includes scope limitations and useful future work | Documented |

## Evidence identifiers
- Initial successful Android build and 7 unit/widget tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49842382445
- Initial 2 Android integration tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49842382456
- Latest build, strict analysis (zero issues), unit/widget tests and artifacts: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102617
- Live REST and Android reminder tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102735
- Expanded Android flow tests: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102917
- Standalone APK launch, persistent dashboard and eight screenshots: https://github.com/haseeb786-code/MAD-PROJECT/actions/runs/49857102617

## Limits
Academic synthetic-data demonstration; not production security, diagnosis or treatment. Android debug build, not Play Store release. Physical-phone behavior, notification permission denial, full accessibility testing and exhaustive boundary cases have not been independently verified. The supervisor has submitted a team-size exception; no approval is claimed.
