# Replaces TikTok on the connected phone with the hidden blocker.
# Needs adb on PATH, USB debugging enabled, and build\tiktok-blocker.apk (run build.ps1 first).
#   .\install.ps1                  one phone connected
#   .\install.ps1 -Serial XXXX     several connected (serial from `adb devices`)
param([string]$Serial)
$pkg = "com.zhiliaoapp.musically"
$apk = "$PSScriptRoot\build\tiktok-blocker.apk"
$target = if ($Serial) { @("-s", $Serial) } else { @("-d") }

if (-not (Test-Path $apk)) { throw "Run build.ps1 first." }
adb @target get-state | Out-Null
if ($LASTEXITCODE) { throw "Connect exactly one phone, or pass -Serial." }

# Updating works if an earlier blocker with the same key is there. If TikTok
# itself is installed the keys differ, so remove it and install again.
adb @target install -r $apk
if ($LASTEXITCODE) {
    Write-Host "Removing what is installed now, then trying again."
    adb @target shell pm uninstall $pkg
    adb @target install $apk
    if ($LASTEXITCODE) { throw "Install failed" }
}
Write-Host "Blocker installed."
