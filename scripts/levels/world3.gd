class_name World3Levels
## World 3 level definitions. Metadata stubs; geometry + solutions are authored by the level authors.

static func levels() -> Array[Dictionary]:
	var a: Array[Dictionary] = []
	a.append(_l21())
	a.append(_l22())
	a.append(_l23())
	a.append(_l24())
	a.append(_l25())
	a.append(_l26())
	a.append(_l27())
	a.append(_l28())
	a.append(_l29())
	a.append(_l30())
	return a

# ---------------------------------------------------------------- helpers
static func _gate(id: String, pos: Array, dir: Array, src: Array, style := "brass") -> Array:
	return [{"t": "gateframe", "pos": pos, "dir": dir, "style": style},
		{"t": "mover", "id": id, "parts": [{"t": "gatebars", "pos": pos, "dir": dir, "style": style}], "pivot": pos,
			"poses": [{"p": [0, 0, 0]}, {"p": [0, 1.3, 0]}], "sources": src, "dur": 0.7, "sound": "gate"}]

static func _l21() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-4.2, 2.6, -2], [-1.0, 1.9, -2]], "style": "brass"},
		{"t": "track", "pts": [[0.0, 1.7, -2.75], [1.0, 1.45, -3.4], [1.8, 1.25, -3.4]], "style": "copper", "r": 0.5},
		{"t": "block", "pos": [2.1, 1.5, -3.4], "size": [0.2, 0.6, 1.0], "style": "darkwood"},
		{"t": "track", "pts": [[0.0, 1.7, -1.25], [0.8, 1.5, -0.75], [2.0, 1.25, -0.75], [3.0, 1.05, -0.75]], "style": "teal", "r": 0.6},
		{"t": "track", "pts": [[4.1, 0.95, -0.75], [4.9, 0.8, -0.75]], "style": "teal"},
	]
	var mechs: Array = []
	var g := _gate("gate", [-2.8, 2.25, -2], [1, 0], ["lever"])
	parts.append(g[0]); mechs.append(g[1])
	mechs.append({"t": "mover", "id": "cog", "pivot": [-1.0, 1.9, -2],
		"parts": [{"t": "track", "pts": [[-1.0, 1.9, -2], [0.0, 1.7, -2.75]], "style": "brass_dark"}],
		"poses": [{"r": [0, 0, 0]}, {"r": [0, -70, 0]}], "sources": ["dial"], "dur": 0.8, "snap": true, "sound": "turntable"})
	mechs.append({"t": "mover", "id": "bridge", "pivot": [3.55, 1.0, -0.75],
		"parts": [{"t": "track", "pts": [[3.0, 1.05, -0.75], [4.1, 0.95, -0.75]], "style": "brass"}],
		"poses": [{"p": [0, 0, 1.6]}, {"p": [0, 0, 0]}], "sources": ["lever2"], "dur": 0.9, "sound": "slide"})
	mechs.append({"t": "switch", "id": "lever", "kind": "lever", "pos": [-2.8, 0, -0.9], "targets": ["gate"], "style": "brass"})
	mechs.append({"t": "switch", "id": "dial", "kind": "dial", "pos": [-0.6, 0, -0.5], "targets": ["cog"], "style": "copper"})
	mechs.append({"t": "switch", "id": "lever2", "kind": "lever", "pos": [3.5, 0, 0.6], "targets": ["bridge"], "style": "teal"})
	return {"id": 21, "world": 3, "name": "Cog Works", "objective": "Wake the clockwork with the first switch.", "difficulty": 3, "par_moves": 3,
		"start": {"pos": [-3.9, 2.82, -2]}, "goal": {"pos": [5.6, 0.7, -0.75], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-1.9, 2.25, -2], [1.4, 1.5, -0.75]],
		"hints": ["Three switches: a lever, a dial and another lever.", "The cog turntable must point at the teal track, and the brass bridge must be slid into place.", "Lever opens the gate, turn the dial, pull the far lever, then release."],
		"hint_mechs": [["lever", "dial", "lever2"], ["cog", "bridge"], ["lever", "dial", "lever2"]],
		"solution": [{"a": "tap", "id": "lever"}, {"a": "tap", "id": "dial"}, {"a": "tap", "id": "lever2"}, {"a": "wait", "t": 1.3}, {"a": "release"}]}

