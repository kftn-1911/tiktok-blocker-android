# Blocks TikTok by keeping a placeholder with its package name in the phone's
# Guest profile only. The main profile then has nothing to uninstall.
# Needs adb on PATH, USB debugging enabled, and build\tiktok-blocker.apk (run build.ps1 first).
#   .\install.ps1                  one phone connected
#   .\install.ps1 -Serial XXXX     several connected (serial from `adb devices`)
#   .\install.ps1 -Status          only show whether the block is on
param([string]$Serial, [switch]$Status)
$pkg = "com.zhiliaoapp.musically"
$apk = "$PSScriptRoot\build\tiktok-blocker.apk"
# The outer @() matters: without it a single "-d" becomes a string and is split into characters.
$target = @(if ($Serial) { "-s", $Serial } else { "-d" })

adb @target get-state | Out-Null
if ($LASTEXITCODE) { throw "Connect exactly one phone, or pass -Serial." }

# `pm list users` prints UserInfo{id:name:flags}, flags in hex. 0x4 = guest, 0x100 = temporary.
$guest = $null
$others = @()
foreach ($line in (adb @target shell pm list users)) {
    if ($line -match 'UserInfo\{(\d+):.*:([0-9a-fA-F]+)\}') {
        $flags = [Convert]::ToInt64($Matches[2], 16)
        if ($flags -band 0x4) { $guest = $Matches[1]; $temporary = [bool]($flags -band 0x100) }
        else { $others += $Matches[1] }
    }
}
if (-not $guest) { throw "No Guest profile found. Switch to Guest once on the phone, switch back, then run this again." }
if ($temporary) { throw "This phone deletes its Guest profile after each use, so the block would not last." }

function Test-Installed($user) {
    [bool](adb @target shell pm list packages --user $user $pkg | Where-Object { $_.Trim() -eq "package:$pkg" })
}
function Test-Blocked { (Test-Installed $guest) -and -not (Test-Installed 0) }

if ($Status) { if (Test-Blocked) { "Block is ON" } else { "Block is OFF" }; return }
# The blocker has a fixed version code. If it is already on the phone, keep it, so
# there is never a moment without a block. Otherwise remove TikTok and install it.
$isBlocker = [bool](adb @target shell dumpsys package $pkg | Select-String "versionCode=2100000000 ")
if (-not $isBlocker) {
    if (-not (Test-Path $apk)) { throw "Run build.ps1 first." }
    adb @target shell pm uninstall $pkg | Out-Null
    Write-Host "Installing. If the phone asks, allow it."
    adb @target install $apk
    if ($LASTEXITCODE) { throw "Install failed, so TikTok is NOT blocked. Unlock the phone, run this again and allow the install." }
}
# Some phones ignore `install --user`, so add it to Guest, then take it out of the rest.
adb @target shell pm install-existing --user $guest $pkg
if (-not (Test-Installed $guest)) { throw "Could not add the blocker to the Guest profile." }
foreach ($user in $others) {
    if (Test-Installed $user) { adb @target shell pm uninstall --user $user $pkg | Out-Null }
}
if (Test-Blocked) { "Block is ON" } else { throw "The blocker is not only in the Guest profile. The block is not reliable." }
