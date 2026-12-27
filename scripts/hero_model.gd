class_name HeroModel
extends Node3D
## 三位主角的分件模型與動作。面向 +Z；右手在 -X 側。

const JOINTS := ["hip", "tor", "hd", "aR", "eR", "wp", "aL", "eL", "of", "lR", "kR", "lL", "kL"]

var id := "knight"
var j := {}
var cape: MeshInstance3D
var capemat: ShaderMaterial
var pose := {}
var hip_y := 0.86
var weapon_tip: Node3D
var mats: Array[ShaderMaterial] = []

var anim := ""
var at := 0.0
var alen := 1.0
var aloop := false
var run_phase := 0.0
var run_amt := 0.0
var spin_yaw := 0.0
var time := 0.0


var look := {}
var air_pose := 0        # 1 上升 2 下墜


static func create(hero_id: String, gear_look := {}) -> HeroModel:
	var m := HeroModel.new()
	m.id = hero_id
	m.look = gear_look
	m._build()
	return m


func _joint(n: String, parent: Node3D, p: Vector3) -> Node3D:
	var q := Node3D.new()
	q.position = p
	parent.add_child(q)
	j[n] = q
	return q


func _build() -> void:
	var hip := _joint("hip", self, Vector3(0, hip_y, 0))
	var tor := _joint("tor", hip, Vector3(0, 0.06, 0))
	_joint("hd", tor, Vector3(0, 0.6, 0.0))
	_joint("aR", tor, Vector3(-0.3, 0.48, 0))
	_joint("eR", j.aR, Vector3(0, -0.29, 0))
	_joint("wp", j.eR, Vector3(0, -0.29, 0.02))
	_joint("aL", tor, Vector3(0.3, 0.48, 0))
	_joint("eL", j.aL, Vector3(0, -0.29, 0))
	_joint("of", j.eL, Vector3(0, -0.29, 0.02))
	_joint("lR", hip, Vector3(-0.13, 0.0, 0))
	_joint("kR", j.lR, Vector3(0, -0.42, 0))
	_joint("lL", hip, Vector3(0.13, 0.0, 0))
	_joint("kL", j.lL, Vector3(0, -0.42, 0))
	match id:
		"knight": _knight()
		"mage": _mage()
		"elf": _elf()
	_extras()
	for k in JOINTS:
		pose[k] = Vector3.ZERO
	play("idle", 1.0, true)


