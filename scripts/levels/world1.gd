class_name World1Levels
## World 1 level definitions. Metadata stubs; geometry + solutions are authored by the level authors.

static func levels() -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	a.append(_l1())
	a.append(_l2())
	a.append(_l3())
	a.append(_l4())
	a.append(_l5())
	a.append(_l6())
	a.append(_l7())
	a.append(_l8())
	a.append(_l9())
	a.append(_l10())
	return a

static func _l1() -> Dictionary:
	return {"id": 1, "world": 1, "name": "First Roll", "objective": "Pull the lever to open the gate, then release the marble.", "difficulty": 1, "par_moves": 1,
		"start": {"pos": [-2.7, 2.35, 0]}, "goal": {"pos": [3.3, 0.75, 0], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-3, 2.2, 0], [2.6, 0.9, 0]], "style": "turq"},
			{"t": "gateframe", "pos": [0, 1.55, 0], "dir": [1, 0], "style": "wood"}],
		"mechs": [
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [0, 1.55, 0], "dir": [1, 0], "style": "wood"}], "pivot": [0, 1.55, 0],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["lever"], "dur": 0.7, "sound": "gate"},
			{"t": "switch", "id": "lever", "kind": "lever", "pos": [0.6, 0, 1.0], "targets": ["gate"]}],
		"gems": [[-1.5, 2.1, 0]],
		"hints": ["Tap the lever beside the track.", "The gate blocks the marble until the lever is pulled.", "Pull the lever, wait for the gate to rise, then press Release."],
		"hint_mechs": [["lever"], ["gate"], ["lever"]],
		"solution": [{"a": "tap", "id": "lever"}, {"a": "wait", "t": 1.0}, {"a": "release"}]}

static func _gate(id: String, pos: Array, dir: Array, src: Array, h := 1.3) -> Array:
	return [{"t": "gateframe", "pos": pos, "dir": dir, "style": "wood"},
		{"t": "mover", "id": id, "parts": [{"t": "gatebars", "pos": pos, "dir": dir, "style": "wood"}], "pivot": pos,
			"poses": [{"p": [0, 0, 0]}, {"p": [0, h, 0]}], "sources": src, "dur": 0.7, "sound": "gate"}]

static func _l2() -> Dictionary:
	var g1 := _gate("gate1", [-0.5, 2.54, -1.5], [1, 0], ["lev_a"])
	var g2 := _gate("gate2", [0.0, 1.2, 1.5], [-1, 0], ["lev_b"])
	return {"id": 2, "world": 1, "name": "Two Doors", "objective": "Open both doors. The first one only stays open for a moment!", "difficulty": 1, "par_moves": 2,
		"start": {"pos": [-2.7, 3.07, -1.5]}, "goal": {"pos": [-3.2, 0.7, 1.5], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-3, 2.9, -1.5], [2.5, 2.1, -1.5], [2.5, 1.5, 1.5], [-2.5, 0.9, 1.5]], "style": "turq"},
			g1[0], g2[0],
			{"t": "block", "pos": [-4.1, 0.9, 1.5], "size": [0.25, 1.4, 1.6], "style": "wood_dark"}],
		"mechs": [g1[1], g2[1],
			{"t": "switch", "id": "lev_a", "kind": "lever", "pos": [-0.5, 0, -0.4], "targets": ["gate1"], "timer": 4.0},
			{"t": "switch", "id": "lev_b", "kind": "lever", "pos": [0.0, 0, 2.6], "targets": ["gate2"]}],
		"gems": [[-1.9, 3.0, -1.5], [1.5, 1.6, 1.5], [-1.5, 1.25, 1.5]],
		"hints": ["There are two levers, one for each door.", "The first door shuts again after a few seconds. Open the second door first.", "Pull the far lever, then the near lever, then press Release right away."],
		"hint_mechs": [["lev_a", "lev_b"], ["lev_b", "gate2"], ["lev_b", "lev_a"]],
		"solution": [{"a": "tap", "id": "lev_b"}, {"a": "tap", "id": "lev_a"}, {"a": "wait", "t": 0.9}, {"a": "release"}]}

static func _wall(pos: Array, size: Array, rot := 0.0) -> Dictionary:
	return {"t": "block", "pos": pos, "size": size, "rot": rot, "style": "wood_dark"}

