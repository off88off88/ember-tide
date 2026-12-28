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
var skin: Color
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
	skin = Color({"knight": "e8b48f", "mage": "dba888", "elf": "f2cfb2"}[id] as String)
	var armor := Style.of(id, look, "armor")
	_head()
	Wear.body(self, armor)
	Wear.hands(self, Style.of(id, look, "ring"), armor.on)
	Wear.feet(self, Style.of(id, look, "boots"))
	Wear.weapon(self, Style.of(id, look, "weapon"))
	Wear.cape(self, Style.of(id, look, "amulet"))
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


## 臉、頭髮與頭部裝備；整張臉被面甲遮住時不必畫頭髮
func _head() -> void:
	var he := Style.of(id, look, "helm")
	var k := MeshKit.new()
	var covered := he.on and Wear.helm(k, id, he)
	var hood := he.on and (id == "mage" and he.z in [1, 6] or id == "elf" and he.z in [2, 6, 7, 8])   # 兜帽會壓住瀏海
	match id:
		"knight":
			var hair := Color("8a4f28")
			if not covered:
				_face(k, skin, Color("2f66b0"), hair.darkened(0.25))
				k.ball(Vector3(0, 0.26, -0.035), Vector3(0.235, 0.23, 0.225), hair, Vector3(-26, 0, 0), 7, 10, 0.7)
			if not he.on:
				for q in [[-0.13, 0.4, 0.13, 40, 24], [0.0, 0.43, 0.15, 48, 0], [0.12, 0.41, 0.13, 42, -22], [-0.18, 0.36, -0.05, -30, 50], [0.18, 0.36, -0.05, -30, -50], [0.0, 0.43, -0.12, -40, 0], [-0.09, 0.3, -0.2, -100, 10], [0.09, 0.3, -0.2, -100, -10]]:
					k.cyl(Vector3(q[0], q[1], q[2]), 0.085, 0.0, 0.2, hair, Vector3(q[3], 0, q[4]), 5)
		"mage":
			var hair := Color("d9dcea")
			_face(k, skin, Color("7a4fd0"), Color("aeb2c6"))
			k.ball(Vector3(0, 0.24, -0.04), Vector3(0.235, 0.24, 0.22), hair, Vector3(-16, 0, 0), 6, 10, 0.62)
			for s in [-1, 1]:
				k.cyl(Vector3(0.19 * s, 0.13, 0.07), 0.0, 0.06, 0.3, hair, Vector3(6, 0, 6 * s), 5)
				if not hood:
					k.cyl(Vector3(0.1 * s, 0.33, 0.17), 0.0, 0.07, 0.16, hair, Vector3(-20, 0, 25 * s), 5)
			k.cyl(Vector3(0, 0.02, -0.17), 0.05, 0.14, 0.42, hair, Vector3(8, 0, 0), 7)
			if not he.on:
				for q in [[0.0, 0.45, 0.0, -30, 0], [-0.1, 0.43, -0.06, -40, 26], [0.1, 0.43, -0.06, -40, -26]]:
					k.cyl(Vector3(q[0], q[1], q[2]), 0.1, 0.0, 0.16, hair, Vector3(q[3], 0, q[4]), 5)
		"elf":
			var hair := Color("f0d98c")
			_face(k, skin, Color("2f9a5c"), Color("b89a4c"))
			k.ball(Vector3(0, 0.25, -0.035), Vector3(0.232, 0.225, 0.22), hair, Vector3(-16, 0, 0), 6, 10, 0.6)
			k.cyl(Vector3(0, 0.02, -0.17), 0.07, 0.17, 0.52, hair, Vector3(10, 0, 0), 8)
			k.cyl(Vector3(0, -0.32, -0.14), 0.0, 0.075, 0.24, hair, Vector3(4, 0, 0), 7)
			for s in [-1, 1]:
				k.cyl(Vector3(0.33 * s, 0.235, -0.05), 0.055, 0.0, 0.32, skin, Vector3(-22, 0, -68 * s), 5, Vector2(1, 0.5))
				k.cyl(Vector3(0.18 * s, 0.1, 0.1), 0.0, 0.055, 0.36, hair, Vector3(4, 0, 4 * s), 5)
				if not hood:
					k.cyl(Vector3(0.09 * s, 0.36, 0.17), 0.0, 0.08, 0.17, hair, Vector3(-18, 0, 38 * s), 5)
	k.node(j.hd)


func _tip(z: float) -> void:
	weapon_tip = Node3D.new()
	weapon_tip.position = Vector3(0, 0, z)
	j.wp.add_child(weapon_tip)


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
