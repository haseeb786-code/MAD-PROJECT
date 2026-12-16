#!/usr/bin/env bash
set -euo pipefail
mkdir -p screenshots
flutter test integration_test/persistence_test.dart -d emulator-5554
flutter test integration_test/app_flow_test.dart -d emulator-5554
flutter build apk --debug --target lib/main.dart
adb install -r build/app/outputs/flutter-apk/app-debug.apk
python3 scripts/capture_android.py
