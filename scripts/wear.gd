class_name Wear
extends RefCounted
## 紙娃娃：沒穿裝備時是粗麻布衣與木製武器，穿上哪個部位就把那個部位整件換掉。
## 十個區域各是一套不同剪裁，稀有度越高做工越完整（多一層甲片、鑲邊、寶石）。

const LINEN := Color("c8b288")
const LINEN_D := Color("a08a62")
const PATCH := Color("8d7a5c")
const ROPE := Color("8a6638")
const WOOD := Color("94683c")
const WOOD_D := Color("6b4628")
const LEATHER := Color("7a5030")

## 身體：[胸甲, 肩, 下擺, 領]
const BODY := {
	"knight": [
		["leather", "cap", "strips", ""], ["scale", "fur", "strips", ""], ["bell", "round", "faulds", "gorget"],
		["plate", "point", "faulds", "gorget"], ["heavy", "square", "faulds", "high"], ["brig", "spike", "tunic", "gorget"],
		["lam", "flat", "lames", ""], ["plate", "layer", "tunic", "high"], ["ribbed", "point", "lames", "gorget"], ["royal", "layer", "long", "fur"]],
	"mage": [
		["wrap", "puff", "robe", ""], ["vest", "fur", "ragged", "fur"], ["panel", "mantle", "bellskirt", "high"],
		["coat", "point", "robe", "high"], ["apron", "cap", "robe", "gorget"], ["wrap", "puff", "petal", "ruff"],
		["coat", "flat", "ragged", "high"], ["panel", "wing", "tiered", "ruff"], ["star", "mantle", "bellskirt", "high"], ["royal", "layer", "tiered", "fur"]],
	"elf": [
		["leather", "cap", "leaves", ""], ["scale", "fur", "strips", "fur"], ["vest", "round", "tunic", ""],
		["coat", "point", "tunic", "high"], ["brig", "square", "strips", "gorget"], ["wrap", "puff", "petal", ""],
		["lam", "flat", "strips", "high"], ["plate", "wing", "tunic", "gorget"], ["ribbed", "point", "leaves", "high"], ["royal", "layer", "long", "fur"]],
}


# ---------- 身體 ----------
static func body(m: HeroModel, a: Style) -> void:
	var hip := MeshKit.new()
	var tor := MeshKit.new()
	var id := m.id
	var w := {"knight": 1.0, "mage": 0.9, "elf": 0.88}[id] as float
	if not a.on:
		_linen(hip, tor, w)
		hip.node(m.j.hip)
		tor.node(m.j.tor)
		for s in [-1, 1]:
			var k := MeshKit.new()
			k.cyl(Vector3(0, -0.1, 0), 0.098, 0.088, 0.24, LINEN, Vector3.ZERO, 8)
			k.cyl(Vector3(0, -0.215, 0), 0.105, 0.1, 0.025, LINEN_D, Vector3.ZERO, 8)
			k.cyl(Vector3(0, -0.24, 0), 0.058, 0.062, 0.12, m.skin, Vector3.ZERO, 8)
			if s > 0:
				k.box(Vector3(0.09, -0.1, 0.02), Vector3(0.02, 0.09, 0.09), PATCH, Vector3(12, 0, 0))
			k.node(m.j["aR" if s < 0 else "aL"])
			_thigh(m, s, LINEN_D, 0.0, a)
		return
	var c: Array = BODY[id][a.z]
	_skirt(hip, c[2], a, w, id)
	# 腰帶
	hip.cyl(Vector3(0, 0.08, 0), 0.215 * w, 0.215 * w, 0.075, LEATHER if a.r < 2 else a.dark, Vector3.ZERO, 12, Vector2(1, 0.78))
	hip.box(Vector3(0, 0.08, 0.172 * w), Vector3(0.1, 0.09, 0.03), a.trim)
	if a.r >= 2:
		hip.box(Vector3(0, 0.08, 0.19 * w), Vector3(0.045, 0.045, 0.03), a.gem, Vector3(0, 0, 45))
	hip.node(m.j.hip)
	_chest(tor, c[0], a, w)
	_collar(tor, c[3], a, w)
	tor.node(m.j.tor)
	var metal: bool = c[0] in ["bell", "plate", "heavy", "ribbed", "royal"] and id != "mage"
	for s in [-1, 1]:
		var k := MeshKit.new()
		var sleeve := a.deep if metal else a.cloth
		if id == "mage":
			k.cyl(Vector3(0, -0.13, 0), 0.105, 0.09, 0.3, a.cloth, Vector3.ZERO, 9)
		else:
			k.cyl(Vector3(0, -0.14, 0), 0.075 * w, 0.085 * w, 0.29, sleeve, Vector3.ZERO, 8)
			if metal and a.r >= 1:
				k.cyl(Vector3(0, -0.19, 0), 0.088, 0.094, 0.14, a.metal, Vector3.ZERO, 8)
		_shoulder(k, c[1], a, s, w)
		k.node(m.j["aR" if s < 0 else "aL"])
		if id == "mage":
			# 寬袖跟著袍子走
			k = MeshKit.new()
			var wide: float = [0.15, 0.13, 0.17, 0.12, 0.11, 0.16, 0.13, 0.18, 0.17, 0.19][a.z]
			k.cyl(Vector3(0, -0.1, 0), wide, 0.09, 0.25, a.cloth, Vector3.ZERO, 10)
			k.cyl(Vector3(0, -0.215, 0), wide + 0.01, wide + 0.004, 0.035, a.trim, Vector3.ZERO, 10)
			k.node(m.j["eR" if s < 0 else "eL"])
		_thigh(m, s, a.deep if id != "elf" else a.dark.lerp(a.deep, 0.5), 1.0 if metal else 0.0, a)


static func _linen(hip: MeshKit, tor: MeshKit, w: float) -> void:
	# 粗布上衣：直筒、下擺毛邊、麻繩腰帶、補丁
	hip.cyl(Vector3(0, -0.1, 0), 0.265 * w, 0.2 * w, 0.32, LINEN, Vector3.ZERO, 11, Vector2(1, 0.8))
	for i in 9:
		var t := TAU * i / 9.0
		hip.box(Vector3(sin(t) * 0.25 * w, -0.275 - 0.012 * (i % 3), cos(t) * 0.2 * w), Vector3(0.1, 0.05 + 0.02 * (i % 2), 0.03), LINEN_D if i % 3 == 0 else LINEN, Vector3(0, rad_to_deg(t), 4 * (i % 3 - 1)))
	hip.cyl(Vector3(0, 0.07, 0), 0.212 * w, 0.212 * w, 0.045, ROPE, Vector3.ZERO, 10, Vector2(1, 0.8))
	hip.ball(Vector3(0.07, 0.07, 0.17 * w), Vector3(0.035, 0.035, 0.03), ROPE, Vector3.ZERO, 3, 6)
	for q in [-1, 1]:
		hip.box(Vector3(0.07 + 0.02 * q, -0.03, 0.195 * w), Vector3(0.022, 0.19, 0.02), ROPE, Vector3(-8, 0, 8 * q))
	hip.box(Vector3(-0.13 * w, -0.14, 0.195 * w), Vector3(0.1, 0.1, 0.02), PATCH, Vector3(-10, -22, 8))
	tor.cyl(Vector3(0, 0.25, 0), 0.19 * w, 0.24 * w, 0.44, LINEN, Vector3.ZERO, 11, Vector2(1, 0.72))
	tor.ball(Vector3(0, 0.45, 0), Vector3(0.27 * w, 0.1, 0.18 * w), LINEN, Vector3.ZERO, 4, 10)
	tor.ring(Vector3(0, 0.53, 0.01), 0.115, 0.03, LINEN_D, Vector3(82, 0, 0), 10)
	# 胸前開口與綁繩
	tor.box(Vector3(0, 0.42, 0.165 * w), Vector3(0.035, 0.2, 0.02), LINEN_D.darkened(0.3), Vector3(-6, 0, 0))
	for i in 3:
		tor.box(Vector3(0, 0.36 + i * 0.055, 0.178 * w), Vector3(0.09, 0.012, 0.012), ROPE, Vector3(0, 0, 24 if i % 2 else -24))
	tor.box(Vector3(0.12 * w, 0.22, 0.155 * w), Vector3(0.1, 0.11, 0.02), PATCH, Vector3(0, 20, -10))


static func _thigh(m: HeroModel, s: int, col: Color, plate: float, a: Style) -> void:
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.2, 0), 0.085, 0.11, 0.42, col, Vector3.ZERO, 8)
	if plate > 0.0:
		k.box(Vector3(0, -0.19, 0.065), Vector3(0.14, 0.26, 0.08), a.metal, Vector3.ZERO, Vector2(1.1, 1))
		if a.r >= 2:
			k.box(Vector3(0, -0.19, 0.11), Vector3(0.03, 0.24, 0.02), a.trim)
	k.node(m.j["lR" if s < 0 else "lL"])


