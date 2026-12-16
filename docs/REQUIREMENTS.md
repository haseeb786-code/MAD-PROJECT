# Requirements and traceability
Instructor: SE4192 semester project guidelines. Topic approval confirmed by owner. Group names and actual deadline not supplied.
| Requirement | Implementation | Verification status |
|---|---|---|
| Problem, target users, scope | README | Defined |
| Flutter/Dart multiple screens/navigation | lib/main.dart, lib/ui/screens.dart | Written; build pending |
| Forms, validation, dynamic lists | Profile, activity and journal editors | Widget test written; not run |
| State management | Provider + CareState | Unit test written; not run |
| Local data and async | SqliteCareRepository | Device integration test written; not run |
| REST API | Open Library /search.json, timeout and fallback | Mock tests written; live validation pending |
| Nontrivial functionality | Date-filtered activity plans, completion, 7-day summaries, observations | Device verification pending |
| Local reminders | One-time Android inexact notifications, explicit permission, cancellation | Device verification pending |
| Source and APK | CI prepares Android scaffold and generates source archive + debug APK | Build pending |
| Report | Actual screenshots, results, architecture, contributions required | Pending |
| Demonstration | Three students, individual real contributions | Pending |
## Architecture
UI -> Provider CareState -> SQLite repository. Resource UI -> HTTP client -> Open Library (public book catalog); no personal records sent. Activity menu -> Android local notification adapter, no clinical advice.
## Data model
Activities: id/title/category/date/time/note/completed. Observations: id/date/context/observed mood/note. Settings: key/value. All locally persisted.
## Tests still needed
Physical/emulated Android launch, cold restart, reminder permission and delivery, edit/delete, small screen layout, live API success/offline failure, and report screenshots. Do not count any written test as passed until executed. Book results are search metadata, not clinical recommendations. Inexact notifications may be delayed.
