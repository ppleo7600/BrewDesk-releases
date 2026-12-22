#!/usr/bin/env bash
set -uo pipefail
PKG=io.brewdesk.pos
mkdir -p out dl
log() { echo "$*" | tee -a out/result.txt; }
alive() { adb shell pidof $PKG >/dev/null && echo yes || echo no; }
curl -fsSL https://brewdesk.io/downloads/BrewDesk-android.apk -o dl/app.apk
adb shell settings put secure immersive_mode_confirmations confirmed
adb install dl/app.apk
log "installed $(adb shell dumpsys package $PKG | grep -oE 'versionCode=[0-9]+' | head -1)"
adb shell am start -W -n $PKG/.MainActivity >/dev/null
sleep 8; adb exec-out screencap -p > out/1-first-8s.png
sleep 35; adb exec-out screencap -p > out/2-first-run.png
log "running 43s after first start: $(alive)"
log "front window: $(adb shell dumpsys window | grep -m1 mCurrentFocus | tr -d '\r')"
log "runtime permissions: $(adb shell dumpsys package $PKG | sed -n '/runtime permissions:/,/^$/p' | grep granted | tr -s ' ' | tr '\n' ';')"
adb shell am force-stop $PKG
adb shell am start -W -n $PKG/.MainActivity >/dev/null
sleep 30; adb exec-out screencap -p > out/3-restart.png
log "running after restart: $(alive)"
adb reboot; adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 5; done
sleep 40; adb exec-out screencap -p > out/4-after-reboot.png
log "front window after device reboot: $(adb shell dumpsys window | grep -m1 mCurrentFocus | tr -d '\r')"
adb uninstall $PKG
log "installed after uninstall: $(adb shell pm list packages $PKG | grep -c $PKG)"
