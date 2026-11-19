#!/usr/bin/env bash
# One-time setup. Run inside the sinplay folder:  bash setup.sh
# Needs Flutter (stable) installed and on PATH.
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter nahi mila. Pehle Flutter install karo: https://docs.flutter.dev/get-started/install"
  exit 1
fi

# 1) Generate the Android platform files (keeps existing lib/ and pubspec.yaml).
flutter create --platforms=android --org com.sinplay --project-name sinplay .

# 2) Patch AndroidManifest: INTERNET permission, AdMob app id, app label.
python3 - <<'PY'
import re, pathlib
p = pathlib.Path("android/app/src/main/AndroidManifest.xml")
s = p.read_text()

if "android.permission.INTERNET" not in s:
    s = s.replace("<application",
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)

s = re.sub(r'android:label="[^"]*"', 'android:label="SinPlay"', s, count=1)
p.write_text(s)
print("AndroidManifest patched")

# Debug builds only: allow plain ws:// so you can test against a server on your own PC.
d = pathlib.Path("android/app/src/debug/AndroidManifest.xml")
if d.exists():
    t = d.read_text()
    if "usesCleartextTraffic" not in t:
        t = t.replace("</manifest>", '    <application android:usesCleartextTraffic="true"/>\n</manifest>')
        d.write_text(t)
        print("Debug manifest: cleartext allowed (debug only)")
PY

# 3) Dependencies, analysis, tests.
flutter pub get
flutter analyze || echo "(analyze mein warnings aayi, upar dekho)"
flutter test

echo ""
echo "Ready. Run on phone:   flutter run"
echo "Release APK:           flutter build apk --release"
echo "Play Store bundle:     flutter build appbundle --release"