func _make_cape(col: Color, trim: Color, w0: float, w1: float, h: float, y: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 6
	var ny := 8
	for yy in ny + 1:
		for xx in nx + 1:
			var u := float(xx) / nx
			var vv := float(yy) / ny
			var w := lerpf(w0, w1, vv)
			st.set_uv(Vector2(u, vv))
			st.set_normal(Vector3(0, 0, -1))
			st.add_vertex(Vector3((u - 0.5) * w, -vv * h, -0.05 - 0.07 * cos((u - 0.5) * PI)))
	for yy in ny:
		for xx in nx:
			var a := yy * (nx + 1) + xx
			for q in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(q)
	cape = MeshInstance3D.new()
	cape.mesh = st.commit()
	capemat = ShaderMaterial.new()
	capemat.shader = load("res://shaders/cape.gdshader")
	capemat.set_shader_parameter("col", col)
	capemat.set_shader_parameter("trim", trim)
	cape.material_override = capemat
	cape.position = Vector3(0, y, -0.13)
	j.tor.add_child(cape)


func _face(k: MeshKit, skin: Color, eye: Color, brow: Color) -> void:
	k.ball(Vector3(0, 0.2, 0.01), Vector3(0.205, 0.225, 0.205), skin, Vector3.ZERO, 7, 12)
	k.box(Vector3(0, 0.06, 0.05), Vector3(0.2, 0.1, 0.2), skin, Vector3.ZERO, Vector2(1.45, 1.3))
	k.cyl(Vector3(0, -0.02, 0), 0.075, 0.075, 0.12, skin.darkened(0.12), Vector3.ZERO, 8)
	for s in [-1, 1]:
		k.box(Vector3(0.078 * s, 0.185, 0.2), Vector3(0.062, 0.068, 0.02), Color("f7f3ee"), Vector3(-4, 18 * s, 0))
		k.box(Vector3(0.076 * s, 0.183, 0.208), Vector3(0.036, 0.06, 0.02), eye, Vector3(-4, 18 * s, 0))
		k.box(Vector3(0.08 * s, 0.243, 0.203), Vector3(0.085, 0.02, 0.025), brow, Vector3(0, 18 * s, 9 * s))
	k.box(Vector3(0, 0.135, 0.215), Vector3(0.03, 0.05, 0.03), skin.darkened(0.06), Vector3(14, 0, 0))
	k.box(Vector3(0, 0.075, 0.195), Vector3(0.07, 0.012, 0.02), skin.darkened(0.4))


# ---------- 男騎士 雷昂 ----------
func _knight() -> void:
	var ar := Style.of(id, look, "armor")
	var steel := ar.metal
	var dark := ar.dark
	var gold := ar.trim
	var blue := ar.cloth
	var skin := Color("e8b48f")
	var hair := Color("8a4f28")
	var k := MeshKit.new()
	k.cyl(Vector3(0, 0.02, 0), 0.25, 0.19, 0.2, dark, Vector3.ZERO, 10, Vector2(1, 0.75))
	k.cyl(Vector3(0, 0.09, 0), 0.21, 0.21, 0.06, gold, Vector3.ZERO, 10, Vector2(1, 0.78))
	k.box(Vector3(0, -0.14, 0.15), Vector3(0.2, 0.32, 0.03), blue, Vector3(-6, 0, 0), Vector2(0.85, 1))
	k.box(Vector3(0, -0.29, 0.168), Vector3(0.22, 0.035, 0.035), gold)
	for s in [-1, 1]:
		k.box(Vector3(0.18 * s, -0.1, 0), Vector3(0.12, 0.25, 0.26), steel, Vector3(0, 0, 14 * s), Vector2(0.9, 0.85))
	k.node(j.hip)
	k = MeshKit.new()
	k.cyl(Vector3(0, 0.15, 0), 0.19, 0.22, 0.24, dark, Vector3.ZERO, 10, Vector2(1, 0.75))
	k.ball(Vector3(0, 0.38, 0.01), Vector3(0.29, 0.24, 0.2), steel, Vector3.ZERO, 7, 12)
	k.box(Vector3(0, 0.36, 0.19), Vector3(0.05, 0.3, 0.05), gold, Vector3(-4, 0, 0))
	k.box(Vector3(0, 0.42, 0.21), Vector3(0.12, 0.12, 0.04), ar.gem, Vector3(0, 0, 45))
	k.box(Vector3(0, 0.42, 0.2), Vector3(0.17, 0.17, 0.03), gold, Vector3(0, 0, 45))
	k.cyl(Vector3(0, 0.56, 0), 0.17, 0.13, 0.1, gold, Vector3.ZERO, 10)
	k.node(j.tor)
	k = MeshKit.new()
	_face(k, skin, Color("2f66b0"), hair.darkened(0.25))
	var he := Style.of(id, look, "helm")
	k.ball(Vector3(0, 0.26, -0.035), Vector3(0.235, 0.22, 0.225), hair, Vector3(-14, 0, 0), 6, 10, 0.62)
	if he.on or look.is_empty():
		_knight_helm(k, he, hair)
	else:
		for q in [[-0.13, 0.4, 0.13, 40, 24], [0.0, 0.43, 0.15, 48, 0], [0.12, 0.41, 0.13, 42, -22], [-0.18, 0.36, -0.05, -30, 50], [0.18, 0.36, -0.05, -30, -50], [0.0, 0.43, -0.12, -40, 0], [-0.09, 0.3, -0.2, -100, 10], [0.09, 0.3, -0.2, -100, -10]]:
			k.cyl(Vector3(q[0], q[1], q[2]), 0.085, 0.0, 0.2, hair, Vector3(q[3], 0, q[4]), 5)
	k.node(j.hd)
	for s in [-1, 1]:
		var A := "aR" if s < 0 else "aL"
		var E_ := "eR" if s < 0 else "eL"
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.14, 0), 0.075, 0.085, 0.28, dark, Vector3.ZERO, 8)
		k.ball(Vector3(0.03 * s, 0.03, 0), Vector3(0.18, 0.15, 0.17), steel, Vector3(0, 0, -14 * s), 5, 9)
		k.ball(Vector3(0.05 * s, -0.05, 0), Vector3(0.16, 0.1, 0.15), steel.darkened(0.15), Vector3(0, 0, -14 * s), 4, 9)
		k.ring(Vector3(0.05 * s, 0.0, 0), 0.165, 0.028, gold, Vector3(90, 0, 0), 12)
		ar.motif(k, Vector3(0.12 * s, 0.13, 0), Basis(Vector3.BACK, deg_to_rad(-28 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.34 * ar.big())
		k.node(j[A])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.07, 0.095, 0.24, steel, Vector3.ZERO, 8)
		k.cyl(Vector3(0, -0.02, 0), 0.1, 0.1, 0.05, gold, Vector3.ZERO, 8)
		k.box(Vector3(0, -0.29, 0.01), Vector3(0.11, 0.12, 0.12), dark)
		k.node(j[E_])
		_armored_leg(s, Style.of(id, look, "boots"))
	var we := Style.of(id, look, "weapon")
	_sword(we)
	blue = we.cloth
	gold = we.trim
	steel = we.metal
	# 鳶形盾
	k = MeshKit.new()
	for q in [[1.0, gold, 0.0], [0.88, blue, 0.018]]:
		var sc: float = q[0]
		k.box(Vector3(0.1 + q[2], 0.06, 0), Vector3(0.05, 0.42 * sc, 0.46 * sc), q[1])
		k.box(Vector3(0.1 + q[2], -0.15 - 0.17 * sc, 0), Vector3(0.05, 0.36 * sc, 0.04), q[1], Vector3.ZERO, Vector2(1, 11.5 * sc))
	if we.z == 0:
		k.box(Vector3(0.15, 0.03, 0), Vector3(0.03, 0.4, 0.06), steel)
		k.box(Vector3(0.15, 0.08, 0), Vector3(0.03, 0.06, 0.3), steel)
	else:
		we.motif(k, Vector3(0.155, -0.17, 0), Basis(Vector3.UP, PI / 2.0), 0.42)
	var sh := k.node(j.of)
	# 盾尖朝下、盾面轉向前方
	sh.basis = Basis(Vector3.BACK, deg_to_rad(-50)) * Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(1, 1.1, 1))
	_dress_cape(Color("a8262f"), 0.46, 0.86, 1.05, 0.53)


