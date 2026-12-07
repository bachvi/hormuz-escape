# Hormuz Escape — Flutter (native)

Native Flutter + Flame rewrite of Hormuz Escape. **No WebView, no embedded
HTML.** The game loop, physics, collisions, rendering and UI are all
Dart/Flame. All user-facing text is English (global release).

## What it is

Top-down arcade survival: steer a neutral merchant ship through a strait,
dodging mines, missiles, drone boats, patrol ships and aircraft. 7 stages,
4,200 m total. One-finger steering with ship inertia, hold BOOST to speed
up, SMOKE breaks off chasing drone boats. Near-miss combos, container
pickups, crew rescue, 4 ships (Fishing Boat, Container Ship, Oil Tanker,
LNG Carrier with shield).

Sprites are drawn with Flame canvas vector drawing in the same flat
top-down style as the original 12 PNG assets (those PNGs have a sea
background baked in, so they are reference only — see the design doc).
No country names, no flags, no real-world events.

## Run

```sh
flutter pub get
flutter run
```

## Build Android (debug APK)

The APK is built by GitHub Actions on every push to `flutter/` (see
`.github/workflows/flutter-android.yml`): open the repo on GitHub →
**Actions** → the latest run → **Artifacts** → `hormuz-escape-debug-apk`,
download the zip and install `app-debug.apk` on your phone (see the
sideload note in the repo README).

To build locally instead, you need Flutter 3.50.2, JDK 17, Android SDK
with API 36, build-tools 36.0.0 and NDK 28.2.13676358, plus Gradle 9.5.0
(the wrapper downloads it on first build):

```sh
flutter pub get
flutter build apk --debug
# APK: build/app/outputs/flutter-apk/app-debug.apk
```

Notes:

- `android/gradle.properties` uses `-Xmx3G` (instead of the Flutter
  template's `-Xmx8G`) so the build also fits on a 7 GB CI runner.
- The Gradle wrapper jar and the Android launcher icons are binaries
  and are not stored in this repo; CI generates them
  (`gradle wrapper`, plus placeholder `mipmap/ic_launcher.png` files).
  Replace the placeholder icons with real ones before a store release.
  The iOS AppIcon PNGs are likewise not in the repo yet — add them
  before building on a Mac.
- Local builds did not work on the original dev machine (2026-12-07):
  its sandbox egress proxy blocks raw TCP from Java processes, so
  Gradle cannot download its dependencies there. If you build on a
  similar sandbox, enable direct network protocols (`other_tcp`) for
  the assistant, or just use the GitHub Actions build above.

## Build iOS

iOS cannot be built on Linux — it needs macOS + Xcode. The code is
iOS-ready (standard Flutter project, portrait, no platform-specific
plugins): open `ios/Runner.xcworkspace` on a Mac and build, or use a CI
runner with macOS.

## Missions — known limitation (first build)

Missions track the current session (see `lib/game_data.dart`):
sail 1,500 m in one run without a hit, rescue 2 crew (session total),
10 near-misses in one run. True daily missions — progress saved by local
date, reset at 00:00 local time — are the planned follow-up, as specified
in `../HORMUZ_ESCAPE_DESIGN.md` section 8.