static func _chest(k: MeshKit, kind: String, a: Style, w: float) -> void:
	var f := 0.17 * w      # 胸口前緣
	k.cyl(Vector3(0, 0.25, 0), 0.19 * w, 0.24 * w, 0.44, a.deep, Vector3.ZERO, 12, Vector2(1, 0.72))
	k.ball(Vector3(0, 0.45, 0), Vector3(0.27 * w, 0.09, 0.18 * w), a.deep, Vector3.ZERO, 4, 10)
	match kind:
		"leather":
			k.cyl(Vector3(0, 0.27, 0), 0.2 * w, 0.255 * w, 0.38, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.76))
			for s in [-1, 1]:
				k.box(Vector3(0.1 * s * w, 0.34, f + 0.02), Vector3(0.05, 0.36, 0.025), LEATHER, Vector3(-4, 8 * s, -8 * s))
				for i in 1 + a.r:
					k.box(Vector3(0.1 * s * w, 0.2 + i * 0.075, f + 0.04), Vector3(0.028, 0.028, 0.02), a.trim, Vector3(0, 0, 45))
			k.cyl(Vector3(0, 0.12, 0), 0.208 * w, 0.212 * w, 0.05, LEATHER, Vector3.ZERO, 12, Vector2(1, 0.78))
		"scale", "lam":
			# 一排排甲片
			var rows := 4 if kind == "scale" else 5
			for y in rows:
				var hh := 0.13 + y * 0.32 / (rows - 1)
				var rr := lerpf(0.215, 0.262, float(y) / rows) * w
				var n := 12 if kind == "scale" else 14
				for i in n:
					var t := TAU * (i + (0.5 if y % 2 and kind == "scale" else 0.0)) / n
					var col := a.metal if (i + y) % 2 == 0 else a.metal.darkened(0.14)
					var p := Vector3(sin(t) * rr, hh, cos(t) * rr * 0.78)
					if kind == "scale":
						k.box(p, Vector3(0.115 * w, 0.12, 0.025), col, Vector3(10, rad_to_deg(t), 0), Vector2(1.0, 1))
						k.box(p + Vector3(0, -0.07, 0), Vector3(0.05 * w, 0.05, 0.022), col, Vector3(10, rad_to_deg(t), 0))
					else:
						k.box(p, Vector3(0.1 * w, 0.07, 0.03), a.metal, Vector3(6, rad_to_deg(t), 0))
				if kind == "lam" and a.r >= 1:
					k.cyl(Vector3(0, hh - 0.042, 0), rr + 0.012, rr + 0.012, 0.016, a.trim, Vector3.ZERO, 14, Vector2(1, 0.78))
		"bell":
			k.cyl(Vector3(0, 0.2, 0), 0.29 * w, 0.235 * w, 0.22, a.metal, Vector3.ZERO, 14, Vector2(1, 0.8))
			k.ball(Vector3(0, 0.33, 0), Vector3(0.275 * w, 0.2, 0.215 * w), a.metal, Vector3.ZERO, 6, 14)
			k.cyl(Vector3(0, 0.1, 0), 0.305 * w, 0.295 * w, 0.04, a.trim, Vector3.ZERO, 14, Vector2(1, 0.8))
			k.cyl(Vector3(0, 0.3, 0), 0.272 * w, 0.268 * w, 0.025, a.trim, Vector3.ZERO, 14, Vector2(1, 0.8))
		"plate", "heavy", "ribbed", "royal":
			k.ball(Vector3(0, 0.36, 0.01), Vector3(0.285 * w, 0.23, 0.205 * w), a.metal, Vector3.ZERO, 7, 14)
			k.cyl(Vector3(0, 0.17, 0), 0.2 * w, 0.235 * w, 0.14, a.metal.darkened(0.12), Vector3.ZERO, 12, Vector2(1, 0.78))
			if kind == "plate":
				k.box(Vector3(0, 0.33, 0.2 * w), Vector3(0.05, 0.3, 0.05), a.metal.lightened(0.12), Vector3(-4, 0, 45 * 0))
				for s in [-1, 1]:
					k.box(Vector3(0.085 * s * w, 0.41, 0.195 * w), Vector3(0.17 * w, 0.03, 0.03), a.trim, Vector3(-8, 14 * s, 24 * s))
			elif kind == "heavy":
				k.box(Vector3(0, 0.36, 0.13 * w), Vector3(0.42 * w, 0.28, 0.2), a.metal, Vector3(-4, 0, 0), Vector2(0.86, 0.8))
				for q in [-1, 1]:
					for y in [0.27, 0.45]:
						k.cyl(Vector3(0.15 * q * w, y, 0.235 * w), 0.024, 0.024, 0.03, a.trim, Vector3(90, 0, 0), 6)
				if a.r >= 1:
					for y in 3:
						k.box(Vector3(0, 0.3 + y * 0.06, 0.24 * w), Vector3(0.16, 0.022, 0.03), a.gem)
			elif kind == "ribbed":
				for i in 5:
					var t := (i - 2) * 22.0
					k.box(Vector3(sin(deg_to_rad(t)) * 0.24 * w, 0.34, cos(deg_to_rad(t)) * 0.2 * w), Vector3(0.028, 0.34 - 0.03 * absf(i - 2), 0.04), a.metal.lightened(0.16), Vector3(-4, t, -t * 0.25))
				k.cyl(Vector3(0, 0.37, 0.205 * w), 0.075, 0.075, 0.03, a.trim, Vector3(82, 0, 0), 6)
			else:
				k.box(Vector3(0, 0.36, 0.2 * w), Vector3(0.2 * w, 0.3, 0.035), a.dark, Vector3(-4, 0, 0), Vector2(1.5, 1))
				for s in [-1, 1]:
					k.box(Vector3(0.12 * s * w, 0.36, 0.205 * w), Vector3(0.028, 0.34, 0.045), a.trim, Vector3(-4, 10 * s, -13 * s))
				k.cyl(Vector3(0, 0.36, 0.225 * w), 0.062, 0.062, 0.03, a.trim, Vector3(86, 0, 0), 8)
			k.box(Vector3(0, 0.36, 0.232 * w), Vector3(0.06, 0.06, 0.03), a.gem, Vector3(0, 0, 45))
		"brig":
			k.cyl(Vector3(0, 0.27, 0), 0.215 * w, 0.265 * w, 0.4, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.78))
			for y in 4:
				for i in 7:
					var t := deg_to_rad((i - 3) * 21.0)
					var rr := (0.228 + y * 0.012) * w
					k.box(Vector3(sin(t) * rr, 0.13 + y * 0.095, cos(t) * rr * 0.79), Vector3(0.026, 0.026, 0.02), a.trim, Vector3(0, rad_to_deg(t), 45))
			k.box(Vector3(0, 0.27, f + 0.045), Vector3(0.035, 0.38, 0.02), a.dark, Vector3(-4, 0, 0))
		"vest":
			k.cyl(Vector3(0, 0.27, 0), 0.21 * w, 0.262 * w, 0.4, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.77))
			k.box(Vector3(0, 0.3, f + 0.03), Vector3(0.13 * w, 0.4, 0.03), a.metal.lightened(0.2), Vector3(-5, 0, 0), Vector2(1.5, 1))
			for s in [-1, 1]:
				k.box(Vector3(0.085 * s * w, 0.3, f + 0.045), Vector3(0.024, 0.4, 0.025), a.trim, Vector3(-5, 0, -6 * s))
			for i in 2 + a.r / 2:
				k.box(Vector3(0, 0.18 + i * 0.08, f + 0.055), Vector3(0.12, 0.018, 0.02), LEATHER)
		"wrap":
			for s in [1, -1]:
				k.box(Vector3(0.055 * s * w, 0.34, f + 0.01 + (0.018 if s > 0 else 0.0)), Vector3(0.17 * w, 0.4, 0.04), a.cloth, Vector3(-5, 14 * s, 26 * s))
				k.box(Vector3(-0.01 * s * w, 0.37, f + 0.03 + (0.018 if s > 0 else 0.0)), Vector3(0.03, 0.38, 0.03), a.trim, Vector3(-5, 14 * s, 26 * s))
			k.cyl(Vector3(0, 0.25, -0.01), 0.205 * w, 0.255 * w, 0.42, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.74))
			k.cyl(Vector3(0, 0.1, 0), 0.212 * w, 0.216 * w, 0.1, a.dark, Vector3.ZERO, 12, Vector2(1, 0.8))
		"panel":
			k.cyl(Vector3(0, 0.26, 0), 0.2 * w, 0.258 * w, 0.43, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.76))
			k.box(Vector3(0, 0.27, f + 0.03), Vector3(0.18 * w, 0.44, 0.03), a.metal.lightened(0.25), Vector3(-6, 0, 0), Vector2(1.15, 1))
			for i in 1 + a.r:
				k.box(Vector3(0, 0.13 + i * 0.08, f + 0.05), Vector3(0.035, 0.035, 0.02), a.gem, Vector3(0, 0, 45))
		"coat":
			k.cyl(Vector3(0, 0.26, 0), 0.215 * w, 0.27 * w, 0.44, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.78))
			for s in [-1, 1]:
				k.box(Vector3(0.075 * s * w, 0.38, f + 0.045), Vector3(0.1 * w, 0.24, 0.03), a.metal, Vector3(-6, 10 * s, -20 * s), Vector2(1.4, 1))
				for i in 3:
					k.cyl(Vector3(0.07 * s * w, 0.12 + i * 0.07, f + 0.055), 0.016, 0.016, 0.02, a.trim, Vector3(90, 0, 0), 6)
			k.box(Vector3(0, 0.17, f + 0.045), Vector3(0.016, 0.22, 0.02), a.dark, Vector3(-4, 0, 0))
		"apron":
			k.cyl(Vector3(0, 0.26, 0), 0.2 * w, 0.255 * w, 0.43, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.76))
			k.box(Vector3(0, 0.25, f + 0.03), Vector3(0.26 * w, 0.38, 0.035), a.dark, Vector3(-5, 0, 0), Vector2(0.8, 1))
			for s in [-1, 1]:
				k.box(Vector3(0.11 * s * w, 0.47, f - 0.02), Vector3(0.045, 0.16, 0.03), a.dark, Vector3(-40, 0, 6 * s))
				k.cyl(Vector3(0.1 * s * w, 0.41, f + 0.06), 0.022, 0.022, 0.02, a.trim, Vector3(84, 0, 0), 6)
			k.box(Vector3(0, 0.22, f + 0.055), Vector3(0.15, 0.1, 0.03), a.metal, Vector3(-5, 0, 0))
		"star":
			k.cyl(Vector3(0, 0.26, 0), 0.2 * w, 0.26 * w, 0.43, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.76))
			for i in 8:
				var t := i * 45.0
				k.box(Vector3(0, 0.33, f + 0.05) + Basis(Vector3.BACK, deg_to_rad(t)) * Vector3(0, 0.055, 0), Vector3(0.022, 0.13 if i % 2 == 0 else 0.07, 0.02), a.trim, Vector3(0, 0, t))
			k.ball(Vector3(0, 0.33, f + 0.06), Vector3(0.035, 0.035, 0.025), a.gem, Vector3.ZERO, 4, 8)
	if kind == "royal" and w < 0.95:
		k.cyl(Vector3(0, 0.12, 0), 0.215 * w, 0.22 * w, 0.06, a.trim, Vector3.ZERO, 12, Vector2(1, 0.8))


static func _collar(k: MeshKit, kind: String, a: Style, w: float) -> void:
	match kind:
		"":
			k.ring(Vector3(0, 0.52, 0.01), 0.12, 0.03, a.trim, Vector3(80, 0, 0), 12)
		"gorget":
			k.cyl(Vector3(0, 0.54, 0), 0.175, 0.125, 0.13, a.metal, Vector3.ZERO, 12)
			k.cyl(Vector3(0, 0.605, 0), 0.132, 0.13, 0.02, a.trim, Vector3.ZERO, 12)
		"high":
			for i in 7:
				var t := deg_to_rad(180.0 + (i - 3) * 36.0)
				k.box(Vector3(sin(t) * 0.17, 0.6, cos(t) * 0.16 - 0.01), Vector3(0.12, 0.2 + 0.02 * a.r, 0.03), a.cloth, Vector3(12, rad_to_deg(t), 0), Vector2(1.2, 1))
				k.box(Vector3(sin(t) * 0.19, 0.705 + 0.01 * a.r, cos(t) * 0.18 - 0.01), Vector3(0.14, 0.02, 0.035), a.trim, Vector3(12, rad_to_deg(t), 0))
		"fur":
			for i in 11:
				var t := TAU * i / 11.0
				k.ball(Vector3(sin(t) * 0.2 * w, 0.52, cos(t) * 0.155), Vector3(0.085, 0.075, 0.08), Color("e6dccb") if i % 2 else Color("cfc2ac"), Vector3.ZERO, 3, 6)
		"ruff":
			for i in 12:
				var t := TAU * i / 12.0
				k.box(Vector3(sin(t) * 0.17, 0.545, cos(t) * 0.16), Vector3(0.075, 0.03, 0.13), a.metal.lightened(0.35) if i % 2 else a.trim, Vector3(-16, rad_to_deg(t), 14 if i % 2 else -14))


