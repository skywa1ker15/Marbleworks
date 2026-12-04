# MARBLEWORKS

A premium 3D mechanical marble-puzzle game for Android, built in Godot 4.4 (GDScript, Jolt physics). Portrait, touch-first, fully offline, no accounts, no ads, no monetisation.

You operate prebuilt machines (levers, buttons, dials, gates, turntables, lifts, sliding bridges, diverters, conveyors, launchers, magnets, timed gates, sequence locks), then release a real-physics marble and guide it to the cup.

## Content
- **30 levels in 3 worlds**: Wooden Wonders (1-10), Sweet Factory (11-20), The Clockwork Lab (21-30). Each has an objective, difficulty, 3 progressive hints, gems, a par and a scripted solution.
- **Stars**: 1 = reach the cup, 2 = moves <= par, 3 = collect every gem.
- **Progression**: local save, unlocks, 10 marble skins, 7 trails, 3 track themes, statistics, completion %, per-level bests.
- **Audio**: 66 fully synthesised sounds (material-aware rolling/impacts, mechanisms, UI) and 4 music tracks; separate music/SFX volume and mute.
- **Settings**: music, SFX, camera sensitivity, graphics quality (Low/Medium/High), haptics, reset progress (with confirmation).
- **Controls**: tap mechanisms; one-finger drag orbits, two-finger pinch zooms/pans, camera reset button.

## Project layout
| Path | Purpose |
|---|---|
| `scripts/art`, `scripts/art/shaders` | procedural geometry, materials, lighting/environment (no imported art) |
| `scripts/marble`, `scripts/mech`, `scripts/level`, `scripts/camera` | marble, mechanisms, level builder/runtime, orbit camera |
| `scripts/levels/world{1,2,3}.gd` | the 30 level definitions (DSL: `docs/LEVELS.md`) |
| `scripts/core`, `scripts/ui` | save data, quality, game flow, UI screens |
| `tools/audiogen` | offline audio synthesis (`python3 tools/audiogen/build_all.py`); see `docs/AUDIO.md` |
| `tools/android` | Godot-to-APK pipeline; see `tools/android/README.md` |
| `tests/` | validator, save, audio and smoke tests |

## Running the tests
```
tools/reimport.sh                                   # rebuild class cache once
godot --headless --fixed-fps 120 --path . --script tests/validate_levels.gd         # all 30 levels
godot --headless --path . res://tests/test_save.tscn
godot --headless --path . --script tests/audio_test.gd
godot --headless --path . res://tests/smoke_game.tscn
```
The level validator checks, for every level, that the scripted solution wins with moves <= par and all gems, that releasing without any input does **not** win, and that the solution survives +-0.12 s timing jitter.

## Building the APK
`tools/android/build_apk.sh /path/to/project build/MARBLEWORKS.apk --abis arm64-v8a,armeabi-v7a --compress-libs` (needs the toolchain set up by `tools/android/setup_android_toolchain.sh`; first run needs network access to dl.google.com and Maven Central). The APK is **debug-signed** with the standard Android debug key: installable for sideloading, not for store release.

## Compatibility
Android 7.0+ (minSdk 24), OpenGL ES 3 / Vulkan capable device, arm64-v8a and armeabi-v7a. Only the VIBRATE permission; no INTERNET.

## Known limitations
- The APK has been built and statically checked (signature, alignment, manifest, contents; the game data runs in desktop Godot from the APK's asset tree) but **has not been run on an Android device or emulator**, so on-device startup, performance (60 FPS target) and haptics are unverified.
- Audio was judged from spectrograms and loudness metrics only; music/SFX balance has not been auditioned by ear.
- Visual tuning was done through software-rendered screenshots (lavapipe) only.
- The Android back button and real haptics are untested.
