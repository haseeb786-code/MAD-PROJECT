# ASD Care Companion
SE4192 Mobile Application Development • standalone semester project

Care Companion helps a caregiver organize daily routines and therapy activities, record descriptive observations and review activity completion. Topic approval is confirmed by the project owner. Use synthetic data only; not a clinical, diagnostic or treatment tool. No FYP or DS dependencies.

## Development status
Initial implementation includes demo onboarding, navigation, activity creation/editing/completion, journal, seven-day summaries, SQLite, Provider, REST book discovery with offline suggestions and Android local notification scheduling. Tests are written but their execution and Android runtime behavior are not yet confirmed.

## Build and verification
The GitHub Actions Android workflow prepares a Flutter Android scaffold, installs dependencies, analyzes the app, runs unit/widget tests, builds a debug APK and uploads a source archive containing the generated Android project. A debug APK is appropriate for academic device testing; actual install/launch and reminder delivery still require verification. See docs/REQUIREMENTS.md for traceability and remaining evidence. To build locally on a machine with Flutter 3.29.3 and Android SDK: run bash scripts/prepare_android.sh, flutter pub get, flutter analyze, flutter test and flutter build apk --debug.

## Report and group
Group names, submission deadline, actual individual contributions, screenshots and executed test results remain to be collected. No test passes or verified APK are claimed here.
