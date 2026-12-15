# BOOP-BUG-0001: `flutter build ios --simulator` fails on Xcode 27

**Legacy ID:** `BUG-001` (same story; not a new allocation).

**Status:** Proposed. A workaround exists.

## Context

Running `flutter build ios --simulator` with Flutter 3.38.7 and Xcode 27.2
fails with:

```
Binary .../Flutter.framework/Flutter does not contain architectures "arm64 x86_64".
```

The analysis is in
[research/ios-xcode-27.md](../research/ios-xcode-27.md).

## Workaround

Run `flutter run -d <simulator-udid>` instead. It builds only the active
simulator architecture and works.

## Open questions

- Which fix does the user want?
  - Upgrade the shared Flutter SDK to a release that handles Xcode 27. This
    is not yet verified; it would also unblock
    [BOOP-CHORE-0001](BOOP-CHORE-0001-dependency-upgrades.md).
  - Keep the workaround.
  - Use an older Xcode.

  The shared SDK is not to be upgraded without the user's say.

## Remaining work

- Confirm whether a newer Flutter stable fixes this, by checking its
  release notes or source.
- Apply the fix once the user decides.