static func _l3() -> Dictionary:
	var g := _gate("gate", [0, 1.39, 3.3], [0, 1], ["lev"])
	return {"id": 3, "world": 1, "name": "Turn Around", "objective": "Turn the turntable so the track leads to the cup.", "difficulty": 1, "par_moves": 3,
		"start": {"pos": [0, 2.32, 0]}, "goal": {"pos": [-3.5, 0.7, 4.2], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[2.75, 1.5, 0], [4.8, 0.9, 0]], "style": "mint"},
			{"t": "track", "pts": [[0, 1.5, -2.75], [0, 0.9, -4.8]], "style": "mint"},
			{"t": "track", "pts": [[0, 1.5, 2.75], [0, 1.2, 4.2], [-2.8, 0.9, 4.2]], "style": "turq"},
			g[0], _wall([-4.4, 0.9, 4.2], [0.25, 1.4, 1.6]),
			{"t": "block", "pos": [0, 0.98, 0], "size": [0.45, 1.96, 0.45], "style": "wood"}],
		"mechs": [g[1],
			{"t": "mover", "id": "turn", "pivot": [0, 2.1, 0], "tap": true, "spin": [0, 0, 0], "dur": 0.9, "sound": "turntable",
				"parts": [{"t": "track", "pts": [[-0.4, 2.2, 0], [2.5, 1.55, 0]], "style": "cream"}, _wall([-0.52, 2.35, 0], [0.2, 0.5, 0.8])],
				"poses": [{"p": [0, 0, 0]}, {"r": [0, 90, 0]}, {"r": [0, -90, 0]}]},
			{"t": "switch", "id": "lev", "kind": "lever", "pos": [1.4, 0, 3.4], "targets": ["gate"]}],
		"gems": [[0, 2.05, 1.2], [0, 1.53, 3.6], [-1.4, 1.26, 4.2]],
		"hints": ["The turntable decides which way the marble goes.", "Turn it twice so the track points toward the cup, and open the gate with the lever.", "Tap the turntable twice, pull the lever, then Release."],
		"hint_mechs": [["turn"], ["turn", "lev"], ["turn", "turn", "lev"]],
		"solution": [{"a": "tap", "id": "turn"}, {"a": "wait", "t": 1.0}, {"a": "tap", "id": "turn"}, {"a": "tap", "id": "lev"}, {"a": "wait", "t": 1.2}, {"a": "release"}]}

static func _l4() -> Dictionary:
	var g := _gate("gate", [2.0, 2.39, 0.3], [1, 0], ["lev"])
	return {"id": 4, "world": 1, "name": "Lift Off", "objective": "Ride the lift up to the high track. Time it right!", "difficulty": 2, "par_moves": 3,
		"start": {"pos": [-1.9, 2.4, 3.8]}, "goal": {"pos": [-2.8, 0.8, -2.5], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-2.2, 2.3, 3.8], [0, 1.5, 3.8], [0, 1.0, 1.3]], "style": "turq"},
			{"t": "track", "pts": [[0.9, 2.6, 0.3], [3.5, 2.1, 0.3], [3.5, 1.7, -2.5], [-2.0, 1.0, -2.5]], "style": "mint"},
			g[0], _wall([-4.0, 1.0, -2.5], [0.25, 1.4, 1.6]),
			{"t": "block", "pos": [-1.2, 1.7, 0.5], "size": [0.3, 3.4, 0.6], "style": "wood"}],
		"mechs": [g[1],
			{"t": "mover", "id": "lift", "pivot": [0, 0.8, 0.5], "tap": true, "dur": 1.4, "sound": "lift",
				"parts": [{"t": "plate", "pos": [0, 0.8, 0.5], "size": [1.4, 1.2], "dir": [1, 0], "rails": "nw", "style": "cream"}],
				"poses": [{"p": [0, 0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, -14]}]},
			{"t": "switch", "id": "lev", "kind": "lever", "pos": [2.0, 0, 1.6], "targets": ["gate"], "timer": 5.0}],
		"gems": [[-0.8, 1.9, 3.8], [3.0, 2.4, 0.3], [1.0, 1.4, -2.5]],
		"hints": ["The marble cannot climb by itself. Use the lift.", "Let the marble roll onto the lift first, then raise it and tilt it.", "Release, tap the lift to raise it, tap again to tilt, then pull the lever to open the gate."],
		"hint_mechs": [["lift"], ["lift"], ["lift", "lev"]],
		"solution": [{"a": "wait", "t": 0.5}, {"a": "release"}, {"a": "wait", "t": 3.6}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 1.8}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 2.5}, {"a": "tap", "id": "lev"}, {"a": "wait", "t": 1.0}]}

