# Install the previous release, then let the app update itself (no installer run by us).
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force out, dl | Out-Null
. ./scripts/windows-common.ps1
$f = 'dl/old.exe'
Invoke-WebRequest "https://github.com/$env:GITHUB_REPOSITORY/releases/download/v1.0.55/BrewDesk-x64.exe" -OutFile $f
Start-Process (Resolve-Path $f).Path -ArgumentList '/S' -Wait
$app = Find-App
Log "installed $(Ver $app)"
$hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
$orig = Get-Content $hosts
Add-Content $hosts "`n127.0.0.1 github.com"
Start-Process $app -ArgumentList '--remote-debugging-port=9222'
Start-Sleep 45
node scripts/cdp.mjs mark | Tee-Object -Append out/result.txt
Start-Sleep 5; Stop-App
Set-Content $hosts $orig; ipconfig /flushdns | Out-Null
Log 'launching normally, waiting for the app to update itself'
Start-Process $app
$last = ''; $done = $false
for ($i = 1; $i -le 60; $i++) {
  Start-Sleep 5
  $v = if (Test-Path $app) { Ver $app } else { 'missing' }
  $n = @(Get-Process BrewDesk -ErrorAction SilentlyContinue).Count
  $state = "version=$v running=$($n -gt 0)"
  if ($state -ne $last) { Log "t=$($i*5)s $state"; Shot "t$($i*5)"; $last = $state }
  if ($v -like '1.0.56*' -and $n -gt 0) { $done = $true; break }
}
Start-Sleep 40; Shot 'after-update'
Log "self-update done: $done"
Stop-App
Start-Process $app -ArgumentList '--remote-debugging-port=9222'
Start-Sleep 45; Shot 'relaunch'
node scripts/cdp.mjs check | Tee-Object -Append out/result.txt
Stop-App
if (-not $done) { exit 1 }
