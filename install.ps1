# Yen's Macros one-line installer. Run this in PowerShell:
#   irm https://raw.githubusercontent.com/yensobased1/yens-macros/main/install.ps1 | iex
# It downloads yens_macros.exe from this repo, checks its SHA-256, puts it in
# %LOCALAPPDATA%\YensMacros, adds a Start menu shortcut and starts it.
$ErrorActionPreference = 'Stop'
$base = 'https://raw.githubusercontent.com/yensobased1/yens-macros/main'
$dir  = Join-Path $env:LOCALAPPDATA 'YensMacros'
$exe  = Join-Path $dir 'yens_macros.exe'
$tmp  = "$exe.download"

New-Item -ItemType Directory -Force $dir | Out-Null
Write-Host "Downloading Yen's Macros..."
Invoke-WebRequest "$base/yens_macros.exe" -OutFile $tmp -UseBasicParsing
$sums = (Invoke-WebRequest "$base/SHA256SUMS.txt" -UseBasicParsing).Content
if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }
$want = ($sums -split '\s+')[0].ToLower()
$got  = (Get-FileHash $tmp -Algorithm SHA256).Hash.ToLower()
if ($want -ne $got) {
    Remove-Item $tmp -Force
    throw "The download didn't match its checksum, so nothing was installed. Try again later."
}
Get-Process yens_macros -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Move-Item -Force $tmp $exe

$lnk = Join-Path ([Environment]::GetFolderPath('Programs')) "Yen's Macros.lnk"
$shell = New-Object -ComObject WScript.Shell
$s = $shell.CreateShortcut($lnk)
$s.TargetPath = $exe
$s.WorkingDirectory = $dir
$s.Save()

Write-Host "Installed to $exe (checksum OK) and added Yen's Macros to the Start menu."
Start-Process $exe
