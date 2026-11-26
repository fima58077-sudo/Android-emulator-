# Android Emulator for iOS — source project

SwiftUI prototype for iOS 15+: Material You-inspired interface, Android 10 x86 ISO download, ISO import through Files, and Basic/JIT mode selection.

## Important limitations

This project is currently a **download/import interface prototype**. It does not boot Android yet. A real Android x86 emulator requires a compatible virtualization/emulation engine ported and integrated for iOS (for example, a suitably built QEMU), plus device-specific testing. An ISO file alone cannot run Android.

The JIT option is currently a selectable UI setting only. The app cannot enable JIT by itself or guarantee that iOS permits it. The selected mode is reported in the launch placeholder.

## Build using GitHub Actions

1. Create a GitHub repository and upload all files from this ZIP.
2. Open **Actions**.
3. Run **Build unsigned IPA** (or push to main/master).
4. Download the `AndroidEmulator-unsigned-ipa` artifact from the completed workflow.

The IPA is unsigned. Installation requires a signing/install method compatible with your iPhone and iOS version.

## ISO source

`https://archive.org/download/androidx86-10-isos/Android%2010%20x86%20%28Eng%29.iso`
