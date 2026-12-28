class_name Fx
extends Node3D
## 特效：刀光、衝擊波、粒子、光柱。每種都共用網格，數量有上限。

const MAX_P := 420

var _mm: MultiMesh
var _p := []          # [pos, vel, life, max, size, grav]
var _live: Array[Dictionary] = []
var _shaders := {}
var _arcs := {}
var _plane: PlaneMesh
var _cyl: CylinderMesh


func _ready() -> void:
	for s in ["slash", "ring", "pillar", "spark", "warn", "lane"]:
		_shaders[s] = load("res://shaders/%s.gdshader" % s)
	_plane = PlaneMesh.new()
	_plane.size = Vector2(2, 2)
	_cyl = CylinderMesh.new()
	_cyl.top_radius = 1.0
	_cyl.bottom_radius = 1.0
	_cyl.height = 1.0
	_cyl.cap_top = false
	_cyl.cap_bottom = false
	_cyl.radial_segments = 16
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	_mm.mesh = q
	_mm.instance_count = MAX_P
	_mm.visible_instance_count = 0
	_mm.custom_aabb = AABB(Vector3(-90, -10, -90), Vector3(180, 60, 180))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat("spark")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _mat(s: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shaders[s]
	return m


func _arc_mesh(deg: int) -> ArrayMesh:
	if _arcs.has(deg):
		return _arcs[deg]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := maxi(8, deg / 10)
	for i in seg + 1:
		var u := float(i) / seg
		var a := deg_to_rad(lerpf(-deg * 0.5, deg * 0.5, u))
		for r in [[0.35, 0.0], [1.0, 1.0]]:
			st.set_uv(Vector2(u, r[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(sin(a) * r[0], 0, cos(a) * r[0]))
	for i in seg:
		var b := i * 2
		for q in [b, b + 1, b + 2, b + 1, b + 3, b + 2]:
			st.add_index(q)
	_arcs[deg] = st.commit()
	return _arcs[deg]


func _spawn(mesh: Mesh, shader: String, col: Color, xf: Transform3D, life: float, o := {}) -> MeshInstance3D:
	if _live.size() > 90:
		_live[0].n.queue_free()
		_live.pop_front()
	var n := MeshInstance3D.new()
	n.mesh = mesh
	var m := _mat(shader)
	m.set_shader_parameter("col", col)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.transform = xf
	add_child(n)
	var d := {"n": n, "m": m, "t": 0.0, "life": life}
	d.merge(o)
	_live.append(d)
	return n


## 刀光。rev 表示反向揮動，tilt 為傾斜角
func slash(at: Vector3, yaw: float, r: float, deg: int, col: Color, tilt := 0.0, rev := false, life := 0.28) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(tilt)) * Basis.from_scale(Vector3(-r if rev else r, r, r))
	_spawn(_arc_mesh(deg), "slash", col, Transform3D(b, at), life)


func vslash(at: Vector3, yaw: float, r: float, col: Color, up := false) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI / 2.0) * Basis.from_scale(Vector3(r if up else -r, r, r))
	_spawn(_arc_mesh(170), "slash", col, Transform3D(b, at), 0.28)


func ring(at: Vector3, r: float, col: Color, life := 0.45) -> void:
	_spawn(_plane, "ring", col, Transform3D(Basis.from_scale(Vector3(r, 1, r)), at + Vector3.UP * 0.12), life)


func pillar(at: Vector3, r: float, h: float, col: Color, life := 0.6, swirl := 3.0) -> void:
	var n := _spawn(_cyl, "pillar", col, Transform3D(Basis.from_scale(Vector3(r, h, r)), at + Vector3.UP * h * 0.5), life)
	(n.material_override as ShaderMaterial).set_shader_parameter("swirl", swirl)


func warn(at: Vector3, r: float, life: float) -> MeshInstance3D:
	return _spawn(_plane, "warn", Color.RED, Transform3D(Basis.from_scale(Vector3(r, 1, r)), at + Vector3.UP * 0.08), life)


## 直線衝刺的預警帶
func lane(a: Vector3, b: Vector3, w: float, life: float) -> void:
	var d := b - a
	var y := atan2(d.x, d.z)
	_spawn(_plane, "lane", Color.RED, Transform3D(Basis(Vector3.UP, y) * Basis.from_scale(Vector3(w, 1, d.length() * 0.5)), (a + b) * 0.5 + Vector3.UP * 0.08), life)


## 兩點間的閃電
func bolt(a: Vector3, b: Vector3, col: Color, w := 0.16) -> void:
	var k := 5
	var last := a
	for i in range(1, k + 1):
		var p := a.lerp(b, float(i) / k)
		if i < k:
			p += Vector3(randf_range(-0.5, 0.5), randf_range(-0.4, 0.4), randf_range(-0.5, 0.5))
		var d := p - last
		var l := d.length()
		if l > 0.01:
			var y := d / l
			var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
			var bas := Basis(x * w, y * l, x.cross(y) * w)
			_spawn(_cyl, "pillar", col, Transform3D(bas, (last + p) * 0.5), 0.22)
		last = p


func burst(at: Vector3, col: Color, n: int, spd: float, size := 0.25, grav := 6.0) -> void:
	for i in n:
		if _p.size() >= MAX_P:
			return
		var d := Vector3(randf_range(-1, 1), randf_range(0.1, 1.2), randf_range(-1, 1)).normalized()
		var life := randf_range(0.25, 0.65)
		_p.append([at + d * 0.2, d * spd * randf_range(0.4, 1.1), life, life, size * randf_range(0.6, 1.3), grav, col])


func mote(at: Vector3, vel: Vector3, col: Color, life: float, size: float) -> void:
	if _p.size() < MAX_P:
		_p.append([at, vel, life, life, size, 0.0, col])


## 提早結束某個特效。節點一律由這裡釋放，外部不可自行 queue_free
func kill(n) -> void:
	for i in _live.size():
		if is_same(_live[i].n, n):
			_live[i].n.queue_free()
			_live.remove_at(i)
			return


func clear() -> void:
	for d in _live:
		d.n.queue_free()
	_live.clear()
	_p.clear()


func _process(dt: float) -> void:
	var i := 0
	while i < _live.size():
		var d := _live[i]
		d.t += dt
		var u: float = d.t / d.life
		if u >= 1.0:
			d.n.queue_free()
			_live.remove_at(i)
			continue
		d.m.set_shader_parameter("t", u)
		i += 1
	i = 0
	while i < _p.size():
		var p: Array = _p[i]
		p[2] -= dt
		if p[2] <= 0.0:
			_p[i] = _p[-1]
			_p.pop_back()
			continue
		p[1].y -= p[5] * dt
		p[0] += p[1] * dt
		_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, p[0]))
		var u: float = p[2] / p[3]
		_mm.set_instance_custom_data(i, Color(p[4] * (0.4 + 0.6 * u), 0, 0, 0))
		var c: Color = p[6]
		c.a = u
		_mm.set_instance_color(i, c)
		i += 1
	_mm.visible_instance_count = _p.size()
