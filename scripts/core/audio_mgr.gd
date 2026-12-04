extends Node
## AudioMgr (autoload) - pooled SFX, named loops, marble rolling, impacts, music crossfades.
## All audio is synthesised offline by tools/audiogen (see docs/AUDIO.md). No network, no external data.
##
## Public API (contract, see docs/ARCHITECTURE.md):
##   sfx(name, vol=1, pitch=1)            one-shot (pooled, voice stealing, +-4% micro variation, 30 ms anti-spam)
##   loop_start(key, name, vol=1, pitch=1) / loop_set(key, vol, pitch=1) / loop_stop(key)
##   set_rolling(speed, surface, on_ground)
##   impact(surface, strength)
##   play_music(track, fade=1.5)          "menu" "world1" "world2" "world3" ; "" stops
##   apply_settings() / set_ducking(on)
## Extras (not part of the contract): has_sound(name), stop_all_loops(), static volume_to_db(v).

const DIR := "res://assets/audio/"
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"

const POOL_SIZE := 24                 # >= 16 simultaneous one-shots
const ANTI_SPAM_MSEC := 30            # same sfx name within this window is dropped
const VARIATION := 0.04               # +-4 % pitch / volume micro variation
const DUCK_DB := -7.0                 # music bus attenuation while ducking
const DUCK_CUTOFF_HZ := 2600.0        # music low-pass while ducking
const OPEN_CUTOFF_HZ := 20500.0
const SILENT_DB := -80.0

const SFX_NAMES: Array[StringName] = [
	&"ui_click", &"ui_back", &"ui_toggle", &"ui_open", &"ui_close", &"ui_star", &"ui_unlock", &"ui_error",
	&"level_start", &"level_complete", &"level_fail", &"hint", &"switch_flip", &"button_press", &"lever_clunk",
	&"gate_open", &"gate_close", &"lift_arrive", &"turntable_click", &"clack_wood", &"clack_metal", &"clack_glass",
	&"clack_rubber", &"gem_collect", &"goal_reach", &"launcher_charge", &"launcher_fire", &"magnet_on", &"magnet_off",
	&"marble_drop", &"release_click", &"tick", &"timed_warning", &"seq_correct", &"seq_wrong", &"camera_reset", &"whoosh",
]
const LOOP_NAMES: Array[StringName] = [&"lift_motor", &"conveyor", &"slide_motor", &"magnet_hum", &"gate_motor"]
const SURFACES: Array[StringName] = [&"wood", &"metal", &"glass", &"rubber", &"ceramic"]
const MUSIC_TRACKS: Array[StringName] = [&"menu", &"world1", &"world2", &"world3"]

# rolling mapping
const ROLL_MIN_SPEED := 0.05
const ROLL_VOL_SPEED := 4.0           # volume = clamp(speed / 4, 0, 1) ...
const ROLL_MASTER := 0.7              # ... times this
const ROLL_PITCH_MIN := 0.8
const ROLL_PITCH_MAX := 1.5
const ROLL_PITCH_SPEED := 8.0         # speed at which pitch reaches ROLL_PITCH_MAX
const ROLL_TIMEOUT := 0.3             # seconds without set_rolling() -> fade out (marble gone)


class Voice extends RefCounted:
	var player: AudioStreamPlayer
	var sound: StringName = &""
	var cur := 0.0                    # current linear gain 0..1
	var target := 0.0
	var pitch := 1.0
	var target_pitch := 1.0
	var up := 4.0                     # linear gain units / second
	var down := 3.0
	var free_when_silent := false
	var equal_power := false          # music crossfades use sqrt gain


var _paths: Dictionary = {}           # name -> res path
var _streams: Dictionary = {}         # name -> AudioStream (shared, loop flag set for loop kinds)
var _oneshot_streams: Dictionary = {} # loop-kind sounds used through sfx(): non-looping duplicates
var _warned: Dictionary = {}
var _last_play_msec: Dictionary = {}

var _pool: Array[AudioStreamPlayer] = []
var _pool_start_usec: PackedInt64Array = PackedInt64Array()
var _pool_db: PackedFloat32Array = PackedFloat32Array()

