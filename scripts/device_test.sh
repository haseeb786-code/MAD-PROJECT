#!/usr/bin/env bash
set -euo pipefail
flutter test integration_test/persistence_test.dart -d emulator-5554
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart -d emulator-5554
# Integration tests build a test entrypoint. Restore the real app entrypoint before standalone launch.
flutter build apk --debug --target lib/main.dart
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am force-stop edu.cust.asd_care_companion
adb shell am start -W -n edu.cust.asd_care_companion/.MainActivity
mkdir -p screenshots
for attempt in $(seq 1 12); do
  sleep 3
  adb shell uiautomator dump /sdcard/care-ui.xml >/dev/null || true
  adb shell cat /sdcard/care-ui.xml > screenshots/launch-ui.xml || true
  if grep -qE 'Care Companion|Get started|Today.s progress' screenshots/launch-ui.xml; then
    adb exec-out screencap -p > screenshots/07-standalone-launch.png
    exit 0
  fi
done
echo 'Standalone UI did not become visible in time'
adb exec-out screencap -p > screenshots/standalone-launch-failure.png
exit 1