static func _l22() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-3, 4.5, -3], [3, 3.7, -3], [3, 3.2, 0], [-3, 2.5, 0], [-3, 2.1, 3], [3, 1.15, 3]], "style": "brass", "r": 0.8},
	]
	var mechs: Array = []
	var g1 := _gate("gateA", [-1.2, 4.26, -3], [1, 0], ["lever"])
	var g2 := _gate("gateB", [1.0, 2.97, 0], [-1, 0], ["lever"], "teal")
	var g3 := _gate("gateC", [0.0, 1.62, 3], [1, 0], ["lock"], "copper")
	for g in [g1, g2, g3]:
		parts.append(g[0]); mechs.append(g[1])
	mechs.append({"t": "seq", "id": "lock", "pos": [0, 2.0, 1.6], "order": ["bC", "bA", "bB"], "targets": ["gateC"]})
	mechs.append({"t": "switch", "id": "lever", "kind": "lever", "pos": [-3.6, 0, -2.2], "targets": ["gateA", "gateB"], "style": "brass"})
	mechs.append({"t": "switch", "id": "bA", "kind": "button", "pos": [-0.9, 0, 1.5], "targets": ["lock"], "style": "teal"})
	mechs.append({"t": "switch", "id": "bB", "kind": "button", "pos": [0.0, 0, 1.5], "targets": ["lock"], "style": "copper"})
	mechs.append({"t": "switch", "id": "bC", "kind": "button", "pos": [0.9, 0, 1.5], "targets": ["lock"], "style": "brass"})
	return {"id": 22, "world": 3, "name": "Brass Gate", "objective": "Open the brass gates in sequence.", "difficulty": 3, "par_moves": 4,
		"start": {"pos": [-2.7, 4.67, -3]}, "goal": {"pos": [4.3, 0.95, 3], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[1.5, 4.1, -3], [3.0, 3.45, -1.5], [-1.8, 2.85, 0.1]],
		"hints": ["The lever frees the upper two gates; the last gate is a sequence lock.", "The lamp row shows three lights: press the buttons in the right order. A wrong press resets it.", "Lever, then buttons brass, teal, copper (right to left). Then release."],
		"hint_mechs": [["lever"], ["lock", "bA", "bB", "bC"], ["lever", "bC", "bA", "bB"]],
		"solution": [{"a": "tap", "id": "lever"}, {"a": "tap", "id": "bC"}, {"a": "tap", "id": "bA"}, {"a": "tap", "id": "bB"}, {"a": "wait", "t": 1.2}, {"a": "release"}]}

static func _l23() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-4.2, 4.1, -3], [-1.6, 3.55, -3]], "style": "teal"},
		{"t": "plate", "pos": [0.0, 3.45, -3.0], "size": [3.2, 2.2], "dir": [1, 0], "rails": "s", "style": "brass"},
		{"t": "track", "pts": [[1.7, 3.4, -3], [3.6, 3.0, -3]], "style": "copper"},
		{"t": "block", "pos": [3.85, 3.2, -3], "size": [0.2, 0.7, 1.0], "style": "darkwood"},
		{"t": "post", "pos": [0.0, 0, -4.7], "r": 0.1, "h": 4.3, "style": "brass_dark"},
		{"t": "block", "pos": [0.0, 4.35, -4.25], "size": [0.14, 0.12, 0.9], "style": "brass_dark"},
		{"t": "post", "pos": [0.0, 0, -1.2], "r": 0.1, "h": 4.3, "style": "brass_dark"},
		{"t": "block", "pos": [0.0, 4.35, -1.7], "size": [0.14, 0.12, 1.0], "style": "brass_dark"},
		{"t": "track", "pts": [[1.2, 3.38, -4.05], [1.2, 3.0, -5.3], [-0.6, 2.71, -5.3]], "style": "teal", "hw": 0.5, "r": 0.7},
		{"t": "track", "pts": [[-1.7, 2.54, -5.3], [-3.2, 2.3, -5.3]], "style": "teal", "hw": 0.5},
		{"t": "block", "pos": [-4.1, 0.7, -5.3], "size": [1.3, 1.4, 1.3], "style": "darkwood"},
	]
	var mechs: Array = []
	var g := _gate("gate", [-2.8, 3.8, -3], [1, 0], ["lev1"])
	parts.append(g[0]); mechs.append(g[1])
	mechs.append({"t": "magnet", "id": "mag1", "pos": [0.0, 4.45, -3.8], "radius": 2.6, "strength": 12.0, "tap": true, "on": false})
	mechs.append({"t": "magnet", "id": "mag2", "pos": [0.0, 4.45, -2.2], "radius": 2.6, "strength": 12.0, "tap": true, "on": true})
	mechs.append({"t": "mover", "id": "bridge", "pivot": [-1.15, 2.6, -5.3],
		"parts": [{"t": "track", "pts": [[-0.6, 2.71, -5.3], [-1.7, 2.54, -5.3]], "style": "brass", "hw": 0.5}],
		"poses": [{"p": [0, 0, -1.8]}, {"p": [0, 0, 0]}], "sources": ["lev2"], "dur": 0.9, "sound": "slide"})
	mechs.append({"t": "switch", "id": "lev1", "kind": "lever", "pos": [-2.8, 0, -1.6], "targets": ["gate"], "style": "brass"})
	mechs.append({"t": "switch", "id": "lev2", "kind": "lever", "pos": [-1.15, 0, -3.9], "targets": ["bridge"], "style": "teal"})
	return {"id": 23, "world": 3, "name": "Magnet Maze", "objective": "Use the magnet to pull the marble across.", "difficulty": 4, "par_moves": 4,
		"start": {"pos": [-3.9, 4.3, -3]}, "goal": {"pos": [-4.1, 2.0, -5.3], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-2.1, 3.9, -3], [0.5, 3.65, -3.55], [-0.2, 2.95, -5.1]],
		"hints": ["Two electromagnets hang over the brass plate, and they pull the marble sideways.", "One magnet is already on and pulls the marble the wrong way. Switch it off, switch the other on.", "Open the gate, turn the south magnet off and the north magnet on, slide the bridge in, then release."],
		"hint_mechs": [["mag1", "mag2"], ["mag2", "mag1"], ["lev1", "mag2", "mag1", "lev2"]],
		"solution": [{"a": "tap", "id": "lev1"}, {"a": "tap", "id": "mag2"}, {"a": "tap", "id": "mag1"}, {"a": "tap", "id": "lev2"}, {"a": "wait", "t": 1.2}, {"a": "release"}]}