var _loops: Dictionary = {}           # key -> Voice
var _roll: Dictionary = {}            # surface -> Voice
var _roll_active: StringName = &""
var _roll_target_vol := 0.0
var _roll_target_pitch := 1.0
var _roll_age := 10.0

var _music_cur: Voice = null
var _music_name: StringName = &""
var _music_fading: Array[Voice] = []

var _duck := 0.0
var _duck_target := 0.0
var _duck_applied := -1.0
var _music_lp: AudioEffectLowPassFilter = null
var _paused_app := false
var _save: Node = null
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_build_path_table()
	_ensure_buses()
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = SFX_BUS
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_pool.append(p)
		_pool_start_usec.append(0)
		_pool_db.append(SILENT_DB)
	_save = get_node_or_null("/root/SaveData")
	if _save != null and _save.has_signal("settings_changed"):
		_save.connect("settings_changed", _on_setting_changed)
	apply_settings()


# ----------------------------------------------------------------------------- setup
func _build_path_table() -> void:
	var names: Array[StringName] = []
	names.append_array(SFX_NAMES)
	names.append_array(LOOP_NAMES)
	for s in SURFACES:
		names.append(StringName("roll_" + String(s)))
		for k in 3:
			names.append(StringName("bounce_%s_%d" % [s, k + 1]))
	for t in MUSIC_TRACKS:
		names.append(StringName("music_" + String(t)))
	for n in names:
		for ext in ["wav", "ogg"]:
			var p: String = "%s%s.%s" % [DIR, String(n), ext]
			if ResourceLoader.exists(p):
				_paths[n] = p
				break


func _ensure_buses() -> void:
	var mi := AudioServer.get_bus_index(MUSIC_BUS)
	if mi < 0:
		AudioServer.add_bus()
		mi = AudioServer.bus_count - 1
		AudioServer.set_bus_name(mi, MUSIC_BUS)
		AudioServer.set_bus_send(mi, &"Master")
	if AudioServer.get_bus_effect_count(mi) == 0:
		_music_lp = AudioEffectLowPassFilter.new()
		_music_lp.cutoff_hz = OPEN_CUTOFF_HZ
		_music_lp.resonance = 0.6
		AudioServer.add_bus_effect(mi, _music_lp)
	else:
		for e in range(AudioServer.get_bus_effect_count(mi)):
			var fx := AudioServer.get_bus_effect(mi, e)
			if fx is AudioEffectLowPassFilter:
				_music_lp = fx
				break
	var si := AudioServer.get_bus_index(SFX_BUS)
	if si < 0:
		AudioServer.add_bus()
		si = AudioServer.bus_count - 1
		AudioServer.set_bus_name(si, SFX_BUS)
		AudioServer.set_bus_send(si, &"Master")
		# gentle glue compressor, then a hard limiter so overlapping sounds never clip
		var comp := AudioEffectCompressor.new()
		comp.threshold = -12.0
		comp.ratio = 3.0
		comp.attack_us = 800.0
		comp.release_ms = 140.0
		comp.gain = 1.5
		AudioServer.add_bus_effect(si, comp)
		var lim: AudioEffect = null
		if ClassDB.class_exists(&"AudioEffectHardLimiter"):
			lim = ClassDB.instantiate(&"AudioEffectHardLimiter") as AudioEffect
			lim.set("ceiling_db", -1.0)
			lim.set("pre_gain_db", 0.0)
			lim.set("release", 0.1)
		else:
			lim = AudioEffectLimiter.new()
			lim.set("ceiling_db", -1.0)
		AudioServer.add_bus_effect(si, lim)


func _on_setting_changed(key: String) -> void:
	if key == "music_volume" or key == "sfx_volume" or key == "muted":
		apply_settings()


# ----------------------------------------------------------------------------- settings
static func volume_to_db(v: float) -> float:
	## Perceptual curve: linear 0..1 slider -> gain v^2 -> dB. 0 -> silent.
	v = clampf(v, 0.0, 1.0)
	if v <= 0.0005:
		return SILENT_DB
	return linear_to_db(v * v)


