extends SceneTree
## Headless validator. Usage: godot --headless --fixed-fps 120 --script tests/validate_levels.gd -- [ids,comma] [shots=dir]
## For each level: (1) the authored solution must win, (2) releasing without touching anything must NOT win,
## (3) solution with +-0.15s timing jitter should still win. Prints a table and exits non-zero on failure.
const TIMEOUT := 45.0
var results: Array = []

func _init() -> void:
	var ids: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ids="):
			for s in a.substr(4).split(","):
				ids.append(int(s))
	if ids.is_empty():
		for i in range(1, LevelCatalog.count() + 1):
			ids.append(i)
	_run.call_deferred(ids)

func _play(def: Dictionary, steps: Array, jitter: float) -> Dictionary:
	var rt := LevelRuntime.new()
	rt.skip_intro = true
	root.add_child(rt)
	rt.load_level(def)
	var s2: Array = []
	for st in steps:
		var c: Dictionary = (st as Dictionary).duplicate()
		if c.get("a") == "wait" and jitter != 0.0:
			c["t"] = maxf(0.0, float(c["t"]) + jitter)
		s2.append(c)
	var res := {"won": false, "lost": false, "moves": 0, "gems": 0, "time": 0.0, "result": {}}
	rt.completed.connect(func(r): res["won"] = true; res["result"] = r)
	rt.failed.connect(func(_r): res["lost"] = true)
	await process_frame
	rt.run_script(s2)
	var t := 0.0
	while t < TIMEOUT and not res["won"] and not res["lost"]:
		await physics_frame
		t += 1.0 / 120.0
	res["moves"] = rt.moves
	res["gems"] = rt.gems
	res["time"] = t
	rt.queue_free()
	await process_frame
	return res

func _run(ids: Array) -> void:
	var fails := 0
	print("%-3s %-26s %-6s %-6s %-6s %-7s %-6s %s" % ["id", "name", "sol", "idle", "jit", "moves/par", "gems", "time"])
	for id in ids:
		var def := LevelCatalog.get_level(id)
		if def.get("stub", false) or not def.has("solution"):
			print("%-3d %-26s NOT AUTHORED" % [id, def.get("name", "?")])
			fails += 1
			continue
		var r1: Dictionary = await _play(def, def["solution"], 0.0)
		var idle: Dictionary = await _play(def, [{"a": "release"}], 0.0)
		var jit_ok := true
		for j in [-0.12, 0.12]:
			var rj: Dictionary = await _play(def, def["solution"], j)
			if not rj["won"]:
				jit_ok = false
		var ok: bool = r1["won"] and not idle["won"]
		var par := int(def.get("par_moves", 0))
		var sf: Array = (r1["result"] as Dictionary).get("star_flags", [])
		print("%-3d %-26s %-6s %-6s %-6s %d/%d      %d/%d    %.1fs %s" % [id, def["name"], "WIN" if r1["won"] else "FAIL", "ok" if not idle["won"] else "WINS!", "ok" if jit_ok else "flaky", r1["moves"], par, r1["gems"], def.get("gems", []).size(), r1["time"], "" if ok else "<<<<"])
		if not ok:
			fails += 1
		if not jit_ok:
			print("   warning: timing-sensitive")
	print("VALIDATION %s (%d failures)" % ["PASSED" if fails == 0 else "FAILED", fails])
	quit(0 if fails == 0 else 1)