static func _l5() -> Dictionary:
	return {"id": 5, "world": 1, "name": "Slide Over", "objective": "Slide the bridges across the gaps. The second one only stays out for a while!", "difficulty": 2, "par_moves": 2,
		"start": {"pos": [-3.0, 4.0, 2.0]}, "goal": {"pos": [-2.2, 0.7, -4.0], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-3.4, 3.9, 2.0], [-0.6, 3.1, 2.0]], "style": "turq"},
			{"t": "track", "pts": [[1.25, 2.58, 2.0], [3.0, 2.2, 2.0], [3.0, 1.7, -1.2]], "style": "mint"},
			{"t": "track", "pts": [[3.0, 1.42, -3.1], [3.0, 1.2, -4.0], [-1.5, 0.9, -4.0]], "style": "turq"},
			_wall([-3.05, 1.0, -4.0], [0.25, 1.4, 1.6])],
		"mechs": [
			{"t": "mover", "id": "bridge1", "pivot": [0.3, 2.9, 0.2], "sources": ["lv1"], "dur": 1.0, "sound": "slide",
				"parts": [{"t": "track", "pts": [[-0.65, 3.09, 0.2], [1.2, 2.59, 0.2]], "style": "wood", "support": false}],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 1.8]}]},
			{"t": "mover", "id": "bridge2", "pivot": [4.6, 1.5, -2.1], "sources": ["lv2"], "dur": 1.0, "sound": "slide",
				"parts": [{"t": "track", "pts": [[4.6, 1.69, -1.25], [4.6, 1.43, -3.05]], "style": "wood", "support": false}],
				"poses": [{"p": [0, 0, 0]}, {"p": [-1.6, 0, 0]}]},
			{"t": "switch", "id": "lv1", "kind": "lever", "pos": [0.3, 0, 3.6], "targets": ["bridge1"]},
			{"t": "switch", "id": "lv2", "kind": "lever", "pos": [4.5, 0, 0.2], "targets": ["bridge2"], "timer": 3.5}],
		"gems": [[-1.8, 3.65, 2.0], [3.0, 2.14, 0.3], [0.5, 1.24, -4.0]],
		"hints": ["Both levers move a bridge across a gap.", "The second bridge slides back after a few seconds, so pull it when the marble is close.", "Pull the first lever, release, then pull the second lever just before the marble reaches the gap."],
		"hint_mechs": [["lv1", "lv2"], ["lv2", "bridge2"], ["lv1", "lv2"]],
		"solution": [{"a": "tap", "id": "lv1"}, {"a": "wait", "t": 1.2}, {"a": "release"}, {"a": "wait", "t": 2.8}, {"a": "tap", "id": "lv2"}, {"a": "wait", "t": 6.0}]}

static func _flap(id: String, px: float, y: float, pz: float) -> Dictionary:
	return {"t": "mover", "id": id, "pivot": [px, y, pz], "tap": true, "dur": 0.6, "sound": "turntable",
		"parts": [{"t": "block", "pos": [px - 0.39, y, pz - 0.39], "size": [1.06, 0.5, 0.08], "rot": 135, "style": "coral"}],
		"poses": [{"p": [0, 0, 0]}, {"r": [0, 90, 0]}]}