static func _l24() -> Dictionary:
	var tm := 3.5
	var parts: Array = [
		{"t": "track", "pts": [[-2.8, 4.9, -2.8], [2.8, 4.12, -2.8], [2.8, 3.34, 2.8], [-2.8, 2.56, 2.8], [-2.8, 1.97, -1.4], [-0.5, 1.65, -1.4]], "style": "darkwood", "r": 0.8},
		{"t": "track", "pts": [[0.56, 1.48, -2.15], [1.4, 1.35, -2.7]], "style": "copper", "r": 0.5},
		{"t": "block", "pos": [1.6, 1.6, -2.8], "size": [0.2, 0.6, 1.0], "style": "darkwood", "rot": 35},
		{"t": "track", "pts": [[0.56, 1.48, -0.65], [1.0, 1.4, -0.35], [1.0, 1.2, 0.7]], "style": "teal", "r": 0.5},
		{"t": "block", "pos": [1.0, 0.2, 1.6], "size": [1.4, 0.4, 1.4], "style": "darkwood"},
	]
	var mechs: Array = []
	var gl := [["gA", [-1.0, 4.65, -2.8], [1, 0], "tA", "brass"], ["gB", [2.8, 3.73, 0.0], [0, 1], "tB", "teal"], ["gC", [0.0, 2.95, 2.8], [-1, 0], "tC", "copper"], ["gD", [-2.8, 2.28, 0.8], [0, -1], "tD", "brass"]]
	for e in gl:
		var g := _gate(e[0], e[1], e[2], [e[3]], e[5 - 1])
		parts.append(g[0]); mechs.append(g[1])
	mechs.append({"t": "mover", "id": "cog", "pivot": [-0.5, 1.65, -1.4],
		"parts": [{"t": "track", "pts": [[-0.5, 1.65, -1.4], [0.56, 1.48, -2.15]], "style": "brass_dark"}],
		"poses": [{"r": [0, 0, 0]}, {"r": [0, -70, 0]}], "sources": ["dial"], "dur": 0.8, "snap": true, "sound": "turntable"})
	mechs.append({"t": "switch", "id": "tA", "kind": "button", "pos": [-1.0, 0, -4.2], "targets": ["gA"], "timer": tm, "style": "brass"})
	mechs.append({"t": "switch", "id": "tB", "kind": "button", "pos": [4.2, 0, 0.0], "targets": ["gB"], "timer": tm, "style": "teal"})
	mechs.append({"t": "switch", "id": "tC", "kind": "button", "pos": [0.0, 0, 4.2], "targets": ["gC"], "timer": tm, "style": "copper"})
	mechs.append({"t": "switch", "id": "tD", "kind": "button", "pos": [-4.2, 0, 0.8], "targets": ["gD"], "timer": tm, "style": "brass"})
	mechs.append({"t": "switch", "id": "dial", "kind": "dial", "pos": [-0.5, 0, 0.0], "targets": ["cog"], "style": "copper"})
	return {"id": 24, "world": 3, "name": "Tick Tock", "objective": "Beat the timed gates.", "difficulty": 4, "par_moves": 5,
		"start": {"pos": [-2.5, 5.1, -2.8]}, "goal": {"pos": [1.0, 1.0, 1.6], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[0.6, 4.6, -2.8], [2.68, 3.71, 1.4], [-2.88, 2.21, -0.96]],
		"hints": ["Each button opens its gate for only a few seconds.", "Press a button only when the marble is about to reach its gate. The dial must send the marble down the teal branch.", "Turn the dial, release, then press the gate buttons one by one as the marble approaches: brass, teal, copper, brass."],
		"hint_mechs": [["tA", "tB", "tC", "tD"], ["dial", "cog"], ["dial", "tA", "tB", "tC", "tD"]],
		"solution": [{"a": "wait", "t": 0.5}, {"a": "tap", "id": "dial"}, {"a": "wait", "t": 0.3}, {"a": "release"}, {"a": "wait", "t": 0.5}, {"a": "tap", "id": "tA"}, {"a": "wait", "t": 3.4}, {"a": "tap", "id": "tB"}, {"a": "wait", "t": 2.4}, {"a": "tap", "id": "tC"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "tD"}, {"a": "wait", "t": 40}]}

static func _tilt_table(id: String, pos: Array, size: Array, open: Dictionary, style: String, poses: Array, src: String) -> Dictionary:
	return {"t": "mover", "id": id, "pivot": pos, "parts": [{"t": "plate", "pos": pos, "size": size, "dir": [1, 0], "rails": "nsew", "open": open, "style": style, "thick": 0.14}],
		"poses": poses, "sources": [src], "dur": 0.8, "snap": true, "sound": "turntable"}

