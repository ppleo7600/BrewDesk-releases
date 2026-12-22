#!/usr/bin/env bash
# No update involved: open a published build the way a person does and see if its window is on screen.
set -uo pipefail
mkdir -p out dl
log() { echo "$*" | tee -a out/result.txt; }
APP=/Applications/BrewDesk.app
shot() { screencapture -x "out/$1.png" && sips -s format jpeg -Z 1400 "out/$1.png" --out "out/$1.jpg" >/dev/null && rm "out/$1.png"; }
stop() { pkill -x BrewDesk; sleep 5; pkill -9 -x BrewDesk; sleep 3; }
for v in 1.0.56 1.0.55; do
  rm -rf "$APP" "$HOME/Library/Application Support/BrewDesk" "$HOME/Library/Application Support/brewdesk-desktop"
  curl -fsSL "https://github.com/$GITHUB_REPOSITORY/releases/download/v$v/BrewDesk-arm64.dmg" -o "dl/$v.dmg"
  hdiutil attach -nobrowse -mountpoint /tmp/bd "dl/$v.dmg" >/dev/null; cp -R /tmp/bd/BrewDesk.app /Applications/; hdiutil detach /tmp/bd >/dev/null
  sudo cp /etc/hosts /tmp/hosts.orig; echo "127.0.0.1 github.com" | sudo tee -a /etc/hosts >/dev/null
  for n in first second; do
    open "$APP"; sleep 40; shot "$v-$n-open"
    log "$v $n open:"; swift scripts/mac-windows.swift | tee -a out/result.txt
    stop
  done
  sudo cp /tmp/hosts.orig /etc/hosts
done
