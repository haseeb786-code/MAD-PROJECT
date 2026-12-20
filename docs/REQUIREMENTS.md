# SE4192 requirements and evidence

The instructor’s five sections are the basis of this checklist. Passwords, role gates, timed attempts, reminders and the reading shelf are implementation choices. No clinical claim is made.

| Guideline | Implementation and evidence |
| --- | --- |
| 1. Real problem, objectives, target users and scope | README and report describe handoffs among four roles in one fictional case. |
| Group and period | Three students over ten weeks in the written guideline. The project owner reports an approved two-person exception. Course dates remain with the instructor. |
| Flutter and Dart | pubspec.yaml, lib/main.dart and packaged Android project. |
| Components, screens and navigation | Material widgets, NavigationBar, IndexedStack, Navigator routes, dialogs, date picker and settings. |
| Forms and validation | Sign-in errors, nickname, activity and journal validation, target bounds 1–8, total attempts from target to 10, notes and required stages. |
| Dynamic data | Filterable plan, checkboxes, calculated daily completion, seven-day chart, timer, outcomes, history and cumulative independent percentage. |
| Local storage | SQLite activities, observations and settings. One JSON value stores the practice history and active stage together. No saved login session. |
| Async and REST | Async database operations, password worker isolate, HTTP GET to Open Library, timeout, loading, empty list, offline suggestions and retry. |
| State management | Provider with CareState, role checks, busy guard and notifyListeners. Local UI state for forms and timer display. |
| Beyond CRUD | Six-stage role handoff, independent target, attempt logging and undo, elapsed time, review, acknowledgment, archived timeline, summary statistics, local reminders. |
| 2. Complete organized source and Android APK | Flutter build workflow, dependency lockfile, Android project, tests, generated debug APK. See verification notes for results. |
| Testing | test/care_test.dart, test/widget_test.dart, integration_test, scripts/capture_android.py. Service results distinguish live responses from offline fallback. |
| 3. Demonstration and technical questions | docs/VIVA.md covers the whole flow, code concepts and hands-on rehearsal. Live participation remains a student responsibility. |
| 4. Report | Private report covers title, members, problem, objectives, users, solution, features, stack, design, screenshots, storage, API, testing, contributions, conclusion and future work. Students must confirm personal contributions. |
| 5. Only three main deliverables | Submit ZIP, APK and DOCX. Supporting notes stay inside the ZIP. |

## Extended checks in 2.1

- Permission, withdrawal, staff-only assessment fields, returned assessment, version increase, release and follow-up date arithmetic are in test/review_test.dart.
- Navigation, date and category filters, editor validation, journal changes, nickname, sign out and profile controls are in test/controls_test.dart.
- docs/ALIGNMENT.md identifies the December 19 design themes demonstrated and the clinical functions intentionally excluded.
- docs/VERIFICATION.md in the packaged source records actual results. The live demonstration and attribution are personal responsibilities.
