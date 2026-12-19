# Removes TikTok from the connected phone, installs the hidden blocker and
# protects it from being uninstalled.
# Needs adb on PATH and USB debugging enabled. Uses tiktok-blocker.apk next to
# this script (from a release) or build\tiktok-blocker.apk (from build.ps1).
#   .\install.ps1                  one phone connected
#   .\install.ps1 -Serial XXXX     several connected (serial from `adb devices`)
#   .\install.ps1 -Status          only show whether the block is on
param([string]$Serial, [switch]$Status)
$pkg = "com.zhiliaoapp.musically"
$admin = "$pkg/blocker.AdminReceiver"
$target = if ($Serial) { @("-s", $Serial) } else { @("-d") }

function Test-Protected { [bool](adb @target shell dumpsys device_policy | Select-String -SimpleMatch $admin) }

adb @target get-state | Out-Null
if ($LASTEXITCODE) { throw "Connect exactly one phone, or pass -Serial." }
if ($Status) { if (Test-Protected) { "Block is ON" } else { "Block is OFF" }; return }

$apk = "$PSScriptRoot\tiktok-blocker.apk", "$PSScriptRoot\build\tiktok-blocker.apk" |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $apk) { throw "tiktok-blocker.apk not found. Download it from the release or run build.ps1." }

# If the blocker is already protected, update it in place instead of removing it.
if (-not (Test-Protected)) { adb @target shell pm uninstall $pkg | Out-Null }
adb @target install -r $apk
if ($LASTEXITCODE) { throw "Install failed" }
adb @target shell dpm set-active-admin --user 0 $admin
if (Test-Protected) { "Block is ON" } else { throw "Installed, but uninstall protection could not be turned on." }