static func _shoulder(k: MeshKit, kind: String, a: Style, s: int, w: float) -> void:
	var g := w * (0.88 + 0.05 * a.r)
	var rot := Vector3(0, 0, -16 * s)
	match kind:
		"cap":
			k.ball(Vector3(0.02 * s, 0.02, 0), Vector3(0.14, 0.12, 0.14) * g, a.cloth.darkened(0.15), rot, 4, 9)
			k.cyl(Vector3(0.03 * s, -0.045, 0), 0.142 * g, 0.138 * g, 0.03, a.trim, rot, 10)
		"fur":
			for i in 7:
				var t := TAU * i / 7.0
				k.ball(Vector3(0.03 * s + sin(t) * 0.09, 0.03, cos(t) * 0.09), Vector3(0.085, 0.075, 0.085), Color("8d7c63") if i % 2 else Color("a5937a"), Vector3.ZERO, 3, 6)
			k.ball(Vector3(0.03 * s, 0.07, 0), Vector3(0.1, 0.06, 0.1) * g, a.metal, rot, 3, 8)
		"round", "layer":
			k.ball(Vector3(0.03 * s, 0.03, 0), Vector3(0.18, 0.155, 0.175) * g, a.metal, rot, 6, 12, 0.6)
			k.cyl(Vector3(0.045 * s, -0.02, 0), 0.178 * g, 0.172 * g, 0.03, a.trim, rot, 12)
			if kind == "layer":
				for i in 2 + (1 if a.r >= 3 else 0):
					k.cyl(Vector3((0.05 + i * 0.014) * s, -0.06 - i * 0.05, 0), (0.168 - i * 0.014) * g, (0.15 - i * 0.012) * g, 0.055, a.metal.darkened(0.1 + 0.06 * (i % 2)), rot, 12)
		"point":
			k.cyl(Vector3(0.04 * s, 0.03, 0), 0.19 * g, 0.05, 0.16, a.metal, Vector3(0, 0, -30 * s), 6)
			k.cyl(Vector3(0.015 * s, -0.05, 0), 0.165 * g, 0.17 * g, 0.06, a.metal.darkened(0.15), Vector3(0, 0, -22 * s), 6)
			k.cyl(Vector3(0.03 * s, -0.015, 0), 0.196 * g, 0.19 * g, 0.022, a.trim, Vector3(0, 0, -30 * s), 6)
		"square":
			k.box(Vector3(0.05 * s, 0.03, 0), Vector3(0.26, 0.17, 0.29) * g, a.metal, Vector3(0, 0, -14 * s), Vector2(0.78, 0.8))
			k.box(Vector3(0.045 * s, -0.06, 0), Vector3(0.275, 0.035, 0.305) * g, a.trim, Vector3(0, 0, -14 * s))
			k.box(Vector3(0.05 * s, -0.11, 0), Vector3(0.22, 0.09, 0.24) * g, a.dark, Vector3(0, 0, -10 * s))
		"spike":
			k.ball(Vector3(0.03 * s, 0.02, 0), Vector3(0.165, 0.14, 0.16) * g, a.metal, rot, 5, 10)
			for q in [[-0.07, 58.0], [0.0, 34.0], [0.07, 58.0]]:
				k.cyl(Vector3(0.13 * s, 0.1 - absf(q[0]) * 0.4, q[0]), 0.034, 0.0, 0.15, a.dark, Vector3(q[0] * 400.0, 0, -q[1] * s), 5)
			k.cyl(Vector3(0.04 * s, -0.04, 0), 0.165 * g, 0.16 * g, 0.03, a.trim, rot, 10)
		"flat":
			# 垂在上臂外側的大片札甲
			for i in 3 + (1 if a.r >= 3 else 0):
				k.box(Vector3((0.1 + i * 0.012) * s, 0.05 - i * 0.075, 0), Vector3(0.035, 0.08, 0.25 - i * 0.012) * Vector3(1, 1, g), a.metal, Vector3(0, 0, 10 * s))
				k.box(Vector3((0.112 + i * 0.012) * s, 0.015 - i * 0.075, 0), Vector3(0.03, 0.014, 0.25 - i * 0.012) * Vector3(1, 1, g), a.trim, Vector3(0, 0, 10 * s))
			k.box(Vector3(0.03 * s, 0.09, 0), Vector3(0.16, 0.035, 0.22) * g, a.metal, Vector3(0, 0, -12 * s))
		"puff":
			k.ball(Vector3(0.02 * s, -0.02, 0), Vector3(0.155, 0.15, 0.155) * g, a.cloth.lightened(0.08), Vector3.ZERO, 5, 10)
			k.cyl(Vector3(0, -0.14, 0), 0.1 * g, 0.105 * g, 0.03, a.trim, Vector3.ZERO, 10)
		"mantle":
			for i in 2:
				k.cyl(Vector3(0.02 * s, 0.0 - i * 0.07, 0), (0.2 - i * 0.015) * g, 0.09 * g, 0.13, a.deep if i == 0 else a.cloth, Vector3(0, 0, -12 * s), 10)
				k.cyl(Vector3(0.035 * s, -0.06 - i * 0.07, 0), (0.204 - i * 0.015) * g, (0.198 - i * 0.015) * g, 0.02, a.trim, Vector3(0, 0, -12 * s), 10)
		"wing":
			# 往上翹的寬肩板
			k.box(Vector3(0.08 * s, 0.05, 0), Vector3(0.3, 0.035, 0.26) * g, a.metal, Vector3(0, 0, 16 * s))
			k.box(Vector3(0.085 * s, 0.075, 0), Vector3(0.26, 0.025, 0.05) * g, a.trim, Vector3(0, 0, 16 * s))
			k.box(Vector3(0.05 * s, -0.01, 0), Vector3(0.22, 0.05, 0.22) * g, a.cloth, Vector3(0, 0, 4 * s))
	if a.r >= 3:
		k.box(Vector3(0.11 * s, 0.03, 0.1), Vector3(0.05, 0.05, 0.05), a.gem, Vector3(45, 0, 45))


static func _skirt(k: MeshKit, kind: String, a: Style, w: float, id: String) -> void:
	k.cyl(Vector3(0, -0.01, 0), 0.2 * w, 0.2 * w, 0.2, a.deep, Vector3.ZERO, 11, Vector2(1, 0.78))
	match kind:
		"strips":
			for i in 10:
				var t := TAU * i / 10.0
				k.box(Vector3(sin(t) * 0.225 * w, -0.13, cos(t) * 0.18 * w), Vector3(0.115 * w, 0.29, 0.028), a.cloth if i % 2 else a.cloth.darkened(0.2), Vector3(-9, rad_to_deg(t), 0))
				if a.r >= 1:
					k.box(Vector3(sin(t) * 0.255 * w, -0.24, cos(t) * 0.205 * w), Vector3(0.06, 0.04, 0.025), a.trim, Vector3(-9, rad_to_deg(t), 0))
		"faulds", "lames":
			var n := 3 + a.r / 2
			for i in n:
				if kind == "faulds":
					k.cyl(Vector3(0, 0.0 - i * 0.065, 0), (0.25 + i * 0.016) * w, (0.215 + i * 0.016) * w, 0.075, a.metal if i % 2 == 0 else a.metal.darkened(0.14), Vector3.ZERO, 12, Vector2(1, 0.8))
				else:
					for q in 6:
						var t := TAU * q / 6.0 + PI / 6.0
						k.box(Vector3(sin(t) * (0.23 + i * 0.018) * w, -0.02 - i * 0.075, cos(t) * (0.19 + i * 0.016) * w), Vector3(0.18 * w, 0.065, 0.03), a.metal, Vector3(-12, rad_to_deg(t), 0))
						k.box(Vector3(sin(t) * (0.24 + i * 0.018) * w, -0.055 - i * 0.075, cos(t) * (0.2 + i * 0.016) * w), Vector3(0.18 * w, 0.012, 0.03), a.trim, Vector3(-12, rad_to_deg(t), 0))
			if kind == "faulds":
				k.cyl(Vector3(0, -0.04 - (n - 1) * 0.065, 0), (0.256 + n * 0.016) * w, (0.25 + n * 0.016) * w, 0.02, a.trim, Vector3.ZERO, 12, Vector2(1, 0.8))
		"tunic", "long":
			var h := 0.36 if kind == "tunic" else 0.56
			for s in [0.0, 180.0]:
				for q in [-1, 1]:
					var b := Basis(Vector3.UP, deg_to_rad(s))
					k.box(b * Vector3(0.075 * q * w, -h * 0.5, 0.185 * w + h * 0.08), Vector3(0.155 * w, h, 0.028), a.cloth, Vector3(-8, s, 2 * q), Vector2(0.8, 1))
					k.box(b * Vector3(0.078 * q * w, -h + 0.02, 0.205 * w + h * 0.13), Vector3(0.16 * w, 0.03, 0.034), a.trim, Vector3(-8, s, 2 * q))
			for q in [-1, 1]:
				k.box(Vector3(0.2 * q * w, -0.12, 0), Vector3(0.05, 0.26, 0.25 * w), a.metal if id != "mage" else a.deep, Vector3(0, 0, 12 * q), Vector2(0.9, 0.85))
				if a.r >= 2:
					k.box(Vector3(0.235 * q * w, -0.225, 0), Vector3(0.05, 0.025, 0.26 * w), a.trim, Vector3(0, 0, 12 * q))
		"leaves", "petal":
			var layers := 2 if a.r < 3 else 3
			for y in layers:
				for i in 7:
					var t := TAU * (i + y * 0.5) / 7.0
					var r := (0.2 + 0.025 * (layers - y)) * w
					var col := a.cloth if y % 2 == 0 else a.deep.lightened(0.1)
					k.cyl(Vector3(sin(t) * r, -0.1 - (layers - 1 - y) * 0.09, cos(t) * r * 0.82), 0.0 if kind == "leaves" else 0.05, 0.11 * w, 0.28, col, Vector3(-14, rad_to_deg(t), 0), 6, Vector2(1, 0.3))
		"robe", "tiered", "bellskirt", "ragged":
			match kind:
				"robe":
					k.cyl(Vector3(0, -0.24, 0), 0.4, 0.185, 0.64, a.cloth, Vector3.ZERO, 13, Vector2(1, 0.88))
					k.cyl(Vector3(0, -0.55, 0), 0.412, 0.4, 0.05, a.trim, Vector3.ZERO, 13, Vector2(1, 0.88))
				"tiered":
					for i in 3:
						k.cyl(Vector3(0, -0.08 - i * 0.185, 0), 0.29 + i * 0.08, 0.2 + i * 0.06, 0.22, a.cloth if i % 2 == 0 else a.deep.lightened(0.08), Vector3.ZERO, 13, Vector2(1, 0.88))
						k.cyl(Vector3(0, -0.18 - i * 0.185, 0), 0.298 + i * 0.08, 0.29 + i * 0.08, 0.03, a.trim, Vector3.ZERO, 13, Vector2(1, 0.88))
				"bellskirt":
					k.ball(Vector3(0, -0.24, 0), Vector3(0.36, 0.3, 0.32), a.cloth, Vector3.ZERO, 6, 13)
					k.cyl(Vector3(0, -0.42, 0), 0.44, 0.345, 0.28, a.cloth, Vector3.ZERO, 13, Vector2(1, 0.9))
					k.cyl(Vector3(0, -0.55, 0), 0.45, 0.44, 0.04, a.trim, Vector3.ZERO, 13, Vector2(1, 0.9))
				"ragged":
					k.cyl(Vector3(0, -0.18, 0), 0.34, 0.185, 0.52, a.cloth, Vector3.ZERO, 12, Vector2(1, 0.88))
					for i in 12:
						var t := TAU * i / 12.0
						k.cyl(Vector3(sin(t) * 0.335, -0.5, cos(t) * 0.295), 0.0, 0.1, 0.17 + 0.07 * (i % 3), a.cloth if i % 2 else a.deep, Vector3(-10, rad_to_deg(t), 0), 4, Vector2(1, 0.35))
			# 前襟
			k.box(Vector3(0, -0.24, 0.255), Vector3(0.17, 0.6, 0.03), a.deep if a.z % 3 else a.metal.lightened(0.15), Vector3(-17, 0, 0), Vector2(0.62, 1))
			for i in a.r:
				k.box(Vector3(0, -0.08 - i * 0.12, 0.225 + i * 0.037), Vector3(0.042, 0.042, 0.03), a.gem, Vector3(-17, 0, 45))