func _knight_helm(k: MeshKit, h: Style, hair: Color) -> void:
	# 開面盔：保留臉，盔體、護頰與冠飾依區域變化
	k.ball(Vector3(0, 0.27, -0.03), Vector3(0.258, 0.25, 0.25), h.metal, Vector3(-16, 0, 0), 6, 12, 0.56)
	k.ring(Vector3(0, 0.29, -0.005), 0.245, 0.04, h.trim, Vector3(82, 0, 0), 14)
	for s in [-1, 1]:
		k.box(Vector3(0.215 * s, 0.13, 0.06), Vector3(0.045, 0.24, 0.17), h.metal, Vector3(0, 0, 5 * s), Vector2(1, 1.3))
		k.box(Vector3(0.235 * s, 0.1, 0.13), Vector3(0.03, 0.2, 0.04), h.trim, Vector3(0, 0, 5 * s))
	k.box(Vector3(0, 0.06, -0.2), Vector3(0.34, 0.2, 0.05), h.metal, Vector3(18, 0, 0))
	if h.z % 3 == 1:
		k.box(Vector3(0, 0.2, 0.235), Vector3(0.035, 0.17, 0.03), h.trim, Vector3(-6, 0, 0))
	if h.z in [0, 1, 4, 6, 7]:
		for s in [-1, 1]:
			h.motif(k, Vector3(0.22 * s, 0.33, -0.02), Basis(Vector3.BACK, deg_to_rad(-34 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.42 * h.big())
	else:
		h.motif(k, Vector3(0, 0.46, 0.05), Basis.IDENTITY, 0.46 * h.big())
	if h.r >= 3:
		k.box(Vector3(0, 0.36, 0.23), Vector3(0.08, 0.08, 0.04), h.gem, Vector3(-14, 0, 45))
	if h.r >= 1:
		# 盔後長纓
		for i in 5:
			k.ball(Vector3(0, 0.42 - i * 0.1, -0.22 - 0.05 * sin(i * 0.8)), Vector3(0.05, 0.09, 0.07), h.cloth, Vector3.ZERO, 4, 6)


## 十種劍形，劍尖朝 +Z
func _sword(w: Style) -> void:
	var k := MeshKit.new()
	var steel := w.metal.lightened(0.35)
	var L: float = [1.08, 1.05, 1.0, 1.12, 1.0, 1.24, 1.1, 1.14, 1.12, 1.3][w.z] + 0.03 * w.r
	k.cyl(Vector3(0, 0, -0.05), 0.026, 0.026, 0.3, w.deep, Vector3(90, 0, 0), 8)
	k.ball(Vector3(0, 0, -0.22), Vector3(0.048, 0.048, 0.048), w.trim, Vector3.ZERO, 4, 8)
	k.box(Vector3(0, 0, 0.12), Vector3(0.09, 0.09, 0.09), w.gem, Vector3(45, 0, 0))
	if w.z in [0, 3, 8]:
		k.box(Vector3(0, 0, 0.12), Vector3(0.07, 0.36, 0.06), w.trim)
	else:
		k.box(Vector3(0, 0, 0.12), Vector3(0.07, 0.2, 0.06), w.trim)
		for q in [-1, 1]:
			w.motif(k, Vector3(0, 0.08 * q, 0.13), Basis(Vector3(0, 0, 1), Vector3(0, q, 0.25).normalized(), Vector3(1, 0, 0) * -q), 0.24 * w.big())
	var m := 0.14 + L * 0.5
	match w.z:
		3:
			k.cyl(Vector3(0, 0, m), 0.085, 0.07, L, w.gem, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
			k.cyl(Vector3(0, 0, m + L * 0.5 + 0.11), 0.07, 0.0, 0.22, w.gem, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
		4:
			k.box(Vector3(0, 0.03, m), Vector3(0.05, 0.24, L), w.dark)
			k.box(Vector3(0, -0.08, m), Vector3(0.056, 0.04, L * 0.96), w.gem)
			k.box(Vector3(0, 0.03, m + L * 0.5 + 0.05), Vector3(0.05, 0.24, 0.12), w.dark, Vector3(28, 0, 0))
		5:
			k.cyl(Vector3(0, 0, m), 0.045, 0.0, L, steel, Vector3(90, 0, 0), 6)
			for i in 6:
				k.cyl(Vector3(0, 0.05 * (1 if i % 2 else -1), 0.3 + i * 0.14), 0.03, 0.0, 0.14, w.cloth, Vector3(50 * (-1 if i % 2 else 1) + (0 if i % 2 else 180), 0, 0), 4)
		6:
			for i in 7:
				var u := i / 6.0
				k.box(Vector3(0, 0.32 * u * u, 0.2 + u * L * 0.93), Vector3(0.03, 0.15 * (1.0 - u * 0.75), L / 6.0), steel, Vector3(-34 * u, 0, 0))
				k.box(Vector3(0, 0.32 * u * u - 0.045 * (1.0 - u * 0.7), 0.2 + u * L * 0.93), Vector3(0.036, 0.025, L / 6.0), w.gem, Vector3(-34 * u, 0, 0))
		8:
			for q in [-1, 1]:
				k.box(Vector3(0, 0.055 * q, m), Vector3(0.028, 0.055, L), steel)
				k.cyl(Vector3(0, 0.055 * q, m + L * 0.5 + 0.08), 0.04, 0.0, 0.17, steel, Vector3(90, 0, 0), 4, Vector2(0.4, 1))
			k.box(Vector3(0, 0, m), Vector3(0.02, 0.05, L * 0.95), w.gem)
		9:
			for i in 8:
				k.box(Vector3(0, 0.035 * (1 if i % 2 else -1), 0.2 + i * L / 8.0), Vector3(0.04, 0.17, L / 7.0), w.dark, Vector3(18 * (1 if i % 2 else -1), 0, 0))
				k.box(Vector3(0, 0.035 * (1 if i % 2 else -1), 0.2 + i * L / 8.0), Vector3(0.048, 0.05, L / 7.0), w.gem, Vector3(18 * (1 if i % 2 else -1), 0, 0))
			k.cyl(Vector3(0, 0, 0.2 + L), 0.1, 0.0, 0.26, w.gem, Vector3(90, 0, 0), 4, Vector2(0.3, 0.8))
		_:
			var wd: float = [0.13, 0.12, 0.19, 0, 0, 0, 0, 0.14][w.z]
			k.box(Vector3(0, 0, m), Vector3(0.028, wd, L), steel)
			k.box(Vector3(0, 0, m - 0.05), Vector3(0.036, wd * 0.27, L * 0.86), w.gem)
			k.cyl(Vector3(0, 0, m + L * 0.5 + 0.09), wd * 0.71, 0.0, 0.2, steel, Vector3(90, 0, 0), 4, Vector2(0.18, 0.72))
			if w.z == 1:
				for i in 5:
					k.cyl(Vector3(0, 0.08, 0.35 + i * 0.17), 0.045, 0.0, 0.13, steel, Vector3(30, 0, 0), 4)
	k.node(j.wp)
	_tip(L + 0.25)


func _armored_leg(s: int, b: Style) -> void:
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.2, 0), 0.085, 0.115, 0.4, b.dark, Vector3.ZERO, 8)
	k.box(Vector3(0, -0.18, 0.06), Vector3(0.14, 0.24, 0.1), b.metal)
	k.node(j["lR" if s < 0 else "lL"])
	k = MeshKit.new()
	k.cyl(Vector3(0, -0.18, 0), 0.075, 0.1, 0.36, b.metal, Vector3.ZERO, 8)
	k.ball(Vector3(0, 0.0, 0.05), Vector3(0.09, 0.09, 0.08), b.trim, Vector3.ZERO, 4, 8)
	k.box(Vector3(0, -0.38, 0.045), Vector3(0.15, 0.12, 0.29), b.metal, Vector3.ZERO, Vector2(0.85, 0.7))
	_boot_mark(k, s, b)
	k.node(j["kR" if s < 0 else "kL"])


func _cloth_leg(s: int, cloth: Color, b: Style) -> void:
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.2, 0), 0.075, 0.105, 0.42, cloth, Vector3.ZERO, 8)
	k.node(j["lR" if s < 0 else "lL"])
	var boot := Color("5a3c29") if b.z == 0 else b.dark.lerp(b.cloth, 0.35)
	k = MeshKit.new()
	k.cyl(Vector3(0, -0.17, 0), 0.068, 0.088, 0.36, boot, Vector3.ZERO, 8)
	k.cyl(Vector3(0, -0.01, 0), 0.1, 0.105, 0.06, b.trim, Vector3.ZERO, 8)
	k.box(Vector3(0, -0.385, 0.045), Vector3(0.125, 0.1, 0.27), boot, Vector3.ZERO, Vector2(0.85, 0.7))
	_boot_mark(k, s, b)
	k.node(j["kR" if s < 0 else "kL"])


