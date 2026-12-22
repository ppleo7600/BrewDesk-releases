#!/usr/bin/env bash
# Where do the homepage download addresses go today? Public URLs only.
set -uo pipefail
gh_dl=https://github.com/ppleo7600/BrewDesk-releases/releases/latest/download
site=https://brewdesk.io/downloads
mkdir -p dl; i=0; fail=0
for url in "$site/BrewDesk-android.apk" "$gh_dl/BrewDesk-x64.exe" "$gh_dl/BrewDesk-arm64.dmg" "$gh_dl/BrewDesk-x64.dmg" \
           "$site/BrewDesk-x64.exe" "$site/BrewDesk-arm64.dmg" "$site/BrewDesk-x64.dmg"; do
  i=$((i+1)); echo "=== $url"
  # drop the signed query string of the final storage address
  curl -sSIL "$url" | tr -d '\r' | grep -iE '^(HTTP/|location:|cache-control:|age:|cf-cache-status:)' | sed -E 's/(release-assets[^?]*)\?.*/\1?.../'
  curl -fsSL "$url" -o "dl/$i" || { echo "download failed"; fail=1; continue; }
  echo "sha256 $(sha256sum "dl/$i" | cut -d' ' -f1)"
  case "$url" in
    *.apk) "$(ls "$ANDROID_HOME"/build-tools/*/aapt | tail -1)" dump badging "dl/$i" | grep -oE "versionCode='[0-9]+' versionName='[^']+'" ;;
    *.exe) 7z e -so "dl/$i" '$PLUGINSDIR/app-64.7z' > dl/app.7z 2>/dev/null; 7z e -y -odl/x dl/app.7z BrewDesk.exe >/dev/null 2>&1; exiftool -s3 -ProductVersion dl/x/BrewDesk.exe ;;
  esac
done
echo "=== release assets"
curl -fsSL "https://api.github.com/repos/$GITHUB_REPOSITORY/releases?per_page=10" |
  jq -r '.[] | select(.draft|not) | .tag_name as $t | .assets[] | select(.name|test("\\.(apk|exe|dmg)$")) | "\($t) \(.name) \(.digest)"'
exit $fail