static func _l25() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-5.6, 5.0, -3], [-3.55, 4.45, -3]], "style": "brass"},
		{"t": "track", "pts": [[-1.7, 3.9, -1.78], [-1.7, 3.6, -0.8], [0.8, 3.3, -0.8], [0.8, 3.15, -0.05]], "style": "teal", "r": 0.6},
		{"t": "track", "pts": [[-1.7, 3.9, -4.22], [-1.7, 3.6, -5.2]], "style": "copper", "r": 0.5},
		{"t": "block", "pos": [-1.7, 3.9, -5.45], "size": [1.0, 0.7, 0.2], "style": "darkwood"},
		{"t": "track", "pts": [[2.04, 2.66, 1.85], [3.6, 2.35, 1.85], [3.6, 2.0, 2.7], [2.05, 1.8, 2.7]], "style": "teal", "r": 0.4},
		{"t": "track", "pts": [[-0.4, 2.66, 1.85], [-1.6, 2.4, 1.85]], "style": "copper", "r": 0.5},
		{"t": "block", "pos": [-1.85, 2.65, 1.85], "size": [0.2, 0.7, 1.0], "style": "darkwood"},
		{"t": "track", "pts": [[-0.05, 1.26, 1.46], [-0.05, 1.1, 0.7]], "style": "copper", "r": 0.5},
		{"t": "block", "pos": [-0.05, 1.35, 0.45], "size": [1.0, 0.7, 0.2], "style": "darkwood"},
		{"t": "track", "pts": [[-0.05, 1.26, 3.94], [-0.05, 1.15, 4.6]], "style": "teal", "r": 0.5},
		{"t": "block", "pos": [-0.05, 0.3, 5.3], "size": [1.4, 0.6, 1.4], "style": "darkwood"},
	]
	var mechs: Array = []
	var g := _gate("gate", [-4.6, 4.77, -3], [1, 0], ["lever"])
	parts.append(g[0]); mechs.append(g[1])
	mechs.append(_tilt_table("tabA", [-2.3, 4.25, -3.0], [2.4, 2.4], {"w": [-0.5, 0.5], "n": [0.1, 1.1], "s": [0.1, 1.1]}, "brass", [{"r": [0, 0, 0]}, {"r": [14, 0, 0]}, {"r": [-14, 0, 0]}], "dA"))
	mechs.append(_tilt_table("tabB", [0.8, 3.0, 1.2], [2.4, 2.4], {"n": [-0.5, 0.5], "e": [0.2, 1.1], "w": [0.2, 1.1]}, "teal", [{"r": [0, 0, 0]}, {"r": [0, 0, -14]}, {"r": [0, 0, 14]}], "dB"))
	mechs.append(_tilt_table("tabC", [0.6, 1.6, 2.7], [2.4, 2.4], {"e": [-0.5, 0.5], "n": [-1.1, -0.2], "s": [-1.1, -0.2]}, "copper", [{"r": [0, 0, 0]}, {"r": [-14, 0, 0]}, {"r": [14, 0, 0]}], "dC"))
	mechs.append({"t": "switch", "id": "lever", "kind": "lever", "pos": [-4.6, 0, -4.2], "targets": ["gate"], "style": "brass"})
	mechs.append({"t": "switch", "id": "dA", "kind": "dial", "pos": [-4.6, 0, -1.0], "targets": ["tabA"], "states": 3, "style": "brass"})
	mechs.append({"t": "switch", "id": "dB", "kind": "dial", "pos": [3.0, 0, -0.2], "targets": ["tabB"], "states": 3, "style": "teal"})
	mechs.append({"t": "switch", "id": "dC", "kind": "dial", "pos": [-2.0, 0, 3.6], "targets": ["tabC"], "states": 3, "style": "copper"})
	return {"id": 25, "world": 3, "name": "Gravity Well", "objective": "Tilt the platforms to steer the marble.", "difficulty": 4, "par_moves": 5,
		"start": {"pos": [-5.3, 5.2, -3]}, "goal": {"pos": [-0.05, 0.9, 5.3], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-1.75, 3.95, -1.2], [0.58, 3.48, -0.7], [3.51, 2.52, 1.86]],
		"hints": ["Each tilting table has a dial: flat, tilt one way, tilt the other way.", "The marble must leave the top table toward the teal chute, the middle table eastward, and the bottom table southward.", "Lever, then dial 1 click on the first two tables and 2 clicks on the bottom one. Release."],
		"hint_mechs": [["dA", "dB", "dC"], ["tabA", "tabB", "tabC"], ["lever", "dA", "dB", "dC"]],
		"solution": [{"a": "tap", "id": "lever"}, {"a": "tap", "id": "dA"}, {"a": "tap", "id": "dB"}, {"a": "tap", "id": "dC"}, {"a": "tap", "id": "dC"}, {"a": "wait", "t": 1.2}, {"a": "release"}, {"a": "wait", "t": 40}]}

static func _lift(id: String, pos: Array, size: Array, open: Dictionary, h: float, tilt: float, style: String) -> Dictionary:
	return {"t": "mover", "id": id, "pivot": pos, "tap": true, "parts": [{"t": "plate", "pos": pos, "size": size, "dir": [1, 0], "rails": "nsew", "open": open, "style": style, "thick": 0.14}],
		"poses": [{"p": [0, 0, 0], "r": [9, 0, 0]}, {"p": [0, h, 0], "r": [9, 0, 0]}, {"p": [0, h, 0], "r": [9, 0, tilt]}], "dur": 1.7, "sound": "lift",
		"pick": [pos[0], pos[1] + 0.5, pos[2]]}