# ---------- 護手（戒指欄位） ----------
static func hands(m: HeroModel, g: Style, armored: bool) -> void:
	for s in [-1, 1]:
		var k := MeshKit.new()
		var sleeve := m.id == "mage" and armored
		k.ball(Vector3(0, -0.29, 0.01), Vector3(0.058, 0.068, 0.058), m.skin if not g.on else g.dark, Vector3.ZERO, 5, 8)
		if not g.on:
			k.cyl(Vector3(0, -0.12, 0), 0.052, 0.062, 0.26, m.skin, Vector3.ZERO, 8)
			for i in 3:
				k.cyl(Vector3(0, -0.15 - i * 0.035, 0), 0.064, 0.066, 0.026, LINEN if i % 2 == 0 else LINEN_D, Vector3(6 if i % 2 else -6, 0, 0), 8)
		else:
			var z := g.z
			if sleeve:
				k.cyl(Vector3(0, -0.24, 0), 0.066, 0.07, 0.09, g.dark, Vector3.ZERO, 8)
				k.cyl(Vector3(0, -0.2, 0), 0.082, 0.078, 0.03, g.trim, Vector3.ZERO, 8)
			else:
				k.cyl(Vector3(0, -0.12, 0), 0.058, 0.066, 0.26, g.deep, Vector3.ZERO, 8)
				match z % 5:
					0:
						k.cyl(Vector3(0, -0.14, 0), 0.066, 0.086, 0.2, g.cloth, Vector3.ZERO, 8)
						for i in 3:
							k.box(Vector3(0, -0.08 - i * 0.05, 0.075 - i * 0.005), Vector3(0.09, 0.014, 0.02), LEATHER)
					1:
						for i in 6:
							var t := TAU * i / 6.0
							k.box(Vector3(sin(t) * 0.075, -0.13, cos(t) * 0.075), Vector3(0.055, 0.2, 0.025), g.metal, Vector3(-5, rad_to_deg(t), 0))
						k.cyl(Vector3(0, -0.12, 0), 0.09, 0.09, 0.03, LEATHER, Vector3.ZERO, 8)
					2:
						for i in 4:
							k.cyl(Vector3(0, -0.05 - i * 0.05, 0), 0.075 - i * 0.002, 0.084 - i * 0.002, 0.045, g.metal if i % 2 == 0 else g.trim, Vector3.ZERO, 10)
					3:
						k.cyl(Vector3(0, -0.13, 0), 0.068, 0.1, 0.22, g.metal, Vector3.ZERO, 6)
						k.cyl(Vector3(0.0, 0.01, -0.03), 0.07, 0.0, 0.14, g.metal, Vector3(-24, 0, 0), 5)
					4:
						k.box(Vector3(0, -0.13, 0), Vector3(0.15, 0.22, 0.16), g.metal, Vector3.ZERO, Vector2(1.15, 1.15))
						k.box(Vector3(0, -0.29, 0.02), Vector3(0.135, 0.1, 0.14), g.metal)
				k.cyl(Vector3(0, -0.03, 0), 0.104, 0.104, 0.028, g.trim, Vector3.ZERO, 8)
			k.box(Vector3(0, -0.31, 0.055), Vector3(0.1, 0.05, 0.03), g.metal)
			if g.r >= 2:
				k.box(Vector3(0, -0.27, 0.07), Vector3(0.045, 0.045, 0.03), g.gem, Vector3(0, 0, 45))
		k.node(m.j["eR" if s < 0 else "eL"])


# ---------- 腳 ----------
static func feet(m: HeroModel, b: Style) -> void:
	for s in [-1, 1]:
		var k := MeshKit.new()
		if not b.on:
			# 裹布與草鞋
			k.cyl(Vector3(0, -0.12, 0), 0.062, 0.084, 0.3, LINEN_D, Vector3.ZERO, 8)
			for i in 4:
				k.cyl(Vector3(0, -0.22 - i * 0.035, 0), 0.062, 0.066, 0.024, LINEN if i % 2 == 0 else PATCH, Vector3(7 if i % 2 else -7, 0, 0), 8)
			k.box(Vector3(0, -0.385, 0.045), Vector3(0.105, 0.07, 0.24), m.skin, Vector3.ZERO, Vector2(0.8, 0.7))
			k.box(Vector3(0, -0.425, 0.045), Vector3(0.125, 0.025, 0.27), ROPE)
			k.box(Vector3(0, -0.36, 0.07), Vector3(0.11, 0.03, 0.03), ROPE, Vector3(20, 0, 0))
			k.node(m.j["kR" if s < 0 else "kL"])
			continue
		var plate := m.id == "knight" or b.z in [3, 4, 7, 9] and m.id == "elf"
		var main := b.metal if plate else b.dark.lerp(b.cloth, 0.4)
		var top := -0.02 if b.z % 2 == 0 else 0.05
		match b.z:
			0, 5:
				k.cyl(Vector3(0, -0.17, 0), 0.07, 0.092, 0.36, LEATHER if b.z == 0 else main, Vector3.ZERO, 8)
				for i in 3:
					k.box(Vector3(0, -0.1 - i * 0.075, 0.08), Vector3(0.11, 0.016, 0.02), b.trim, Vector3(0, 0, 12 if i % 2 else -12))
			1, 6:
				k.cyl(Vector3(0, -0.18, 0), 0.075, 0.09, 0.34, main, Vector3.ZERO, 8)
				if b.z == 1:
					for i in 7:
						var t := TAU * i / 7.0
						k.ball(Vector3(sin(t) * 0.085, 0.0, cos(t) * 0.085), Vector3(0.05, 0.055, 0.05), Color("a5937a"), Vector3.ZERO, 3, 5)
				else:
					for i in 3:
						k.box(Vector3(0, -0.07 - i * 0.09, 0.075), Vector3(0.14, 0.075, 0.03), b.metal, Vector3(4, 0, 0))
			2, 8:
				k.cyl(Vector3(0, -0.2, 0), 0.105 if b.z == 2 else 0.07, 0.085, 0.34, main, Vector3.ZERO, 9)
				k.cyl(Vector3(0, -0.12, 0), 0.098, 0.096, 0.03, b.trim, Vector3.ZERO, 9)
				if b.z == 8:
					k.box(Vector3(0, -0.18, 0.08), Vector3(0.03, 0.3, 0.04), b.trim)
			_:
				k.cyl(Vector3(0, -0.18, 0), 0.075, 0.1, 0.36, main, Vector3.ZERO, 6 if b.z == 3 else 9)
				k.box(Vector3(0, -0.17, 0.075), Vector3(0.09, 0.28, 0.05), main.lightened(0.1), Vector3.ZERO, Vector2(1.3, 1))
		k.cyl(Vector3(0, top, 0), 0.1, 0.106, 0.045, b.trim, Vector3.ZERO, 9)
		if plate or b.r >= 3:
			k.ball(Vector3(0, 0.02, 0.055), Vector3(0.085, 0.09, 0.07), b.metal, Vector3.ZERO, 4, 8)
			if b.z in [3, 8]:
				k.cyl(Vector3(0, 0.05, 0.11), 0.045, 0.0, 0.14, b.metal, Vector3(38, 0, 0), 5)
		# 鞋頭
		var toe := main if not b.z in [0] else LEATHER
		k.box(Vector3(0, -0.385, 0.045), Vector3(0.14, 0.11, 0.27), toe, Vector3.ZERO, Vector2(0.85, 0.7))
		if b.z in [3, 6, 8]:
			k.cyl(Vector3(0, -0.4, 0.23), 0.06, 0.0, 0.16, toe, Vector3(78, 0, 0), 5)
		elif b.z in [4, 7, 9] or b.r >= 2:
			k.box(Vector3(0, -0.39, 0.16), Vector3(0.15, 0.1, 0.08), b.metal, Vector3.ZERO, Vector2(0.85, 0.7))
		if b.r >= 2:
			k.box(Vector3(0, top, 0.105), Vector3(0.045, 0.045, 0.03), b.gem, Vector3(0, 0, 45))
		k.node(m.j["kR" if s < 0 else "kL"])


# ---------- 頭 ----------
static func helm(k: MeshKit, id: String, h: Style) -> bool:
	## 回傳是否蓋住頭髮
	match id:
		"knight": return _helm_knight(k, h)
		"mage": return _helm_mage(k, h)
	return _helm_elf(k, h)


static func _dome(k: MeshKit, h: Style, s := 1.0, cut := 0.56) -> void:
	k.ball(Vector3(0, 0.27, -0.03), Vector3(0.262, 0.255, 0.256) * s, h.metal, Vector3(-16, 0, 0), 6, 13, cut)


static func _band(k: MeshKit, h: Style, r := 0.25) -> void:
	k.ring(Vector3(0, 0.29, -0.005), r, 0.038, h.trim, Vector3(82, 0, 0), 15)
	if h.r >= 2:
		k.box(Vector3(0, 0.3, r + 0.005), Vector3(0.065, 0.065, 0.035), h.gem, Vector3(0, 0, 45))


static func _cheeks(k: MeshKit, h: Style, long := 0.24) -> void:
	for s in [-1, 1]:
		k.box(Vector3(0.218 * s, 0.25 - long * 0.5, 0.05), Vector3(0.045, long, 0.18), h.metal, Vector3(0, 0, 5 * s), Vector2(1, 1.3))
	k.box(Vector3(0, 0.08, -0.205), Vector3(0.36, 0.24, 0.05), h.metal, Vector3(18, 0, 0))


