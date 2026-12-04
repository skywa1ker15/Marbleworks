# MARBLEWORKS audio

Everything is synthesised offline (numpy/scipy, fixed RNG seeds -> byte-identical WAVs on every run; OGGs decode identically).
No samples, no network. Source: `tools/audiogen/`, output: `assets/audio/` (+ Godot `.import` files), runtime: `scripts/core/audio_mgr.gd`.

## Regenerate / validate
```
pip install numpy scipy soundfile matplotlib        # soundfile's bundled libsndfile writes OGG Vorbis (no ffmpeg needed)
python3 tools/audiogen/build_all.py                 # all 66 files (~40 s); --only sfx | music | menu,world1,... | <sfx name>
python3 tools/audiogen/analyze.py --png             # objective checks + spectrograms -> tools/audiogen/_analysis/*.png
/opt/gd/godot --headless --path . --import          # (re)generate .import files after rebuilding
/opt/gd/godot --headless --path . --script tests/audio_test.gd
```
`analyze.py` exits 1 on: missing required file, clipping, DC > 0.003, near-silence, loop seam discontinuity, music length outside 60-100 s.
It also warns on SFX peak != about -3 dBFS, music loudness outside -23..-17 LUFS, and checks that spectral centroids order rubber < wood < ceramic < metal/glass.

Library layout: `dsp.py` (filters, Schroeder reverb with damped block-wise combs, look-ahead limiter, K-weighted LUFS, loop helpers, mastering),
`instruments.py` (modal material models wood/metal/glass/rubber/ceramic + music-box, marimba, kalimba, glock, celesta, pizzicato, harpsichord,
muted EP, bubble synth, brass bell, pad, sub bass, shaker, clock tick, soft kick), `sfx.py` (all one-shots, loops, rolling, impacts),
`music.py` (chord/motif/pattern composition for the 4 tracks), `build_all.py`, `analyze.py`.

## Sound list
* UI: ui_click ui_back ui_toggle ui_open ui_close ui_star ui_unlock ui_error
* Flow: level_start whoosh level_complete (music-box/marimba arpeggio + chord + sparkle, 4.2 s) level_fail hint goal_reach gem_collect release_click camera_reset
* Mechanisms: switch_flip button_press lever_clunk gate_open gate_close lift_arrive turntable_click clack_{wood,metal,glass,rubber} launcher_charge launcher_fire magnet_on magnet_off marble_drop tick timed_warning seq_correct seq_wrong
* Loops (2 s, seamless: all tones are integer-cycle, noise is filtered circularly): lift_motor conveyor slide_motor magnet_hum gate_motor
* Rolling loops (2 s): roll_wood (warm low rumble + soft thuds) roll_metal (bright hiss + two ring resonances) roll_glass (thin high whine) roll_rubber (dull soft) roll_ceramic (mid-bright)
* Impacts: bounce_{wood,metal,glass,rubber,ceramic}_{1,2,3} (soft -> hard: harder = brighter, longer ring, extra micro-bounces; the manager adds +-4 % pitch variation)
* Music (stereo OGG, seamless): `menu` 66 bpm 87 s D pentatonic music-box + pad; `world1` 84 bpm 91 s G (lydian colour) marimba/kalimba/upright pizz + wooden percussion;
  `world2` 100 bpm 77 s F celesta/glock + muted EP + toy bubbles + euclidean clock/shaker rhythm; `world3` 92 bpm 83 s A minor harpsichord/pizz + ticking clock + brass-bells + deep pad.
  Each: 8-bar progression x 4 (menu x 3), layers enter per section, melodies generated from 2-bar motifs (A / A' / B variations, chord-tone snapping on strong beats, cadence on the root),
  humanised timing/velocity. Seams: the reverb tail is rendered past the end and folded onto the start; EQ + limiter run circularly.

## Mastering
SFX: DC removed, 25 Hz high-pass, 5 ms fade-in / 12 ms fade-out, peak normalised to -3 dBFS (mono, 44.1 kHz, 16-bit WAV; OGG when > 2 s).
Loops: peak <= -3 dBFS, RMS -19 dBFS, no fades. Music: about -21 LUFS integrated, limited at -0.9 dBFS. Default bus gains (music 0.7^2, sfx 0.9^2) keep music about 6 dB under that.

## Sizes (assets/audio, 66 files)
total 8.4 MB (WAV/OGG sources; Godot additionally stores WAVs as QOA in the APK, roughly 4x smaller): music 3.8 MB, rolling loops 0.9 MB, impacts 0.8 MB, UI 0.4 MB, clacks 0.3 MB, rest (mechanisms, motors, flow) about 2.2 MB.

## AudioMgr behaviour notes
* Pool of 24 `AudioStreamPlayer`s on bus SFX; voice stealing picks the quietest/oldest (a newcomer 12 dB quieter than everything playing is dropped); same name within 30 ms is suppressed; +-4 % pitch & volume jitter on every `sfx()`.
* Buses `Music` (low-pass used for ducking, -7 dB) and `SFX` (compressor + hard limiter -1 dB) are created at runtime when missing. Volumes: `linear^2` -> dB (`AudioMgr.volume_to_db`), muted -> bus mute. Reacts to `SaveData.settings_changed`.
* Loops: WAV loops carry a RIFF `smpl` chunk (importer detects it) **and** `AudioMgr._make_loop()` forces `LOOP_FORWARD` / `AudioStreamOggVorbis.loop` at load time, so the flags are right even if import settings are reset.
  Using a loop sound through `sfx()` plays a non-looping duplicate. Loop/rolling/music players start at a random offset (except music) so identical loops never phase-lock.
* Rolling: one looping player per surface; target gain `clamp(speed/4,0,1)*0.7`, pitch `lerp(0.8,1.5,speed/8)`, silent if `speed<0.05` or not on ground, surfaces cross-fade (~0.15 s). If `set_rolling` is not called for 0.3 s it fades out by itself.
* `impact(surface, strength)`: variant 1 (<0.35), 2 (<0.7), 3; volume `0.12 + 0.88*strength^0.85`. `strength < 0.04` is ignored.
* `process_mode = ALWAYS`: UI sounds and music continue while the tree is paused. `NOTIFICATION_APPLICATION_PAUSED` mutes Master and stops one-shots, `..._RESUMED` restores.
* Extras beyond the contract: `has_sound(name)`, `stop_all_loops()`, static `volume_to_db(v)`.

## Known limitations
Timbres/music were validated with spectrograms, loudness, seam and centroid numbers only (no human listening); expect to tweak mix gains in `music.py` (`gain=` per layer) after a listen.
Godot may import WAVs as QOA (lossy, default in 4.4) - set `compress/mode=0` in the `.import` files if lossless one-shots are preferred.
