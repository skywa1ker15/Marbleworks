# Godot 4.4.1 project -> debug-signed Android APK (no Godot export templates)

```
tools/android/
  build_apk.sh                  # the pipeline (auto-runs setup on first use)
  setup_android_toolchain.sh    # idempotent: SDK pieces, debug keystore, Gradle cache warm-up
  extract_pck.py                # .pck -> res:// tree (MD5-verified)
  make_icon.py                  # procedural launcher icon (mint/turquoise marble on cream, adaptive + legacy)
  template/                     # the Android Gradle project (app module) mirroring Godot's official template
```

## Commands

```bash
# one-time (build_apk.sh does this automatically if missing; ~2-3 min, ~1.3 GB in /opt/andr)
tools/android/setup_android_toolchain.sh

tools/android/build_apk.sh <godot_project_dir> <output.apk> \
    [--package com.marbleworks.game] [--label MARBLEWORKS] \
    [--version-code N] [--version-name X] \
    [--orientation portrait|landscape|reverseLandscape|sensorPortrait|fullSensor...] \
    [--abis arm64-v8a,armeabi-v7a] [--compress-libs] [--no-run-check]
```

* `--compress-libs` deflates the native libs inside the APK and sets `extractNativeLibs=true` (the
  system extracts them at install). It shrinks the download a lot (see sizes below) at the price of
  ~2x on-device disk use for the libs and a slightly slower install.
* Defaults: label = `application/config/name` of the project, orientation = `display/window/handheld/orientation`
  if present else **portrait**, ABIs arm64-v8a + armeabi-v7a, package `com.marbleworks.game`, v1.0 / code 1.
* Env: `ANDR_HOME` (default `/opt/andr`), `GODOT_BIN` (default `/opt/gd/godot`, must be 4.4.1),
  `GRADLE_NO_DAEMON=1`, `KEEP_WORK=0` (delete the per-output work dir afterwards; each is ~0.5-1 GB).
* The user's project is never modified: it is mirrored into `$ANDR_HOME/work/<apkname>-<hash>/proj`.
  Any `export_presets.cfg` / `android/` dir in the project is ignored (the pipeline writes its own preset).

## What it does (all offline-capable after setup)

1. **Pack with the headless editor, no templates.** Mirrors the project, forces
   `rendering/textures/vram_compression/import_etc2_astc=true`, runs `godot --headless --import`, then
   `--export-pack PackOnly game.pck` with a throw-away **Linux** preset (`texture_format/etc2_astc=true`,
   `s3tc_bptc=false`, so imported textures are the ETC2/ASTC variants phones need). `--export-pack`
   verified to need no export templates. (Using the Android preset instead would demand the Android SDK /
   build template inside the editor, so it is avoided.)
2. **`.pck` -> individual files.** `extract_pck.py` unpacks the PCK (format 2 as written by 4.4.1; v3 also
   handled; every file MD5-checked against the PCK directory) into `assets/` with the res:// path preserved:
   `project.binary`, `.godot/imported/*.ctex|.sample|...`, `.godot/exported/...`, `*.gdc`, `*.remap`,
   `*.import`, `.godot/global_script_class_cache.cfg`, `uid_cache.bin`, ... plus `assets/_cl_` (the
   command-line file, 4 zero bytes = 0 arguments, like the official exporter writes).
3. **Gradle/AGP build.** `template/` = AGP 8.7.3 app module, `compileSdk/targetSdk 34`, `minSdk 24`,
   depends on `org.godotengine:godot:4.4.1.stable` (+`androidx.fragment:fragment:1.7.1`, which the AAR
   declares only as a runtime dep but `GodotActivity` extends `FragmentActivity`). `GodotApp extends GodotActivity`,
   portrait, `resizeableActivity=true`, `glEsVersion 0x00030000` required, `android.hardware.vulkan.level/version`
   not required, only `VIBRATE`, **no INTERNET**, black `GodotAppMainTheme`/`GodotAppSplashTheme`,
   `isGame`, `largeHeap`, `allowBackup=false`. Game data goes in as the app's `assets/` source dir with Godot's
   own `ignoreAssetsPattern` (so the `.godot` dot-directory is kept). Signed with `$ANDR_HOME/debug.keystore`
   (alias `androiddebugkey`, passwords `android`; a generated **development** key, not a release credential).
   Release build type (not debuggable), unminified, lint off. APK signature scheme v2 (v1 is unnecessary for minSdk 24).
4. **Verify** (printed every build): `zipalign -c`, `apksigner verify --print-certs`, `aapt2 dump badging` summary,
   and a *run-check*: the APK's `assets/` tree is unzipped and run with the desktop 4.4.1 engine
   (`--headless --path assets --quit-after 10`; a project dir that has only `project.binary`, no `project.godot`,
   exactly like the APK asset layout). Non-fatal warning if it fails (a game may legitimately dislike desktop).

