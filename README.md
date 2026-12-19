# TikTok Blocker for Android

**Stop wasting time on TikTok.** A tiny hidden app that takes TikTok's place on your Android phone, installed with one `adb` script. No root needed.

## Install

You need a Windows PC, [adb](https://developer.android.com/tools/releases/platform-tools) on your PATH, and a phone with **USB debugging** on.

1. Download `tiktok-blocker.apk` and `install.ps1` from the [latest release](https://github.com/kftn-1911/tiktok-blocker-android/releases/latest) into the same folder.
2. Connect the phone, open PowerShell in that folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

It removes TikTok and its data, installs the blocker and protects it. It should end with `Block is ON`. Add `-Status` to check later without changing anything.

Installing the APK by tapping it isn't enough: the script is what turns the protection on.

## How it works

- **It takes TikTok's package name.** Android allows one app per package name (`com.zhiliaoapp.musically`) and refuses to replace it with an app signed by someone else.
- **It is a device admin app.** Android refuses to uninstall an active device admin, so the blocker can't simply be removed to make room for TikTok.
- **It stays out of sight.** It has no icon and appears in Settings as "Sys Cfg Cache", so it's easy to forget about.

It asks for no permissions, has no internet access and requests no admin powers: it can't read your data, lock your phone or erase it.

## Undo

1. In Settings, search for **device admin apps**, choose **Sys Cfg Cache** and deactivate it.
2. Uninstall it under Settings → Apps.

## Limits

- It's a strong speed bump, not a permanent lock. You can always undo it with the steps above.
- It covers the main TikTok app only. TikTok Lite and regional versions use other package names.
- The TikTok website still works in a browser. A DNS filter can block that.

## Testing

Tested on an Android 17 emulator: uninstalling is refused while the block is on, and the undo steps work. The Play Store's own Uninstall button has not been tested yet.

## Build it yourself

Needs Windows PowerShell, the [Android SDK](https://developer.android.com/studio) and a JDK (17 or newer). Run `.\build.ps1`, then `.\install.ps1`. The first build creates your own signing key, `release.jks`. Keep it private.

## Disclaimer

Not affiliated with TikTok or ByteDance. Only install it on your own device.
