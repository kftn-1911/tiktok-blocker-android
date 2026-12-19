# Builds build\tiktok-blocker.apk.
# Needs: Android SDK (build-tools + a platform) and a JDK (17 or newer).
# Signs with release.jks, created on first run. Keep that file and its password
# file private and backed up: updates must be signed with the same key.
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
function Assert-Ok($step) { if ($LASTEXITCODE) { throw "$step failed" } }

$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA\Android\Sdk" }
$bt  = (Get-ChildItem "$sdk\build-tools" | Sort-Object { [version]($_.Name -replace '-.*') } | Select-Object -Last 1).FullName
$jar = "$((Get-ChildItem "$sdk\platforms" | Sort-Object { [double]($_.Name -replace '^android-([\d.]+).*', '$1') } | Select-Object -Last 1).FullName)\android.jar"
if (-not $env:JAVA_HOME) {
    $jdk = Get-ChildItem "C:\Program Files\Microsoft\jdk-*" -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
    if (-not $jdk) { throw "No JDK found. Set JAVA_HOME." }
    $env:JAVA_HOME = $jdk.FullName
}
$java = "$env:JAVA_HOME\bin"

if (Test-Path build) { Remove-Item -Recurse -Force build }
New-Item -ItemType Directory build\classes, build\gen | Out-Null

& "$bt\aapt2.exe" compile --dir res -o build\res.zip; Assert-Ok "aapt2 compile"
& "$bt\aapt2.exe" link -o build\unsigned.apk -I $jar --manifest AndroidManifest.xml --java build\gen --custom-package blocker `
    --min-sdk-version 24 --target-sdk-version 35 `
    --version-code 2100000000 --version-name 3.0 build\res.zip; Assert-Ok "aapt2 link"
$sources = Get-ChildItem src, build\gen -Recurse -Filter *.java | Select-Object -ExpandProperty FullName
& "$java\javac.exe" --release 11 -cp $jar -d build\classes $sources; Assert-Ok "javac"
$classes = Get-ChildItem build\classes -Recurse -Filter *.class | Select-Object -ExpandProperty FullName
& "$bt\d8.bat" --release --min-api 24 --lib $jar --output build $classes; Assert-Ok "d8"
& "$java\jar.exe" uf build\unsigned.apk -C build classes.dex; Assert-Ok "adding classes.dex"
& "$bt\zipalign.exe" -f -p 4 build\unsigned.apk build\tiktok-blocker.apk; Assert-Ok "zipalign"

if (-not (Test-Path release.jks)) {
    [guid]::NewGuid().ToString("N") | Out-File release.jks.pass -Encoding ascii -NoNewline
    & "$java\keytool.exe" -genkeypair -keystore release.jks -storepass:file release.jks.pass `
        -alias blocker -keyalg RSA -keysize 3072 -validity 18250 -dname "CN=TikTok Blocker"; Assert-Ok "keytool"
}
& "$bt\apksigner.bat" sign --ks release.jks --ks-pass file:release.jks.pass build\tiktok-blocker.apk; Assert-Ok "apksigner sign"
& "$bt\apksigner.bat" verify build\tiktok-blocker.apk; Assert-Ok "apksigner verify"
Write-Host "Built build\tiktok-blocker.apk"
