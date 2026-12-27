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


static func create(hero_id: String) -> HeroModel:
	var m := HeroModel.new()
	m.id = hero_id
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
	var steel := Color("aeb9cc")
	var dark := Color("4a566e")
	var gold := Color("e3b457")
	var blue := Color("274b86")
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
	k.box(Vector3(0, 0.42, 0.21), Vector3(0.12, 0.12, 0.04), Color(0.35, 0.75, 1.0, 0.15), Vector3(0, 0, 45))
	k.box(Vector3(0, 0.42, 0.2), Vector3(0.17, 0.17, 0.03), gold, Vector3(0, 0, 45))
	k.cyl(Vector3(0, 0.56, 0), 0.17, 0.13, 0.1, gold, Vector3.ZERO, 10)
	k.node(j.tor)
	k = MeshKit.new()
	_face(k, skin, Color("2f66b0"), hair.darkened(0.25))
	k.ball(Vector3(0, 0.26, -0.035), Vector3(0.235, 0.22, 0.225), hair, Vector3(-14, 0, 0), 6, 10, 0.62)
	for q in [[-0.13, 0.4, 0.13, 40, 24], [0.0, 0.43, 0.15, 48, 0], [0.12, 0.41, 0.13, 42, -22], [-0.18, 0.36, -0.05, -30, 50], [0.18, 0.36, -0.05, -30, -50], [0.0, 0.43, -0.12, -40, 0], [-0.09, 0.3, -0.2, -100, 10], [0.09, 0.3, -0.2, -100, -10]]:
		k.cyl(Vector3(q[0], q[1], q[2]), 0.085, 0.0, 0.2, hair, Vector3(q[3], 0, q[4]), 5)
	k.ring(Vector3(0, 0.29, 0), 0.222, 0.035, gold, Vector3(84, 0, 0), 14)
	for s in [-1, 1]:
		k.box(Vector3(0.235 * s, 0.32, -0.02), Vector3(0.03, 0.2, 0.12), steel, Vector3(-24, 0, -10 * s), Vector2(1, 0.3))
	k.node(j.hd)
	for s in [-1, 1]:
		var A := "aR" if s < 0 else "aL"
		var E_ := "eR" if s < 0 else "eL"
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.14, 0), 0.075, 0.085, 0.28, dark, Vector3.ZERO, 8)
		k.ball(Vector3(0.03 * s, 0.03, 0), Vector3(0.18, 0.15, 0.17), steel, Vector3(0, 0, -14 * s), 5, 9)
		k.ball(Vector3(0.05 * s, -0.05, 0), Vector3(0.16, 0.1, 0.15), steel.darkened(0.15), Vector3(0, 0, -14 * s), 4, 9)
		k.ring(Vector3(0.05 * s, 0.0, 0), 0.165, 0.028, gold, Vector3(90, 0, 0), 12)
		k.node(j[A])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.07, 0.095, 0.24, steel, Vector3.ZERO, 8)
		k.cyl(Vector3(0, -0.02, 0), 0.1, 0.1, 0.05, gold, Vector3.ZERO, 8)
		k.box(Vector3(0, -0.29, 0.01), Vector3(0.11, 0.12, 0.12), dark)
		k.node(j[E_])
		_armored_leg(s, steel, dark, gold)
	# 長劍
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, -0.05), 0.026, 0.026, 0.3, Color("5a2f22"), Vector3(90, 0, 0), 8)
	k.ball(Vector3(0, 0, -0.22), Vector3(0.048, 0.048, 0.048), gold, Vector3.ZERO, 4, 8)
	k.box(Vector3(0, 0, 0.12), Vector3(0.07, 0.36, 0.06), gold)
	k.box(Vector3(0, 0, 0.12), Vector3(0.09, 0.09, 0.09), Color(0.35, 0.75, 1.0, 0.1), Vector3(45, 0, 0))
	k.box(Vector3(0, 0, 0.68), Vector3(0.028, 0.13, 1.08), Color("dfe9f7"))
	k.box(Vector3(0, 0, 0.62), Vector3(0.036, 0.035, 0.94), Color(0.45, 0.8, 1.0, 0.35))
	k.cyl(Vector3(0, 0, 1.31), 0.092, 0.0, 0.2, Color("dfe9f7"), Vector3(90, 0, 0), 4, Vector2(0.18, 0.72))
	k.node(j.wp)
	_tip(1.35)
	# 鳶形盾
	k = MeshKit.new()
	for q in [[1.0, gold, 0.0], [0.88, blue, 0.018]]:
		var sc: float = q[0]
		k.box(Vector3(0.1 + q[2], 0.06, 0), Vector3(0.05, 0.42 * sc, 0.46 * sc), q[1])
		k.box(Vector3(0.1 + q[2], -0.15 - 0.17 * sc, 0), Vector3(0.05, 0.36 * sc, 0.04), q[1], Vector3.ZERO, Vector2(1, 11.5 * sc))
	k.box(Vector3(0.15, 0.03, 0), Vector3(0.03, 0.4, 0.06), steel)
	k.box(Vector3(0.15, 0.08, 0), Vector3(0.03, 0.06, 0.3), steel)
	var sh := k.node(j.of)
	# 盾尖朝下、盾面轉向前方
	sh.basis = Basis(Vector3.BACK, deg_to_rad(-50)) * Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3(1, 1.1, 1))
	_make_cape(Color("a8262f"), gold, 0.46, 0.86, 1.05, 0.53)