static func _l26() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-2.4, 1.5, -5.5], [-2.4, 1.15, -3.75]], "style": "brass"},
		{"t": "track", "pts": [[-1.57, 3.0, -2.7], [1.0, 2.55, -2.7]], "style": "teal"},
		{"t": "track", "pts": [[3.7, 2.45, -2.7], [4.4, 2.3, -2.7], [4.4, 1.75, 0.5], [3.4, 1.45, 0.5], [3.4, 1.15, 1.7]], "style": "copper", "r": 0.6},
		{"t": "track", "pts": [[2.55, 3.6, 2.8], [-1.8, 2.6, 2.8], [-1.8, 2.0, 4.5], [-4.2, 1.5, 4.5]], "style": "teal", "r": 0.7},
		{"t": "block", "pos": [-5.0, 0.37, 4.5], "size": [1.3, 0.74, 1.3], "style": "darkwood"},
		{"t": "post", "pos": [-3.45, 0, -3.5], "r": 0.07, "h": 3.4, "style": "brass_dark"},
		{"t": "post", "pos": [-3.45, 0, -2.5], "r": 0.07, "h": 3.4, "style": "brass_dark"},
		{"t": "post", "pos": [4.35, 0, 1.9], "r": 0.07, "h": 4.1, "style": "brass_dark"},
		{"t": "post", "pos": [4.35, 0, 3.1], "r": 0.07, "h": 4.1, "style": "brass_dark"},
		{"t": "post", "pos": [1.4, 0, -3.2], "r": 0.08, "h": 2.3, "style": "brass_dark"},
		{"t": "post", "pos": [3.4, 0, -3.2], "r": 0.08, "h": 2.3, "style": "brass_dark"},
	]
	var mechs: Array = []
	var g := _gate("gate", [-0.5, 2.9, 2.8], [-1, 0], ["lvG"])
	parts.append(g[0]); mechs.append(g[1])
	mechs.append(_lift("lift1", [-2.4, 1.0, -3.0], [1.6, 1.4], {"n": [-0.4, 0.4], "e": [-0.1, 0.65]}, 2.2, -14, "brass"))
	mechs.append(_lift("lift2", [3.4, 0.95, 2.5], [1.6, 1.4], {"n": [-0.4, 0.4], "w": [-0.1, 0.65]}, 2.9, 14, "copper"))
	mechs.append({"t": "conveyor", "id": "belt", "pos": [2.4, 2.5, -2.7], "size": [2.4, 1.0], "dir": [1, 0], "speed": 1.8, "rails": "ns", "sources": ["lvB"], "style": "brass"})
	mechs.append({"t": "switch", "id": "lvB", "kind": "lever", "pos": [2.4, 0, -4.2], "targets": ["belt"], "style": "teal"})
	mechs.append({"t": "switch", "id": "lvG", "kind": "lever", "pos": [-0.5, 0, 1.4], "targets": ["gate"], "style": "brass"})
	return {"id": 26, "world": 3, "name": "Clockwork Tower", "objective": "Climb the tower with lifts and conveyors.", "difficulty": 5, "par_moves": 6,
		"start": {"pos": [-2.4, 1.71, -5.2]}, "goal": {"pos": [-5.0, 1.3, 4.5], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-1.0, 3.12, -2.7], [4.5, 2.2, -0.9], [0.4, 3.3, 2.8]],
		"hints": ["Each lift takes two taps: one to rise, one to tilt the cradle and roll the marble out.", "Switch the conveyor and the final gate on first. Tap a lift only when the marble is sitting in its cradle.", "Levers first, release, tap the brass lift twice, wait for the marble to reach the copper lift, tap it twice."],
		"hint_mechs": [["lift1", "lift2"], ["lvB", "lvG"], ["lvB", "lvG", "lift1", "lift2"]],
		"solution": [{"a": "tap", "id": "lvB"}, {"a": "tap", "id": "lvG"}, {"a": "wait", "t": 0.5}, {"a": "release"}, {"a": "wait", "t": 2.5}, {"a": "tap", "id": "lift1"}, {"a": "wait", "t": 2.2}, {"a": "tap", "id": "lift1"}, {"a": "wait", "t": 10.3}, {"a": "tap", "id": "lift2"}, {"a": "wait", "t": 2.2}, {"a": "tap", "id": "lift2"}, {"a": "wait", "t": 30}]}

