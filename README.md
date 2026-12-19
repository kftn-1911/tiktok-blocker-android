# TikTok Blocker for Android

**Stop wasting time on TikTok.** This stops TikTok from being installed on your Android phone, using `adb`. No root and no device admin.

## Install

You need:
- Windows PowerShell, the [Android SDK](https://developer.android.com/studio), a JDK (17 or newer) and `adb` on your PATH
- a phone with **USB debugging** on and a **Guest profile** (switch to Guest once, then switch back, to create it)

Download or clone this repository, connect the phone, and run these in its folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The second command removes TikTok and its data, then turns on the block. Keep the phone unlocked and allow the install if it asks. It should end with `Block is ON`. Add `-Status` to check later without changing anything.

The first build also creates your own signing key, `release.jks`. Keep it private.

### If the phone refuses the install

Some phones block installs from a PC, especially after several in a row. Realme phones show `Failure [-99]`. Install it by hand instead:

1. Copy the blocker to the phone: `adb push build\tiktok-blocker.apk /sdcard/Download/`
2. On the phone, open it from Downloads and tap **Install**. Play Protect may warn you, because it uses TikTok's package name.
3. Run `install.ps1` again straight away. It finds the blocker and moves it to the Guest profile without reinstalling it.

Until step 3 is done, the blocker can still be uninstalled from the Play Store.

## How it works

1. Android identifies apps by package name, and the name is shared by every profile on the phone. All copies must be signed with the same key.
2. This project builds an empty placeholder app with TikTok's package name, `com.zhiliaoapp.musically`, signed with your own key.
3. The placeholder is installed **only in the Guest profile**.

When you try to install TikTok in your main profile, Android refuses, because the name is taken by an app with a different signature. Your main profile doesn't have the placeholder, so the Play Store has nothing to uninstall there.

The placeholder has no code, no icon and no permissions. Android lists it as "Sys Cfg Cache".

## Keep the Guest profile

**Deleting or resetting the Guest profile removes the block.** When you leave Guest mode, don't choose to delete or reset the guest.

## Undo

```powershell
adb uninstall com.zhiliaoapp.musically
```

## Limits

- It's a strong speed bump, not a permanent lock. You can undo it with the command above or by deleting the Guest profile.
- It covers the main TikTok app only. TikTok Lite and regional versions use other package names.
- The TikTok website still works in a browser. A DNS filter can block that.

## Tested on

Realme RMX5010 with Android 16: installing TikTok from the Play Store fails. The phone refused some installs from the PC, so the final setup used the steps for installing by hand. Other phones may handle Guest profiles differently.

## Disclaimer

Not affiliated with TikTok or ByteDance. Only install it on your own device.
