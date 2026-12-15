# iOS on Xcode 27: simulator builds and the UIScene lifecycle

These findings come from Phase 1 on Flutter 3.38.7, Xcode 27.2 and the
iOS 27.2 simulator. They support [BOOP-BUG-0001](../stories/BOOP-BUG-0001-ios-simulator-build-xcode-27.md)
and the iOS notes in [README.md](../../../README.md).

## Simulator build fails in lipo thinning

- **Where.** `flutter build ios --simulator` asks for a universal simulator
  build (arm64 + x86_64). Flutter's `thinFramework` runs
  `lipo <binary> -verify_arch arm64 x86_64`. It is defined in
  `packages/flutter_tools/lib/src/build_system/targets/darwin.dart` in the
  Flutter SDK.
- **Symptom.** On Xcode 27, this check fails, and Flutter throws
  `Binary … does not contain architectures "arm64 x86_64"`.
- **Workaround.** `flutter run -d <simulator-udid>` builds only the active
  architecture, so it passes the check and launches normally.
- **Not verified.** Whether a newer Flutter stable changes this check.

## iOS 27 requires the UIScene lifecycle

- **Symptom.** An app built with the iOS 27 SDK without a scene manifest
  crashes at launch with "UIScene life cycle is required for apps built with
  this SDK".
- **Fix applied.** We applied Flutter 3.38.7's own UIScene migration
  template by hand:
  - `ios/Runner/AppDelegate.swift` adopts `FlutterImplicitEngineDelegate`
    and registers plugins in `didInitializeImplicitFlutterEngine`.
  - `ios/Runner/Info.plist` gains a `UIApplicationSceneManifest` using
    `FlutterSceneDelegate` and the `Main` storyboard.
- **Not used.** Flutter's global `enable-uiscene-migration` flag
  (`flutter_tools/lib/src/features.dart`) was deliberately left off, so the
  user's shared SDK config stays unchanged.
- **Caution.** Do not revert these files.
