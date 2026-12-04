class_name Palette
## Shared colour palette. World identities: 1 Wooden Wonders, 2 Sweet Factory, 3 Clockwork Lab.

# --- Wood
const WOOD_LIGHT := Color("d9a46c")
const WOOD_MID := Color("b87a46")
const WOOD_DARK := Color("7d4b2b")
const WOOD_DEEP := Color("4a2c1d")      # world 3 dark wood
# --- World 1
const TURQUOISE := Color("2fb5a8")
const TURQUOISE_DEEP := Color("1d8d8a")
const MINT := Color("a6e3c9")
const CREAM := Color("f6ebd3")
const IVORY := Color("fff8e7")
# --- World 2
const PINK := Color("f7b8cb")
const ROSE := Color("e98aa8")
const ROSE_DEEP := Color("c9627f")
const BABY_BLUE := Color("a9d6f5")
const BABY_BLUE_DEEP := Color("6fb1e0")
const CONVEYOR_CREAM := Color("fff0da")
# --- World 3
const TEAL_GLASS := Color("3fa9a5")
const TEAL_DEEP := Color("0f4f55")
const BRASS := Color("cfa34a")
const BRASS_DARK := Color("8d6a26")
const NAVY := Color("14262b")
# --- Shared
const STEEL := Color("c9ced6")
const RUBBER := Color("3a3434")
const GOLD := Color("ffd86b")
const INK := Color("3b2a20")          # UI text colour (dark warm brown)
const INK_SOFT := Color("6b5444")
const BG_CREAM := Color("f6ebd3")
const PAPER := Color("fffaf0")
const ACCENT_GLOW := Color("ffe9a8")  # interaction glow
const GOAL_GLOW := Color("8dffd2")

static func world_accent(w: int) -> Color:
	match w:
		1: return TURQUOISE
		2: return ROSE
		_: return BRASS

static func world_bg(w: int) -> Color:
	match w:
		1: return Color("f3e6c9")
		2: return Color("fbdde6")
		_: return Color("1b3a40")
