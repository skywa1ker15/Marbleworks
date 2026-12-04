class_name World2Levels
## World 2 level definitions. Metadata stubs; geometry + solutions are authored by the level authors.

static func levels() -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	a.append(_l11())
	a.append(_l12())
	a.append(_l13())
	a.append(_l14())
	a.append(_l15())
	a.append(_l16())
	a.append(_l17())
	a.append(_l18())
	a.append(_l19())
	a.append(_l20())
	return a

static func _l11() -> Dictionary:
	return {"id": 11, "world": 2, "name": "Conveyor Belt", "objective": "Switch on the conveyors to carry the marble along the line.", "difficulty": 2, "par_moves": 2,
		"start": {"pos": [-4.5, 2.5, 0.0]}, "goal": {"pos": [3.9, 0.65, -2.7], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-5.2, 2.4, 0.0], [-1.1, 1.1, 0.0]], "style": "pink"},
			{"t": "track", "pts": [[2.2, 0.95, -2.7], [3.4, 0.5, -2.7]], "style": "rose"}],
		"mechs": [
			{"t": "conveyor", "id": "belt_a", "pos": [-0.5, 1.0, -1.0], "size": [3.0, 1.0], "dir": [0, -1], "rails": "sw", "speed": 1.9, "sources": ["lever_a"], "style": "icing"},
			{"t": "conveyor", "id": "belt_b", "pos": [0.5, 1.0, -2.7], "size": [3.0, 1.0], "dir": [1, 0], "rails": "nw", "speed": 1.9, "sources": ["lever_b"], "style": "sky"},
			{"t": "switch", "id": "lever_a", "kind": "lever", "pos": [-2.0, 0, -1.2], "targets": ["belt_a"], "timer": 7, "style": "pink"},
			{"t": "switch", "id": "lever_b", "kind": "lever", "pos": [1.5, 0, -1.3], "targets": ["belt_b"], "timer": 7, "style": "sky"}],
		"gems": [[-3.2, 1.9, 0.0], [-0.5, 1.2, -1.3], [1.2, 1.2, -2.7]],
		"hints": ["Neither belt runs by itself. Find the levers.", "The marble stalls on each belt until it is switched on.", "Switch on the first belt, release the marble, then switch on the second belt when it arrives."],
		"hint_mechs": [["lever_a", "lever_b"], ["belt_a", "belt_b"], ["lever_a", "lever_b"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_a"}, {"a": "release"}, {"a": "wait", "t": 3.5}, {"a": "tap", "id": "lever_b"}, {"a": "wait", "t": 4.0}]}

static func _l12() -> Dictionary:
	var z := 1.4  # z offset
	return {"id": 12, "world": 2, "name": "Candy Line", "objective": "Route the marble along the pink assembly line.", "difficulty": 2, "par_moves": 3,
		"start": {"pos": [-4.6, 3.58, -1.0]}, "goal": {"pos": [4.95, 0.9, -0.8], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-5.2, 3.5, -1.0], [-2.3, 2.9, -1.0]], "style": "rose", "support": true},
			{"t": "track", "pts": [[-0.75, 2.5, -1.0], [0.6, 2.2, -1.0]], "style": "tile_cream"},
			{"t": "track", "pts": [[-1.1, 2.5, 0.0], [-0.4, 2.3, 0.7], [1.15, 1.97, 0.7]], "style": "pink", "support": true},
			{"t": "track", "pts": [[2.55, 1.55, 0.7], [3.9, 1.3, 0.7]], "style": "tile_cream"},
			{"t": "track", "pts": [[2.15, 1.55, -0.05], [2.9, 1.35, -0.8], [4.2, 1.1, -0.8]], "style": "sky", "support": true},
			{"t": "gateframe", "pos": [3.5, 1.28, -0.8], "dir": [1, 0], "style": "icing"}],
		"mechs": [
			{"t": "mover", "id": "swing1", "parts": [{"t": "track", "pts": [[-2.1, 2.85, -1.0], [-0.9, 2.6, -1.0]], "style": "icing"}], "pivot": [-2.1, 2.85, -1.0],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -45, 0]}], "sources": ["lever_1"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "swing2", "parts": [{"t": "track", "pts": [[1.2, 1.95, 0.7], [2.4, 1.7, 0.7]], "style": "icing"}], "pivot": [1.2, 1.95, 0.7],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, 45, 0]}], "sources": ["lever_2"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [3.5, 1.28, -0.8], "dir": [1, 0], "style": "icing"}], "pivot": [3.5, 1.28, -0.8],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["button_g"], "dur": 0.7, "sound": "gate"},
			{"t": "switch", "id": "lever_1", "kind": "lever", "pos": [-1.9, 0, 0.9], "targets": ["swing1"], "style": "rose"},
			{"t": "switch", "id": "lever_2", "kind": "lever", "pos": [1.3, 0, 1.9], "targets": ["swing2"], "style": "pink"},
			{"t": "switch", "id": "button_g", "kind": "button", "pos": [3.3, 0, 0.4], "targets": ["gate"], "style": "sky"}],
		"gems": [[-3.6, 3.2, -1.0], [0.3, 2.35, 0.7], [3.0, 1.55, -0.8]],
		"hints": ["Both junctions start pointing the wrong way, and a gate blocks the end.", "Only one branch at each junction leads on. The other drops off the edge.", "Flip the first lever, the second lever, then press the button to open the gate before releasing."],
		"hint_mechs": [["swing1", "swing2", "gate"], ["lever_1", "lever_2"], ["lever_1", "lever_2", "button_g"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_1"}, {"a": "tap", "id": "lever_2"}, {"a": "tap", "id": "button_g"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 8.0}]}

static func _l13() -> Dictionary:
	return {"id": 13, "world": 2, "name": "Timed Treat", "objective": "Open the timed gates just as the marble arrives, and be quick.", "difficulty": 3, "par_moves": 3,
		"start": {"pos": [-4.4, 4.26, 2.6]}, "goal": {"pos": [-5.1, 0.75, -1.8], "r": 0.5},
		"parts": [
			{"t": "track", "pts": [[-5.0, 4.2, 2.6], [-2.5, 3.6, 2.6], [4.2, 2.55, 2.6], [4.2, 1.7, -1.8], [1.05, 1.45, -1.8]], "style": "pink", "support": true},
			{"t": "track", "pts": [[-0.25, 1.3, -1.8], [-4.4, 0.95, -1.8]], "style": "rose", "support": true},
			{"t": "gateframe", "pos": [1.5, 3.0, 2.6], "dir": [1, 0], "style": "icing"},
			{"t": "gateframe", "pos": [4.2, 2.25, 0.8], "dir": [0, -1], "style": "icing"}],
		"mechs": [
			{"t": "mover", "id": "gate1", "parts": [{"t": "gatebars", "pos": [1.5, 3.0, 2.6], "dir": [1, 0], "style": "icing"}], "pivot": [1.5, 3.0, 2.6],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_1"], "dur": 0.5, "sound": "gate"},
			{"t": "mover", "id": "gate2", "parts": [{"t": "gatebars", "pos": [4.2, 2.25, 0.8], "dir": [0, -1], "style": "icing"}], "pivot": [4.2, 2.25, 0.8],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_2"], "dur": 0.5, "sound": "gate"},
			{"t": "mover", "id": "bridge", "parts": [{"t": "track", "pts": [[1.05, 1.455, 0.2], [-0.25, 1.3, 0.2]], "style": "sky"}], "pivot": [0.4, 1.5, 0.2],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, -2.0]}], "sources": ["lever_b"], "dur": 1.2, "sound": "slide"},
			{"t": "switch", "id": "btn_1", "kind": "button", "pos": [1.5, 0, 3.9], "targets": ["gate1"], "timer": 3.2, "style": "pink"},
			{"t": "switch", "id": "btn_2", "kind": "button", "pos": [5.3, 0, 0.8], "targets": ["gate2"], "timer": 3.2, "style": "sky"},
			{"t": "switch", "id": "lever_b", "kind": "lever", "pos": [0.4, 0, 0.0], "targets": ["bridge"], "style": "rose"}],
		"gems": [[-1.5, 3.45, 2.6], [4.2, 2.1, 0.0], [-2.4, 1.25, -1.8]],
		"hints": ["Two buttons open gates only for a few seconds, and a lever brings in a bridge.", "Slide the bridge in first, then release. Press each button only as the marble nears its gate.", "Bridge lever, release, press the first button as the marble approaches gate one, then the second button on the far side."],
		"hint_mechs": [["btn_1", "btn_2", "lever_b"], ["lever_b", "bridge"], ["lever_b", "btn_1", "btn_2"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_b"}, {"a": "wait", "t": 1.5}, {"a": "release"}, {"a": "wait", "t": 2.4}, {"a": "tap", "id": "btn_1"}, {"a": "wait", "t": 2.4}, {"a": "tap", "id": "btn_2"}, {"a": "wait", "t": 9.0}]}

static func _l14() -> Dictionary:
	return {"id": 14, "world": 2, "name": "Double Lift", "objective": "Use two lifts to climb the factory.", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-4.6, 1.96, 0.0]}, "goal": {"pos": [5.4, 0.95, 0.4], "r": 0.8},
		"parts": [
			{"t": "track", "pts": [[-5.2, 1.9, 0.0], [-1.55, 0.98, 0.0]], "style": "pink", "support": true},
			{"t": "track", "pts": [[-1.55, 2.33, 0.0], [-3.4, 2.2, 0.0], [-3.4, 2.0, -2.2], [1.35, 1.5, -2.2]], "style": "sky", "support": true},
			{"t": "track", "pts": [[2.0, 2.78, -1.55], [2.0, 2.25, 0.4], [4.3, 1.15, 0.4]], "style": "rose", "support": true},
			{"t": "block", "pos": [6.6, 1.15, 0.4], "size": [0.25, 1.0, 2.0], "style": "rose"}],
		"mechs": [
			{"t": "mover", "id": "lift1", "parts": [{"t": "plate", "pos": [-0.9, 0.9, 0.0], "size": [1.2, 1.2], "rails": "nse", "style": "icing"}], "pivot": [-0.9, 0.9, 0.0],
				"poses": [{"p": [0, 0, 0], "r": [0, 0, -6]}, {"p": [0, 1.6, 0], "r": [0, 0, -6]}, {"p": [0, 1.6, 0], "r": [0, 0, 14]}], "sources": ["lever_1"], "dur": 1.1, "sound": "lift"},
			{"t": "mover", "id": "lift2", "parts": [{"t": "plate", "pos": [2.0, 1.45, -2.2], "size": [1.2, 1.2], "rails": "ne", "style": "icing"}], "pivot": [2.0, 1.45, -2.2],
				"poses": [{"p": [0, 0, 0], "r": [0, 0, -6]}, {"p": [0, 1.5, 0], "r": [0, 0, -6]}, {"p": [0, 1.5, 0], "r": [14, 0, 0]}], "sources": ["lever_2"], "dur": 1.1, "sound": "lift"},
			{"t": "switch", "id": "lever_1", "kind": "lever", "pos": [-0.9, 0, 1.7], "states": 3, "targets": ["lift1"], "style": "pink"},
			{"t": "switch", "id": "lever_2", "kind": "lever", "pos": [3.6, 0, -2.6], "states": 3, "targets": ["lift2"], "style": "sky"}],
		"gems": [[-3.4, 1.7, 0.0], [-3.4, 2.25, -1.2], [2.0, 2.2, -0.2]],
		"hints": ["Each lift needs two pulls: one to raise it, one to tip it.", "Wait until the marble is sitting in the lift before you raise it.", "Raise lift one, tip it, wait for the marble to reach the second lift, then raise and tip that one too."],
		"hint_mechs": [["lift1", "lift2"], ["lever_1"], ["lever_1", "lever_2"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "release"}, {"a": "wait", "t": 3.0}, {"a": "tap", "id": "lever_1"}, {"a": "wait", "t": 1.4}, {"a": "tap", "id": "lever_1"}, {"a": "wait", "t": 8.0}, {"a": "tap", "id": "lever_2"}, {"a": "wait", "t": 1.4}, {"a": "tap", "id": "lever_2"}, {"a": "wait", "t": 7.0}]}

static func _l15() -> Dictionary:
	return {"id": 15, "world": 2, "name": "Spin Cycle", "objective": "Time the rotating machinery.", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-4.4, 3.66, 2.3]}, "goal": {"pos": [5.1, 0.75, 3.0], "r": 0.6},
		"parts": [
			{"t": "track", "pts": [[-4.4, 3.5, 2.6], [-4.4, 3.0, -1.2, 0.8], [-2.95, 2.5, -1.2]], "style": "pink", "support": true},
			{"t": "track", "pts": [[-1.6, 2.25, -2.55], [-1.6, 1.9, -3.5]], "style": "tile_cream"},
			{"t": "track", "pts": [[-1.6, 2.25, 0.15], [-1.6, 2.0, 0.8, 0.5], [1.8, 1.6, 0.8, 0.5], [1.8, 1.5, 1.7]], "style": "sky", "support": true},
			{"t": "track", "pts": [[0.45, 1.3, 3.0], [-0.8, 1.0, 3.0]], "style": "tile_cream"},
			{"t": "track", "pts": [[3.15, 1.3, 3.0], [4.3, 0.95, 3.0]], "style": "rose", "support": true},
			{"t": "block", "pos": [6.2, 0.9, 3.0], "size": [0.25, 1.0, 1.8], "style": "rose"}],
		"mechs": [
			{"t": "mover", "id": "tt_a", "parts": [{"t": "track", "pts": [[-2.8, 2.4, -1.2], [-1.6, 2.4, -1.2], [-1.6, 2.4, -2.4]], "style": "icing", "r": 0.6}], "pivot": [-1.6, 2.4, -1.2],
				"spin": [0, 90, 0], "steps": 4, "tap": true, "dur": 0.7, "snap": true, "sound": "turntable", "pick": [-1.6, 2.7, -1.2]},
			{"t": "mover", "id": "tt_b", "parts": [{"t": "track", "pts": [[0.6, 1.45, 3.0], [1.8, 1.45, 3.0], [1.8, 1.45, 1.8]], "style": "icing", "r": 0.6}], "pivot": [1.8, 1.45, 3.0],
				"spin": [0, 90, 0], "steps": 4, "tap": true, "dur": 0.7, "snap": true, "sound": "turntable", "pick": [1.8, 1.75, 3.0]}],
		"gems": [[-4.4, 3.15, 0.8], [-1.6, 2.6, -1.2], [0.1, 1.85, 0.8]],
		"hints": ["Both turntables hold an elbow piece. Each tap turns it a quarter turn the same way.", "The first elbow must turn once. The second has to turn until its arms face north and east.", "Tap the first turntable once and the second turntable three times, then release. Do not turn them while the marble is on them."],
		"hint_mechs": [["tt_a", "tt_b"], ["tt_a", "tt_b"], ["tt_a", "tt_b"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "tt_a"}, {"a": "tap", "id": "tt_b"}, {"a": "wait", "t": 0.8}, {"a": "tap", "id": "tt_b"}, {"a": "wait", "t": 0.8}, {"a": "tap", "id": "tt_b"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 10.0}]}

