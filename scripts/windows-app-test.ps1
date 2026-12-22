$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force out, dl | Out-Null
$base = "https://github.com/$env:GITHUB_REPOSITORY/releases/download"
function Get-Installer($tag) {
  $f = "dl/$tag.exe"
  Invoke-WebRequest "$base/$tag/BrewDesk-x64.exe" -OutFile $f
  return (Resolve-Path $f).Path
}
function Install($exe) {
  Start-Process $exe -ArgumentList '/S' -Wait
  $app = Get-ChildItem "$env:LOCALAPPDATA\Programs" -Recurse -Filter BrewDesk.exe | Select-Object -First 1
  if (-not $app) { throw 'BrewDesk.exe not found after install' }
  "$($app.VersionInfo.ProductVersion)" | Add-Content out/result.txt
  return $app.FullName
}
function Shot($name) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  [System.Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save("$PWD/out/$name.png")
}
function Run($app, $name, $mode) {
  Start-Process $app -ArgumentList '--remote-debugging-port=9222'
  Start-Sleep 45
  Shot $name
  node scripts/cdp.mjs $mode | Tee-Object -Append out/result.txt
  if ($LASTEXITCODE -ne 0) { throw "$name failed" }
  Start-Sleep 5
  Get-Process BrewDesk -ErrorAction SilentlyContinue | Stop-Process -Force
}
$new = Get-Installer $env:NEW_TAG
if ($env:OLD_TAG) {
  $old = Get-Installer $env:OLD_TAG
  # keep the old app from updating itself before we install the new one
  $hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
  Add-Content $hosts "`n127.0.0.1 github.com"
  Run (Install $old) '1-old' 'mark'
  Run (Install $new) '2-updated' 'check'
} else {
  Run (Install $new) '1-fresh' 'open'
}