func _armored_leg(s: int, steel: Color, dark: Color, gold: Color) -> void:
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.2, 0), 0.085, 0.115, 0.4, dark, Vector3.ZERO, 8)
	k.box(Vector3(0, -0.18, 0.06), Vector3(0.14, 0.24, 0.1), steel)
	k.node(j["lR" if s < 0 else "lL"])
	k = MeshKit.new()
	k.cyl(Vector3(0, -0.18, 0), 0.075, 0.1, 0.36, steel, Vector3.ZERO, 8)
	k.ball(Vector3(0, 0.0, 0.05), Vector3(0.09, 0.09, 0.08), gold, Vector3.ZERO, 4, 8)
	k.box(Vector3(0, -0.38, 0.045), Vector3(0.15, 0.12, 0.29), steel, Vector3.ZERO, Vector2(0.85, 0.7))
	k.node(j["kR" if s < 0 else "kL"])


func _cloth_leg(s: int, cloth: Color, boot: Color, trim: Color) -> void:
	var k := MeshKit.new()
	k.cyl(Vector3(0, -0.2, 0), 0.075, 0.105, 0.42, cloth, Vector3.ZERO, 8)
	k.node(j["lR" if s < 0 else "lL"])
	k = MeshKit.new()
	k.cyl(Vector3(0, -0.17, 0), 0.068, 0.088, 0.36, boot, Vector3.ZERO, 8)
	k.cyl(Vector3(0, -0.01, 0), 0.1, 0.105, 0.06, trim, Vector3.ZERO, 8)
	k.box(Vector3(0, -0.385, 0.045), Vector3(0.125, 0.1, 0.27), boot, Vector3.ZERO, Vector2(0.85, 0.7))
	k.node(j["kR" if s < 0 else "kL"])


func _tip(z: float) -> void:
	weapon_tip = Node3D.new()
	weapon_tip.position = Vector3(0, 0, z)
	j.wp.add_child(weapon_tip)


# ---------- 男法師 賽勒斯 ----------
func _mage() -> void:
	var robe := Color("3b3478")
	var deep := Color("241f4d")
	var gold := Color("e8c069")
	var star := Color(0.55, 0.65, 1.0, 0.1)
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
	# 尖帽
	k.cyl(Vector3(0, 0.37, -0.02), 0.44, 0.42, 0.035, robe, Vector3(-8, 0, 0), 14)
	k.cyl(Vector3(0, 0.42, -0.03), 0.235, 0.215, 0.09, gold, Vector3(-8, 0, 0), 12)
	k.cyl(Vector3(0, 0.57, -0.06), 0.225, 0.12, 0.26, robe, Vector3(-12, 0, 0), 12)
	k.cyl(Vector3(0.0, 0.76, -0.13), 0.12, 0.05, 0.2, robe, Vector3(-32, 0, 0), 10)
	k.cyl(Vector3(0.0, 0.85, -0.24), 0.05, 0.0, 0.17, robe, Vector3(-75, 0, 0), 8)
	k.ball(Vector3(0, 0.85, -0.34), Vector3(0.045, 0.045, 0.045), star, Vector3.ZERO, 4, 6)
	k.box(Vector3(0, 0.44, 0.195), Vector3(0.09, 0.09, 0.04), star, Vector3(0, 0, 45))
	k.node(j.hd)
	for s in [-1, 1]:
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.085, 0.1, 0.3, robe, Vector3.ZERO, 8)
		k.ball(Vector3(0.02 * s, 0.02, 0), Vector3(0.15, 0.12, 0.15), deep, Vector3.ZERO, 4, 9)
		k.node(j["aR" if s < 0 else "aL"])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.12, 0), 0.155, 0.085, 0.28, robe, Vector3.ZERO, 9)
		k.cyl(Vector3(0, -0.25, 0), 0.165, 0.158, 0.04, gold, Vector3.ZERO, 9)
		k.cyl(Vector3(0, -0.265, 0), 0.135, 0.13, 0.02, deep, Vector3.ZERO, 9)
		k.ball(Vector3(0, -0.31, 0.01), Vector3(0.062, 0.07, 0.062), skin, Vector3.ZERO, 4, 8)
		k.node(j["eR" if s < 0 else "eL"])
		_cloth_leg(s, deep, Color("4d3426"), gold)
	# 法杖
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, 0.1), 0.026, 0.032, 1.6, Color("6a4630"), Vector3(90, 0, 0), 7)
	k.cyl(Vector3(0, 0, 0.88), 0.05, 0.07, 0.1, gold, Vector3(90, 0, 0), 8)
	k.ring(Vector3(0, 0, 1.08), 0.17, 0.04, gold, Vector3(0, 90, 0), 11, 300.0)
	k.cyl(Vector3(0, 0, 1.02), 0.0, 0.085, 0.13, Color(0.5, 0.65, 1.0, 0.0), Vector3(90, 0, 0), 6)
	k.cyl(Vector3(0, 0, 1.16), 0.085, 0.0, 0.17, Color(0.5, 0.65, 1.0, 0.0), Vector3(90, 0, 0), 6)
	k.node(j.wp)
	_tip(1.1)
	_make_cape(Color("2b2660"), gold, 0.44, 0.92, 1.08, 0.5)