static func _l27() -> Dictionary:
	var parts: Array = [
			{"t": "track", "pts": [[-2.47, 4.80, -2.47], [0.00, 4.51, -3.35], [0.68, 4.42, -3.03]], "style": "brass", "r": 0.9},
			{"t": "track", "pts": [[1.59, 4.31, -2.60], [3.06, 3.93, 0.00], [2.78, 3.85, 0.58]], "style": "teal", "r": 0.9},
			{"t": "track", "pts": [[2.35, 3.72, 1.48], [0.00, 3.35, 2.77], [-0.48, 3.27, 2.54]], "style": "copper", "r": 0.9},
			{"t": "track", "pts": [[-1.38, 3.13, 2.09], [-2.48, 2.76, 0.00], [-1.65, 2.47, -1.65], [-1.30, 2.41, -1.77]], "style": "brass", "r": 0.9},
			{"t": "track", "pts": [[-0.35, 2.24, -2.08], [1.45, 1.89, -1.45], [1.90, 1.60, -0.00], [1.04, 1.45, -0.00]], "style": "teal", "r": 0.9},
			{"t": "block", "pos": [0.24, 0.3, -0.00], "size": [1.4, 0.6, 1.4], "style": "darkwood"},
		]
	var mechs: Array = []
	mechs.append({"t": "mover", "id": "arm1", "tap": true, "hold": 4.2, "pivot": [1.32, 4.42, -4.39], "parts": [{"t": "track", "pts": [[1.32, 4.42, -4.39], [2.23, 4.31, -3.96]], "style": "brass_dark"}], "poses": [{"p": [0, 0, 0]}, {"p": [-0.64, 0, 1.36]}], "dur": 0.8, "sound": "slide", "pick": [1.78, 4.82, -4.17]})
	mechs.append({"t": "mover", "id": "arm2", "tap": true, "hold": 4.2, "pivot": [4.13, 3.85, 1.23], "parts": [{"t": "track", "pts": [[4.13, 3.85, 1.23], [3.70, 3.72, 2.13]], "style": "brass_dark"}], "poses": [{"p": [0, 0, 0]}, {"p": [-1.35, 0, -0.65]}], "dur": 0.8, "sound": "slide", "pick": [3.92, 4.25, 1.68]})
	mechs.append({"t": "mover", "id": "arm3", "tap": true, "hold": 4.2, "pivot": [-1.15, 3.27, 3.88], "parts": [{"t": "track", "pts": [[-1.15, 3.27, 3.88], [-2.05, 3.13, 3.43]], "style": "brass_dark"}], "poses": [{"p": [0, 0, 0]}, {"p": [0.67, 0, -1.34]}], "dur": 0.8, "sound": "slide", "pick": [-1.60, 3.67, 3.66]})
	mechs.append({"t": "mover", "id": "arm4", "tap": true, "hold": 4.2, "pivot": [-1.77, 2.41, -3.20], "parts": [{"t": "track", "pts": [[-1.77, 2.41, -3.20], [-0.82, 2.24, -3.51]], "style": "brass_dark"}], "poses": [{"p": [0, 0, 0]}, {"p": [0.47, 0, 1.43]}], "dur": 0.8, "sound": "slide", "pick": [-1.29, 2.81, -3.35]})
	var g1 := _gate("gate1", [-1.36, 4.67, -2.87], [0.942, -0.335], ["lv1"], "brass")
	var g2 := _gate("gate2", [-2.17, 2.91, 0.93], [-0.318, -0.948], ["lv2"], "teal")
	parts.append(g1[0]); mechs.append(g1[1]); parts.append(g2[0]); mechs.append(g2[1])
	mechs.append({"t": "switch", "id": "lv1", "kind": "lever", "pos": [-3.9, 0, -3.7], "targets": ["gate1"], "style": "brass"})
	mechs.append({"t": "switch", "id": "lv2", "kind": "lever", "pos": [-4.3, 0, 1.4], "targets": ["gate2"], "timer": 5.0, "style": "teal"})
	return {"id": 27, "world": 3, "name": "The Escapement", "objective": "Release the marble at exactly the right moment.", "difficulty": 5, "par_moves": 6,
		"start": {"pos": [-2.19, 4.98, -2.58]}, "goal": {"pos": [0.24, 1.25, 0.0], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-0.71, 4.79, -3.11], [2.49, 4.25, -0.79], [-2.32, 3.04, 0.54]],
		"hints": ["Four swing bridges close only for a few seconds after you tap them.", "Tap each bridge just before the marble reaches its gap. The teal gate also re-closes after a few seconds.", "Open the first gate, release, then tap bridge 1, bridge 2, bridge 3, the teal lever, bridge 4 as the marble approaches each."],
		"hint_mechs": [["arm1", "arm2", "arm3", "arm4"], ["arm1", "lv2"], ["lv1", "arm1", "arm2", "arm3", "lv2", "arm4"]],
		"solution": [{"a": "tap", "id": "lv1"}, {"a": "wait", "t": 0.5}, {"a": "release"}, {"a": "wait", "t": 1.8}, {"a": "tap", "id": "arm1"}, {"a": "wait", "t": 3.0}, {"a": "tap", "id": "arm2"}, {"a": "wait", "t": 3.5}, {"a": "tap", "id": "arm3"}, {"a": "wait", "t": 1.1}, {"a": "tap", "id": "lv2"}, {"a": "wait", "t": 2.0}, {"a": "tap", "id": "arm4"}, {"a": "wait", "t": 40}]}

static func _elbow(id: String, c: Array, style: String, pick_dy := 0.4) -> Dictionary:
	# turntable elbow: in-arm faces west at state 0, out-arm faces north; each tap turns it a quarter turn
	var x: float = c[0]; var y: float = c[1]; var z: float = c[2]
	return {"t": "mover", "id": id, "pivot": c, "tap": true, "spin": [0, 90, 0], "steps": 4, "dur": 0.7, "snap": true, "sound": "turntable",
		"parts": [{"t": "track", "pts": [[x - 1.0, y + 0.08, z], [x, y, z], [x, y - 0.12, z - 1.0]], "style": style, "r": 0.5}],
		"pick": [x, y + pick_dy, z]}

static func _l29() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[0.0, 3.3, 4.4], [0.0, 2.73, 1.15]], "style": "brass"},
		{"t": "track", "pts": [[-1.15, 2.43, 0.0], [-2.25, 2.23, 0.0]], "style": "teal"},
		{"t": "track", "pts": [[-3.4, 1.93, 1.15], [-3.4, 1.63, 2.65]], "style": "copper"},
		{"t": "track", "pts": [[-2.25, 1.33, 3.8], [2.0, 0.95, 3.8]], "style": "ivory"},
		{"t": "block", "pos": [3.7, 0.5, 3.8], "size": [0.25, 1.0, 1.6], "style": "darkwood"},
	]
	var mechs: Array = []
	mechs.append(_elbow("planetA", [0.0, 2.6, 0.0], "brass_dark"))
	mechs.append(_elbow("planetB", [-3.4, 2.1, 0.0], "teal"))
	mechs.append(_elbow("planetC", [-3.4, 1.5, 3.8], "copper"))
	return {"id": 29, "world": 3, "name": "Orrery", "objective": "The planets must align.", "difficulty": 4, "par_moves": 6,
		"start": {"pos": [0.0, 3.5, 4.2]}, "goal": {"pos": [2.7, 0.75, 3.8], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[0.0, 3.1, 3.0], [-1.7, 2.45, 0.0], [-3.4, 1.85, 2.0]],
		"hints": ["Three turntables, each holding an elbow of track.", "Every elbow must face the arriving track so the marble rolls in and out along the ring.", "Turn the first once, the second twice, the third three times. Then release."],
		"hint_mechs": [["planetA", "planetB", "planetC"], ["planetA", "planetB", "planetC"], ["planetA", "planetB", "planetC"]],
		"solution": [{"a": "tap", "id": "planetA"}, {"a": "tap", "id": "planetB"}, {"a": "tap", "id": "planetB"}, {"a": "tap", "id": "planetC"}, {"a": "tap", "id": "planetC"}, {"a": "tap", "id": "planetC"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 30}]}