static func _helm_knight(k: MeshKit, h: Style) -> bool:
	match h.z:
		0:   # 皮盔鐵箍
			k.ball(Vector3(0, 0.27, -0.03), Vector3(0.258, 0.25, 0.25), LEATHER, Vector3(-16, 0, 0), 6, 12, 0.56)
			k.ring(Vector3(0, 0.29, -0.02), 0.25, 0.035, h.metal, Vector3(0, 90, 0), 10, 180.0)
			k.ring(Vector3(0, 0.29, -0.02), 0.25, 0.035, h.metal, Vector3.ZERO, 10, 180.0)
			_band(k, h)
		1:   # 骨面盔：獸顎護額
			_dome(k, h)
			_cheeks(k, h, 0.2)
			for i in 7:
				k.cyl(Vector3((i - 3) * 0.062, 0.265, 0.235 - absf(i - 3) * 0.022), 0.0, 0.026, 0.09, Color("efe6cf"), Vector3(-6, 0, 0), 4)
			_band(k, h)
		2:   # 鐘形盔
			k.cyl(Vector3(0, 0.34, -0.02), 0.3, 0.235, 0.18, h.metal, Vector3(-6, 0, 0), 14)
			k.ball(Vector3(0, 0.43, -0.03), Vector3(0.235, 0.16, 0.235), h.metal, Vector3(-6, 0, 0), 5, 14, 0.55)
			k.cyl(Vector3(0, 0.26, -0.01), 0.325, 0.31, 0.035, h.trim, Vector3(-6, 0, 0), 14)
			k.cyl(Vector3(0, 0.61, -0.05), 0.045, 0.045, 0.06, h.trim, Vector3(-6, 0, 0), 8)
			for s in [-1, 1]:
				k.box(Vector3(0.225 * s, 0.15, 0.03), Vector3(0.03, 0.2, 0.12), h.dark, Vector3(0, 0, 5 * s))
		3:   # 尖脊面甲掀起
			_dome(k, h, 1.0, 0.6)
			_cheeks(k, h, 0.26)
			k.box(Vector3(0, 0.45, -0.04), Vector3(0.035, 0.12, 0.42), h.trim, Vector3(-8, 0, 0), Vector2(0.6, 0.6))
			k.cyl(Vector3(0, 0.4, 0.2), 0.17, 0.0, 0.3, h.metal.lightened(0.1), Vector3(58, 0, 0), 6, Vector2(1, 0.55))
		4:   # 全罩桶盔，縫裡透火光
			k.cyl(Vector3(0, 0.2, 0.0), 0.245, 0.255, 0.46, h.metal, Vector3.ZERO, 10)
			k.cyl(Vector3(0, 0.45, 0.0), 0.255, 0.21, 0.06, h.metal.darkened(0.15), Vector3.ZERO, 10)
			k.box(Vector3(0, 0.23, 0.235), Vector3(0.3, 0.035, 0.05), Color(h.gem, 0.0))
			k.box(Vector3(0, 0.18, 0.245), Vector3(0.045, 0.42, 0.04), h.trim)
			k.cyl(Vector3(0, 0.31, 0.0), 0.262, 0.262, 0.03, h.trim, Vector3.ZERO, 10)
			for i in 3:
				k.box(Vector3(0.09, 0.03 + i * 0.045, 0.232), Vector3(0.05, 0.014, 0.03), h.dark)
				k.box(Vector3(-0.09, 0.03 + i * 0.045, 0.232), Vector3(0.05, 0.014, 0.03), h.dark)
			return true
		5:   # 護鼻盔，頂上一排短棘
			_dome(k, h)
			_cheeks(k, h)
			_band(k, h)
			k.box(Vector3(0, 0.19, 0.24), Vector3(0.04, 0.2, 0.03), h.trim, Vector3(-6, 0, 0))
			for i in 5:
				var t := deg_to_rad(48.0 - i * 30.0)
				k.cyl(Vector3(0, 0.27 + cos(t) * 0.29, -0.03 + sin(t) * 0.29), 0.035, 0.0, 0.13, h.dark, Vector3(rad_to_deg(t), 0, 0), 5)
		6:   # 寬護頸盔與新月前立
			_dome(k, h)
			for i in 3:
				for q in 5:
					var t := deg_to_rad(180.0 + (q - 2) * 34.0)
					k.box(Vector3(sin(t) * (0.27 + i * 0.03), 0.2 - i * 0.07, cos(t) * (0.27 + i * 0.03) - 0.02), Vector3(0.17, 0.065, 0.03), h.metal, Vector3(-24, rad_to_deg(t), 0))
					k.box(Vector3(sin(t) * (0.285 + i * 0.03), 0.17 - i * 0.07, cos(t) * (0.285 + i * 0.03) - 0.02), Vector3(0.17, 0.012, 0.03), h.trim, Vector3(-24, rad_to_deg(t), 0))
			k.box(Vector3(0, 0.33, 0.24), Vector3(0.34, 0.035, 0.12), h.dark, Vector3(14, 0, 0))
			k.ring(Vector3(0, 0.5, 0.23), 0.13, 0.03, h.trim, Vector3(0, 0, 180), 10, 180.0)
		7:   # 高脊盔
			_dome(k, h, 1.02, 0.6)
			_cheeks(k, h, 0.28)
			_band(k, h, 0.258)
			for i in 6:
				var t := deg_to_rad(52.0 - i * 27.0)
				k.box(Vector3(0, 0.27 + cos(t) * 0.32, -0.03 + sin(t) * 0.32), Vector3(0.045, 0.16, 0.16), h.cloth, Vector3(rad_to_deg(t), 0, 0), Vector2(1, 1.2))
		8:   # 全罩尖面盔
			k.ball(Vector3(0, 0.23, 0.0), Vector3(0.27, 0.29, 0.275), h.metal, Vector3.ZERO, 8, 12)
			k.cyl(Vector3(0, 0.12, 0.22), 0.2, 0.025, 0.3, h.metal.lightened(0.08), Vector3(96, 0, 0), 8, Vector2(1, 0.95))
			for s in [-1, 1]:
				k.box(Vector3(0.095 * s, 0.27, 0.255), Vector3(0.13, 0.032, 0.05), Color(h.gem, 0.0), Vector3(0, 20 * s, 10 * s))
			k.box(Vector3(0, 0.45, -0.02), Vector3(0.03, 0.09, 0.34), h.trim, Vector3.ZERO, Vector2(1, 0.5))
			k.cyl(Vector3(0, -0.03, 0), 0.24, 0.2, 0.07, h.trim, Vector3.ZERO, 12)
			return true
		9:   # 冠盔
			_dome(k, h, 1.0, 0.6)
			_cheeks(k, h, 0.3)
			k.cyl(Vector3(0, 0.33, -0.015), 0.268, 0.272, 0.07, h.trim, Vector3(-7, 0, 0), 14)
			for i in 9:
				var t := TAU * i / 9.0
				var tall := 0.2 if i == 0 else 0.13
				k.cyl(Vector3(sin(t) * 0.262, 0.36 + tall * 0.5, cos(t) * 0.262 - 0.02), 0.045, 0.0, tall, h.trim, Vector3(-7, rad_to_deg(t), 0), 4, Vector2(1, 0.5))
			k.box(Vector3(0, 0.35, 0.265), Vector3(0.075, 0.075, 0.04), h.gem, Vector3(0, 0, 45))
	return false


static func _hood(k: MeshKit, h: Style, deep := 1.0, tail := 0.3) -> void:
	k.ball(Vector3(0, 0.25, -0.05), Vector3(0.28, 0.285, 0.28 * deep), h.cloth, Vector3(-30, 0, 0), 9, 16, 0.6)
	k.cyl(Vector3(0, 0.4, -0.25), 0.16, 0.0, tail, h.cloth, Vector3(-66, 0, 0), 9)
	k.ring(Vector3(0, 0.225, 0.12), 0.258, 0.04, h.trim, Vector3(-4, 0, -20), 15, 220.0)
	k.cyl(Vector3(0, 0.0, -0.04), 0.27, 0.23, 0.15, h.deep, Vector3.ZERO, 12)


static func _hat(k: MeshKit, h: Style, wide: float, tall: float, bend: float, fat := 1.0) -> void:
	k.cyl(Vector3(0, 0.37, -0.02), wide, wide - 0.02, 0.035, h.cloth, Vector3(-8, 0, 0), 16)
	k.cyl(Vector3(0, 0.372, -0.02), wide + 0.012, wide + 0.012, 0.018, h.trim, Vector3(-8, 0, 0), 16)
	k.cyl(Vector3(0, 0.42, -0.03), 0.24 * fat, 0.222 * fat, 0.09, h.trim, Vector3(-8, 0, 0), 13)
	var p := Vector3(0, 0.45, -0.035)
	var ang := -8.0
	var r := 0.225 * fat
	for i in 4:
		var l := tall / 4.0
		ang -= bend * (i * 0.55)
		var b := Basis(Vector3.RIGHT, deg_to_rad(ang))
		var r1 := r * 0.62 if i < 3 else 0.0
		k.cyl(p + b * Vector3(0, l * 0.5, 0), r, r1, l * 1.08, h.cloth, Vector3(ang, 0, 0), 12)
		p += b * Vector3(0, l, 0)
		r = r1
	if h.r >= 2:
		k.ball(p, Vector3(0.042, 0.042, 0.042), h.gem, Vector3.ZERO, 4, 6)


