# TikTok Blocker for Android

**Stop wasting time on TikTok.** A tiny hidden app that takes TikTok's place on your Android phone, installed with `adb`. No root and no device admin.

## Install

You need Windows PowerShell, the [Android SDK](https://developer.android.com/studio), a JDK (17 or newer), `adb` on your PATH, and a phone with **USB debugging** on.

Download or clone this repository, connect the phone, and run these in its folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The first builds the blocker. The second removes TikTok and its data, then installs the blocker in its place.

The first build also creates your own signing key, `release.jks`. Keep it private.

## How it works

Android allows one app per package name and refuses to replace it with an app signed by someone else. The blocker uses TikTok's package name, `com.zhiliaoapp.musically`, so TikTok can't be installed over it.

It has no code, no icon and no permissions. In Settings it appears as "Sys Cfg Cache", so it's easy to forget about.

## Undo

Uninstall "Sys Cfg Cache" under Settings → Apps, or run:

```powershell
adb uninstall com.zhiliaoapp.musically
```

## Limits

- **It's a speed bump, not a lock.** The blocker can be uninstalled like any other app, including from TikTok's page in the Play Store. TikTok can then be installed again.
- It covers the main TikTok app only. TikTok Lite and regional versions use other package names.
- The TikTok website still works in a browser. A DNS filter can block that.

## Disclaimer

Not affiliated with TikTok or ByteDance. Only install it on your own device.