static func _l6() -> Dictionary:
	return {"id": 6, "world": 1, "name": "Fork in the Road", "objective": "Flip the junctions so the marble takes the right branches.", "difficulty": 2, "par_moves": 2,
		"start": {"pos": [-4.8, 4.02, -1.5]}, "goal": {"pos": [-1.7, 0.7, -5.0], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-5.2, 3.9, -1.5], [-3.5, 3.5, -1.5]], "style": "turq"},
			{"t": "track", "pts": [[-3.5, 3.5, -1.5], [-1.6, 3.1, -1.5]], "style": "cream", "hw": 0.85},
			{"t": "block", "pos": [-1.4, 3.2, -1.5], "size": [0.5, 0.5, 0.36], "style": "wood"},
			{"t": "track", "pts": [[-1.5, 3.05, -2.0], [-0.2, 2.8, -3.0], [1.6, 2.4, -3.0]], "style": "mint"},
			{"t": "track", "pts": [[-1.5, 3.05, -1.0], [0.0, 2.7, -0.6], [2.0, 2.3, 0.4], [3.5, 1.9, 0.4]], "style": "mint"},
			{"t": "track", "pts": [[1.6, 2.4, -3.0], [3.3, 2.05, -3.0]], "style": "cream", "hw": 0.85},
			{"t": "block", "pos": [3.5, 2.1, -3.0], "size": [0.5, 0.5, 0.36], "style": "wood"},
			{"t": "track", "pts": [[3.5, 1.95, -3.5], [4.2, 1.8, -4.2], [3.4, 1.45, -5.0], [-1.0, 0.9, -5.0]], "style": "turq"},
			{"t": "track", "pts": [[3.5, 1.95, -2.5], [4.5, 1.7, -2.2], [5.3, 1.5, -2.2]], "style": "mint"},
			_wall([-2.55, 1.0, -5.0], [0.25, 1.4, 1.6])],
		"mechs": [_flap("flip1", -1.6, 3.45, -1.5), _flap("flip2", 3.35, 2.4, -3.0)],
		"gems": [[-4.2, 3.88, -1.5], [0.8, 2.8, -3.0], [1.0, 1.36, -5.0]],
		"hints": ["Tap a junction flap to change where the marble goes.", "Both flaps send the marble the wrong way at the start. Flip each one.", "Tap the first flap, tap the second flap, then press Release."],
		"hint_mechs": [["flip1", "flip2"], ["flip1", "flip2"], ["flip1", "flip2"]],
		"solution": [{"a": "tap", "id": "flip1"}, {"a": "tap", "id": "flip2"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 9.0}]}

static func _l7() -> Dictionary:
	var g := _gate("gate", [4.1, 2.45, 0.3], [1, 0], ["lev"])
	return {"id": 7, "world": 1, "name": "Double Duty", "objective": "Turn the turntable, ride the lift, then open the gate.", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-3.8, 3.77, -1.0]}, "goal": {"pos": [-0.1, 0.9, -2.2], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-1.05, 2.95, -1.0], [-0.4, 2.8, -1.0]], "style": "mint"},
			{"t": "track", "pts": [[-3.8, 2.95, -3.75], [-3.8, 2.4, -5.2]], "style": "mint"},
			{"t": "track", "pts": [[-3.8, 2.95, 1.75], [-3.8, 2.55, 3.8], [2.5, 1.5, 3.8], [2.5, 1.0, 1.3]], "style": "turq"},
			{"t": "track", "pts": [[3.4, 2.6, 0.3], [4.8, 2.3, 0.3], [4.8, 1.8, -2.2], [0.6, 1.1, -2.2]], "style": "mint"},
			g[0], _wall([-0.95, 1.1, -2.2], [0.25, 1.4, 1.6]),
			{"t": "block", "pos": [-3.8, 1.5, -1.0], "size": [0.45, 3.0, 0.45], "style": "wood"},
			{"t": "block", "pos": [1.3, 1.7, 0.5], "size": [0.3, 3.4, 0.6], "style": "wood"}],
		"mechs": [g[1],
			{"t": "mover", "id": "turn", "pivot": [-3.8, 3.55, -1.0], "tap": true, "dur": 0.9, "sound": "turntable",
				"parts": [{"t": "track", "pts": [[-4.2, 3.65, -1.0], [-1.3, 3.0, -1.0]], "style": "cream"}, _wall([-4.32, 3.85, -1.0], [0.2, 0.5, 0.8])],
				"poses": [{"p": [0, 0, 0]}, {"r": [0, -90, 0]}, {"r": [0, 90, 0]}]},
			{"t": "mover", "id": "lift", "pivot": [2.5, 0.8, 0.5], "tap": true, "dur": 1.4, "sound": "lift",
				"parts": [{"t": "plate", "pos": [2.5, 0.8, 0.5], "size": [1.4, 1.2], "dir": [1, 0], "rails": "nw", "style": "cream"}],
				"poses": [{"p": [0, 0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, -14]}]},
			{"t": "switch", "id": "lev", "kind": "lever", "pos": [4.1, 0, 1.6], "targets": ["gate"], "timer": 5.0}],
		"gems": [[-3.8, 2.96, 2.8], [4.8, 2.35, -0.5], [2.5, 1.63, -2.2]],
		"hints": ["Three machines work together here: the turntable, the lift and the gate.", "Point the turntable toward the lift track. After the marble sits on the lift, raise it and tilt it.", "Turn the turntable once, Release, then lift, tilt and pull the lever as the marble comes through."],
		"hint_mechs": [["turn", "lift", "lev"], ["turn", "lift"], ["turn", "lift", "lev"]],
		"solution": [{"a": "tap", "id": "turn"}, {"a": "wait", "t": 1.2}, {"a": "release"}, {"a": "wait", "t": 8.2}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 1.8}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 1.0}, {"a": "tap", "id": "lev"}, {"a": "wait", "t": 1.0}]}