static func _helm_mage(k: MeshKit, h: Style) -> bool:
	match h.z:
		0: _hat(k, h, 0.42, 0.5, 24.0)
		1:
			_hood(k, h)
			for s in [-1, 1]:
				k.box(Vector3(0.13 * s, 0.42, 0.13), Vector3(0.11, 0.05, 0.05), h.metal, Vector3(-20, 30 * s, -28 * s))
		2:   # 鐘形圓帽與垂紗
			k.cyl(Vector3(0, 0.37, -0.02), 0.34, 0.26, 0.12, h.cloth, Vector3(-6, 0, 0), 14)
			k.ball(Vector3(0, 0.43, -0.03), Vector3(0.262, 0.2, 0.262), h.cloth, Vector3(-6, 0, 0), 6, 14, 0.55)
			k.cyl(Vector3(0, 0.315, -0.02), 0.35, 0.342, 0.025, h.trim, Vector3(-6, 0, 0), 14)
			for i in 5:
				var t := deg_to_rad(180.0 + (i - 2) * 34.0)
				k.box(Vector3(sin(t) * 0.31, 0.15, cos(t) * 0.31), Vector3(0.17, 0.34, 0.015), h.deep.lightened(0.15), Vector3(0, rad_to_deg(t), 0))
		3:   # 高冠
			k.cyl(Vector3(0, 0.36, -0.02), 0.238, 0.242, 0.08, h.trim, Vector3(-6, 0, 0), 14)
			k.cyl(Vector3(0, 0.55, -0.04), 0.225, 0.275, 0.32, h.cloth, Vector3(-6, 0, 0), 8)
			k.cyl(Vector3(0, 0.72, -0.06), 0.285, 0.285, 0.035, h.trim, Vector3(-6, 0, 0), 8)
			k.box(Vector3(0, 0.55, 0.22), Vector3(0.09, 0.2, 0.03), h.gem, Vector3(4, 0, 0), Vector2(0.5, 1))
		4:   # 纏頭巾
			for i in 3:
				k.ring(Vector3(0, 0.33 + i * 0.075, -0.03), 0.2 - i * 0.03, 0.115 - i * 0.012, h.cloth if i % 2 == 0 else h.cloth.lightened(0.12), Vector3(80 + i * 6, 0, 0), 13)
			k.ball(Vector3(0, 0.45, -0.03), Vector3(0.17, 0.15, 0.17), h.cloth, Vector3.ZERO, 4, 10)
			k.box(Vector3(0.05, 0.02, -0.24), Vector3(0.14, 0.4, 0.03), h.cloth, Vector3(8, 0, 6))
			k.box(Vector3(0, 0.37, 0.24), Vector3(0.085, 0.085, 0.04), h.gem, Vector3(0, 0, 45))
		5:   # 寬簷軟帽
			_hat(k, h, 0.56, 0.3, 34.0, 1.06)
		6:   # 深兜帽加面紗
			_hood(k, h, 1.12, 0.42)
			k.box(Vector3(0, 0.08, 0.2), Vector3(0.3, 0.18, 0.05), h.deep, Vector3(-8, 0, 0), Vector2(1.15, 1))
		7:   # 雙層尖冠
			k.cyl(Vector3(0, 0.36, -0.02), 0.24, 0.245, 0.08, h.trim, Vector3(-6, 0, 0), 14)
			for q in [-1, 1]:
				k.cyl(Vector3(0, 0.57, -0.04 + 0.085 * q), 0.2, 0.02, 0.38, h.cloth if q > 0 else h.deep, Vector3(-6 + 6 * q, 0, 0), 4, Vector2(1.25, 0.4))
			k.box(Vector3(0, 0.52, 0.12), Vector3(0.035, 0.24, 0.03), h.trim, Vector3(-4, 0, 0))
		8: _hat(k, h, 0.48, 0.78, 13.0, 1.02)
		9:   # 火焰冠
			k.cyl(Vector3(0, 0.36, -0.02), 0.245, 0.25, 0.09, h.trim, Vector3(-7, 0, 0), 14)
			for i in 9:
				var t := TAU * i / 9.0
				var tall := 0.34 - 0.13 * absf(sin(t * 0.5))
				k.cyl(Vector3(sin(t) * 0.24, 0.4 + tall * 0.5, cos(t) * 0.24 - 0.02), 0.06, 0.0, tall, h.gem if i % 2 == 0 else h.trim, Vector3(-9, rad_to_deg(t), 0), 4, Vector2(1, 0.5))
			k.box(Vector3(0, 0.37, 0.245), Vector3(0.08, 0.08, 0.04), h.gem, Vector3(0, 0, 45))
	return false


static func _helm_elf(k: MeshKit, h: Style) -> bool:
	match h.z:
		0:   # 頭巾
			k.ball(Vector3(0, 0.27, -0.035), Vector3(0.245, 0.24, 0.235), h.cloth, Vector3(-16, 0, 0), 6, 12, 0.5)
			_band(k, h, 0.243)
			for q in [-1, 1]:
				k.box(Vector3(0.05 * q, 0.2, -0.29), Vector3(0.06, 0.22, 0.02), h.cloth, Vector3(22, 0, 14 * q))
		1:   # 骨片額甲與毛皮
			for i in 9:
				var t := deg_to_rad(180.0 + (i - 4) * 32.0)
				k.ball(Vector3(sin(t) * 0.225, 0.33, cos(t) * 0.225 - 0.02), Vector3(0.075, 0.08, 0.075), Color("a5937a") if i % 2 else Color("8d7c63"), Vector3.ZERO, 3, 6)
			for i in 5:
				k.box(Vector3((i - 2) * 0.075, 0.36, 0.225 - absf(i - 2) * 0.025), Vector3(0.065, 0.12 - absf(i - 2) * 0.012, 0.03), h.metal, Vector3(-14, (i - 2) * 16, 0))
		2: _hood(k, h, 0.95, 0.24)
		3:   # 冰晶額冠
			_band(k, h, 0.24)
			for i in 5:
				var t := deg_to_rad((i - 2) * 28.0)
				k.cyl(Vector3(sin(t) * 0.24, 0.42 - absf(i - 2) * 0.02, cos(t) * 0.24 - 0.01), 0.04, 0.0, 0.24 - absf(i - 2) * 0.05, h.metal, Vector3(-6, rad_to_deg(t), 0), 5)
			for s in [-1, 1]:
				k.box(Vector3(0.225 * s, 0.16, 0.08), Vector3(0.03, 0.18, 0.1), h.metal, Vector3(0, 0, 6 * s), Vector2(1, 1.4))
		4:   # 皮帽與護目鏡
			k.ball(Vector3(0, 0.27, -0.035), Vector3(0.25, 0.245, 0.24), h.dark, Vector3(-16, 0, 0), 6, 12, 0.56)
			for s in [-1, 1]:
				k.cyl(Vector3(0.085 * s, 0.35, 0.225), 0.068, 0.068, 0.05, h.trim, Vector3(76, 0, 0), 10)
				k.cyl(Vector3(0.085 * s, 0.355, 0.245), 0.05, 0.05, 0.03, h.gem, Vector3(76, 0, 0), 10)
				k.box(Vector3(0.215 * s, 0.14, -0.02), Vector3(0.03, 0.22, 0.13), h.dark, Vector3(0, 0, 5 * s))
			k.ring(Vector3(0, 0.34, -0.02), 0.236, 0.03, LEATHER, Vector3(82, 0, 0), 14)
		5:   # 三角獵帽
			k.cyl(Vector3(0, 0.35, 0.02), 0.34, 0.3, 0.05, h.cloth, Vector3(-4, 0, 0), 12, Vector2(0.86, 1.15))
			k.cyl(Vector3(0, 0.45, -0.03), 0.235, 0.15, 0.2, h.cloth, Vector3(-14, 0, 0), 10)
			k.box(Vector3(0, 0.55, -0.05), Vector3(0.05, 0.05, 0.26), h.cloth.darkened(0.15), Vector3(-14, 0, 0))
			k.cyl(Vector3(0, 0.385, -0.01), 0.244, 0.238, 0.04, h.trim, Vector3(-8, 0, 0), 12)
			for s in [-1, 1]:
				k.box(Vector3(0.27 * s, 0.39, -0.02), Vector3(0.03, 0.11, 0.4), h.cloth.darkened(0.12), Vector3(0, 0, -16 * s))
		6:   # 兜帽加面罩
			_hood(k, h, 1.0, 0.34)
			k.box(Vector3(0, 0.09, 0.19), Vector3(0.28, 0.16, 0.07), h.dark, Vector3(-6, 0, 0), Vector2(1.2, 1))
		7:   # 輕盔
			_dome(k, h, 0.97, 0.52)
			_band(k, h, 0.246)
			k.box(Vector3(0, 0.44, 0.02), Vector3(0.05, 0.14, 0.34), h.trim, Vector3(-10, 0, 0), Vector2(0.4, 0.5))
			for s in [-1, 1]:
				k.box(Vector3(0.23 * s, 0.33, -0.06), Vector3(0.03, 0.12, 0.26), h.metal.lightened(0.1), Vector3(24, 0, -10 * s), Vector2(1, 0.4))
		8:   # 半面星盔
			_dome(k, h, 0.98, 0.56)
			k.box(Vector3(0, 0.3, 0.225), Vector3(0.36, 0.09, 0.05), h.metal, Vector3(-4, 0, 0), Vector2(0.9, 1))
			for s in [-1, 1]:
				k.box(Vector3(0.09 * s, 0.295, 0.25), Vector3(0.1, 0.022, 0.03), Color(h.gem, 0.0), Vector3(0, 0, 12 * s))
			k.cyl(Vector3(0, 0.55, -0.06), 0.06, 0.0, 0.2, h.trim, Vector3(-14, 0, 0), 5)
		9:   # 王冠
			k.cyl(Vector3(0, 0.33, -0.015), 0.244, 0.25, 0.08, h.trim, Vector3(-7, 0, 0), 14)
			for i in 11:
				var t := TAU * i / 11.0
				var tall := 0.24 if i == 0 else (0.17 if i % 2 else 0.11)
				k.cyl(Vector3(sin(t) * 0.246, 0.36 + tall * 0.5, cos(t) * 0.246 - 0.02), 0.038, 0.0, tall, h.trim if i % 2 else h.gem, Vector3(-7, rad_to_deg(t), 0), 4, Vector2(1, 0.5))
			k.box(Vector3(0, 0.34, 0.245), Vector3(0.07, 0.07, 0.04), h.gem, Vector3(0, 0, 45))
	return false


# ---------- 武器 ----------
static func weapon(m: HeroModel, w: Style) -> void:
	match m.id:
		"knight":
			_sword(m, w)
			_shield(m, w)
		"mage": _staff(m, w)
		"elf": _bow(m, w)


