#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [ ! -d android ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  flutter create --platforms=android --project-name=asd_care_companion --org=edu.cust --no-pub "$tmp/app"
  cp -R "$tmp/app/android" .
fi
python3 - <<'PY'
from pathlib import Path
p=Path('android/app/src/main/AndroidManifest.xml')
s=p.read_text()
if 'android.permission.POST_NOTIFICATIONS' not in s:
  s=s.replace('<application', '''<uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <application''',1)
  s=s.replace('</application>','''<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
    </application>''')
  s=s.replace('android:label="asd_care_companion"','android:label="Care Companion"')
  p.write_text(s)
p=Path('android/app/build.gradle.kts')
if not p.exists(): raise SystemExit('Expected Kotlin DSL Android scaffold')
s=p.read_text()
s=s.replace('ndkVersion = flutter.ndkVersion', 'ndkVersion = "27.0.12077973"')
if 'isCoreLibraryDesugaringEnabled' not in s:
  s=s.replace('compileOptions {','compileOptions {\n        isCoreLibraryDesugaringEnabled = true',1)
  s += '\n dependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
p.write_text(s)
PY