func _setting(key: String, default_value: Variant) -> Variant:
	if _save == null:
		_save = get_node_or_null("/root/SaveData")
	if _save != null and _save.has_method("get_setting"):
		var v: Variant = _save.call("get_setting", key)
		if v != null:
			return v
	return default_value


func apply_settings() -> void:
	var mv := float(_setting("music_volume", 0.7))
	var sv := float(_setting("sfx_volume", 0.9))
	var muted := bool(_setting("muted", false))
	var mi := AudioServer.get_bus_index(MUSIC_BUS)
	var si := AudioServer.get_bus_index(SFX_BUS)
	if mi >= 0:
		AudioServer.set_bus_volume_db(mi, volume_to_db(mv) + DUCK_DB * _duck)
		AudioServer.set_bus_mute(mi, muted or mv <= 0.0005)
	if si >= 0:
		AudioServer.set_bus_volume_db(si, volume_to_db(sv))
		AudioServer.set_bus_mute(si, muted or sv <= 0.0005)


func set_ducking(on: bool) -> void:
	_duck_target = 1.0 if on else 0.0


# ----------------------------------------------------------------------------- stream access
func has_sound(sound: StringName) -> bool:
	return _paths.has(sound)


func _warn_once(msg: String) -> void:
	if not _warned.has(msg):
		_warned[msg] = true
		push_warning("AudioMgr: " + msg)


func _is_loop_kind(sound: StringName) -> bool:
	var s := String(sound)
	return LOOP_NAMES.has(sound) or s.begins_with("roll_") or s.begins_with("music_")


func _make_loop(s: AudioStream) -> void:
	if s is AudioStreamWAV:
		var w := s as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = maxi(1, int(round(w.get_length() * float(w.mix_rate))))
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
		(s as AudioStreamOggVorbis).loop_offset = 0.0


func _load(sound: StringName) -> AudioStream:
	if _streams.has(sound):
		return _streams[sound]
	var path: String = _paths.get(sound, "")
	if path == "":
		_warn_once("unknown or missing sound '%s'" % sound)
		return null
	var s := load(path) as AudioStream
	if s == null:
		_warn_once("failed to load '%s'" % path)
		return null
	if _is_loop_kind(sound):
		_make_loop(s)
	_streams[sound] = s
	return s


