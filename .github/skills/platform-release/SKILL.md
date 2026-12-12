---
name: platform-release
description: Prepare boop for a release build or store submission on Android, iOS or Web, covering app identity, icons and splash assets, versioning, signing and on-device behaviour. Use only for the platforms the user names.
---

# Platform release

Work only on the platforms the user asked for. Do not touch the others.
Signing secrets never enter the repository or chat. `.aiignore` exclusions
are not a security boundary.

## Shared

- **Version.** `version:` in `pubspec.yaml` (currently `0.1.0+1`) sets the
  build name and number for every platform. Bump it only when asked.
- **Identity.** The app id is `club.lowxp.boop` everywhere. The display name
  is "boop.".
- **Pre-flight.** Run the project check from AGENTS.md (format, analyse,
  test) before any release build.

## Android (`android/`)

- **Config.** `android/app/build.gradle.kts` holds `applicationId`,
  `namespace` and the SDK levels. The release `signingConfig` currently uses
  the debug keys.
- **Signing.** Use a `key.properties` file and a keystore kept outside the
  repository. `android/.gitignore` already ignores `key.properties`, `*.jks`
  and `*.keystore`. Ask the user for the keystore location; never generate or
  commit keys yourself.
- **Assets.**
  - Launcher icons: `android/app/src/main/res/mipmap-*/`. These are still the
    Flutter defaults.
  - Launch colour: `android/app/src/main/res/values/colors.xml` (Deep Plum
    `#23192D`).
- **Build.** `flutter build appbundle` for Play, or `flutter build apk` for
  sideloading.

## iOS (`ios/`)

- **Config.** `ios/Runner.xcodeproj` sets the bundle id and the iOS 15
  minimum. `ios/Runner/Info.plist` holds the display name and the
  `UIApplicationSceneManifest`. Keep the UIScene setup in `AppDelegate.swift`;
  iOS 27 needs it.
- **Signing.** Use the team and provisioning profile in Xcode. Do not commit
  `.p12`, `.p8` or `.mobileprovision` files.
- **Assets.**
  - App icon: `ios/Runner/Assets.xcassets/AppIcon.appiconset` (Flutter
    defaults).
  - Launch screen: `ios/Runner/Base.lproj/LaunchScreen.storyboard`.
- **Build.** `flutter build ipa`. Simulator builds through
  `flutter build ios --simulator` currently fail on Xcode 27 (see AGENTS.md
  known issues).

## Web (`web/`)

- **Config.** `web/index.html` and `web/manifest.json` hold the name, theme
  colours and icons. The icons are in `web/icons/` and `web/favicon.png`.
- **Build.** `flutter build web --release`, which writes to `build/web`. Set
  `--base-href` if the app is hosted under a subpath. Haptics do nothing on
  the web.

## Device behaviour

- Install the release artifact on a real device where possible and check:
  - cold start: native launch colour, then the splash
  - all four tabs
  - the theme toggle
  - haptics
  - safe areas
  - rotation and lock behaviour
- **Brand colour duplication.** The native launch colour appears in
  `colors.xml`, `LaunchScreen.storyboard` and `web/`. Change all three
  together.

## Report

For each platform the user asked about, report:

- the artifact path
- the version
- the signing identity used (never the secrets)
- the devices tested
- every step you could not perform or verify, such as store upload,
  notarisation or physical-device install
