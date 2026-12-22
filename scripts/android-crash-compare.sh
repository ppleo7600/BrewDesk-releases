#!/usr/bin/env bash
# Fresh install of one published APK, one cold start, then why it exited (if it did).
set -uo pipefail
PKG=io.brewdesk.pos
url="https://github.com/$GITHUB_REPOSITORY/releases/download/$TAG"
apk=$(curl -fsSL "$url/latest-android.json" | jq -r .apk)
curl -fsSL "$url/$apk" -o app.apk
adb root; adb wait-for-device
adb install app.apk
adb logcat -c
adb shell am start -W -n $PKG/.MainActivity
sleep 60
if adb shell pidof $PKG >/dev/null; then echo "RESULT $TAG alive"; else echo "RESULT $TAG exited"; fi
echo "--- exit-info"; adb shell dumpsys activity exit-info $PKG
echo "--- logcat"; adb logcat -d | grep -E "Killing [0-9]+:$PKG|depends on provider|FATAL EXCEPTION|AndroidRuntime|ANR in|lowmemorykiller|com\.google\.android\.gms[^ ]* \(pid [0-9]+\) has died|chromium.*(FATAL|crash)" | cut -c1-260 | head -40