func _boot_mark(k: MeshKit, s: int, b: Style) -> void:
	if not b.on:
		return
	b.motif(k, Vector3(0.08 * s, -0.24, -0.02), Basis(Vector3.BACK, deg_to_rad(-30 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.2 * b.big())
	if b.r >= 3:
		k.box(Vector3(0, -0.36, 0.17), Vector3(0.07, 0.07, 0.05), b.gem, Vector3(0, 0, 45))


## 披風由護符決定
func _dress_cape(col: Color, w0: float, w1: float, h: float, y: float) -> void:
	var a := Style.of(id, look, "amulet")
	if a.on and a.z > 0:
		col = a.cloth
	_make_cape(col, Color(a.trim, 1.0), w0, w1 * (0.86 + 0.07 * a.r), h * (0.84 + 0.06 * a.r), y)


## 護符背飾、戒指光環
func _extras() -> void:
	var a := Style.of(id, look, "amulet")
	if a.on:
		var k := MeshKit.new()
		a.motif(k, Vector3(0, 0.42, 0.24), Basis(Vector3.RIGHT, 0.1), 0.17)
		if a.r >= 3:
			for s in [-1, 1]:
				a.motif(k, Vector3(0.14 * s, 0.38, -0.27), Basis(Vector3.BACK, deg_to_rad(-52 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.62 if a.r == 3 else 0.88)
		k.node(j.tor)
	var g := Style.of(id, look, "ring")
	if g.on:
		var k := MeshKit.new()
		k.ring(Vector3(0, -0.2, 0), 0.115, 0.03, g.trim, Vector3(90, 0, 0), 12)
		for i in 3:
			var t := TAU * i / 3
			k.box(Vector3(sin(t) * 0.125, -0.2, cos(t) * 0.125), Vector3(0.05, 0.05, 0.05), g.gem, Vector3(45, 0, 45))
		if g.r >= 3:
			k.ring(Vector3(0, -0.3, 0), 0.2, 0.016, g.gem, Vector3(90, 0, 0), 16)
		k.node(j.eL, false)


func _tip(z: float) -> void:
	weapon_tip = Node3D.new()
	weapon_tip.position = Vector3(0, 0, z)
	j.wp.add_child(weapon_tip)


# ---------- 男法師 賽勒斯 ----------
func _mage() -> void:
	var ar := Style.of(id, look, "armor")
	var robe := ar.cloth
	var deep := ar.deep
	var gold := ar.trim
	var star := ar.gem
	var skin := Color("dba888")
	var hair := Color("d9dcea")
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.24, 0), 0.42, 0.19, 0.62, robe, Vector3.ZERO, 12, Vector2(1, 0.88))
	k.cyl(Vector3(0, -0.54, 0), 0.435, 0.42, 0.05, gold, Vector3.ZERO, 12, Vector2(1, 0.88))
	k.box(Vector3(0, -0.22, 0.27), Vector3(0.18, 0.6, 0.03), deep, Vector3(-17, 0, 0), Vector2(0.7, 1))
	for i in 3:
		k.box(Vector3(0, -0.06 - i * 0.16, 0.235 + i * 0.047), Vector3(0.05, 0.05, 0.03), star, Vector3(-17, 0, 45))
	k.cyl(Vector3(0, 0.07, 0), 0.2, 0.2, 0.08, gold, Vector3.ZERO, 10, Vector2(1, 0.8))
	k.box(Vector3(0.17, -0.06, 0.13), Vector3(0.11, 0.14, 0.07), Color("6b4128"), Vector3(0, 30, 0))
	k.node(j.hip)
	k = MeshKit.new()
	k.cyl(Vector3(0, 0.24, 0), 0.19, 0.25, 0.42, robe, Vector3.ZERO, 12, Vector2(1, 0.72))
	k.box(Vector3(0, 0.27, 0.17), Vector3(0.13, 0.4, 0.03), Color("efe6d2"), Vector3(6, 0, 0))
	k.ball(Vector3(0, 0.46, 0), Vector3(0.34, 0.12, 0.23), deep, Vector3.ZERO, 5, 12)
	k.cyl(Vector3(0, 0.55, -0.02), 0.2, 0.17, 0.16, gold, Vector3(-8, 0, 0), 12)
	k.box(Vector3(0, 0.42, 0.22), Vector3(0.09, 0.09, 0.05), star, Vector3(0, 0, 45))
	k.node(j.tor)
	k = MeshKit.new()
	_face(k, skin, Color("7a4fd0"), Color("aeb2c6"))
	k.ball(Vector3(0, 0.24, -0.04), Vector3(0.235, 0.24, 0.22), hair, Vector3(-16, 0, 0), 6, 10, 0.62)
	for s in [-1, 1]:
		k.cyl(Vector3(0.19 * s, 0.13, 0.07), 0.0, 0.06, 0.3, hair, Vector3(6, 0, 6 * s), 5)
		k.cyl(Vector3(0.1 * s, 0.33, 0.17), 0.0, 0.07, 0.16, hair, Vector3(-20, 0, 25 * s), 5)
	k.cyl(Vector3(0, 0.02, -0.17), 0.05, 0.14, 0.42, hair, Vector3(8, 0, 0), 7)
	var he := Style.of(id, look, "helm")
	if he.on or look.is_empty():
		_mage_hat(k, he)
	k.node(j.hd)
	for s in [-1, 1]:
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.085, 0.1, 0.3, robe, Vector3.ZERO, 8)
		k.ball(Vector3(0.02 * s, 0.02, 0), Vector3(0.15, 0.12, 0.15), deep, Vector3.ZERO, 4, 9)
		ar.motif(k, Vector3(0.09 * s, 0.09, 0), Basis(Vector3.BACK, deg_to_rad(-30 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.28 * ar.big())
		k.node(j["aR" if s < 0 else "aL"])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.12, 0), 0.155, 0.085, 0.28, robe, Vector3.ZERO, 9)
		k.cyl(Vector3(0, -0.25, 0), 0.165, 0.158, 0.04, gold, Vector3.ZERO, 9)
		k.cyl(Vector3(0, -0.265, 0), 0.135, 0.13, 0.02, deep, Vector3.ZERO, 9)
		k.ball(Vector3(0, -0.31, 0.01), Vector3(0.062, 0.07, 0.062), skin, Vector3.ZERO, 4, 8)
		k.node(j["eR" if s < 0 else "eL"])
		_cloth_leg(s, deep, Style.of(id, look, "boots"))
	# 法杖：杖頭是放大的區域紋飾
	var we := Style.of(id, look, "weapon")
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, 0.1), 0.026, 0.032, 1.6, we.dark if we.z > 0 else Color("6a4630"), Vector3(90, 0, 0), 7)
	k.cyl(Vector3(0, 0, 0.88), 0.05, 0.07, 0.1, we.trim, Vector3(90, 0, 0), 8)
	if we.z == 0:
		k.ring(Vector3(0, 0, 1.08), 0.17, 0.04, we.trim, Vector3(0, 90, 0), 11, 300.0)
	else:
		we.motif(k, Vector3(0, 0, 0.92), Basis(Vector3.RIGHT, PI / 2.0), 0.5 * we.big())
	k.cyl(Vector3(0, 0, 1.02), 0.0, 0.075, 0.12, we.gem, Vector3(90, 0, 0), 6)
	k.cyl(Vector3(0, 0, 1.15), 0.075, 0.0, 0.15, we.gem, Vector3(90, 0, 0), 6)
	if we.r >= 3:
		k.ring(Vector3(0, 0, 1.08), 0.28, 0.02, we.gem, Vector3.ZERO, 16)
	k.node(j.wp)
	_tip(1.1)
	_dress_cape(Color("2b2660"), 0.44, 0.92, 1.08, 0.5)


