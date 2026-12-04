class_name SeqMech
extends MechBase
## Sequence lock: inputs must be activated in `order`; wrong input resets progress. Outputs 1 to targets when complete.
## def: {t:"seq", id, order:[ids], targets:[ids], pos:[x,y,z] (lamp row position)}
var order: Array = []
var targets: Array = []
var prog := 0
var lamps: Array = []
func _build() -> void:
	order = def.get("order", [])
	targets = def.get("targets", [])
	var p := PartBuilder.v3(def.get("pos", [0, 1, 0]))
	position = p
	for i in order.size():
		var m := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.1; sm.height = 0.2
		m.mesh = sm
		m.material_override = Materials.instance_of("glow_off")
		m.position = Vector3((i - (order.size() - 1) * 0.5) * 0.28, 0, 0)
		add_child(m)
		lamps.append(m)
func _lamp(i: int, on: bool) -> void:
	lamps[i].material_override = Materials.instance_of("glow_green" if on else "glow_off")
func set_input(src: String, value: int) -> void:
	if value <= 0 or prog >= order.size():
		return
	if src == order[prog]:
		_lamp(prog, true)
		prog += 1
		Snd.sfx(&"seq_correct")
		if prog == order.size():
			Snd.sfx(&"gate_open")
			emit_to(targets, 1)
	else:
		for i in lamps.size(): _lamp(i, false)
		prog = 1 if src == order[0] else 0
		if prog == 1: _lamp(0, true)
		Snd.sfx(&"seq_wrong")
func reset_mech() -> void:
	super.reset_mech()
	prog = 0
	for i in lamps.size(): _lamp(i, false)
	emit_to(targets, 0)
