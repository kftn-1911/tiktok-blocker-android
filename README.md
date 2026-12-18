# TikTok Blocker for Android

**Stop wasting time on TikTok.** A tiny app that takes TikTok's place on your Android phone, so endless scrolling stops being one tap away.

It's a personal self-control tool. No root, no PC and no account needed.

## Install

1. **Uninstall TikTok**, and any older version of this blocker.
2. Download **[tiktok-blocker.apk](https://github.com/kftn-1911/tiktok-blocker-android/releases/latest/download/tiktok-blocker.apk)** on your phone and tap it.
3. Allow your browser or file manager to install unknown apps if Android asks.
4. Open **TikTok Blocker**, tap **Turn on protection**, then **Activate**.

Step 4 matters: without it, the blocker can be uninstalled like any other app.

Play Protect may warn you, because this app comes from outside the Play Store and uses TikTok's package name. The full source is in this repository if you want to check it or build it yourself.

If Android says the setting is restricted, open Settings → Apps → TikTok Blocker → ⋮ → **Allow restricted settings**, then try step 4 again.

## How it works

- **It takes TikTok's package name.** Android allows one app per package name (`com.zhiliaoapp.musically`) and refuses to replace it with an app signed by someone else.
- **It is a device admin app.** Android refuses to uninstall an active device admin, so the blocker can't simply be removed to make room for TikTok.

It asks for no permissions, has no internet access and requests no admin powers: it can't read your data, lock your phone or erase it.

## Undo

1. In Settings, search for **device admin apps**, choose **TikTok Blocker** and deactivate it.
2. Uninstall it like any other app.

## Limits

- It's a strong speed bump, not a permanent lock. You can always undo it with the steps above.
- It covers the main TikTok app only. TikTok Lite and regional versions use other package names.
- The TikTok website still works in a browser. A DNS filter can block that.

## Testing

Tested on an Android 17 emulator: uninstalling is refused while protection is on, both on screen and over `adb`, and works again after turning it off. The Play Store's own Uninstall button has not been tested yet.

## Build it yourself

Needs Windows PowerShell, the [Android SDK](https://developer.android.com/studio) and a JDK (17 or newer).

```powershell
.\build.ps1      # builds build\tiktok-blocker.apk
.\install.ps1    # optional: replaces TikTok on a phone connected over USB
```

The first build creates your own signing key, `release.jks`. Keep it private.

## Disclaimer

Not affiliated with TikTok or ByteDance. Only install it on your own device.