static func _l28() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-4.2, 4.1, -3], [-1.6, 3.55, -3]], "style": "teal"},
		{"t": "plate", "pos": [0.0, 3.45, -3.0], "size": [3.2, 2.2], "dir": [1, 0], "rails": "s", "style": "ivory"},
		{"t": "track", "pts": [[1.7, 3.4, -3], [3.6, 3.0, -3]], "style": "copper"},
		{"t": "block", "pos": [3.85, 3.2, -3], "size": [0.2, 0.7, 1.0], "style": "darkwood"},
		{"t": "post", "pos": [0.0, 0, -4.7], "r": 0.1, "h": 4.3, "style": "steel"},
		{"t": "block", "pos": [0.0, 4.35, -4.25], "size": [0.14, 0.12, 0.9], "style": "steel"},
		{"t": "post", "pos": [0.0, 0, -1.2], "r": 0.1, "h": 4.3, "style": "steel"},
		{"t": "block", "pos": [0.0, 4.35, -1.7], "size": [0.14, 0.12, 1.0], "style": "steel"},
		{"t": "track", "pts": [[1.2, 3.38, -4.05], [1.2, 3.0, -5.3], [-1.4, 2.3, -5.3]], "style": "teal", "hw": 0.5, "r": 0.7},
		{"t": "track", "pts": [[-1.6, 2.26, -5.3], [-2.6, 2.03, -5.3]], "style": "brass"},
		{"t": "track", "pts": [[-3.75, 1.73, -4.15], [-3.75, 1.45, -3.1]], "style": "copper"},
		{"t": "block", "pos": [-3.75, 0.8, -1.5], "size": [1.4, 1.6, 0.2], "style": "darkwood"},
	]
	var mechs: Array = []
	var g := _gate("gate", [-2.8, 3.8, -3], [1, 0], ["lock"])
	parts.append(g[0]); mechs.append(g[1])
	var g2 := _gate("gate2", [-2.1, 2.15, -5.3], [1, 0], ["tm"], "copper")
	parts.append(g2[0]); mechs.append(g2[1])
	mechs.append({"t": "magnet", "id": "mag1", "pos": [0.0, 4.45, -3.8], "radius": 2.6, "strength": 12.0, "tap": true, "on": false})
	mechs.append({"t": "magnet", "id": "mag2", "pos": [0.0, 4.45, -2.2], "radius": 2.6, "strength": 12.0, "tap": true, "on": true})
	mechs.append(_elbow("tuner", [-3.75, 1.9, -5.3], "brass_dark"))
	mechs.append({"t": "seq", "id": "lock", "pos": [-3.6, 2.2, 0.8], "order": ["bQ", "bR", "bP"], "targets": ["gate"]})
	mechs.append({"t": "switch", "id": "bP", "kind": "button", "pos": [-4.4, 0, 1.5], "targets": ["lock"], "style": "teal"})
	mechs.append({"t": "switch", "id": "bQ", "kind": "button", "pos": [-3.6, 0, 1.5], "targets": ["lock"], "style": "copper"})
	mechs.append({"t": "switch", "id": "bR", "kind": "button", "pos": [-2.8, 0, 1.5], "targets": ["lock"], "style": "brass"})
	mechs.append({"t": "switch", "id": "tm", "kind": "button", "pos": [-1.0, 0, -6.0], "targets": ["gate2"], "timer": 5.0, "style": "copper"})
	return {"id": 28, "world": 3, "name": "Resonance", "objective": "Chain every mechanism together.", "difficulty": 5, "par_moves": 8,
		"start": {"pos": [-3.9, 4.3, -3]}, "goal": {"pos": [-3.75, 1.25, -2.35], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[-2.1, 3.9, -3], [0.5, 3.65, -3.55], [-0.2, 2.83, -5.3]],
		"hints": ["A sequence lock guards the start, two magnets steer the plate, a timed gate closes the way and a turntable ends it.", "Flip the magnets so the marble leaves the plate to the north. The turntable elbow must face the incoming track, and the copper gate stays open only briefly.", "Buttons teal-last order: copper, brass, teal. Magnets swapped. Turn the turntable twice. Release, and press the timer button as the marble nears the copper gate."],
		"hint_mechs": [["lock", "mag1", "mag2"], ["mag1", "mag2", "tuner", "tm"], ["bQ", "bR", "bP", "mag2", "mag1", "tuner", "tm"]],
		"solution": [{"a": "tap", "id": "bQ"}, {"a": "tap", "id": "bR"}, {"a": "tap", "id": "bP"}, {"a": "tap", "id": "mag2"}, {"a": "tap", "id": "mag1"}, {"a": "tap", "id": "tuner"}, {"a": "tap", "id": "tuner"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 4.2}, {"a": "tap", "id": "tm"}, {"a": "wait", "t": 30}]}

