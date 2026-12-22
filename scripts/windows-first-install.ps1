# A PC without the app: download from the homepage address, double-click style install, restart, uninstall.
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force out, dl | Out-Null
. ./scripts/windows-common.ps1
curl.exe -fsSL https://brewdesk.io/downloads/BrewDesk-x64.exe -o dl/setup.exe
$sig = Get-AuthenticodeSignature dl/setup.exe
Log "installer version $(Ver dl/setup.exe)"
Log "signature $($sig.Status) signer=$($sig.SignerCertificate.Subject)"
Start-Process (Resolve-Path dl/setup.exe).Path
Start-Sleep 4; Shot '1-installing'
for ($i = 0; $i -lt 36 -and -not (Get-Process BrewDesk -ErrorAction SilentlyContinue); $i++) { Start-Sleep 5 }
Log "app started by itself after install: $([bool](Get-Process BrewDesk -ErrorAction SilentlyContinue))"
Start-Sleep 30; Shot '2-first-run'
$app = Find-App
Log "installed to $($app.Replace($env:LOCALAPPDATA,'%LOCALAPPDATA%'))"
$links = @("$([Environment]::GetFolderPath('Desktop'))\BrewDesk.lnk", "$([Environment]::GetFolderPath('Programs'))\BrewDesk.lnk")
Log "desktop shortcut: $(Test-Path $links[0])  start menu shortcut: $(Test-Path $links[1])"
Stop-App
Start-Process $links[0]
Start-Sleep 40; Shot '3-restart'
Log "running after restart from shortcut: $([bool](Get-Process BrewDesk -ErrorAction SilentlyContinue))"
Stop-App
$un = Join-Path (Split-Path $app) 'Uninstall BrewDesk.exe'
Start-Process $un -ArgumentList '/S' -Wait
Start-Sleep 30
Log "after uninstall: app file=$(Test-Path $app) desktop link=$(Test-Path $links[0]) start link=$(Test-Path $links[1]) user data=$(Test-Path "$env:APPDATA\brewdesk-desktop")"
$reg = Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -ErrorAction SilentlyContinue | Where-Object DisplayName -like 'BrewDesk*'
Log "after uninstall: listed in installed apps=$([bool]$reg)"
Shot '4-uninstalled'