## Seesaw: 2.4m track tilted +-10 deg about its centre (about Z). up=true: right end high at pose 0 (marble waits at the left end).
static func _seesaw(id: String, px: float, py: float, up: bool, src: String) -> Dictionary:
	var lo := py - 0.21
	var hi := py + 0.21
	var l := lo if up else hi
	var r := hi if up else lo
	return {"t": "mover", "id": id, "pivot": [px, py, 0], "sources": [src], "dur": 0.8, "sound": "turntable",
		"parts": [{"t": "track", "pts": [[px - 1.2, l, 0], [px + 1.2, r, 0]], "style": "cream", "support": false},
			{"t": "block", "pos": [px - 1.3, l + 0.12, 0], "size": [0.14, 0.45, 0.8], "style": "wood_dark"}],
		"poses": [{"r": [0, 0, 0]}, {"r": [0, 0, -20.0 if up else 20.0]}]}

static func _l8() -> Dictionary:
	var g := _gate("gate", [2.2, 1.36, 2.2], [-1, 0], ["lvc"])
	return {"id": 8, "world": 1, "name": "Seesaw Surprise", "objective": "Tilt the seesaws to pass the marble down the line. Mind the timing!", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-4.4, 4.06, 0]}, "goal": {"pos": [-0.7, 0.9, 2.2], "r": 0.5},
		"parts": [
			{"t": "block", "pos": [-3.6, 1.8, 0], "size": [0.3, 3.6, 0.3], "style": "wood"},
			{"t": "block", "pos": [-1.0, 1.5, 0], "size": [0.3, 3.0, 0.3], "style": "wood"},
			{"t": "block", "pos": [1.6, 1.2, 0], "size": [0.3, 2.4, 0.3], "style": "wood"},
			{"t": "track", "pts": [[3.05, 2.45, 0], [4.2, 2.05, 0], [4.2, 1.6, 2.2], [0.0, 1.1, 2.2]], "style": "mint"},
			g[0], _wall([-1.55, 1.1, 2.2], [0.25, 1.4, 1.6])],
		"mechs": [g[1],
			_seesaw("s1", -3.6, 4.0, true, "lva"), _seesaw("s2", -1.0, 3.4, false, "lva"), _seesaw("s3", 1.6, 2.8, true, "lvb"),
			{"t": "switch", "id": "lva", "kind": "lever", "pos": [-2.3, 0, -1.4], "targets": ["s1", "s2"]},
			{"t": "switch", "id": "lvb", "kind": "lever", "pos": [1.6, 0, -1.4], "targets": ["s3"]},
			{"t": "switch", "id": "lvc", "kind": "lever", "pos": [2.2, 0, 3.4], "targets": ["gate"], "timer": 5.0}],
		"gems": [[-3.3, 4.15, 0], [-1.0, 3.6, 0], [4.2, 2.04, 1.0]],
		"hints": ["The marble waits at the low end of each seesaw.", "The first lever tilts two seesaws at once, in opposite directions. Use it twice.", "Release, pull the first lever, wait for the marble to settle, pull it again, then pull the second lever and the gate lever."],
		"hint_mechs": [["lva", "lvb"], ["lva", "s1", "s2"], ["lva", "lvb", "lvc"]],
		"solution": [{"a": "wait", "t": 0.5}, {"a": "release"}, {"a": "wait", "t": 1.5}, {"a": "tap", "id": "lva"}, {"a": "wait", "t": 3.0}, {"a": "tap", "id": "lva"}, {"a": "wait", "t": 3.0}, {"a": "tap", "id": "lvb"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "lvc"}, {"a": "wait", "t": 6.0}]}

