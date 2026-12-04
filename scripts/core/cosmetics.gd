class_name Cosmetics
## Static catalog of unlockable cosmetics. Everything unlocks purely through gameplay.
## unlock = {type, n}: "start" always; "stars" total stars >= n; "levels" completed levels >= n;
## "world" all levels of world n completed; "gems" total best gems >= n.
## Skins are data only: marble_skin.gd (3D side) maps the id to shader params.

const SKINS := [
	{"id": "classic", "name": "Classic Glass", "desc": "Clear glass with a soft blue core.", "preview_color": Color("9fd8e8"), "unlock": {"type": "start", "n": 0}},
	{"id": "steel", "name": "Ball Bearing", "desc": "Polished steel, heavy and bright.", "preview_color": Color("b9c0ca"), "unlock": {"type": "levels", "n": 3}},
	{"id": "wood", "name": "Wooden Bead", "desc": "Warm hand-turned beechwood.", "preview_color": Color("c98f55"), "unlock": {"type": "levels", "n": 6}},
	{"id": "ceramic", "name": "Blue Ceramic", "desc": "Glazed porcelain with a cobalt shine.", "preview_color": Color("4f7fd0"), "unlock": {"type": "stars", "n": 12}},
	{"id": "quartz", "name": "Rose Quartz", "desc": "A milky pink crystal.", "preview_color": Color("f0a9c0"), "unlock": {"type": "world", "n": 1}},
	{"id": "brass", "name": "Brass", "desc": "Burnished clockwork brass.", "preview_color": Color("cfa34a"), "unlock": {"type": "gems", "n": 15}},
	{"id": "emerald", "name": "Emerald", "desc": "Deep green gemstone.", "preview_color": Color("2fa86e"), "unlock": {"type": "levels", "n": 20}},
	{"id": "galaxy", "name": "Galaxy", "desc": "A swirl of stars inside.", "preview_color": Color("5a46b8"), "unlock": {"type": "world", "n": 2}},
	{"id": "moonstone", "name": "Moonstone", "desc": "Pearly with a drifting glow.", "preview_color": Color("dfe6f5"), "unlock": {"type": "gems", "n": 40}},
	{"id": "gold", "name": "Solid Gold", "desc": "For true marble masters.", "preview_color": Color("ffd041"), "unlock": {"type": "stars", "n": 75}},
]

const TRAILS := [
	{"id": "none", "name": "No Trail", "desc": "Clean and simple.", "preview_color": Color("c9bfa8"), "unlock": {"type": "start", "n": 0}},
	{"id": "comet", "name": "Comet", "desc": "A soft glowing tail.", "preview_color": Color("8fd3ff"), "unlock": {"type": "levels", "n": 4}},
	{"id": "sparkle", "name": "Sparkles", "desc": "Glittering dust behind you.", "preview_color": Color("ffe27a"), "unlock": {"type": "stars", "n": 10}},
	{"id": "bubbles", "name": "Bubbles", "desc": "Little floating bubbles.", "preview_color": Color("9be8dc"), "unlock": {"type": "levels", "n": 12}},
	{"id": "rainbow", "name": "Rainbow", "desc": "Every colour in a ribbon.", "preview_color": Color("ff7fa8"), "unlock": {"type": "gems", "n": 20}},
	{"id": "flame", "name": "Ember", "desc": "A flickering warm streak.", "preview_color": Color("ff8a3d"), "unlock": {"type": "world", "n": 2}},
	{"id": "stardust", "name": "Stardust", "desc": "Cosmic glitter for champions.", "preview_color": Color("b79cff"), "unlock": {"type": "stars", "n": 60}},
]

const THEMES := [
	{"id": "classic", "name": "Classic", "desc": "Warm wood and turquoise.", "preview_color": Color("2fb5a8"), "colors": [Color("f3e6c9"), Color("2fb5a8"), Color("d9a46c")], "unlock": {"type": "start", "n": 0}},
	{"id": "candy", "name": "Candy", "desc": "Sugary pastels everywhere.", "preview_color": Color("e98aa8"), "colors": [Color("fbdde6"), Color("e98aa8"), Color("a9d6f5")], "unlock": {"type": "world", "n": 1}},
	{"id": "dusk", "name": "Dusk", "desc": "A moody evening workshop.", "preview_color": Color("cfa34a"), "colors": [Color("1b3a40"), Color("cfa34a"), Color("3fa9a5")], "unlock": {"type": "world", "n": 2}},
]

static func list(kind: String) -> Array:
	match kind:
		"skin": return SKINS
		"trail": return TRAILS
		"theme": return THEMES
	return []

static func kinds() -> Array:
	return ["skin", "trail", "theme"]

static func get_item(kind: String, id: String) -> Dictionary:
	for d in list(kind):
		if d["id"] == id:
			return d
	return {}

static func default_id(kind: String) -> String:
	var l := list(kind)
	return String(l[0]["id"]) if not l.is_empty() else ""

static func item_name(kind: String, id: String) -> String:
	return String(get_item(kind, id).get("name", id))

static func requirement_text(kind: String, id: String) -> String:
	var u: Dictionary = get_item(kind, id).get("unlock", {"type": "start", "n": 0})
	var n := int(u["n"])
	match String(u["type"]):
		"stars": return "Earn %d stars" % n
		"levels": return "Complete %d levels" % n
		"gems": return "Collect %d gems" % n
		"world": return "Complete every level of %s" % LevelCatalog.world_name(n)
	return "Unlocked from the start"

## Returns {cur:int, need:int}; start-type items return need 0.
static func progress_values(kind: String, id: String) -> Dictionary:
	var u: Dictionary = get_item(kind, id).get("unlock", {"type": "start", "n": 0})
	var n := int(u["n"])
	match String(u["type"]):
		"stars": return {"cur": SaveData.total_stars(), "need": n}
		"levels": return {"cur": SaveData.completed_count(), "need": n}
		"gems": return {"cur": SaveData.total_gems(), "need": n}
		"world": return {"cur": SaveData.world_completed_count(n), "need": SaveData.LEVELS_PER_WORLD}
	return {"cur": 0, "need": 0}

static func progress_text(kind: String, id: String) -> String:
	var p := progress_values(kind, id)
	if int(p["need"]) <= 0:
		return ""
	var unit := ""
	match String(get_item(kind, id).get("unlock", {}).get("type", "")):
		"stars": unit = " stars"
		"levels": unit = " levels"
		"gems": unit = " gems"
		"world": unit = " levels"
	return "%d / %d%s" % [mini(int(p["cur"]), int(p["need"])), int(p["need"]), unit]