# ---------- 男妖精 伊爾文 ----------
func _elf() -> void:
	var leaf := Color("3f8a55")
	var deep := Color("21503c")
	var ivory := Color("efe9d6")
	var gold := Color("d9b65e")
	var skin := Color("f2cfb2")
	var hair := Color("f0d98c")
	var gem := Color(0.45, 1.0, 0.65, 0.1)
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
	k.ring(Vector3(0, 0.3, -0.005), 0.222, 0.022, gold, Vector3(80, 0, 0), 14)
	k.box(Vector3(0, 0.335, 0.215), Vector3(0.05, 0.05, 0.03), gem, Vector3(0, 0, 45))
	for s in [-1, 1]:
		k.box(Vector3(0.225 * s, 0.36, -0.03), Vector3(0.02, 0.14, 0.07), leaf, Vector3(-35, 0, -14 * s), Vector2(1, 0.2))
	k.node(j.hd)
	for s in [-1, 1]:
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.14, 0), 0.062, 0.075, 0.28, ivory, Vector3.ZERO, 8)
		k.cyl(Vector3(0.03 * s, 0.03, 0), 0.15, 0.03, 0.16, leaf, Vector3(0, 0, -20 * s), 7)
		k.cyl(Vector3(0.05 * s, -0.04, 0), 0.13, 0.05, 0.13, deep, Vector3(0, 0, -20 * s), 7)
		k.node(j["aR" if s < 0 else "aL"])
		k = MeshKit.new()
		k.cyl(Vector3(0, -0.13, 0), 0.062, 0.08, 0.24, Color("7a5030"), Vector3.ZERO, 8)
		k.cyl(Vector3(0, -0.06, 0), 0.084, 0.086, 0.04, gold, Vector3.ZERO, 8)
		k.ball(Vector3(0, -0.29, 0.01), Vector3(0.058, 0.07, 0.058), skin, Vector3.ZERO, 4, 8)
		k.node(j["eR" if s < 0 else "eL"])
		_cloth_leg(s, Color("d9ceb0"), Color("6b4329"), leaf)
	# 右手：風刃短劍（近身踢擊與箭矢共用的發光箭）
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, 0.25), 0.014, 0.014, 0.8, Color("8a623c"), Vector3(90, 0, 0), 5)
	k.cyl(Vector3(0, 0, 0.71), 0.045, 0.0, 0.14, gem, Vector3(90, 0, 0), 4)
	k.box(Vector3(0, 0, -0.12), Vector3(0.012, 0.09, 0.14), ivory)
	k.node(j.wp)
	_tip(0.7)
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
		k.cyl(Vector3(0, 0.03, 0.5 * s), 0.05, 0.0, 0.24, leaf, Vector3(50 * s, 0, 0), 4, Vector2(0.3, 1))
	k.box(Vector3(0, 0.16, 0), Vector3(0.008, 0.008, 1.6), Color(0.8, 1.0, 0.9, 0.3))
	k.node(j.of)
	_make_cape(Color("2c6b49"), gold, 0.4, 0.74, 0.95, 0.48)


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
	if anim == "idle":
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