static func _slider(id: String, pts: Array, dz: float, src: String, dx := 0.0) -> Dictionary:
	var c: Array = [(pts[0][0] + pts[1][0]) * 0.5, (pts[0][1] + pts[1][1]) * 0.5, pts[0][2]]
	return {"t": "mover", "id": id, "pivot": c, "sources": [src], "dur": 1.0, "sound": "slide",
		"parts": [{"t": "track", "pts": pts, "style": "wood", "support": false}],
		"poses": [{"p": [0, 0, 0]}, {"p": [dx, 0, dz]}]}

static func _l9() -> Dictionary:
	var g1 := _gate("gate1", [-1.0, 4.04, -3.6], [1, 0], ["lva"])
	var g2 := _gate("gate2", [1.8, 1.36, 1.0], [1, 0], ["lvc"])
	return {"id": 9, "world": 1, "name": "Gem Garden", "objective": "Wind through the garden and pick every gem. Two bridges slide back, so time them!", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-3.8, 4.57, -3.6]}, "goal": {"pos": [3.9, 1.0, 1.0], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-4.2, 4.4, -3.6], [3.8, 3.5, -3.6], [3.8, 3.2, -1.4], [1.65, 2.93, -1.4]], "style": "turq"},
			{"t": "track", "pts": [[0.35, 2.78, -1.4], [-3.8, 2.3, -1.4], [-3.8, 2.0, 1.0], [-1.25, 1.71, 1.0]], "style": "mint"},
			{"t": "track", "pts": [[0.15, 1.54, 1.0], [3.2, 1.2, 1.0]], "style": "turq"},
			g1[0], g2[0], _wall([4.8, 1.2, 1.0], [0.25, 1.4, 1.6])],
		"mechs": [g1[1], g2[1],
			_slider("br1", [[1.65, 2.93, 0.2], [0.35, 2.78, 0.2]], -1.6, "lvb"),
			_slider("br2", [[-1.2, 1.7, 2.6], [0.1, 1.55, 2.6]], -1.6, "lvd"),
			{"t": "switch", "id": "lva", "kind": "lever", "pos": [-1.0, 0, -2.5], "targets": ["gate1"]},
			{"t": "switch", "id": "lvb", "kind": "lever", "pos": [1.0, 0, -0.5], "targets": ["br1"], "timer": 5.0},
			{"t": "switch", "id": "lvc", "kind": "lever", "pos": [1.8, 0, 2.2], "targets": ["gate2"]},
			{"t": "switch", "id": "lvd", "kind": "lever", "pos": [-0.5, 0, 3.4], "targets": ["br2"], "timer": 5.0}],
		"gems": [[-3.0, 4.47, -3.6], [3.8, 3.56, -2.5], [-2.8, 2.1, 1.0]],
		"hints": ["Four levers: two gates and two sliding bridges.", "The bridges slide back after a few seconds. Pull their levers as the marble approaches.", "Open the first gate and the second gate before you start. Then release, and pull each bridge lever just as the marble nears its gap."],
		"hint_mechs": [["lva", "lvb", "lvc", "lvd"], ["lvb", "lvd", "br1", "br2"], ["lva", "lvc", "lvb", "lvd"]],
		"solution": [{"a": "tap", "id": "lva"}, {"a": "tap", "id": "lvc"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 4.5}, {"a": "tap", "id": "lvb"}, {"a": "wait", "t": 5.0}, {"a": "tap", "id": "lvd"}, {"a": "wait", "t": 8.0}]}