static func _l16() -> Dictionary:
	return {"id": 16, "world": 2, "name": "Sweet Sequence", "objective": "Press the switches in the correct order.", "difficulty": 4, "par_moves": 5,
		"start": {"pos": [-4.2, 4.28, -2.5]}, "goal": {"pos": [4.95, 0.75, 2.4], "r": 0.6},
		"parts": [
			{"t": "track", "pts": [[-4.8, 4.2, -2.5], [1.6, 3.3, -2.5]], "style": "pink", "support": true},
			{"t": "track", "pts": [[3.05, 3.0, -2.5], [4.3, 2.7, -2.5]], "style": "tile_cream"},
			{"t": "track", "pts": [[2.65, 3.0, -1.55], [3.5, 2.8, -0.7, 0.6], [3.5, 2.6, 0.4, 0.5], [1.0, 2.3, 0.4]], "style": "sky", "support": true},
			{"t": "track", "pts": [[-0.25, 2.15, 0.4], [-3.8, 1.6, 0.4, 0.6], [-3.8, 1.4, 2.4, 0.6], [4.2, 0.95, 2.4]], "style": "rose", "support": true},
			{"t": "gateframe", "pos": [-2.0, 1.85, 0.4], "dir": [-1, 0], "style": "icing"},
			{"t": "block", "pos": [6.0, 0.9, 2.4], "size": [0.25, 1.0, 1.8], "style": "rose"}],
		"mechs": [
			{"t": "mover", "id": "swing", "parts": [{"t": "track", "pts": [[1.7, 3.28, -2.5], [2.9, 3.05, -2.5]], "style": "icing"}], "pivot": [1.7, 3.28, -2.5],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -45, 0]}], "sources": ["lever_s"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "bridge", "parts": [{"t": "track", "pts": [[1.05, 2.295, 2.4], [-0.25, 2.15, 2.4]], "style": "sky"}], "pivot": [0.4, 2.2, 2.4],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, -2.0]}], "sources": ["lever_b"], "dur": 1.2, "sound": "slide"},
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [-2.0, 1.85, 0.4], "dir": [-1, 0], "style": "icing"}], "pivot": [-2.0, 1.85, 0.4],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["lock"], "dur": 0.7, "sound": "gate"},
			{"t": "seq", "id": "lock", "pos": [-2.0, 0.45, 1.5], "order": ["sw_blue", "sw_pink", "sw_white"], "targets": ["gate"]},
			{"t": "switch", "id": "sw_pink", "kind": "button", "pos": [-2.8, 0, 1.2], "targets": ["lock"], "style": "rose"},
			{"t": "switch", "id": "sw_white", "kind": "button", "pos": [-2.0, 0, 1.2], "targets": ["lock"], "style": "icing"},
			{"t": "switch", "id": "sw_blue", "kind": "button", "pos": [-1.2, 0, 1.2], "targets": ["lock"], "style": "sky"},
			{"t": "switch", "id": "lever_s", "kind": "lever", "pos": [1.9, 0, -1.4], "targets": ["swing"], "style": "pink"},
			{"t": "switch", "id": "lever_b", "kind": "lever", "pos": [0.4, 0, 1.2], "targets": ["bridge"], "style": "sky"}],
		"gems": [[-2.0, 3.95, -2.5], [3.5, 2.85, -0.3], [-3.8, 1.8, 1.4]],
		"hints": ["The three round buttons form a lock. The lamps beside them show your progress.", "Press blue first, then pink, then white. A wrong press resets the lock. The levers move a junction and a bridge.", "Blue, pink, white to open the gate. Pull the junction lever and the bridge lever too, then release."],
		"hint_mechs": [["lock", "gate"], ["sw_blue", "sw_pink", "sw_white"], ["sw_blue", "sw_pink", "sw_white", "lever_s", "lever_b"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "sw_blue"}, {"a": "tap", "id": "sw_pink"}, {"a": "tap", "id": "sw_white"}, {"a": "tap", "id": "lever_s"}, {"a": "tap", "id": "lever_b"}, {"a": "wait", "t": 1.6}, {"a": "release"}, {"a": "wait", "t": 12.0}]}

