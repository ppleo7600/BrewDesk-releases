#!/usr/bin/env bash
set -euo pipefail
PKG=io.brewdesk.pos
mkdir -p out dl
for t in "$OLD_TAG" "$NEW_TAG"; do
  gh_url="https://github.com/$GITHUB_REPOSITORY/releases/download/$t"
  apk=$(curl -fsSL "$gh_url/latest-android.json" | jq -r .apk)
  curl -fsSL "$gh_url/$apk" -o "dl/$t.apk"
done
ver() { adb shell dumpsys package $PKG | grep -oE 'versionCode=[0-9]+' | head -1; }
installed() { adb shell dumpsys package $PKG | grep -m1 firstInstallTime; }
run() {
  adb logcat -c
  adb shell am start -W -n $PKG/.MainActivity
  sleep 40
  adb exec-out screencap -p > "out/$1.png"
  adb shell pidof $PKG >/dev/null || { echo "$1: app is not running"; adb logcat -d > "out/$1-log.txt"; exit 1; }
}
adb shell settings put secure immersive_mode_confirmations confirmed
adb install "dl/$OLD_TAG.apk"
run 1-old; before=$(installed); echo "old $(ver)" | tee out/result.txt
adb root; adb wait-for-device
adb shell "echo 1 > /data/data/$PKG/files/ci_marker && chmod 666 /data/data/$PKG/files/ci_marker"
adb shell am force-stop $PKG
adb install -r "dl/$NEW_TAG.apk"
echo "new $(ver)" | tee -a out/result.txt
[ "$before" = "$(installed)" ] || { echo "reinstalled, not updated"; exit 1; }
adb shell cat /data/data/$PKG/files/ci_marker | grep -q 1 || { echo "app data lost"; exit 1; }
echo "data kept after update" | tee -a out/result.txt
run 2-updated