static func _sword(m: HeroModel, w: Style) -> void:
	var k := MeshKit.new()
	if not w.on:
		# 練習用木劍
		k.cyl(Vector3(0, 0, -0.05), 0.028, 0.028, 0.3, ROPE, Vector3(90, 0, 0), 7)
		k.box(Vector3(0, 0, 0.12), Vector3(0.06, 0.24, 0.05), WOOD_D)
		k.box(Vector3(0, 0, 0.58), Vector3(0.05, 0.095, 0.88), WOOD)
		k.box(Vector3(0, 0.03, 0.55), Vector3(0.054, 0.012, 0.7), WOOD_D)
		k.cyl(Vector3(0, 0, 1.06), 0.062, 0.015, 0.1, WOOD, Vector3(90, 0, 0), 4, Vector2(0.5, 1))
		k.node(m.j.wp)
		m._tip(1.1)
		return
	var steel := w.metal.lightened(0.35)
	var L: float = [1.02, 1.05, 1.0, 1.12, 1.0, 1.24, 1.1, 1.14, 1.12, 1.3][w.z] + 0.03 * w.r
	k.cyl(Vector3(0, 0, -0.05), 0.026, 0.026, 0.3, w.deep, Vector3(90, 0, 0), 8)
	k.ball(Vector3(0, 0, -0.22), Vector3(0.048, 0.048, 0.048), w.trim, Vector3.ZERO, 4, 8)
	# 護手：每區形狀不同
	match w.z:
		0, 3, 8: k.box(Vector3(0, 0, 0.12), Vector3(0.07, 0.34, 0.055), w.trim)
		1, 5:
			for q in [-1, 1]:
				k.cyl(Vector3(0, 0.1 * q, 0.15), 0.04, 0.012, 0.2, w.trim, Vector3(28 * q if q > 0 else 180 - 28, 0, 0), 5)
		2: k.cyl(Vector3(0, 0, 0.12), 0.13, 0.13, 0.04, w.trim, Vector3(90, 0, 0), 12)
		4: k.box(Vector3(0, 0, 0.12), Vector3(0.11, 0.26, 0.12), w.metal)
		6: k.cyl(Vector3(0, 0, 0.12), 0.1, 0.1, 0.03, w.trim, Vector3(90, 0, 0), 8)
		_:
			for q in [-1, 1]:
				k.box(Vector3(0, 0.1 * q, 0.14), Vector3(0.06, 0.2, 0.06), w.trim, Vector3(-22 * q, 0, 0), Vector2(1, 0.6) if q > 0 else Vector2(1, 1.4))
	k.box(Vector3(0, 0, 0.12), Vector3(0.09, 0.075, 0.075), w.gem, Vector3(45, 0, 0))
	var c := 0.14 + L * 0.5
	match w.z:
		3:
			k.cyl(Vector3(0, 0, c), 0.085, 0.07, L, w.gem, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
			k.cyl(Vector3(0, 0, c + L * 0.5 + 0.11), 0.07, 0.0, 0.22, w.gem, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
		4:
			k.box(Vector3(0, 0.03, c), Vector3(0.05, 0.24, L), w.dark)
			k.box(Vector3(0, -0.08, c), Vector3(0.056, 0.04, L * 0.96), w.gem)
			k.box(Vector3(0, 0.03, c + L * 0.5 + 0.05), Vector3(0.05, 0.24, 0.12), w.dark, Vector3(28, 0, 0))
		5:
			k.cyl(Vector3(0, 0, c), 0.045, 0.0, L, steel, Vector3(90, 0, 0), 6)
			for i in 6:
				k.cyl(Vector3(0, 0.05 * (1 if i % 2 else -1), 0.3 + i * 0.14), 0.03, 0.0, 0.14, w.cloth, Vector3(50 * (-1 if i % 2 else 1) + (0 if i % 2 else 180), 0, 0), 4)
		6:
			for i in 7:
				var u := i / 6.0
				k.box(Vector3(0, 0.32 * u * u, 0.2 + u * L * 0.93), Vector3(0.03, 0.15 * (1.0 - u * 0.75), L / 6.0), steel, Vector3(-34 * u, 0, 0))
				k.box(Vector3(0, 0.32 * u * u - 0.045 * (1.0 - u * 0.7), 0.2 + u * L * 0.93), Vector3(0.036, 0.025, L / 6.0), w.gem, Vector3(-34 * u, 0, 0))
		8:
			for q in [-1, 1]:
				k.box(Vector3(0, 0.055 * q, c), Vector3(0.028, 0.055, L), steel)
				k.cyl(Vector3(0, 0.055 * q, c + L * 0.5 + 0.08), 0.04, 0.0, 0.17, steel, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
			k.box(Vector3(0, 0, c), Vector3(0.02, 0.05, L * 0.95), w.gem)
		9:
			for i in 8:
				var q := 1 if i % 2 else -1
				k.box(Vector3(0, 0.035 * q, 0.2 + i * L / 8.0), Vector3(0.04, 0.17, L / 7.0), w.dark, Vector3(18 * q, 0, 0))
				k.box(Vector3(0, 0.035 * q, 0.2 + i * L / 8.0), Vector3(0.048, 0.05, L / 7.0), w.gem, Vector3(18 * q, 0, 0))
			k.cyl(Vector3(0, 0, 0.2 + L), 0.1, 0.0, 0.26, w.gem, Vector3(90, 0, 0), 4, Vector2(0.3, 0.8))
		_:
			var wd: float = {0: 0.12, 1: 0.12, 2: 0.19, 7: 0.14}[w.z]
			k.box(Vector3(0, 0, c), Vector3(0.028, wd, L), steel)
			k.box(Vector3(0, 0, c - 0.05), Vector3(0.036, wd * 0.27, L * 0.86), w.gem if w.r >= 2 else steel.darkened(0.25))
			k.cyl(Vector3(0, 0, c + L * 0.5 + 0.09), wd * 0.71, 0.0, 0.2, steel, Vector3(90, 0, 0), 4, Vector2(0.18, 0.72))
			if w.z == 1:
				for i in 5:
					k.cyl(Vector3(0, 0.08, 0.35 + i * 0.17), 0.045, 0.0, 0.13, steel, Vector3(30, 0, 0), 4)
	k.node(m.j.wp)
	m._tip(L + 0.25)


static func _shield(m: HeroModel, w: Style) -> void:
	var k := MeshKit.new()
	var X := Vector3(0, 0, -90)   # 盾面法線朝 +X
	if not w.on:
		# 釘起來的圓木盾
		k.cyl(Vector3(0.09, 0, 0), 0.25, 0.25, 0.04, WOOD, X, 14)
		for i in 4:
			k.box(Vector3(0.115, 0, -0.15 + i * 0.1), Vector3(0.012, 0.44 - 0.12 * absf(i - 1.5), 0.012), WOOD_D)
		k.ring(Vector3(0.1, 0, 0), 0.245, 0.04, ROPE, Vector3(0, 90, 0), 16)
		k.ball(Vector3(0.12, 0, 0), Vector3(0.03, 0.055, 0.055), WOOD_D, Vector3.ZERO, 4, 8)
	else:
		match w.z % 5:
			0, 3:   # 鳶盾
				for q in [[1.0, w.trim, 0.0], [0.88, w.cloth if w.z != 3 else w.metal, 0.018]]:
					var sc: float = q[0]
					k.box(Vector3(0.1 + q[2], 0.06, 0), Vector3(0.05, 0.42 * sc, 0.46 * sc), q[1])
					k.box(Vector3(0.1 + q[2], -0.15 - 0.17 * sc, 0), Vector3(0.05, 0.36 * sc, 0.04), q[1], Vector3.ZERO, Vector2(1, 11.5 * sc))
				k.box(Vector3(0.15, 0.0, 0), Vector3(0.03, 0.5, 0.055), w.metal)
				if w.z in [0, 5]:
					k.box(Vector3(0.15, 0.08, 0), Vector3(0.03, 0.055, 0.34), w.metal)
			1:   # 圓盾
				k.cyl(Vector3(0.09, 0, 0), 0.3, 0.3, 0.05, w.trim, X, 16)
				k.cyl(Vector3(0.11, 0, 0), 0.265, 0.25, 0.05, w.cloth, X, 16)
				k.ball(Vector3(0.13, 0, 0), Vector3(0.07, 0.11, 0.11), w.metal, Vector3.ZERO, 5, 10)
				for i in 6:
					var t := TAU * i / 6.0
					k.cyl(Vector3(0.14, sin(t) * 0.2, cos(t) * 0.2), 0.022, 0.022, 0.03, w.metal, X, 6)
			2:   # 鐘面長圓盾
				k.cyl(Vector3(0.09, 0, 0), 0.28, 0.28, 0.05, w.trim, X, 16, Vector2(1.35, 1))
				k.cyl(Vector3(0.115, 0, 0), 0.25, 0.2, 0.06, w.metal, X, 16, Vector2(1.35, 1))
				k.ring(Vector3(0.15, 0, 0), 0.13, 0.025, w.trim, Vector3(0, 90, 0), 12)
			4:   # 方塔盾
				k.box(Vector3(0.1, -0.04, 0), Vector3(0.05, 0.72, 0.46), w.trim)
				k.box(Vector3(0.12, -0.04, 0), Vector3(0.05, 0.64, 0.38), w.metal)
				for q in [-1, 1]:
					k.box(Vector3(0.15, -0.04 + 0.16 * q, 0), Vector3(0.02, 0.035, 0.38), w.trim)
		k.box(Vector3(0.165, 0.0, 0), Vector3(0.035, 0.085, 0.085), w.gem, Vector3(45, 0, 0))
	var sh := k.node(m.j.of)
	# 盾尖朝下、盾面轉向前方
	sh.basis = Basis(Vector3.BACK, deg_to_rad(-50)) * Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(1, 1.1, 1))


static func _staff(m: HeroModel, w: Style) -> void:
	var k := MeshKit.new()
	if not w.on:
		# 撿來的彎樹枝
		for i in 6:
			k.cyl(Vector3(0.012 * (1 if i % 2 else -1), 0.012 * (i % 3 - 1), -0.62 + i * 0.27), 0.03, 0.034, 0.3, WOOD if i % 2 else WOOD_D, Vector3(90 + (4 if i % 2 else -4), 0, 0), 6)
		k.cyl(Vector3(0, 0.05, 0.96), 0.03, 0.014, 0.24, WOOD, Vector3(58, 0, 0), 5)
		k.cyl(Vector3(0, -0.05, 0.93), 0.024, 0.01, 0.18, WOOD_D, Vector3(128, 0, 0), 5)
		k.cyl(Vector3(0, 0, 0.05), 0.04, 0.04, 0.14, LINEN, Vector3(90, 0, 0), 7)
		k.node(m.j.wp)
		m._tip(1.0)
		return
	k.cyl(Vector3(0, 0, 0.1), 0.026, 0.032, 1.6, w.dark if w.z > 0 else Color("6a4630"), Vector3(90, 0, 0), 7)
	k.cyl(Vector3(0, 0, 0.88), 0.05, 0.07, 0.1, w.trim, Vector3(90, 0, 0), 8)
	k.cyl(Vector3(0, 0, -0.68), 0.03, 0.045, 0.1, w.trim, Vector3(90, 0, 0), 7)
	var g := 0.9 + 0.08 * w.r
	var keep := k.xf
	k.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2.0).scaled(Vector3.ONE * g), Vector3(0, 0, 0.92))   # 之後以 +Y 為杖頭方向
	var orb := func(y: float, r: float) -> void:
		k.cyl(Vector3(0, y - r * 0.6, 0), 0.0, r, r * 1.2, w.gem, Vector3.ZERO, 6)
		k.cyl(Vector3(0, y + r * 0.7, 0), r, 0.0, r * 1.4, w.gem, Vector3.ZERO, 6)
	match w.z:
		0:
			k.ring(Vector3(0, 0.17, 0), 0.16, 0.04, w.trim, Vector3(0, 0, -60), 11, 300.0)
			orb.call(0.17, 0.07)
		1:
			for s in [-1, 1]:
				k.cyl(Vector3(0.06 * s, 0.1, 0), 0.04, 0.03, 0.22, w.metal, Vector3(0, 0, -26 * s), 6)
				k.cyl(Vector3(0.13 * s, 0.28, 0), 0.03, 0.0, 0.24, w.metal, Vector3(0, 0, 12 * s), 5)
				k.cyl(Vector3(0.16 * s, 0.16, 0), 0.022, 0.0, 0.14, w.metal, Vector3(0, 0, -70 * s), 5)
			orb.call(0.2, 0.06)
		2:
			k.ring(Vector3(0, 0.2, 0), 0.2, 0.035, w.trim, Vector3(0, 0, -70), 12, 320.0)
			k.cyl(Vector3(0, 0.2, 0), 0.11, 0.06, 0.16, w.metal, Vector3.ZERO, 10)
			k.ball(Vector3(0, 0.1, 0), Vector3(0.035, 0.035, 0.035), w.gem, Vector3.ZERO, 4, 6)
		3:
			for q in [[0.0, 0.42, 0.0], [0.1, 0.28, -24.0], [-0.1, 0.28, 24.0]]:
				k.cyl(Vector3(q[0], q[1] * 0.3, 0), 0.03, 0.07, q[1] * 0.45, w.gem, Vector3(0, 0, q[2]), 5)
				k.cyl(Vector3(q[0] * 1.5, q[1] * 0.75, 0), 0.07, 0.0, q[1] * 0.6, w.gem, Vector3(0, 0, q[2]), 5)
		4:
			k.cyl(Vector3(0, 0.08, 0), 0.08, 0.15, 0.14, w.dark, Vector3.ZERO, 8)
			for i in 6:
				var t := TAU * i / 6.0
				k.cyl(Vector3(sin(t) * 0.13, 0.24, cos(t) * 0.13), 0.018, 0.012, 0.24, w.trim, Vector3(-12 * cos(t), 0, 12 * sin(t)), 4)
			orb.call(0.22, 0.09)
			k.cyl(Vector3(0, 0.38, 0), 0.08, 0.0, 0.1, w.dark, Vector3.ZERO, 8)
		5:
			for i in 6:
				var t := TAU * i / 6.0
				k.ball(Vector3(sin(t) * 0.12, 0.2, cos(t) * 0.12), Vector3(0.07, 0.14, 0.035), w.cloth.lightened(0.18), Vector3(28 * cos(t), rad_to_deg(t), -28 * sin(t) * 0.0), 4, 6)
			k.ball(Vector3(0, 0.2, 0), Vector3(0.07, 0.09, 0.07), w.gem, Vector3.ZERO, 4, 7)
		6:
			k.ring(Vector3(0, 0.24, 0), 0.2, 0.05, w.metal, Vector3(0, 0, 160), 14, 225.0)
			orb.call(0.22, 0.06)
		7:
			# 音叉狀的雙刃
			for s in [-1, 1]:
				k.box(Vector3(0.09 * s, 0.26, 0), Vector3(0.045, 0.42, 0.04), w.metal.lightened(0.2), Vector3(0, 0, -4 * s), Vector2(0.4, 0.6))
			k.box(Vector3(0, 0.06, 0), Vector3(0.24, 0.05, 0.06), w.trim)
			for i in 3:
				k.box(Vector3(0, 0.15 + i * 0.09, 0), Vector3(0.12, 0.02, 0.02), w.gem, Vector3(0, 0, 28 if i % 2 else -28))
		8:
			k.ring(Vector3(0, 0.24, 0), 0.22, 0.03, w.trim, Vector3.ZERO, 16)
			k.ring(Vector3(0, 0.24, 0), 0.18, 0.025, w.metal, Vector3(0, 70, 0), 14)
			orb.call(0.24, 0.085)
		9:
			k.cyl(Vector3(0, 0.05, 0), 0.07, 0.13, 0.1, w.trim, Vector3.ZERO, 8)
			for i in 6:
				var t := TAU * i / 6.0
				k.cyl(Vector3(sin(t) * 0.12, 0.22, cos(t) * 0.12), 0.04, 0.0, 0.3, w.dark, Vector3(-10 * cos(t), 0, 10 * sin(t)), 4)
			k.cyl(Vector3(0, 0.3, 0), 0.09, 0.0, 0.42, w.gem, Vector3.ZERO, 5)
	k.xf = keep
	k.node(m.j.wp)
	m._tip(1.1)