func _oneshot(sound: StringName) -> AudioStream:
	if not _is_loop_kind(sound):
		return _load(sound)
	if _oneshot_streams.has(sound):
		return _oneshot_streams[sound]
	var base := _load(sound)
	if base == null:
		return null
	var d := base.duplicate() as AudioStream
	if d is AudioStreamWAV:
		(d as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
	elif d is AudioStreamOggVorbis:
		(d as AudioStreamOggVorbis).loop = false
	_oneshot_streams[sound] = d
	return d


# ----------------------------------------------------------------------------- one-shots
func sfx(sound: StringName, vol: float = 1.0, pitch: float = 1.0) -> void:
	if _paused_app:
		return
	var now := Time.get_ticks_msec()
	var last: int = _last_play_msec.get(sound, -100000)
	if now - last < ANTI_SPAM_MSEC:
		return
	var stream := _oneshot(sound)
	if stream == null:
		return
	_last_play_msec[sound] = now
	var v := vol * (1.0 + _rng.randf_range(-VARIATION, VARIATION))
	var pt := pitch * (1.0 + _rng.randf_range(-VARIATION, VARIATION))
	_play_pooled(stream, v, pt)


func _play_pooled(stream: AudioStream, vol: float, pitch: float) -> void:
	if vol <= 0.0005:
		return
	var db := linear_to_db(vol)
	var idx := -1
	for i in _pool.size():
		if not _pool[i].playing:
			idx = i
			break
	if idx < 0:
		# voice stealing: lowest "score" = quiet and old
		var now := Time.get_ticks_usec()
		var best := INF
		for i in _pool.size():
			var age := float(now - _pool_start_usec[i]) / 1_000_000.0
			var score := _pool_db[i] - minf(age, 3.0) * 4.0
			if score < best:
				best = score
				idx = i
		if _pool_db[idx] > db + 12.0:
			return                    # everything playing is much louder than the newcomer
	var p := _pool[idx]
	p.stream = stream
	p.volume_db = db
	p.pitch_scale = clampf(pitch, 0.1, 4.0)
	p.play()
	_pool_start_usec[idx] = Time.get_ticks_usec()
	_pool_db[idx] = db


# ----------------------------------------------------------------------------- impacts
func impact(surface: StringName, strength: float) -> void:
	if strength < 0.04:
		return
	var surf := surface
	if not SURFACES.has(surf):
		_warn_once("unknown surface '%s' (using wood)" % surface)
		surf = &"wood"
	var variant := 1 if strength < 0.35 else (2 if strength < 0.7 else 3)
	var vol := clampf(0.12 + 0.88 * pow(clampf(strength, 0.0, 1.0), 0.85), 0.08, 1.0)
	if strength > 1.0:
		vol = minf(1.0, vol * 1.0 + (strength - 1.0) * 0.1)
	sfx(StringName("bounce_%s_%d" % [surf, variant]), vol, 1.0)


# ----------------------------------------------------------------------------- named loops
func _new_player(bus: StringName) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	return p


func _start_voice(v: Voice, random_offset: bool) -> void:
	_apply_voice(v)
	if random_offset and v.player.stream != null:
		var len := v.player.stream.get_length()
		v.player.play(_rng.randf() * maxf(len - 0.05, 0.0))
	else:
		v.player.play()


func _apply_voice(v: Voice) -> void:
	var g := sqrt(v.cur) if v.equal_power else v.cur
	v.player.volume_db = linear_to_db(g) if g > 0.0005 else SILENT_DB
	v.player.pitch_scale = clampf(v.pitch, 0.1, 4.0)


func loop_start(key: StringName, sound: StringName, vol: float = 1.0, pitch: float = 1.0) -> void:
	if _loops.has(key):
		var old: Voice = _loops[key]
		if old.sound == sound:
			old.target = maxf(vol, 0.0)
			old.target_pitch = pitch
			old.free_when_silent = false
			return
		_drop_voice(old)
		_loops.erase(key)
	var stream := _load(sound)
	if stream == null:
		return
	var v := Voice.new()
	v.sound = sound
	v.player = _new_player(SFX_BUS)
	v.player.stream = stream
	v.target = maxf(vol, 0.0)
	v.target_pitch = pitch
	v.pitch = pitch
	v.up = 5.0
	v.down = 4.0
	_loops[key] = v
	_start_voice(v, true)


func loop_set(key: StringName, vol: float, pitch: float = 1.0) -> void:
	if not _loops.has(key):
		return
	var v: Voice = _loops[key]
	v.target = maxf(vol, 0.0)
	v.target_pitch = pitch
	v.free_when_silent = false


func loop_stop(key: StringName) -> void:
	if not _loops.has(key):
		return
	var v: Voice = _loops[key]
	v.target = 0.0
	v.free_when_silent = true


func stop_all_loops() -> void:
	for k in _loops.keys():
		loop_stop(k)


func _drop_voice(v: Voice) -> void:
	if is_instance_valid(v.player):
		v.player.stop()
		v.player.queue_free()


# ----------------------------------------------------------------------------- rolling
func set_rolling(speed: float, surface: StringName, on_ground: bool) -> void:
	_roll_age = 0.0
	if not on_ground or speed < ROLL_MIN_SPEED:
		_roll_target_vol = 0.0
		return
	var surf := surface
	if not SURFACES.has(surf):
		_warn_once("unknown rolling surface '%s' (using wood)" % surface)
		surf = &"wood"
	_roll_active = surf
	_roll_target_vol = clampf(speed / ROLL_VOL_SPEED, 0.0, 1.0) * ROLL_MASTER
	_roll_target_pitch = lerpf(ROLL_PITCH_MIN, ROLL_PITCH_MAX, clampf(speed / ROLL_PITCH_SPEED, 0.0, 1.0))


func _roll_voice(surf: StringName) -> Voice:
	if _roll.has(surf):
		return _roll[surf]
	var stream := _load(StringName("roll_" + String(surf)))
	if stream == null:
		return null
	var v := Voice.new()
	v.sound = surf
	v.player = _new_player(SFX_BUS)
	v.player.stream = stream
	v.up = 7.0
	v.down = 6.0
	_roll[surf] = v
	return v


func _update_rolling(delta: float) -> void:
	_roll_age += delta
	var active_target := _roll_target_vol if _roll_age < ROLL_TIMEOUT else 0.0
	if active_target > 0.0 and _roll_active != &"":
		_roll_voice(_roll_active)         # make sure it exists
	for surf in _roll.keys():
		var v: Voice = _roll[surf]
		var want := active_target if surf == _roll_active else 0.0
		v.target = want
		v.target_pitch = _roll_target_pitch
		_step_voice(v, delta)


# ----------------------------------------------------------------------------- music
func play_music(track: StringName, fade: float = 1.5) -> void:
	if track == _music_name:
		return
	fade = maxf(fade, 0.02)
	if _music_cur != null:
		_music_cur.target = 0.0
		_music_cur.down = 1.0 / fade
		_music_cur.free_when_silent = true
		_music_fading.append(_music_cur)
		_music_cur = null
	_music_name = track
	if track == &"":
		return
	var stream := _load(StringName("music_" + String(track)))
	if stream == null:
		_music_name = &""
		return
	var v := Voice.new()
	v.sound = track
	v.player = _new_player(MUSIC_BUS)
	v.player.stream = stream
	v.cur = 0.0
	v.target = 1.0
	v.up = 1.0 / fade
	v.equal_power = true
	_music_cur = v
	_start_voice(v, false)


# ----------------------------------------------------------------------------- per-frame
## Moves gain/pitch towards target. Returns false when the voice is silent (player stopped / freed).
func _step_voice(v: Voice, delta: float) -> bool:
	var rate := v.up if v.target > v.cur else v.down
	v.cur = move_toward(v.cur, v.target, rate * delta)
	v.pitch = lerpf(v.pitch, v.target_pitch, 1.0 - exp(-14.0 * delta))
	if v.cur <= 0.0005 and v.target <= 0.0005:
		v.cur = 0.0
		if v.player.playing:
			v.player.stop()
		return false
	if not v.player.playing and not _paused_app:
		_start_voice(v, true)
	else:
		_apply_voice(v)
	return true


func _process(delta: float) -> void:
	# loops
	for k in _loops.keys():
		var v: Voice = _loops[k]
		var alive := _step_voice(v, delta)
		if not alive and v.free_when_silent:
			_drop_voice(v)
			_loops.erase(k)
	_update_rolling(delta)
	# music
	if _music_cur != null:
		_step_voice(_music_cur, delta)
	for i in range(_music_fading.size() - 1, -1, -1):
		var f := _music_fading[i]
		if not _step_voice(f, delta):
			_drop_voice(f)
			_music_fading.remove_at(i)
	# ducking (music bus gain + low-pass)
	if not is_equal_approx(_duck, _duck_target):
		_duck = move_toward(_duck, _duck_target, delta / 0.45)
	if not is_equal_approx(_duck, _duck_applied):
		_duck_applied = _duck
		var mi := AudioServer.get_bus_index(MUSIC_BUS)
		if mi >= 0:
			var mv := float(_setting("music_volume", 0.7))
			AudioServer.set_bus_volume_db(mi, volume_to_db(mv) + DUCK_DB * _duck)
		if _music_lp != null:
			_music_lp.cutoff_hz = lerpf(OPEN_CUTOFF_HZ, DUCK_CUTOFF_HZ, _duck)


# ----------------------------------------------------------------------------- app lifecycle
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_paused_app = true
		AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), true)
		for p in _pool:
			p.stop()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_paused_app = false
		AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), false)
		apply_settings()
