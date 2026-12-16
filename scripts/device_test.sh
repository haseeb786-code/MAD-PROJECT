#!/usr/bin/env bash
set -euo pipefail
flutter test integration_test/persistence_test.dart -d emulator-5554
flutter test integration_test/app_flow_test.dart -d emulator-5554
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am force-stop edu.cust.asd_care_companion
adb shell am start -W -n edu.cust.asd_care_companion/.MainActivity
sleep 5
adb shell pidof edu.cust.asd_care_companion
mkdir -p screenshots
adb exec-out screencap -p > screenshots/android-launch.png