func _mage_hat(k: MeshKit, h: Style) -> void:
	match h.z % 4:
		0, 1:
			var wide := 0.44 if h.z % 4 == 0 else 0.54
			k.cyl(Vector3(0, 0.37, -0.02), wide, wide - 0.02, 0.035, h.cloth, Vector3(-8, 0, 0), 14)
			k.cyl(Vector3(0, 0.42, -0.03), 0.235, 0.215, 0.09, h.trim, Vector3(-8, 0, 0), 12)
			k.cyl(Vector3(0, 0.57, -0.06), 0.225, 0.12, 0.26, h.cloth, Vector3(-12, 0, 0), 12)
			k.cyl(Vector3(0.0, 0.76, -0.13), 0.12, 0.05, 0.2, h.cloth, Vector3(-32, 0, 0), 10)
			k.cyl(Vector3(0.0, 0.85, -0.24), 0.05, 0.0, 0.17, h.cloth, Vector3(-75, 0, 0), 8)
			k.ball(Vector3(0, 0.85, -0.34), Vector3(0.045, 0.045, 0.045), h.gem, Vector3.ZERO, 4, 6)
			for s in [-1, 1]:
				h.motif(k, Vector3(0.2 * s, 0.42, 0.04), Basis(Vector3.BACK, deg_to_rad(-26 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.3 * h.big())
		2:
			# 兜帽
			k.ball(Vector3(0, 0.25, -0.05), Vector3(0.285, 0.29, 0.28), h.cloth, Vector3(-24, 0, 0), 7, 12, 0.62)
			k.cyl(Vector3(0, 0.42, -0.24), 0.16, 0.0, 0.34, h.cloth, Vector3(-68, 0, 0), 9)
			k.ring(Vector3(0, 0.24, 0.05), 0.265, 0.04, h.trim, Vector3(-14, 0, -20), 14, 220.0)
			k.cyl(Vector3(0, 0.0, -0.04), 0.3, 0.25, 0.16, h.deep, Vector3.ZERO, 12)
			h.motif(k, Vector3(0, 0.44, 0.14), Basis(Vector3.RIGHT, -0.2), 0.4 * h.big())
		3:
			# 高冠
			k.cyl(Vector3(0, 0.36, -0.02), 0.235, 0.24, 0.08, h.trim, Vector3(-6, 0, 0), 14)
			k.cyl(Vector3(0, 0.52, -0.04), 0.225, 0.29, 0.28, h.cloth, Vector3(-6, 0, 0), 8)
			k.cyl(Vector3(0, 0.67, -0.06), 0.3, 0.3, 0.04, h.trim, Vector3(-6, 0, 0), 8)
			h.motif(k, Vector3(0, 0.42, 0.22), Basis(Vector3.RIGHT, 0.05), 0.46 * h.big())
	k.box(Vector3(0, 0.41, 0.21), Vector3(0.08, 0.08, 0.04), h.gem, Vector3(0, 0, 45))


# ---------- 男妖精 伊爾文 ----------
func _elf() -> void:
	var ar := Style.of(id, look, "armor")
	var leaf := ar.cloth
	var deep := ar.deep
	var ivory := Color("efe9d6") if ar.z in [0, 3, 5, 7] else ar.metal
	var gold := ar.trim
	var skin := Color("f2cfb2")
	var hair := Color("f0d98c")
	var gem := ar.gem
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.02, 0), 0.23, 0.17, 0.22, deep, Vector3.ZERO, 10, Vector2(1, 0.75))
	k.cyl(Vector3(0, 0.08, 0), 0.185, 0.185, 0.06, Color("7a5030"), Vector3.ZERO, 10, Vector2(1, 0.8))
	k.box(Vector3(0, 0.08, 0.15), Vector3(0.08, 0.08, 0.03), gold)
	for q in [[-0.13, 0.12, 16], [0.13, 0.12, -16], [-0.17, -0.1, 26], [0.17, -0.1, -26], [0, -0.17, 0]]:
		k.cyl(Vector3(q[0], -0.22, q[1]), 0.0, 0.14, 0.34, leaf, Vector3(-12 if q[1] > 0 else 12, 0, -q[2] * 0.6), 4, Vector2(1, 0.4))
	k.node(j.hip)
	k = MeshKit.new()
	k.cyl(Vector3(0, 0.25, 0), 0.165, 0.235, 0.44, leaf, Vector3.ZERO, 10, Vector2(1, 0.7))
	k.box(Vector3(0, 0.33, 0.15), Vector3(0.14, 0.28, 0.04), ivory, Vector3(6, 0, 0), Vector2(1.4, 1))
	k.box(Vector3(0, 0.27, 0.165), Vector3(0.05, 0.6, 0.03), Color("7a5030"), Vector3(4, 0, 38))
	k.ball(Vector3(0, 0.45, 0), Vector3(0.27, 0.09, 0.19), deep, Vector3.ZERO, 4, 10)
	k.box(Vector3(0, 0.46, 0.18), Vector3(0.08, 0.08, 0.04), gem, Vector3(0, 0, 45))
	k.cyl(Vector3(-0.1, 0.34, -0.22), 0.075, 0.09, 0.55, Color("6b4329"), Vector3(0, 0, -24), 8)
	for i in 4:
		k.box(Vector3(-0.24 + i * 0.035, 0.66 - i * 0.01, -0.22), Vector3(0.02, 0.16, 0.05), ivory if i % 2 else gem, Vector3(0, 0, -24))
	k.node(j.tor)
	k = MeshKit.new()
	_face(k, skin, Color("2f9a5c"), Color("b89a4c"))
	k.ball(Vector3(0, 0.25, -0.035), Vector3(0.232, 0.225, 0.22), hair, Vector3(-16, 0, 0), 6, 10, 0.6)
	k.cyl(Vector3(0, 0.02, -0.17), 0.07, 0.17, 0.52, hair, Vector3(10, 0, 0), 8)
	k.cyl(Vector3(0, -0.32, -0.14), 0.0, 0.075, 0.24, hair, Vector3(4, 0, 0), 7)
	for s in [-1, 1]:
		k.cyl(Vector3(0.33 * s, 0.235, -0.05), 0.055, 0.0, 0.32, skin, Vector3(-22, 0, -68 * s), 5, Vector2(1, 0.5))
		k.cyl(Vector3(0.18 * s, 0.1, 0.1), 0.0, 0.055, 0.36, hair, Vector3(4, 0, 4 * s), 5)
		k.cyl(Vector3(0.09 * s, 0.36, 0.17), 0.0, 0.08, 0.17, hair, Vector3(-18, 0, 38 * s), 5)
	var he := Style.of(id, look, "helm")
	if he.on or look.is_empty():
		if he.z % 3 == 2:
			# 遊俠兜帽
			k.ball(Vector3(0, 0.26, -0.05), Vector3(0.262, 0.26, 0.255), he.cloth, Vector3(-22, 0, 0), 6, 12, 0.56)
			k.cyl(Vector3(0, 0.4, -0.22), 0.13, 0.0, 0.26, he.cloth, Vector3(-66, 0, 0), 8)
		k.ring(Vector3(0, 0.3, -0.005), 0.232 if he.z % 3 != 2 else 0.25, 0.026 + 0.004 * he.r, he.trim, Vector3(80, 0, 0), 14)
		k.box(Vector3(0, 0.335, 0.225), Vector3(0.055, 0.055, 0.03), he.gem, Vector3(0, 0, 45))
		for s in [-1, 1]:
			he.motif(k, Vector3(0.2 * s, 0.33, 0.02), Basis(Vector3.BACK, deg_to_rad(-30 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.36 * he.big())
		if he.r >= 3:
			he.motif(k, Vector3(0, 0.38, 0.19), Basis(Vector3.RIGHT, -0.15), 0.26 * he.big())
	k.node(j.hd)
	for s in [-1, 1]:
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.14, 0), 0.062, 0.075, 0.28, ivory, Vector3.ZERO, 8)
		k.cyl(Vector3(0.03 * s, 0.03, 0), 0.15, 0.03, 0.16, leaf, Vector3(0, 0, -20 * s), 7)
		k.cyl(Vector3(0.05 * s, -0.04, 0), 0.13, 0.05, 0.13, deep, Vector3(0, 0, -20 * s), 7)
		ar.motif(k, Vector3(0.09 * s, 0.07, 0), Basis(Vector3.BACK, deg_to_rad(-36 * s)) * Basis.from_scale(Vector3(s, 1, 1)), 0.28 * ar.big())
		k.node(j["aR" if s < 0 else "aL"])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.062, 0.08, 0.24, Color("7a5030"), Vector3.ZERO, 8)
		k.cyl(Vector3(0, -0.06, 0), 0.084, 0.086, 0.04, gold, Vector3.ZERO, 8)
		k.ball(Vector3(0, -0.29, 0.01), Vector3(0.058, 0.07, 0.058), skin, Vector3.ZERO, 4, 8)
		k.node(j["eR" if s < 0 else "eL"])
		_cloth_leg(s, Color("d9ceb0") if ar.z == 0 else ar.dark.lightened(0.15), Style.of(id, look, "boots"))
	# 右手：風刃短劍（近身踢擊與箭矢共用的發光箭）
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, 0.25), 0.014, 0.014, 0.8, Color("8a623c"), Vector3(90, 0, 0), 5)
	k.cyl(Vector3(0, 0, 0.71), 0.045, 0.0, 0.14, gem, Vector3(90, 0, 0), 4)
	k.box(Vector3(0, 0, -0.12), Vector3(0.012, 0.09, 0.14), ivory)
	k.node(j.wp)
	_tip(0.7)
	var we := Style.of(id, look, "weapon")
	gold = we.trim
	leaf = we.cloth if we.z == 0 else we.metal
	# 左手：葉形長弓（弓身在 YZ 平面，弓背朝手臂前方 -Y）
	k = MeshKit.new()
	var pts := []
	for i in 11:
		var u := i / 5.0 - 1.0
		pts.append(Vector3(0, -0.05 + 0.3 * u * u - (0.1 if absf(u) > 0.95 else 0.0), u * 0.82))
	for i in 10:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var mid := (a + b) * 0.5
		var ang := rad_to_deg(atan2(-(b.y - a.y), b.z - a.z))
		k.box(mid, Vector3(0.045, 0.06 + 0.03 * (1.0 - absf(i - 4.5) / 5.0), a.distance_to(b) * 1.08), gold if i in [4, 5] else leaf.lightened(0.1), Vector3(ang, 0, 0))
	for s in [-1, 1]:
		we.motif(k, Vector3(0, -0.02, 0.42 * s), Basis(Vector3(0, 0, s), Vector3(0, -0.8, 0.6 * s).normalized(), Vector3(1, 0, 0)), 0.34 * we.big())
		k.ball(Vector3(0, 0.12, 0.84 * s), Vector3(0.05, 0.05, 0.05), we.gem, Vector3.ZERO, 4, 6)
	k.box(Vector3(0, 0.16, 0), Vector3(0.008, 0.008, 1.6), Color(0.8, 1.0, 0.9, 0.3))
	k.node(j.of)
	_dress_cape(Color("2c6b49"), 0.4, 0.74, 0.95, 0.48)


