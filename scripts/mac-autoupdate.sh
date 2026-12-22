#!/usr/bin/env bash
set -uo pipefail
mkdir -p out dl
log() { echo "$*" | tee -a out/result.txt; }
APP=/Applications/BrewDesk.app
BIN="$APP/Contents/MacOS/BrewDesk"
ver() { defaults read "$APP/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo missing; }
shot() { screencapture -x "out/$1.png" && sips -s format jpeg -Z 1400 "out/$1.png" --out "out/$1.jpg" >/dev/null && rm "out/$1.png"; }
stop() { pkill -x BrewDesk; sleep 5; pkill -9 -x BrewDesk; sleep 2; }
curl -fsSL "https://github.com/$GITHUB_REPOSITORY/releases/download/v1.0.55/BrewDesk-arm64.dmg" -o dl/old.dmg
hdiutil attach -nobrowse -mountpoint /tmp/bd dl/old.dmg >/dev/null
cp -R /tmp/bd/BrewDesk.app /Applications/
hdiutil detach /tmp/bd >/dev/null
log "installed $(ver)"
log "gatekeeper: $(spctl -a -vv "$APP" 2>&1 | tr '\n' ' ')"
sudo cp /etc/hosts /tmp/hosts.orig
echo "127.0.0.1 github.com" | sudo tee -a /etc/hosts >/dev/null
"$BIN" --remote-debugging-port=9222 >/dev/null 2>&1 &
sleep 45
node scripts/cdp.mjs mark | tee -a out/result.txt
sleep 5; stop
sudo cp /tmp/hosts.orig /etc/hosts; sudo dscacheutil -flushcache
log "launching normally, waiting for the app to update itself"
open "$APP"
last=""; done_=false
for i in $(seq 60); do
  sleep 5
  run=false; pgrep -x BrewDesk >/dev/null && run=true
  state="version=$(ver) running=$run"
  [ "$state" != "$last" ] && { log "t=$((i*5))s $state"; shot "t$((i*5))"; last="$state"; }
  [ "$(ver)" = 1.0.56 ] && $run && { done_=true; break; }
done
sleep 40; shot after-update
log "windows 40s after update:"; swift scripts/mac-windows.swift | tee -a out/result.txt
open -a "$APP"; sleep 8; shot after-activate
log "windows after clicking the app:"; swift scripts/mac-windows.swift | tee -a out/result.txt
log "self-update done: $done_"
stop
"$BIN" --remote-debugging-port=9222 >/dev/null 2>&1 &
sleep 45; shot relaunch
node scripts/cdp.mjs check | tee -a out/result.txt
stop
$done_