static func _l17() -> Dictionary:
	return {"id": 17, "world": 2, "name": "Pipe Dream", "objective": "Steer the marble through the glass tubes.", "difficulty": 4, "par_moves": 5,
		"start": {"pos": [-4.4, 4.6, -1.5]}, "goal": {"pos": [-4.4, 0.8, 0.6], "r": 0.6},
		"parts": [
			{"t": "track", "pts": [[-4.8, 4.5, -1.5], [-2.6, 3.9, -1.5]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[-1.05, 3.5, -1.5], [0.3, 3.2, -1.5]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[-1.38, 3.5, -0.55], [-0.7, 3.3, 0.0, 0.5], [0.8, 3.0, 0.0]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[-1.38, 3.5, -2.45], [-0.7, 3.3, -3.0, 0.5], [1.0, 2.9, -3.0]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[2.45, 2.5, -3.0], [3.7, 2.2, -3.0]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[2.14, 2.5, -3.88], [2.8, 2.3, -4.5]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[2.14, 2.5, -2.12], [2.9, 2.3, -1.4, 0.5], [2.9, 1.8, 0.6, 0.6], [1.2, 1.55, 0.6]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[-0.05, 1.45, 0.6], [-0.95, 1.33, 0.6]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[-0.95, 1.33, 0.6], [-2.05, 1.2, 0.6]], "style": "rose", "support": true},
			{"t": "track", "pts": [[-2.05, 1.2, 0.6], [-3.6, 1.0, 0.6]], "style": "glass", "tube": true},
			{"t": "gateframe", "pos": [-1.5, 1.28, 0.6], "dir": [-1, 0], "style": "icing"}],
		"mechs": [
			{"t": "mover", "id": "hub1", "parts": [{"t": "track", "pts": [[-2.5, 3.88, -1.5], [-1.2, 3.6, -1.5]], "style": "glass", "tube": true}], "pivot": [-2.5, 3.88, -1.5],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -40, 0]}, {"p": [0, 0, 0], "r": [0, 40, 0]}], "sources": ["lever_h1"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "hub2", "parts": [{"t": "track", "pts": [[1.1, 2.88, -3.0], [2.3, 2.6, -3.0]], "style": "glass", "tube": true}], "pivot": [1.1, 2.88, -3.0],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -40, 0]}, {"p": [0, 0, 0], "r": [0, 40, 0]}], "sources": ["lever_h2"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "bridge", "parts": [{"t": "track", "pts": [[1.25, 1.555, 2.6], [-0.1, 1.44, 2.6]], "style": "glass", "tube": true}], "pivot": [0.6, 1.5, 2.6],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, -2.0]}], "sources": ["lever_b"], "dur": 1.2, "sound": "slide"},
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [-1.5, 1.28, 0.6], "dir": [-1, 0], "style": "icing"}], "pivot": [-1.5, 1.28, 0.6],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_g"], "dur": 0.7, "sound": "gate"},
			{"t": "switch", "id": "lever_h1", "kind": "dial", "pos": [-2.5, 0, 0.8], "states": 3, "targets": ["hub1"], "style": "rose"},
			{"t": "switch", "id": "lever_h2", "kind": "dial", "pos": [1.1, 0, -1.2], "states": 3, "targets": ["hub2"], "style": "sky"},
			{"t": "switch", "id": "lever_b", "kind": "lever", "pos": [0.6, 0, 1.6], "targets": ["bridge"], "style": "pink"},
			{"t": "switch", "id": "btn_g", "kind": "button", "pos": [-1.5, 0, 1.6], "targets": ["gate"], "style": "icing"}],
		"gems": [[-3.6, 4.15, -1.5], [0.2, 3.5, -3.0], [2.9, 2.1, -0.5]],
		"hints": ["Each pipe junction has three positions: straight, left or right. Only one set of positions reaches the end.", "The first junction must turn toward the back, the second toward the front. A lever slides in the missing pipe and a button opens the gate.", "First dial two clicks, second dial one click, then the bridge lever and the gate button. Release when everything is set."],
		"hint_mechs": [["hub1", "hub2"], ["hub1", "hub2", "bridge", "gate"], ["lever_h1", "lever_h2", "lever_b", "btn_g"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_h1"}, {"a": "tap", "id": "lever_h1"}, {"a": "tap", "id": "lever_h2"}, {"a": "tap", "id": "lever_b"}, {"a": "tap", "id": "btn_g"}, {"a": "wait", "t": 1.6}, {"a": "release"}, {"a": "wait", "t": 14.0}]}

static func _l18() -> Dictionary:
	return {"id": 18, "world": 2, "name": "Sugar Rush", "objective": "Charge the launcher to cross the gap.", "difficulty": 4, "par_moves": 4,
		"start": {"pos": [-4.6, 2.94, 0.0]}, "goal": {"pos": [-2.75, 0.62, 2.4], "r": 0.8},
		"parts": [
			{"t": "track", "pts": [[-5.2, 2.75, 0.0], [-2.5, 2.5, 0.0]], "style": "pink", "support": true},
			{"t": "track", "pts": [[0.4, 1.9, 0.0], [2.8, 1.6, 0.0], [2.8, 1.3, 1.4, 0.5], [1.7, 1.05, 2.4, 0.5], [0.6, 0.9, 2.4]], "style": "sky", "support": true},
			{"t": "gateframe", "pos": [2.0, 1.72, 0.0], "dir": [1, 0], "style": "icing"},
			{"t": "gateframe", "pos": [1.2, 0.98, 2.4], "dir": [-1, 0], "style": "icing"},
			{"t": "block", "pos": [-4.1, 0.9, 2.4], "size": [0.25, 1.0, 1.8], "style": "rose"},
			{"t": "block", "pos": [0.25, 2.05, 0.0], "size": [0.2, 0.5, 0.9], "style": "rose"}],
		"mechs": [
			{"t": "kicker", "id": "k1", "grip": true, "pos": [-2.0, 2.15, 0.0], "dir": [1, 0], "power": 4.7, "lift": 2.4, "tap": true, "style": "rose"},
			{"t": "kicker", "id": "k2", "grip": true, "pos": [-0.1, 0.55, 2.4], "dir": [-1, 0], "power": 4.2, "lift": 2.4, "tap": true, "style": "pink"},
			{"t": "mover", "id": "gate1", "parts": [{"t": "gatebars", "pos": [2.0, 1.72, 0.0], "dir": [1, 0], "style": "icing"}], "pivot": [2.0, 1.72, 0.0],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_1"], "dur": 0.7, "sound": "gate"},
			{"t": "mover", "id": "gate2", "parts": [{"t": "gatebars", "pos": [1.2, 0.98, 2.4], "dir": [-1, 0], "style": "icing"}], "pivot": [1.2, 0.98, 2.4],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_2"], "dur": 0.7, "sound": "gate"},
			{"t": "switch", "id": "btn_1", "kind": "button", "pos": [2.0, 0, -1.2], "targets": ["gate1"], "style": "sky"},
			{"t": "switch", "id": "btn_2", "kind": "button", "pos": [2.4, 0, 3.6], "targets": ["gate2"], "style": "pink"}],
		"gems": [[-3.5, 2.65, 0.0], [-0.25, 2.73, 0.0], [-1.4, 0.95, 2.4]],
		"hints": ["The launchers only fire when the marble is sitting on them.", "Let the marble settle on the first pad before you tap it. Two buttons hold gates along the lower line.", "Tap the first launcher once the marble sits on it, press both gate buttons, then fire the second launcher when the marble is on that pad."],
		"hint_mechs": [["k1", "k2"], ["k1", "btn_1", "btn_2"], ["k1", "btn_1", "btn_2", "k2"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "release"}, {"a": "wait", "t": 3.2}, {"a": "tap", "id": "k1"}, {"a": "wait", "t": 1.5}, {"a": "tap", "id": "btn_1"}, {"a": "wait", "t": 4.0}, {"a": "tap", "id": "btn_2"}, {"a": "wait", "t": 3.5}, {"a": "tap", "id": "k2"}, {"a": "wait", "t": 6.0}]}

static func _post(x: float, z: float, top: float) -> Dictionary:
	return {"t": "post", "pos": [x, 0.0, z], "h": top - 0.17, "r": 0.07, "style": "chrome"}

static func _l19() -> Dictionary:
	return {"id": 19, "world": 2, "name": "Sorting Floor", "objective": "Sort the route with junctions and conveyors.", "difficulty": 4, "par_moves": 6,
		"start": {"pos": [-4.5, 3.8, -4.2]}, "goal": {"pos": [-4.15, 0.7, 2.5], "r": 0.7},
		"parts": [
			{"t": "track", "pts": [[-5.0, 3.7, -4.2], [-2.8, 3.2, -4.2, 0.8], [-2.8, 2.45, -1.7]], "style": "pink", "support": true},
			{"t": "track", "pts": [[1.4, 1.25, 2.5], [-3.4, 0.98, 2.5]], "style": "rose", "support": true},
			{"t": "gateframe", "pos": [-2.1, 1.07, 2.5], "dir": [-1, 0], "style": "icing"},
			{"t": "block", "pos": [-5.0, 0.9, 2.5], "size": [0.25, 1.0, 2.0], "style": "rose"},
			_post(-3.5, -1.4, 2.3), _post(-1.5, -0.6, 2.3), _post(-0.4, 0.3, 1.85), _post(1.5, 1.0, 1.85), _post(2.0, 2.2, 1.3), _post(4.0, 2.9, 1.3)],
		"mechs": [
			{"t": "conveyor", "id": "belt_a", "pos": [-2.5, 2.3, -1.0], "size": [2.4, 1.0], "dir": [1, 0], "rails": "sw", "speed": 1.9, "sources": ["lever_a"], "style": "icing"},
			{"t": "conveyor", "id": "belt_b", "pos": [0.6, 1.85, 0.6], "size": [2.4, 1.0], "dir": [1, 0], "rails": "sw", "speed": 1.9, "sources": ["lever_b"], "style": "sky"},
			{"t": "conveyor", "id": "belt_c", "pos": [3.0, 1.3, 2.5], "size": [3.0, 1.2], "dir": [-1, 0], "rails": "nw", "speed": 1.9, "sources": ["lever_c"], "style": "icing"},
			{"t": "mover", "id": "div1", "parts": [{"t": "track", "pts": [[-1.2, 2.25, -1.0], [0.3, 2.0, -1.0]], "style": "glass", "tube": true}], "pivot": [-1.2, 2.25, -1.0],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -45, 0]}], "sources": ["lever_d1"], "dur": 0.7, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "div2", "parts": [{"t": "track", "pts": [[1.9, 1.8, 0.6], [3.9, 1.5, 0.6]], "style": "glass", "tube": true}], "pivot": [1.9, 1.8, 0.6],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -45, 0]}], "sources": ["lever_d2"], "dur": 0.7, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [-2.1, 1.07, 2.5], "dir": [-1, 0], "style": "icing"}], "pivot": [-2.1, 1.07, 2.5],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["btn_g"], "dur": 0.7, "sound": "gate"},
			{"t": "switch", "id": "lever_a", "kind": "lever", "pos": [-3.0, 0, 0.4], "targets": ["belt_a"], "timer": 9, "style": "pink"},
			{"t": "switch", "id": "lever_d1", "kind": "lever", "pos": [-0.6, 0, -2.2], "targets": ["div1"], "style": "rose"},
			{"t": "switch", "id": "lever_b", "kind": "lever", "pos": [-1.6, 0, 1.2], "targets": ["belt_b"], "timer": 9, "style": "sky"},
			{"t": "switch", "id": "lever_d2", "kind": "lever", "pos": [3.0, 0, 0.0], "targets": ["div2"], "style": "rose"},
			{"t": "switch", "id": "lever_c", "kind": "lever", "pos": [4.4, 0, 3.4], "targets": ["belt_c"], "timer": 9, "style": "pink"},
			{"t": "switch", "id": "btn_g", "kind": "button", "pos": [-2.1, 0, 3.8], "targets": ["gate"], "style": "sky"}],
		"gems": [[-3.7, 3.45, -4.2], [-0.6, 2.25, -0.45], [0.9, 2.05, 0.6]],
		"hints": ["Three belts and two junctions sit between you and the goal. Belts only run for a few seconds once switched on.", "At each junction, the straight way is a trap. Turn it toward the next belt, and switch each belt on just before the marble reaches it.", "Flip both junction levers and open the gate first. Then release and switch on belt one, belt two and belt three in turn as the marble arrives."],
		"hint_mechs": [["belt_a", "belt_b", "belt_c"], ["div1", "div2"], ["lever_d1", "lever_d2", "btn_g", "lever_a", "lever_b", "lever_c"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_d1"}, {"a": "tap", "id": "lever_d2"}, {"a": "tap", "id": "btn_g"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "lever_a"}, {"a": "wait", "t": 4.0}, {"a": "tap", "id": "lever_b"}, {"a": "wait", "t": 4.0}, {"a": "tap", "id": "lever_c"}, {"a": "wait", "t": 10.0}]}

static func _l20() -> Dictionary:
	return {"id": 20, "world": 2, "name": "The Big Bake", "objective": "The factory's grand finale: run the whole production line.", "difficulty": 5, "par_moves": 8,
		"start": {"pos": [-4.5, 3.6, -5.2]}, "goal": {"pos": [-4.35, 1.02, 3.4], "r": 0.8},
		"parts": [
			{"t": "track", "pts": [[-5.0, 3.4, -5.2], [-2.8, 2.9, -5.2, 0.8], [-2.8, 2.35, -3.7]], "style": "tile_pink", "support": true},
			{"t": "track", "pts": [[-0.65, 3.48, -2.35], [-0.65, 3.0, 0.6], [1.4, 2.72, 0.6]], "style": "tile_cream", "support": true},
			{"t": "track", "pts": [[2.62, 2.32, 1.55], [3.3, 2.12, 2.2, 0.5], [3.3, 1.85, 3.4, 0.6], [1.7, 1.62, 3.4]], "style": "glass", "tube": true},
			{"t": "track", "pts": [[1.6, 1.6, 3.4], [-1.0, 1.3, 3.4]], "style": "tile_pink", "support": true},
			{"t": "gateframe", "pos": [0.2, 1.4, 3.4], "dir": [-1, 0], "style": "icing"},
			{"t": "block", "pos": [-5.7, 1.3, 3.4], "size": [0.25, 1.0, 2.0], "style": "rose"},
			_post(-3.5, -4.4, 2.4), _post(-1.5, -2.7, 2.1), _post(-1.5, -3.3, 2.1)],
		"mechs": [
			{"t": "conveyor", "id": "belt", "pos": [-2.5, 2.2, -3.0], "size": [2.4, 1.0], "dir": [1, 0], "rails": "sw", "speed": 1.9, "sources": ["lever_belt"], "style": "sky_deep"},
			{"t": "mover", "id": "lift", "parts": [{"t": "plate", "pos": [-0.65, 2.15, -3.0], "size": [1.2, 1.2], "rails": "ne", "style": "icing"}], "pivot": [-0.65, 2.15, -3.0],
				"poses": [{"p": [0, 0, 0], "r": [0, 0, -6]}, {"p": [0, 1.5, 0], "r": [0, 0, -6]}, {"p": [0, 1.5, 0], "r": [14, 0, 0]}], "sources": ["lever_lift"], "dur": 1.1, "sound": "lift"},
			{"t": "mover", "id": "hub", "parts": [{"t": "track", "pts": [[1.5, 2.7, 0.6], [2.8, 2.42, 0.6]], "style": "glass", "tube": true}], "pivot": [1.5, 2.7, 0.6],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 0, 0], "r": [0, -40, 0]}], "sources": ["lever_hub"], "dur": 0.6, "snap": true, "sound": "gate"},
			{"t": "mover", "id": "gate", "parts": [{"t": "gatebars", "pos": [0.2, 1.4, 3.4], "dir": [-1, 0], "style": "icing"}], "pivot": [0.2, 1.4, 3.4],
				"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": ["lock"], "dur": 0.7, "sound": "gate"},
			{"t": "kicker", "id": "kick", "grip": true, "pos": [-1.7, 0.95, 3.4], "dir": [-1, 0], "power": 4.2, "lift": 2.4, "tap": true, "style": "rose"},
			{"t": "seq", "id": "lock", "pos": [0.2, 0.45, 5.3], "order": ["sw_c", "sw_a", "sw_b"], "targets": ["gate"]},
			{"t": "switch", "id": "sw_a", "kind": "button", "pos": [-0.6, 0, 4.6], "targets": ["lock"], "style": "rose"},
			{"t": "switch", "id": "sw_b", "kind": "button", "pos": [0.2, 0, 4.6], "targets": ["lock"], "style": "icing"},
			{"t": "switch", "id": "sw_c", "kind": "button", "pos": [1.0, 0, 4.6], "targets": ["lock"], "style": "sky"},
			{"t": "switch", "id": "lever_belt", "kind": "lever", "pos": [-2.5, 0, -1.7], "targets": ["belt"], "timer": 7, "style": "pink"},
			{"t": "switch", "id": "lever_lift", "kind": "lever", "pos": [0.9, 0, -2.2], "states": 3, "targets": ["lift"], "style": "sky"},
			{"t": "switch", "id": "lever_hub", "kind": "lever", "pos": [1.5, 0, -0.2], "targets": ["hub"], "style": "rose"}],
		"gems": [[-3.7, 3.15, -5.2], [-0.65, 3.2, -0.8], [3.3, 2.0, 2.8]],
		"hints": ["The whole line has to work: a timed belt, a lift, a pipe junction, a lock and a launcher.", "Set the junction and enter the lock code before releasing. The belt only runs for a few seconds, and the lift needs two pulls: raise, then tip.", "Junction lever, then the three lock buttons right-to-left-to-middle (blue, rose, white). Release, belt lever as the marble arrives, lift twice, and fire the launcher once the marble sits on it."],
		"hint_mechs": [["belt", "lift", "hub", "lock", "kick"], ["hub", "lock", "gate", "belt", "lift"], ["lever_hub", "sw_c", "sw_a", "sw_b", "lever_belt", "lever_lift", "kick"]],
		"solution": [{"a": "wait", "t": 0.3}, {"a": "tap", "id": "lever_hub"}, {"a": "tap", "id": "sw_c"}, {"a": "tap", "id": "sw_a"}, {"a": "tap", "id": "sw_b"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "lever_belt"}, {"a": "wait", "t": 3.0}, {"a": "tap", "id": "lever_lift"}, {"a": "wait", "t": 1.4}, {"a": "tap", "id": "lever_lift"}, {"a": "wait", "t": 11.8}, {"a": "tap", "id": "kick"}, {"a": "wait", "t": 6.0}]}