# ---------- 動作 ----------
func play(a: String, length: float, loop := false) -> void:
	anim = a
	at = 0.0
	alen = maxf(0.05, length)
	aloop = loop


func _process(dt: float) -> void:
	time += dt


## 由 Hero 或選角畫面驅動
func animate(dt: float, speed: float) -> void:
	at += dt
	var target := {}
	spin_yaw = 0.0
	var snap := 16.0
	run_amt = move_toward(run_amt, clampf(speed / 6.0, 0.0, 1.0), dt * 7.0)
	run_phase += dt * (6.0 + speed * 1.15)
	if anim == "idle" and air_pose > 0:
		target = _sample(Anims.get_anim(id, "rise" if air_pose == 1 else "fall"), 0.5)
	elif anim == "idle":
		target = _locomotion()
	else:
		var u := at / alen
		if aloop:
			u = fposmod(u, 1.0)
		target = _sample(Anims.get_anim(id, anim), minf(u, 1.0))
		snap = 34.0
	var w := 1.0 - exp(-snap * dt)
	for k in JOINTS:
		var cur: Vector3 = pose[k]
		cur = cur.lerp(target.get(k, Vector3.ZERO), w)
		pose[k] = cur
		if k == "hip":
			j.hip.position = Vector3(0, hip_y + cur.y, cur.z)
			j.hip.rotation_degrees = Vector3(cur.x, 0, 0)
		else:
			j[k].rotation_degrees = cur
	spin_yaw = target.get("spin", 0.0)
	rotation_degrees.y = spin_yaw
	if capemat:
		capemat.set_shader_parameter("speed", lerpf(capemat.get_shader_parameter("speed") if capemat.get_shader_parameter("speed") != null else 0.0, clampf(speed / 9.0, 0.0, 1.0), minf(1.0, dt * 6.0)))


