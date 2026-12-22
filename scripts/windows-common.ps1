function Log($m) { $m | Tee-Object -Append out/result.txt | Write-Host }
function Ver($p) { (Get-Item $p).VersionInfo.ProductVersion }
function Find-App { (Get-ChildItem "$env:LOCALAPPDATA\Programs" -Recurse -Filter BrewDesk.exe | Select-Object -First 1).FullName }
function Stop-App { Get-Process BrewDesk -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 3 }
function Shot($name) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  [System.Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save("$PWD/out/$name.png")
}