static func _l10() -> Dictionary:
	var g0 := _gate("gate0", [-1.0, 2.08, 3.8], [1, 0], ["lvg"])
	var g := _gate("gate", [4.1, 2.45, 0.3], [1, 0], ["lev"])
	return {"id": 10, "world": 1, "name": "The Great Wooden Machine", "objective": "Turntable, gates, lift and bridge: make every part of the machine work together.", "difficulty": 4, "par_moves": 6,
		"start": {"pos": [-3.8, 3.77, -1.0]}, "goal": {"pos": [-3.1, 0.66, -2.2], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-1.05, 2.95, -1.0], [-0.4, 2.8, -1.0]], "style": "mint"},
			{"t": "track", "pts": [[-3.8, 2.95, -3.75], [-3.8, 2.4, -5.2]], "style": "mint"},
			{"t": "track", "pts": [[-3.8, 2.95, 1.75], [-3.8, 2.55, 3.8], [2.5, 1.5, 3.8], [2.5, 1.0, 1.3]], "style": "turq"},
			{"t": "track", "pts": [[3.4, 2.6, 0.3], [4.8, 2.3, 0.3], [4.8, 1.8, -2.2], [1.3, 1.25, -2.2]], "style": "mint"},
			{"t": "track", "pts": [[0.0, 1.12, -2.2], [-2.4, 0.86, -2.2]], "style": "turq"},
			g0[0], g[0], _wall([-3.95, 0.8, -2.2], [0.25, 1.2, 1.6]),
			{"t": "block", "pos": [-3.8, 1.5, -1.0], "size": [0.45, 3.0, 0.45], "style": "wood"},
			{"t": "block", "pos": [1.3, 1.7, 0.5], "size": [0.3, 3.4, 0.6], "style": "wood"}],
		"mechs": [g0[1], g[1],
			{"t": "mover", "id": "turn", "pivot": [-3.8, 3.55, -1.0], "tap": true, "dur": 0.9, "sound": "turntable",
				"parts": [{"t": "track", "pts": [[-4.2, 3.65, -1.0], [-1.3, 3.0, -1.0]], "style": "cream"}, _wall([-4.32, 3.85, -1.0], [0.2, 0.5, 0.8])],
				"poses": [{"p": [0, 0, 0]}, {"r": [0, -90, 0]}, {"r": [0, 90, 0]}]},
			{"t": "mover", "id": "lift", "pivot": [2.5, 0.8, 0.5], "tap": true, "dur": 1.4, "sound": "lift",
				"parts": [{"t": "plate", "pos": [2.5, 0.8, 0.5], "size": [1.4, 1.2], "dir": [1, 0], "rails": "nw", "style": "cream"}],
				"poses": [{"p": [0, 0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, 0]}, {"p": [0, 2.0, 0], "r": [-6, 0, -14]}]},
			_slider("bridge", [[1.35, 1.24, -0.6], [0.05, 1.1, -0.6]], -1.6, "lvb"),
			{"t": "switch", "id": "lvg", "kind": "lever", "pos": [-1.0, 0, 5.0], "targets": ["gate0"]},
			{"t": "switch", "id": "lev", "kind": "lever", "pos": [4.1, 0, 1.6], "targets": ["gate"], "timer": 5.0},
			{"t": "switch", "id": "lvb", "kind": "lever", "pos": [1.0, 0, -4.0], "targets": ["bridge"], "timer": 5.0}],
		"gems": [[-3.8, 2.96, 2.8], [4.8, 2.35, -0.5], [-1.0, 1.22, -2.2]],
		"hints": ["Everything you learned is here: turntable, gates, lift and bridge.", "Turn the turntable and open the first gate, then Release. Raise and tilt the lift once the marble sits on it.", "The last two levers only stay on for a few seconds. Pull the gate lever, then the bridge lever, as the marble passes."],
		"hint_mechs": [["turn", "lvg", "lift", "lev", "lvb"], ["turn", "lvg", "lift"], ["lev", "lvb"]],
		"solution": [{"a": "tap", "id": "turn"}, {"a": "tap", "id": "lvg"}, {"a": "wait", "t": 1.2}, {"a": "release"}, {"a": "wait", "t": 8.2}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 1.8}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 1.0}, {"a": "tap", "id": "lev"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "lvb"}, {"a": "wait", "t": 8.0}]}