## Toolchain facts (this sandbox)

* Google Maven (`maven.google.com`) just HTTP-301-redirects to `dl.google.com`, which was **blocked** at first.
  Everything on Google's side (AGP, aapt2, R8/d8, androidx, and the SDK platform/build-tools zips) lives only
  there, so this pipeline **requires `dl.google.com` to be allowed** (added in a personal environment named
  `marbleworks` for this session). Maven Central, services.gradle.org and plugins.gradle.org are also used by
  Gradle. After `setup_android_toolchain.sh` has run once, builds use `gradle --offline` (cache in
  `$ANDR_HOME/gradle-home`) and need no network at all; if an offline build fails it retries online.
* The *real* SDK pieces are used (platform 34 `android.jar` and build-tools 34.0.0 incl. aapt2/zipalign/apksigner,
  downloaded from `dl.google.com/android/repository/` with SHA-1 checks), not a fabricated stub SDK, since AGP accepted
  them directly. No licence files are written and `android.builder.sdkDownload=false`.
* Java 21 runs Gradle 8.14.3 + AGP 8.7.3 fine (code compiled with `-source/target 17`).
* The AGP approach works; the manual aapt2/d8/apksig pipeline was therefore not needed and is not implemented.

## How the Godot 4.4.1 Android runtime finds the game (evidence + confidence)

Evidence gathered from the actual 4.4.1.stable AAR (`classes.jar` via `javap`, `libgodot_android.so` via `strings`):

* `Godot.onInitNativeLayer` calls `GodotLib.initialize(activity, godot, activity.getAssets(), godotIO, ...)`, handing the
  APK's `AssetManager` to native code. `libgodot_android.so` imports `AAssetManager_fromJava/_open`, `AAsset_read`, has a
  `FileAccessAndroid` class and the literals `res://project.godot`, `res://project.binary`, `--main-pack`, `.pck`.
* In Godot's `ProjectSettings::setup`, after trying a `--main-pack`/`<exe>.pck`, it falls back to loading `res://project.godot`
  or `res://project.binary` through the platform's res:// file access, which on Android is `FileAccessAndroid` = APK `assets/`.
  This is also how the official Gradle export works: each project file is written to `assets/<res:// path>`, and no `.pck`
  is shipped. We reproduce that file set exactly (it comes from the same `export_project_files` code path via the PCK).
* `Godot.getCommandLine` reads `assets/_cl_` (parsed by `CommandLineFileParser`: u32 count, then u32 length + UTF-8 each);
  a missing file is caught and treated as no args, ours has count 0.
* Alternative (not used): ship `game.pck` as an asset/file and pass `--main-pack`; that requires copying the pck out of the APK
  to a real file first (Android cannot mmap an asset path as a normal file) - strictly more moving parts.

Verification done: (a) the extracted tree contains `project.binary` + `.godot/imported/*`; (b) the desktop 4.4.1 engine runs that
exact tree with no `project.godot` (loads a PNG as `.ctex`, a WAV as `.sample`, a compiled `.gdc` script, a `.tscn`);
(c) the built APK contains those files under `assets/` with the dot-directory preserved.
Confidence the engine locates the data in the APK: **high (~90-95%)** based on the layout matching the official exporter.
**Not verified:** actually executing `libgodot_android.so` (bionic/ARM; no device, no emulator, no KVM), the Vulkan/GLES
startup, activity/theme behaviour, install on a real device, and `GodotDownloaderService`/`ProcessPhoenix` merging in practice.

## Measured (test project: 1 PNG, 1 WAV, 1 script, 1 scene)

| variant | APK size |
|---|---|
| arm64-v8a + armeabi-v7a, uncompressed libs (default) | ~152 MB |
| arm64-v8a only, `--compress-libs` | ~25 MB |

First build including downloads ~170 s; unchanged rebuild ~6 s; rebuild after a project change ~20 s (Godot reimport ~14 s).
Output is identical regardless of the project directory's name or spaces in the path.

## Risks / notes

* `libgodot_android.so` is Godot's stock **template_release** build (all modules, stripped): the engine, not the game, dominates size.
  Native libs in the AAR are 4 KB-page-aligned (16 KB-page devices on Android 15+ may need Godot >= 4.5 builds; irrelevant for sideloaded debug testing).
* The debug keystore is a development key; an APK signed with it cannot update one signed with another key. Generate a release key
  yourself for store distribution (not done here).
* Updating Godot or the AAR version: keep `godot --version` and `org.godotengine:godot:<ver>` in lock-step (the script refuses a non-4.4.1 editor).
* `export_presets.cfg` options of the project (filters, encryption, custom features) are not honoured; the pipeline's own preset exports all resources.
* The work dir `$ANDR_HOME/work/*` keeps Gradle intermediates for incremental builds (large); delete it freely.