static func _bow(m: HeroModel, w: Style) -> void:
	# 右手的箭
	var k := MeshKit.new()
	k.cyl(Vector3(0, 0, 0.25), 0.014, 0.014, 0.8, Color("8a623c"), Vector3(90, 0, 0), 5)
	k.cyl(Vector3(0, 0, 0.71), 0.045 if w.on else 0.03, 0.0, 0.14, w.gem if w.on else WOOD_D, Vector3(90, 0, 0), 4)
	for r in [0, 60, 120]:
		k.box(Vector3(0, 0, -0.1), Vector3(0.012, 0.08, 0.13), Color("e4dcc6"), Vector3(0, 0, r))
	k.node(m.j.wp)
	m._tip(0.7)
	# 左手的弓（弓身在 YZ 平面，弓背朝手臂前方 -Y）
	k = MeshKit.new()
	var z := w.z if w.on else 0
	var half: float = 0.7 if not w.on else [0.76, 0.8, 0.74, 0.82, 0.7, 0.84, 0.86, 0.88, 0.86, 0.94][z] + 0.015 * w.r
	var curve: float = 0.2 if not w.on else [0.26, 0.24, 0.34, 0.3, 0.2, 0.32, 0.38, 0.28, 0.36, 0.34][z]
	var recurve: float = 0.0 if not w.on else [0.06, 0.12, 0.0, 0.08, 0.16, 0.12, 0.0, 0.18, 0.1, 0.16][z]
	var thick: float = 0.042 if not w.on else [0.055, 0.07, 0.06, 0.06, 0.09, 0.055, 0.05, 0.065, 0.055, 0.085][z]
	var limb := WOOD if not w.on else [w.cloth.lerp(WOOD_D, 0.35), w.metal, w.metal, w.metal, w.dark, w.dark, w.metal, w.metal, w.metal, w.dark][z] as Color
	var pts := []
	var n := 12
	for i in n + 1:
		var u := i / (n * 0.5) - 1.0
		pts.append(Vector3(0, -0.05 + curve * u * u - recurve * maxf(0.0, (absf(u) - 0.68) / 0.32), u * half))
	for i in n:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var mid := (a + b) * 0.5
		var ang := rad_to_deg(atan2(-(b.y - a.y), b.z - a.z))
		var u := absf(i - (n - 1) * 0.5) / (n * 0.5)
		var grip := i in [n / 2 - 1, n / 2]
		var th := thick * (1.35 - 0.7 * u)
		var col := limb
		if grip:
			col = ROPE if not w.on else w.deep
		elif w.on and z in [1, 6] and i % 2:
			col = limb.darkened(0.18)
		k.box(mid, Vector3(maxf(0.035, th * 0.7), th, a.distance_to(b) * 1.08), col, Vector3(ang, 0, 0))
		if w.on and not grip:
			match z:
				3, 8:
					k.box(mid + Vector3(0, -th * 0.5, 0), Vector3(0.02, th * 0.5, a.distance_to(b)), w.gem, Vector3(ang, 0, 0))
				4, 9:
					k.box(mid + Vector3(0, -th * 0.2, 0), Vector3(th * 0.78, 0.018, a.distance_to(b)), w.gem, Vector3(ang, 0, 0))
				5:
					if i % 2:
						k.cyl(mid + Vector3(0, -0.06, 0), 0.022, 0.0, 0.1, w.cloth, Vector3(180, 0, 0), 4)
				6:   # 弓背開刃
					k.box(mid + Vector3(0, -th * 0.8, 0), Vector3(0.014, 0.05, a.distance_to(b)), w.metal.lightened(0.4), Vector3(ang, 0, 0))
				7:
					if u > 0.4 and u < 0.95:
						k.box(mid + Vector3(0, -0.07, 0), Vector3(0.02, 0.12, 0.05), w.trim, Vector3(ang, 0, 0))
	for s in [-1, 1]:
		var tip: Vector3 = pts[n if s > 0 else 0]
		k.ball(tip, Vector3(0.032, 0.032, 0.032), WOOD_D if not w.on else w.trim, Vector3.ZERO, 3, 6)
		if w.on:
			k.cyl(Vector3(0, -0.045, 0.13 * s), thick * 0.75, thick * 0.75, 0.035, w.trim, Vector3(90, 0, 0), 7)
			if w.r >= 2:
				k.box(tip + Vector3(0, 0, -0.1 * s), Vector3(0.05, 0.05, 0.05), w.gem, Vector3(45, 0, 45))
	k.box(Vector3(0, (pts[0] as Vector3).y, 0), Vector3(0.008, 0.008, half * 2.0), Color(0.95, 0.92, 0.8, 1.0) if not w.on or w.r < 2 else Color(w.gem, 0.2))
	k.node(m.j.of)


# ---------- 披風（護符欄位） ----------
static func cape(m: HeroModel, a: Style) -> void:
	if not a.on:
		return
	# 上寬, 下寬, 長度, 肩飾
	var c: Array = [[0.4, 0.6, 0.62, "knot"], [0.44, 0.66, 0.72, "fur"], [0.46, 0.92, 0.9, "ring"], [0.42, 0.74, 1.0, "drape"], [0.4, 0.62, 0.8, "plate"],
		[0.44, 0.86, 0.86, "drape"], [0.36, 0.6, 1.08, "knot"], [0.48, 1.0, 1.0, "plate"], [0.46, 0.9, 1.06, "ring"], [0.52, 1.04, 1.12, "fur"]][a.z]
	m._make_cape(a.cloth, Color(a.trim, 1.0), c[0], c[1], c[2] + 0.02 * a.r, 0.52)
	var k := MeshKit.new()
	match c[3]:
		"knot":
			k.ring(Vector3(0, 0.51, 0.0), 0.19, 0.07, a.cloth, Vector3(80, 0, 0), 13)
			k.ball(Vector3(0.09, 0.49, 0.17), Vector3(0.045, 0.045, 0.04), a.cloth.lightened(0.1), Vector3.ZERO, 4, 7)
		"fur":
			for i in 10:
				var t := deg_to_rad(180.0 + (i - 4.5) * 29.0)
				k.ball(Vector3(sin(t) * 0.23, 0.52, cos(t) * 0.17 - 0.01), Vector3(0.09, 0.085, 0.085), Color("b9a98e") if i % 2 else Color("d8cbb4"), Vector3.ZERO, 3, 6)
		"ring":
			for s in [-1, 1]:
				k.ring(Vector3(0.17 * s, 0.49, 0.13), 0.045, 0.02, a.trim, Vector3(0, 20 * s, 0), 9)
				k.box(Vector3(0.18 * s, 0.53, 0.02), Vector3(0.1, 0.03, 0.24), a.cloth, Vector3(-14, 0, -14 * s))
			k.box(Vector3(0, 0.455, 0.185), Vector3(0.3, 0.014, 0.014), a.trim)
		"drape":
			k.cyl(Vector3(0, 0.45, -0.01), 0.34, 0.15, 0.16, a.cloth, Vector3.ZERO, 13, Vector2(1, 0.74))
			k.cyl(Vector3(0, 0.375, -0.01), 0.348, 0.34, 0.02, a.trim, Vector3.ZERO, 13, Vector2(1, 0.74))
		"plate":
			for s in [-1, 1]:
				k.box(Vector3(0.17 * s, 0.52, 0.06), Vector3(0.12, 0.04, 0.2), a.metal, Vector3(-10, 0, -16 * s))
				k.cyl(Vector3(0.15 * s, 0.5, 0.15), 0.04, 0.04, 0.03, a.trim, Vector3(80, 0, 0), 8)
	k.box(Vector3(0, 0.47, 0.19), Vector3(0.07, 0.07, 0.035), a.trim, Vector3(0, 0, 45))
	if a.r >= 1:
		k.box(Vector3(0, 0.47, 0.205), Vector3(0.042, 0.042, 0.03), a.gem, Vector3(0, 0, 45))
	k.node(m.j.tor)
