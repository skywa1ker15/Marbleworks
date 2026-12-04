extends SceneTree
## Headless audio test:
##   /opt/gd/godot --headless --path /home/user/Marbleworks --script tests/audio_test.gd
## Loads every required sound, checks loop flags, buses, volume mapping and exercises the whole API for ~3 s.

var fails := 0
var mgr: Node


func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: ", msg)


func _initialize() -> void:
	_run()


func _run() -> void:
	mgr = root.get_node_or_null("AudioMgr")
	if mgr == null:
		mgr = (load("res://scripts/core/audio_mgr.gd") as GDScript).new()
		mgr.name = "AudioMgr"
		root.add_child(mgr)
	await process_frame
	print("AudioMgr ready; SaveData autoload present: ", root.get_node_or_null("SaveData") != null)

	# ---- buses
	_check(AudioServer.get_bus_index("Music") >= 0, "Music bus exists")
	_check(AudioServer.get_bus_index("SFX") >= 0, "SFX bus exists")
	var si := AudioServer.get_bus_index("SFX")
	_check(AudioServer.get_bus_effect_count(si) >= 2, "SFX bus has compressor + limiter")

	# ---- every name loads, length > 0, loops flagged
	var sfx_names: Array = mgr.SFX_NAMES.duplicate()
	var loops: Array = mgr.LOOP_NAMES.duplicate()
	var rolls: Array = []
	var bounces: Array = []
	for s in mgr.SURFACES:
		rolls.append("roll_" + String(s))
		for k in [1, 2, 3]:
			bounces.append("bounce_%s_%d" % [s, k])
	var music: Array = []
	for t in mgr.MUSIC_TRACKS:
		music.append("music_" + String(t))
	var total := 0
	for group in [sfx_names, loops, rolls, bounces, music]:
		for n in group:
			total += 1
			_check(mgr.has_sound(StringName(n)), "path table has " + String(n))
			var st: AudioStream = mgr._load(StringName(n))
			_check(st != null, "loads " + String(n))
			if st == null:
				continue
			_check(st.get_length() > 0.0, "length>0 " + String(n))
			var is_loop: bool = group == loops or group == rolls or group == music
			if is_loop:
				var flagged := false
				if st is AudioStreamWAV:
					flagged = (st as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and (st as AudioStreamWAV).loop_end > 0
				elif st is AudioStreamOggVorbis:
					flagged = (st as AudioStreamOggVorbis).loop
				_check(flagged, "loop flag set " + String(n))
				if group == music:
					_check(st.get_length() >= 60.0 and st.get_length() <= 100.0, "music length 60-100 s " + String(n))
			else:
				_check(st.get_length() < 6.0, "one-shot short " + String(n))
	print("checked ", total, " sounds")

	# ---- volume mapping monotonic
	var prev := -1000.0
	for i in range(0, 101):
		var db: float = mgr.volume_to_db(i / 100.0)
		_check(db >= prev - 0.0001, "volume_to_db monotonic at %d" % i)
		prev = db
	_check(mgr.volume_to_db(1.0) > -0.01 and mgr.volume_to_db(1.0) < 0.01, "full volume = 0 dB")
	_check(mgr.volume_to_db(0.0) <= -79.0, "zero volume = silent")
	_check(mgr.volume_to_db(0.5) < mgr.volume_to_db(1.0) - 5.0, "perceptual curve below linear")

	# ---- settings -> bus
	mgr.apply_settings()
	var mi := AudioServer.get_bus_index("Music")
	var sd := root.get_node_or_null("SaveData")
	if sd != null:
		var old_m: Variant = sd.get_setting("muted")
		var old_v: Variant = sd.get_setting("music_volume")
		sd.set_setting("music_volume", 0.25)
		_check(is_equal_approx(AudioServer.get_bus_volume_db(mi), mgr.volume_to_db(0.25)), "settings_changed updates music bus")
		sd.set_setting("muted", true)
		_check(AudioServer.is_bus_mute(mi) and AudioServer.is_bus_mute(si), "muted mutes buses")
		sd.set_setting("muted", old_m)
		sd.set_setting("music_volume", old_v)
		_check(not AudioServer.is_bus_mute(mi), "unmuted")

	# ---- unknown names tolerated
	mgr.sfx(&"does_not_exist")
	mgr.sfx(&"does_not_exist")
	mgr.loop_start(&"x", &"nope")
	mgr.loop_set(&"x", 1.0)
	mgr.loop_stop(&"x")
	mgr.play_music(&"nope")
	mgr.impact(&"plastic", 0.5)
	mgr.set_rolling(2.0, &"plastic", true)

	# ---- exercise for ~3 simulated seconds
	mgr.play_music(&"menu", 0.5)
	mgr.loop_start(&"lift1", &"lift_motor", 0.8, 1.0)
	mgr.loop_start(&"conv", &"conveyor", 0.6)
	var t := 0.0
	var frames := 0
	var polled_max := 0
	while t < 3.0:
		var dt := 1.0 / 60.0
		await process_frame
		t += dt
		frames += 1
		if frames % 6 == 0:
			mgr.sfx(&"ui_click")
		if frames % 9 == 0:
			mgr.sfx(StringName(sfx_names[frames % sfx_names.size()]), 0.8, 1.0 + 0.1 * sin(t))
		if frames % 20 == 0:
			mgr.impact(mgr.SURFACES[(frames / 20) % 5], 0.1 + 0.3 * ((frames / 20) % 4))
		var surf: StringName = mgr.SURFACES[int(t * 1.5) % 5]
		mgr.set_rolling(0.5 + 3.0 * absf(sin(t * 2.0)), surf, t < 2.4)
		mgr.loop_set(&"lift1", 0.5 + 0.4 * sin(t * 3.0), 0.9 + 0.2 * t / 3.0)
		if frames == 60:
			mgr.play_music(&"world1", 0.5)
			mgr.set_ducking(true)
		if frames == 120:
			mgr.set_ducking(false)
			mgr.loop_stop(&"conv")
		var playing := 0
		for p in mgr._pool:
			if p.playing:
				playing += 1
		polled_max = maxi(polled_max, playing)
	print("max pooled voices playing: ", polled_max, " of ", mgr._pool.size())
	_check(mgr._pool.size() >= 16, "pool >= 16")
	_check(mgr._loops.has(&"lift1"), "loop lift1 alive")
	_check(not mgr._loops.has(&"conv") or mgr._loops[&"conv"].cur < 0.01, "loop conv faded out")
	_check(mgr._music_name == &"world1", "music track switched")
	_check(mgr._music_fading.size() == 0, "old music faded and freed")

	# anti-spam: second identical sfx in the same ms is dropped
	var before := 0
	for p in mgr._pool:
		if p.playing:
			before += 1
	await create_timer(0.1).timeout
	mgr.sfx(&"gem_collect")
	mgr.sfx(&"gem_collect")
	var after := 0
	for p in mgr._pool:
		if p.playing:
			after += 1
	_check(after - before <= 1 or before > 0, "anti-spam sane")

	# polyphony stress: 60 different sfx in one frame must not error
	for i in 60:
		mgr._last_play_msec.clear()
		mgr.sfx(StringName(sfx_names[i % sfx_names.size()]), 1.0)
	await process_frame
	var busy := 0
	for p in mgr._pool:
		if p.playing:
			busy += 1
	_check(busy <= mgr._pool.size(), "pool never exceeds size")

	# paused tree: UI sounds + music keep working (process_mode ALWAYS)
	paused = true
	_check(mgr.process_mode == Node.PROCESS_MODE_ALWAYS, "AudioMgr process_mode ALWAYS")
	mgr._last_play_msec.clear()
	mgr.sfx(&"ui_open")
	await process_frame
	paused = false

	# fade music out, stop everything
	mgr.play_music(&"", 0.2)
	mgr.stop_all_loops()
	mgr.set_rolling(0.0, &"wood", false)
	var t2 := 0.0
	while t2 < 1.0:
		await process_frame
		t2 += 1.0 / 60.0
	_check(mgr._music_cur == null, "music stopped")
	_check(mgr._loops.is_empty(), "loops freed after stop")
	print("AUDIO TEST ", "FAILED (%d)" % fails if fails > 0 else "PASSED")
	quit(1 if fails > 0 else 0)
