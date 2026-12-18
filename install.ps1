# Removes TikTok (or an older blocker) from ONE connected phone and installs the blocker.
# Needs: adb on PATH, USB debugging enabled, build\tiktok-blocker.apk (run build.ps1 first).
# With several devices connected, pass the serial from `adb devices`: .\install.ps1 -Serial XXXX
param([string]$Serial)
$ErrorActionPreference = "Stop"
$pkg = "com.zhiliaoapp.musically"
$target = if ($Serial) { @("-s", $Serial) } else { @("-d") }

adb @target get-state
if ($LASTEXITCODE) { throw "Connect exactly one phone, or pass -Serial." }
adb @target uninstall $pkg    # fails harmlessly if nothing is installed
adb @target install "$PSScriptRoot\build\tiktok-blocker.apk"
if ($LASTEXITCODE) { throw "Install failed" }
adb @target shell am start -n "$pkg/blocker.MainActivity"
Write-Host "Now tap 'Turn on protection' on the phone."