func _locomotion() -> Dictionary:
	var r := run_amt
	var s := sin(run_phase)
	var c := cos(run_phase)
	var b := sin(time * 2.1)
	var st: Dictionary = Anims.STANCE[id]
	var o := {}
	for k in JOINTS:
		o[k] = st.get(k, Vector3.ZERO)
	o.tor += Vector3(b * 1.5, 0, 0)
	o.aR += Vector3(b * 2.0, 0, 0)
	o.aL += Vector3(b * 2.0, 0, 0)
	var run := {
		"hip": Vector3(6, absf(c) * 0.07 - 0.05, 0),
		"tor": Vector3(12, s * 12, 0), "hd": Vector3(-10, -s * 10, 0),
		"lR": Vector3(s * 48 - 8, 0, 0), "kR": Vector3(38 + c * 38, 0, 0),
		"lL": Vector3(-s * 48 - 8, 0, 0), "kL": Vector3(38 - c * 38, 0, 0),
	}
	var ra: Dictionary = Anims.RUN_ARMS[id]
	for k in ra:
		run[k] = ra[k]
	run.aR += Vector3(-s * 22, 0, 0)
	run.aL += Vector3(s * 22, 0, 0)
	for k in JOINTS:
		o[k] = (o[k] as Vector3).lerp(run.get(k, o[k]), r)
	return o


func _sample(keys: Array, u: float) -> Dictionary:
	var a: Array = keys[0]
	var b: Array = keys[-1]
	for i in keys.size() - 1:
		if u >= keys[i][0] and u <= keys[i + 1][0]:
			a = keys[i]
			b = keys[i + 1]
			break
	if u >= b[0]:
		a = b
	var f: float = 0.0 if a == b else (u - a[0]) / maxf(0.0001, b[0] - a[0])
	f = f * f * (3.0 - 2.0 * f)
	var st: Dictionary = Anims.STANCE[id]
	var o := {}
	for k in JOINTS:
		var va: Vector3 = a[1].get(k, st.get(k, Vector3.ZERO))
		var vb: Vector3 = b[1].get(k, st.get(k, Vector3.ZERO))
		o[k] = va.lerp(vb, f)
	o["spin"] = lerpf(a[1].get("spin", 0.0), b[1].get("spin", 0.0), f)
	return o


func set_flash(v: float, col := Color.WHITE) -> void:
	# 所有角色部件共用同一份材質
	var m := MeshKit.toon(true)
	m.set_shader_parameter("flash", v)
	m.set_shader_parameter("flash_color", col)