static func _l30() -> Dictionary:
	var parts: Array = [
		{"t": "track", "pts": [[-6.0, 4.9, -5.0], [-3.5, 4.6, -5.0], [-3.5, 4.43, -4.65]], "style": "brass", "r": 0.6},
		{"t": "track", "pts": [[-2.35, 4.13, -3.5], [3.6, 3.5, -3.5], [3.6, 3.4, -1.5], [2.65, 3.33, -1.5]], "style": "teal", "r": 0.6},
		{"t": "track", "pts": [[1.5, 3.03, -0.35], [1.5, 2.8, 1.0], [-1.5, 2.45, 1.0], [-1.5, 2.05, 3.05]], "style": "copper", "r": 0.7},
		{"t": "track", "pts": [[-0.67, 3.9, 4.1], [0.9, 3.55, 4.1]], "style": "brass"},
		{"t": "plate", "pos": [2.5, 3.45, 4.1], "size": [3.2, 2.2], "dir": [1, 0], "rails": "s", "style": "ivory"},
		{"t": "track", "pts": [[4.2, 3.5, 4.1], [5.4, 3.2, 4.1]], "style": "copper"},
		{"t": "block", "pos": [5.65, 3.4, 4.1], "size": [0.2, 0.7, 1.0], "style": "darkwood"},
		{"t": "post", "pos": [2.5, 0, 2.2], "r": 0.1, "h": 4.3, "style": "steel"},
		{"t": "block", "pos": [2.5, 4.35, 2.85], "size": [0.14, 0.12, 1.3], "style": "steel"},
		{"t": "track", "pts": [[3.7, 3.38, 3.05], [3.7, 3.0, 1.9], [2.6, 2.6, 1.9]], "style": "teal", "hw": 0.5, "r": 0.5},
		{"t": "track", "pts": [[2.4, 2.55, 1.9], [0.9, 1.9, 1.9]], "style": "brass", "hw": 0.5},
		{"t": "block", "pos": [-0.5, 0.9, 1.9], "size": [0.2, 1.8, 1.4], "style": "darkwood"},
		{"t": "post", "pos": [-2.55, 0, 3.3], "r": 0.07, "h": 4.3, "style": "brass_dark"},
		{"t": "post", "pos": [-2.55, 0, 4.3], "r": 0.07, "h": 4.3, "style": "brass_dark"},
	]
	var mechs: Array = []
	var g1 := _gate("gate", [-5.0, 4.78, -5.0], [1, 0], ["lever"])
	parts.append(g1[0]); mechs.append(g1[1])
	var g2 := _gate("gate2", [1.7, 2.24, 1.9], [1, 0], ["tm"], "copper")
	g2[0]["width"] = 1.1
	g2[1]["parts"][0]["width"] = 1.1
	parts.append(g2[0]); mechs.append(g2[1])
	mechs.append(_elbow("orbitA", [-3.5, 4.3, -3.5], "brass_dark"))
	mechs.append(_elbow("orbitB", [1.5, 3.2, -1.5], "teal"))
	mechs.append(_lift("lift", [-1.5, 1.9, 3.8], [1.6, 1.4], {"n": [-0.4, 0.4], "e": [-0.1, 0.65]}, 2.2, -14, "brass"))
	mechs.append({"t": "magnet", "id": "mag", "pos": [2.5, 4.45, 3.3], "radius": 1.7, "strength": 16.0, "tap": true, "on": false})
	mechs.append({"t": "switch", "id": "lever", "kind": "lever", "pos": [-5.0, 0, -3.8], "targets": ["gate"], "style": "brass"})
	mechs.append({"t": "switch", "id": "tm", "kind": "button", "pos": [4.8, 0, 0.2], "targets": ["gate2"], "timer": 6.0, "style": "copper"})
	return {"id": 30, "world": 3, "name": "The Grand Orrery", "objective": "The final challenge.", "difficulty": 5, "par_moves": 10,
		"start": {"pos": [-5.7, 5.08, -5.0]}, "goal": {"pos": [0.15, 1.65, 1.9], "r": 0.5},
		"parts": parts, "mechs": mechs, "gems": [[1.0, 3.98, -3.5], [0.1, 3.94, 4.1], [3.7, 3.4, 2.5]],
		"hints": ["Open the gate, line up both planets, lift the marble, steer it with the magnet and time the last gate.", "The first planet must face the track from the north, the second from the east. The lift needs two taps, one to rise and one to tilt.", "Lever, planet A three times, planet B twice, magnet on. Release, tap the lift when the marble sits in it and again when it has risen, then press the timer button as the marble nears the copper gate."],
		"hint_mechs": [["lever", "orbitA", "orbitB", "mag"], ["orbitA", "orbitB", "lift"], ["lever", "orbitA", "orbitB", "mag", "lift", "tm"]],
		"solution": [{"a": "tap", "id": "lever"}, {"a": "tap", "id": "orbitA"}, {"a": "tap", "id": "orbitA"}, {"a": "tap", "id": "orbitA"}, {"a": "tap", "id": "orbitB"}, {"a": "tap", "id": "orbitB"}, {"a": "tap", "id": "mag"}, {"a": "wait", "t": 1.0}, {"a": "release"}, {"a": "wait", "t": 19.8}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 2.2}, {"a": "tap", "id": "lift"}, {"a": "wait", "t": 4.6}, {"a": "tap", "id": "tm"}, {"a": "wait", "t": 30}]}
