class_name World
extends Node3D
## 塔內樓層場景：依區域產生地板、牆面、裝飾、光線。

var radius := 26.0
var env: Environment
var sun: DirectionalLight3D
var grass_mat: ShaderMaterial
var portal: Node3D
var portal_ring: MeshInstance3D
var stations := []       # 休息樓層設施 {id, pos, name}
var solids := []         # [位置, 半徑]
var braziers: Array[Vector3] = []
var _body: Node3D
var edges := PackedFloat32Array()   # 場地輪廓：64 個方向的半徑
var patches := []                   # 冰面、泥沼 {k, pos, r}
var recipe := {}
var _inner := 0.0
var gim: Gimmicks
static var _noise: NoiseTexture2D


func _ready() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 18.0
	env.fog_depth_end = 75.0
	env.fog_density = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	if G.high():
		env.glow_enabled = true
		env.glow_intensity = 0.55
		env.glow_bloom = 0.03
		env.glow_hdr_threshold = 1.0
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 38, 0)
	sun.light_energy = 0.9
	sun.shadow_enabled = G.high()
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 42.0
	sun.shadow_opacity = 0.75
	add_child(sun)
	if _noise == null:
		_noise = NoiseTexture2D.new()
		_noise.width = 256
		_noise.height = 256
		_noise.seamless = true
		_noise.generate_mipmaps = true
		var fn := FastNoiseLite.new()
		fn.seed = 7
		fn.frequency = 0.02
		fn.fractal_octaves = 4
		_noise.noise = fn


## 某個角度（atan2(x, z)）上場地有多寬
func edge(a: float) -> float:
	var u := fposmod(a / TAU, 1.0) * 64.0
	var i := int(u) % 64
	return lerpf(edges[i], edges[(i + 1) % 64], u - floorf(u))


func inside(p: Vector3, margin := 0.0) -> bool:
	return Vector2(p.x, p.z).length() < edge(atan2(p.x, p.z)) - margin


## 把位置限制在場地內（不管障礙物），保留高度
func limit(p: Vector3, margin := 0.0) -> Vector3:
	var l := Vector2(p.x, p.z).length()
	if l < _inner - margin:
		return p
	var e := edge(atan2(p.x, p.z)) - margin
	if l > e:
		p.x *= e / l
		p.z *= e / l
	return p


func clamp_pos(p: Vector3, r := 0.4) -> Vector3:
	p.y = 0.0
	p = limit(p, 0.6)
	for s in solids:
		var dx: float = p.x - s[0].x
		var dz: float = p.z - s[0].z
		var rr: float = s[1] + r
		var q := dx * dx + dz * dz
		if q < rr * rr and q > 0.0001:
			var k := rr / sqrt(q)
			p.x = s[0].x + dx * k
			p.z = s[0].z + dz * k
	return p


func blocked(p: Vector3, r := 0.0) -> bool:
	for s in solids:
		if Vector2(p.x - s[0].x, p.z - s[0].z).length() < s[1] + r:
			return true
	return false


func entry() -> Vector3:
	return Vector3(0, 0, edge(0.0) - 3.5)


func exit_pos() -> Vector3:
	return Vector3(0, 0, -edge(PI) + 2.6)


func grip(p: Vector3) -> float:
	for q in patches:
		if q.k == "ice" and Vector2(p.x - q.pos.x, p.z - q.pos.z).length() < q.r:
			return 0.13
	return 1.0


func pace(p: Vector3, air: bool) -> float:
	if not air:
		for q in patches:
			if q.k == "mud" and Vector2(p.x - q.pos.x, p.z - q.pos.z).length() < q.r:
				return 0.55
	return 1.0


func _outline(shape: int, rng: RandomNumberGenerator) -> void:
	edges.resize(64)
	var ph := rng.randf() * TAU
	_inner = 999.0
	for i in 64:
		var a := TAU * i / 64.0
		var c := absf(cos(a))
		var s := absf(sin(a))
		var k := 1.0
		match shape:
			1: k = 0.84 / maxf(c, s)
			2: k = 0.92 / cos(fposmod(a, PI / 3.0) - PI / 6.0)
			3: k = 0.94 + 0.13 * cos(5.0 * a + PI)
			4: k = 1.0 / sqrt(pow(s / 0.72, 2.0) + pow(c / 1.2, 2.0))
			5: k = 0.9 + 0.2 * cos(4.0 * a)
			6: k = minf(0.66 / maxf(0.01, cos(fposmod(a, TAU / 3.0) - PI / 3.0)), 1.12)
			7: k = 1.0 / maxf(s / 0.5, c / 1.25)
			8: k = 1.0 / maxf(s / 1.2, c / 0.66)
			9: k = 0.92 + 0.09 * sin(2.0 * a + ph) + 0.1 * sin(3.0 * a + ph * 2.0)
		edges[i] = radius * k
		_inner = minf(_inner, edges[i] - 0.2)


func build(n: int) -> void:
	if _body:
		_body.queue_free()
	_body = Node3D.new()
	add_child(_body)
	stations.clear()
	solids.clear()
	braziers.clear()
	patches.clear()
	recipe = Zones.recipe(n)
	portal = null
	var z := Zones.zone(n)
	var th: Dictionary = Zones.LIST[z]
	var rest := Zones.is_rest(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 13
	radius = 13.0 if rest else (27.0 if Zones.is_boss(n) else rng.randf_range(23.0, 28.0))
	_outline(0 if rest else recipe.shape, rng)
	var acc := Color(th.acc as String)
	var light := Color(th.light as String)
	var top := Color(th.sky[0] as String)
	var low := Color(th.sky[1] as String)
	env.background_color = low
	env.fog_light_color = low.lerp(top, 0.35)
	env.ambient_light_color = Color(th.amb as String).lerp(Color("ffd9b0"), 0.35 if rest else 0.0)
	env.ambient_light_energy = 1.15
	env.fog_depth_end = 75.0
	env.fog_depth_begin = 18.0
	sun.light_energy = 0.9
	var tint := Color.WHITE
	if not rest:
		match int(recipe.mood):
			1:
				tint = Color(0.55, 0.62, 0.95)
				sun.light_energy = 0.75
			2: tint = Color(1.12, 0.82, 0.66)
			3:
				env.fog_depth_begin = 10.0
				env.fog_depth_end = 34.0
				tint = Color(0.92, 0.95, 0.98)
			4:
				sun.light_energy = 1.15
				tint = Color(1.05, 1.06, 1.08)
			5: tint = Color.WHITE.lerp(acc, 0.42)
	top *= tint
	low *= tint
	light *= tint
	env.background_color = low
	env.fog_light_color = low.lerp(top, 0.35)
	env.ambient_light_color *= Color.WHITE.lerp(tint, 0.6)
	sun.light_color = light
	sun.rotation_degrees.y = 38 + rng.randf_range(-25, 25)
	var mist := PlaneMesh.new()
	mist.size = Vector2(220, 220)
	var mm := ShaderMaterial.new()
	mm.shader = load("res://shaders/mist.gdshader")
	mm.set_shader_parameter("low", low)
	mm.set_shader_parameter("top", top)
	mm.set_shader_parameter("noise", _noise)
	_mi(mist, mm).position.y = -16.0
	_floor(th, rest)
	_walls(th, acc, rng, top, low)
	if rest:
		_rest(th, acc, n)
	else:
		_props(th.prop, acc, th, rng)
		Landmarks.build(self, n, th, acc, rng)
	_weather("ember" if rest else recipe.weather)
	gim = Gimmicks.new()
	_body.add_child(gim)
	gim.build(self, [] if rest else recipe.gims, rng, acc)


## 找一個空位：離入口、出口和障礙物都夠遠
func free_spot(rng: RandomNumberGenerator, gap: float, lo := 0.15, hi := 0.85) -> Vector3:
	for i in 30:
		var a := rng.randf() * TAU
		var p := Vector3(sin(a), 0, cos(a)) * edge(a) * rng.randf_range(lo, hi)
		if inside(p, gap) and not blocked(p, gap) and p.distance_to(entry()) > 5.0 and p.distance_to(exit_pos()) > 5.0:
			var ok := true
			for q in patches:
				if p.distance_to(q.pos) < q.r + gap:
					ok = false
			if ok:
				return p
	return Vector3.INF


## k: [速度, 顏色, 大小, 拉長, 搖擺, 透明度, 數量]
const SKY := {
	"dust": [Vector3(1.2, -0.2, 0.3), "ffe0a8", 0.05, 1.0, 0.8, 0.5, 90],
	"leaf": [Vector3(1.6, -1.5, 0.6), "c98a3a", 0.13, 0.5, 1.2, 0.95, 70],
	"petal": [Vector3(1.0, -1.3, 0.8), "ff9ac0", 0.11, 0.5, 1.2, 0.95, 110],
	"ember": [Vector3(0.4, 1.7, 0.0), "ff8a2a", 0.05, 1.0, 0.9, 1.0, 90],
	"ash": [Vector3(0.5, -0.9, 0.2), "8a8088", 0.07, 0.5, 0.9, 0.8, 140],
	"firefly": [Vector3(0.1, 0.12, 0.0), "c8ff7a", 0.075, 1.0, 1.6, 1.0, 60],
	"rain": [Vector3(-2.5, -19.0, 0.0), "a9c8e8", 0.02, 22.0, 0.0, 0.5, 260],
	"storm": [Vector3(-8.0, -22.0, 2.0), "b8c8ff", 0.022, 26.0, 0.0, 0.6, 380],
	"snow": [Vector3(0.4, -1.5, 0.2), "ffffff", 0.06, 1.0, 0.8, 0.95, 220],
	"blizzard": [Vector3(-9.0, -4.0, 2.0), "eef6ff", 0.045, 3.0, 0.4, 0.9, 360],
	"star": [Vector3(0.0, 0.5, 0.0), "d8c0ff", 0.045, 1.0, 0.5, 1.0, 120],
}


func _weather(k: String) -> void:
	var w: Array = SKY[k]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in (w[6] if G.high() else w[6] / 2):
		var p := Vector3(rng.randf(), rng.randf(), rng.randf())
		for c in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
			st.set_uv(Vector2(c[0], c[1]))
			st.add_vertex(p)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/weather.gdshader")
	m.set_shader_parameter("vel", w[0])
	m.set_shader_parameter("col", Color(w[1] as String))
	m.set_shader_parameter("size", w[2])
	m.set_shader_parameter("stretch", w[3])
	m.set_shader_parameter("sway", w[4])
	m.set_shader_parameter("alpha", w[5])
	var mi := _mi(st.commit(), m)
	mi.custom_aabb = AABB(Vector3(-90, -5, -90), Vector3(180, 60, 180))


func _mi(m: Mesh, mat: Material, shadow := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow and G.high() else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(mi)
	return mi


func _floor(th: Dictionary, rest: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		var a0 := TAU * i / 64
		var a1 := TAU * (i + 1) / 64
		var p0 := Vector3(sin(a0), 0, cos(a0)) * (edge(a0) + 1.4)
		var p1 := Vector3(sin(a1), 0, cos(a1)) * (edge(a1) + 1.4)
		st.set_normal(Vector3.UP)
		for v in [Vector3.ZERO, p1, p0]:
			st.add_vertex(v)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	m.set_shader_parameter("noise", _noise)
	for i in 3:
		m.set_shader_parameter("c%d" % (i + 1), Color(th.floor[i] as String))
	m.set_shader_parameter("glow", Color(0, 0, 0) if rest else Color(th.glow as String))
	m.set_shader_parameter("radius", radius)
	m.set_shader_parameter("accent", Color(th.acc as String))
	m.set_shader_parameter("edges", edges)
	m.set_shader_parameter("pat", 0 if rest else int(recipe.pat))
	_mi(st.commit(), m)


func _walls(th: Dictionary, acc: Color, rng: RandomNumberGenerator, top: Color, low: Color) -> void:
	# 牆面只畫朝內的一面，鏡頭在牆外時不會擋住視線
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall := Color(th.wall as String)
	var glow := Color(acc.r, acc.g, acc.b, 0.0)
	var seg := 64
	var R := 1.2
	var style: int = recipe.wall if radius > 14.0 else 0
	for i in seg:
		var a0 := TAU * i / seg
		var a1 := TAU * (i + 1) / seg
		var m := i % 8
		var bands := [[0.0, 0.8, 0.0, wall.darkened(0.25)], [0.8, 1.05, 0.12, wall.lightened(0.18)], [1.05, 4.6, 0.25, wall], [4.6, 5.0, 0.0, wall.lightened(0.18)], [5.0, 5.5, 0.1, wall.darkened(0.2)]]
		if style == 1:
			# 斷垣：高低不齊
			var h := 0.9 + 3.4 * absf(sin(i * 1.7 + float(recipe.mark)) * cos(i * 0.61))
			bands = [[0.0, 0.5, 0.0, wall.darkened(0.25)], [0.5, h, 0.15, wall], [h, h + 0.18, 0.05, wall.lightened(0.2)]]
		elif style == 2:
			# 矮欄：看得見塔外的天空
			bands = [[0.0, 0.35, 0.0, wall.darkened(0.2)], [0.95, 1.25, 0.0, wall.lightened(0.2)]]
			if i % 2 == 0:
				_wall_quad(st, a0 + 0.02, a0 + 0.05, R - 0.02, 0.35, 0.95, wall.lightened(0.1))
		for b in bands:
			_wall_quad(st, a0, a1, R + b[2], b[0], b[1], b[3])
		var am := TAU * (i - m + 1.0) / seg
		var w := TAU / seg * 0.62
		match style:
			0:
				if m == 0:
					_wall_quad(st, am - w * 1.35, am + w * 1.35, R + 0.2, 1.5, 4.35, wall.lightened(0.28))
					_wall_quad(st, am - w, am + w, R + 0.14, 1.7, 4.1, Color(top.r, top.g, top.b, 0.55))
					_wall_quad(st, am - w * 0.1, am + w * 0.1, R + 0.08, 1.7, 4.1, wall.darkened(0.3))
					_wall_quad(st, am - w, am + w, R + 0.08, 2.9, 3.05, wall.darkened(0.3))
				elif m == 4:
					var bm := am + TAU * 4.0 / seg
					_wall_quad(st, bm - w * 0.7, bm + w * 0.7, R + 0.1, 1.5, 4.5, acc.darkened(0.55))
					_wall_quad(st, bm - w * 0.25, bm + w * 0.25, R + 0.06, 2.5, 3.5, glow.lerp(Color(acc, 1), 0.5))
				elif m % 2 == 1:
					_wall_quad(st, a0 + 0.02, a0 + 0.055, R - 0.1, 0.0, 5.3, wall.lightened(0.1))
			1:
				if m == 2:
					_wall_quad(st, a0 + 0.01, a1 - 0.01, R - 0.12, 0.0, 5.2, wall.lightened(0.16))
			3:
				# 拱龕：發光的壁龕
				if i % 4 == 0:
					_wall_quad(st, a0 + 0.012, a1 - 0.012, R + 0.16, 1.1, 3.6, wall.darkened(0.55))
					_wall_quad(st, a0 + 0.03, a1 - 0.03, R + 0.1, 1.1, 2.3, wall.lightened(0.3))
					_wall_quad(st, a0 + 0.04, a1 - 0.04, R + 0.07, 2.4, 2.9, glow)
				elif i % 4 == 2:
					_wall_quad(st, a0 + 0.02, a1 - 0.02, R - 0.08, 0.0, 5.4, wall.lightened(0.12))
			4:
				# 高窗列柱
				if i % 2 == 0:
					_wall_quad(st, a0 + 0.018, a1 - 0.018, R + 0.15, 1.2, 4.5, Color(top.r, top.g, top.b, 0.4))
				else:
					_wall_quad(st, a0 + 0.02, a1 - 0.02, R - 0.1, 0.0, 5.5, wall.lightened(0.14))
	_mi(st.commit(), MeshKit.toon())
	# 低矮的火盆柱與碎裂的矮欄
	var k := MeshKit.new()
	for i in 8:
		var a := TAU * (i + 0.5) / 8
		var p := Vector3(sin(a), 0, cos(a)) * (edge(a) + 0.3)
		k.cyl(p + Vector3(0, 0.45, 0), 0.5, 0.36, 0.9, wall.lightened(0.1), Vector3.ZERO, 8)
		k.cyl(p + Vector3(0, 1.0, 0), 0.34, 0.58, 0.26, Color("3a3438"), Vector3.ZERO, 8)
		k.ball(p + Vector3(0, 1.16, 0), Vector3(0.44, 0.16, 0.44), glow, Vector3.ZERO, 3, 8)
		braziers.append(p + Vector3(0, 1.3, 0))
	# 塔外飄浮的遠景碎塊
	for i in 16:
		var a := rng.randf() * TAU
		var p := Vector3(sin(a), 0, cos(a)) * rng.randf_range(radius + 12, radius + 32) + Vector3(0, rng.randf_range(-6, 9), 0)
		var s := rng.randf_range(1.0, 3.6)
		k.cyl(p, s * 0.15, s, s * 1.6, wall.darkened(0.35), Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-12, 12)), 6)
	_mi(k.mesh(), MeshKit.toon(), true)


## off 是相對場地邊界往外的距離
func _wall_quad(st: SurfaceTool, a0: float, a1: float, off: float, y0: float, y1: float, col: Color) -> void:
	var p0 := Vector3(sin(a0), 0, cos(a0)) * (edge(a0) + off)
	var p1 := Vector3(sin(a1), 0, cos(a1)) * (edge(a1) + off)
	var A := p0 + Vector3.UP * y0
	var B := p1 + Vector3.UP * y0
	var C := p1 + Vector3.UP * y1
	var D := p0 + Vector3.UP * y1
	st.set_normal(((p1 - p0).cross(Vector3.UP) + Vector3.UP * 0.05).normalized())
	st.set_color(col)
	for v in [A, B, C, A, C, D]:
		st.add_vertex(v)


func _grass(base: Color, tip: Color, count: int, h: float, rng: RandomNumberGenerator, rmin := 0.0, wide := 0.05) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a := i * 1.7
		var o := Vector3(cos(a * 2.3), 0, sin(a * 1.9)) * 0.16
		var side := Vector3(cos(a), 0, sin(a)) * wide
		var lean := Vector3(sin(a * 3.0), 0, cos(a * 2.0)) * 0.14
		for q in [[o - side, 0.0], [o + side, 0.0], [o + lean + Vector3.UP * h * (0.7 + 0.1 * i), 1.0]]:
			st.set_uv(Vector2(0, q[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(q[0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = st.commit()
	mm.instance_count = count if G.high() else count / 2
	for i in mm.instance_count:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf_range(rmin * rmin, 1.0)) * (edge(a) + 0.6)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.25)), Vector3(sin(a) * r, 0, cos(a) * r)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	grass_mat = ShaderMaterial.new()
	grass_mat.shader = load("res://shaders/grass.gdshader")
	grass_mat.set_shader_parameter("base", base)
	grass_mat.set_shader_parameter("tip", tip)
	mi.material_override = grass_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(mi)


func _edge(rng: RandomNumberGenerator, lo := 0.78, hi := 0.96) -> Vector3:
	var a := rng.randf() * TAU
	return Vector3(sin(a), 0, cos(a)) * edge(a) * rng.randf_range(lo, hi)


func _props(kind: String, acc: Color, th: Dictionary, rng: RandomNumberGenerator) -> void:
	var k := MeshKit.new()
	var glow := Color(acc.r, acc.g, acc.b, 0.0)
	var stone := Color(th.wall as String)
	grass_mat = null
	# 共通碎石與斷劍
	for i in 34:
		var p := _edge(rng, 0.2, 0.98)
		var s := rng.randf_range(0.08, 0.26)
		k.box(p + Vector3(0, s * 0.3, 0), Vector3(s * 1.6, s, s * 1.2), stone.lightened(rng.randf() * 0.15), Vector3(rng.randf() * 20, rng.randf() * 360, rng.randf() * 20))
	for i in 9:
		var p := _edge(rng, 0.3, 0.95)
		var r := Vector3(rng.randf_range(-22, 22), rng.randf() * 360, rng.randf_range(-22, 22))
		k.box(p + Vector3(0, 0.45, 0), Vector3(0.09, 1.0, 0.03), Color("8c8a94"), r)
		k.box(p + Vector3(0, 0.85, 0), Vector3(0.36, 0.07, 0.07), Color("6b4a30"), r)
	match kind:
		"wheat":
			_grass(Color("6b5a34"), Color("d8b565"), 1500, 0.75, rng, 0.35, 0.035)
			for i in 7:
				var p := _edge(rng)
				k.cyl(p + Vector3(0, 0.55, 0), 0.75, 0.5, 1.1, Color("c39a4e"), Vector3.ZERO, 9)
				k.cyl(p + Vector3(0, 1.3, 0), 0.62, 0.05, 0.6, Color("d8b565"), Vector3.ZERO, 9)
			for i in 4:
				var p := _edge(rng, 0.85, 0.95)
				k.box(p + Vector3(0, 1.1, 0), Vector3(0.12, 2.2, 0.12), Color("5a4028"))
				k.box(p + Vector3(0, 1.6, 0), Vector3(1.5, 0.1, 0.1), Color("5a4028"), Vector3(0, rng.randf() * 180, 0))
				k.ball(p + Vector3(0, 2.2, 0), Vector3(0.26, 0.28, 0.26), Color("c39a4e"), Vector3.ZERO, 4, 8)
		"moss":
			_grass(Color("2f4a2c"), Color("7fae4e"), 1500, 0.42, rng, 0.0, 0.06)
			for i in 9:
				_ruin(k, _edge(rng), stone, Color("5f7f3e"), rng)
			for i in 8:
				var p := _edge(rng)
				var s := rng.randf_range(0.5, 1.1)
				k.ball(p + Vector3(0, s * 0.3, 0), Vector3(s, s * 0.7, s * 0.9), Color("56753c"), Vector3(0, rng.randf() * 90, 0), 4, 8)
				k.ring(p + Vector3(0, s * 0.5, s * 0.4), s * 0.45, 0.06, Color("d5cba8"), Vector3(20, rng.randf() * 360, 0), 9, 190.0)
		"bell":
			_grass(Color("23343a"), Color("4c7a78"), 500, 0.35, rng, 0.5)
			for i in 9:
				var p := _edge(rng)
				var y := rng.randf() * 360
				k.box(p + Vector3(0, 0.6, 0), Vector3(0.8, 1.2, 0.2), stone.lightened(0.15), Vector3(rng.randf_range(-8, 8), y, rng.randf_range(-8, 8)), Vector2(0.8, 1))
				k.box(p + Vector3(0, 0.75, 0), Vector3(0.1, 0.5, 0.24), glow, Vector3(0, y, 0))
			for i in 4:
				var p := _edge(rng, 0.84, 0.94)
				k.cyl(p + Vector3(0, 0.75, 0), 1.1, 0.65, 1.3, Color("5f7a6c"), Vector3(rng.randf_range(-24, 24), 0, rng.randf_range(-24, 24)), 11)
				k.ball(p + Vector3(0, 1.45, 0), Vector3(0.6, 0.4, 0.6), Color("5f7a6c"), Vector3.ZERO, 4, 10)
		"ice":
			for i in 16:
				var p := _edge(rng)
				for q in 3:
					var s := rng.randf_range(0.7, 2.2)
					k.cyl(p + Vector3(rng.randf_range(-0.6, 0.6), s * 0.45, rng.randf_range(-0.6, 0.6)), s * 0.22, 0.0, s, Color(0.55, 0.82, 1.0, 0.75), Vector3(rng.randf_range(-22, 22), 0, rng.randf_range(-22, 22)), 5)
			for i in 7:
				var p := _edge(rng, 0.88, 0.95)
				var y := rad_to_deg(atan2(p.x, p.z))
				k.box(p + Vector3(0, 1.4, 0), Vector3(2.2, 2.8, 0.55), Color("5a4438"), Vector3(0, y, 0))
				for r in 3:
					for c in 7:
						k.box(p + Basis(Vector3.UP, deg_to_rad(y)) * Vector3(-0.85 + c * 0.28, 0.55 + r * 0.88, -0.22), Vector3(0.2, 0.55 + 0.12 * (c % 3), 0.3), [Color("7a3a34"), Color("3b4f86"), Color("bfa45e"), Color("4a6b52")][(c + r * 2) % 4], Vector3(0, y, 0))
		"forge":
			for i in 7:
				var p := _edge(rng)
				k.box(p + Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 0.8), Color("4b4650"))
				k.box(p + Vector3(0, 0.95, 0), Vector3(1.7, 0.34, 0.7), Color("6b6672"), Vector3(0, rng.randf() * 30, 0))
			for i in 6:
				var p := _edge(rng, 0.88, 0.95)
				k.cyl(p + Vector3(0, 1.7, 0), 0.8, 0.8, 3.4, Color("5a3f34"), Vector3.ZERO, 10)
				for q in 3:
					k.cyl(p + Vector3(0, 0.7 + q * 1.1, 0), 0.86, 0.86, 0.16, Color("a8683a"), Vector3.ZERO, 10)
				k.cyl(p + Vector3(0, 3.45, 0), 0.62, 0.62, 0.1, glow, Vector3.ZERO, 10)
			for i in 5:
				var p := _edge(rng, 0.7, 0.92)
				k.ring(p + Vector3(0, 0.12, 0), 1.0, 0.22, Color("8a5a38"), Vector3(90, 0, 0), 14)
				for q in 8:
					var a := TAU * q / 8
					k.box(p + Vector3(sin(a) * 1.25, 0.12, cos(a) * 1.25), Vector3(0.3, 0.22, 0.3), Color("8a5a38"), Vector3(0, rad_to_deg(a), 0))
		"flower":
			_grass(Color("355a2e"), Color("93c456"), 1800, 0.5, rng, 0.0, 0.05)
			for i in 26:
				var p := _edge(rng, 0.45, 0.97)
				var h := rng.randf_range(0.5, 1.7)
				var c: Color = [Color("ff7ab0"), Color("ffd25a"), Color("b48bff"), Color("ff9a5a")][rng.randi() % 4]
				k.cyl(p + Vector3(0, h * 0.5, 0), 0.05, 0.04, h, Color("3f6a3c"), Vector3.ZERO, 5)
				for q in 6:
					var a := TAU * q / 6
					k.ball(p + Vector3(sin(a) * 0.24, h, cos(a) * 0.24), Vector3(0.18, 0.06, 0.18), c, Vector3.ZERO, 3, 6)
				k.ball(p + Vector3(0, h + 0.03, 0), Vector3(0.12, 0.1, 0.12), Color("ffe9a0"), Vector3.ZERO, 3, 6)
			for i in 6:
				var p := _edge(rng, 0.86, 0.95)
				k.cyl(p + Vector3(0, 0.5, 0), 0.9, 1.15, 1.0, Color("a3623e"), Vector3.ZERO, 10)
				k.ball(p + Vector3(0, 1.5, 0), Vector3(1.2, 1.0, 1.2), Color("4f8a45"), Vector3.ZERO, 5, 9)
		"thorn":
			_grass(Color("3a1a26"), Color("8f3348"), 1100, 0.5, rng, 0.25)
			for i in 9:
				var p := _edge(rng, 0.8, 0.95)
				var h := rng.randf_range(2.0, 3.4)
				k.cyl(p + Vector3(0, h * 0.5, 0), 0.3, 0.12, h, Color("2a1c24"), Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), 6)
				for q in 5:
					var a := rng.randf() * 360
					k.cyl(p + Vector3(sin(deg_to_rad(a)) * 0.5, h * 0.55 + q * h * 0.1, cos(deg_to_rad(a)) * 0.5), 0.09, 0.0, 1.2, Color("2a1c24"), Vector3(55, a, 0), 5)
		"storm":
			for i in 9:
				_ruin(k, _edge(rng), stone, Color("8f9cc8"), rng)
			for i in 6:
				var p := _edge(rng, 0.86, 0.95)
				k.cyl(p + Vector3(0, 1.4, 0), 0.12, 0.08, 2.8, Color("b9a55e"), Vector3.ZERO, 6)
				for q in 3:
					k.ring(p + Vector3(0, 1.4 + q * 0.5, 0), 0.34 - q * 0.07, 0.06, Color("d6c477"), Vector3(90, 0, 0), 9)
				k.ball(p + Vector3(0, 2.95, 0), Vector3(0.24, 0.24, 0.24), glow, Vector3.ZERO, 4, 8)
		"star":
			for i in 10:
				var p := _edge(rng)
				var s := rng.randf_range(0.5, 1.3)
				var y := rng.randf_range(0.9, 2.0)
				k.cyl(p + Vector3(0, y, 0), 0.0, s * 0.45, s * 0.8, glow, Vector3.ZERO, 5)
				k.cyl(p + Vector3(0, y + s * 0.8, 0), s * 0.45, 0.0, s * 0.8, glow, Vector3.ZERO, 5)
			for i in 5:
				var p := _edge(rng, 0.86, 0.94)
				k.cyl(p + Vector3(0, 0.6, 0), 0.5, 0.24, 1.2, Color("8a7440"), Vector3.ZERO, 8)
				k.ring(p + Vector3(0, 1.9, 0), 0.95, 0.09, Color("d8b869"), Vector3(20, rng.randf() * 180, 0), 18)
				k.ring(p + Vector3(0, 1.9, 0), 0.75, 0.07, Color("d8b869"), Vector3(75, rng.randf() * 180, 0), 16)
				k.ball(p + Vector3(0, 1.9, 0), Vector3(0.3, 0.3, 0.3), glow, Vector3.ZERO, 5, 8)
		"throne":
			for i in 9:
				var p := _edge(rng)
				var h := rng.randf_range(1.2, 2.8)
				k.cyl(p + Vector3(0, h * 0.5, 0), 0.5, 0.45, h, Color("2c2632"), Vector3.ZERO, 8)
				k.cyl(p + Vector3(0, h * 0.6, 0), 0.52, 0.5, 0.12, glow, Vector3.ZERO, 8)
			for i in 12:
				var p := _edge(rng, 0.6, 0.96)
				k.cyl(p + Vector3(0, 0.3, 0), 0.24, 0.0, 0.9, Color("1c1922"), Vector3(rng.randf_range(-30, 30), 0, rng.randf_range(-30, 30)), 5)
	_mi(k.mesh(), MeshKit.prop(), true)


func _ruin(k: MeshKit, p: Vector3, stone: Color, moss: Color, rng: RandomNumberGenerator) -> void:
	var h := rng.randf_range(0.9, 2.6)
	k.box(p + Vector3(0, 0.15, 0), Vector3(1.2, 0.3, 1.2), stone.darkened(0.15))
	k.cyl(p + Vector3(0, 0.3 + h * 0.5, 0), 0.44, 0.38, h, stone.lightened(0.12), Vector3.ZERO, 9)
	k.cyl(p + Vector3(0.1, 0.3 + h, 0), 0.42, 0.2, 0.22, moss, Vector3(rng.randf_range(-14, 14), 0, 12), 9)
	if rng.randf() < 0.6:
		k.cyl(p + Vector3(1.1, 0.36, 0.4), 0.36, 0.36, 1.1, stone, Vector3(90, rng.randf() * 180, 0), 9)


# ---------- 休息樓層 ----------
func _rest(th: Dictionary, acc: Color, _n: int) -> void:
	var k := MeshKit.new()
	var wood := Color("6b4a30")
	var iron := Color("5a5662")
	var gold := Color("d9b05a")
	var fire := Color(1.0, 0.55, 0.18, 0.0)
	grass_mat = null
	# 地毯
	k.cyl(Vector3(0, 0.02, 0), 4.6, 4.6, 0.04, acc.darkened(0.6), Vector3.ZERO, 32)
	k.cyl(Vector3(0, 0.035, 0), 4.2, 4.2, 0.04, Color("5b2f36"), Vector3.ZERO, 32)
	k.ring(Vector3(0, 0.06, 0), 3.2, 0.1, gold, Vector3(90, 0, 0), 36)
	# 中央營火：存檔
	for i in 9:
		var a := TAU * i / 9
		k.ball(Vector3(sin(a) * 0.95, 0.14, cos(a) * 0.95), Vector3(0.26, 0.2, 0.24), iron, Vector3(0, i * 40, 0), 4, 6)
	for i in 5:
		k.cyl(Vector3(0, 0.35, 0), 0.11, 0.08, 1.3, wood, Vector3(62, i * 72, 0), 6)
	k.ball(Vector3(0, 0.3, 0), Vector3(0.45, 0.3, 0.45), fire, Vector3.ZERO, 4, 8)
	solids.append([Vector3.ZERO, 1.2])
	stations.append({"id": "fire", "pos": Vector3.ZERO, "name": "營火　存檔與休息", "r": 3.0})
	# 鐵匠
	var b := Vector3(-7.4, 0, -2.6)
	k.box(b + Vector3(0, 0.35, 0), Vector3(0.7, 0.7, 0.6), wood.darkened(0.2))
	k.box(b + Vector3(0, 0.85, 0), Vector3(1.5, 0.32, 0.6), iron)
	k.cyl(b + Vector3(0.95, 0.85, 0), 0.24, 0.02, 0.5, iron, Vector3(0, 0, -90), 6)
	k.box(b + Vector3(-1.9, 1.0, -0.9), Vector3(1.9, 2.0, 1.3), Color("6a4a42"))
	k.box(b + Vector3(-1.4, 0.8, -0.24), Vector3(0.9, 0.8, 0.1), fire)
	k.cyl(b + Vector3(-1.9, 2.8, -1.0), 0.5, 0.36, 1.8, Color("5a3f38"), Vector3.ZERO, 8)
	for i in 4:
		k.box(b + Vector3(-0.6 + i * 0.34, 1.6, -1.7), Vector3(0.09, 1.2, 0.04), Color("b9bdca"), Vector3(0, 0, 180))
		k.box(b + Vector3(-0.6 + i * 0.34, 2.1, -1.7), Vector3(0.28, 0.07, 0.07), gold)
	k.box(b + Vector3(-0.1, 2.3, -1.75), Vector3(1.7, 0.1, 0.1), wood)
	solids.append([b, 0.9])
	solids.append([b + Vector3(-1.9, 0, -0.9), 1.2])
	stations.append({"id": "smith", "pos": b, "name": "鐵匠台　強化與換裝", "r": 2.8})
	# 商人
	var s := Vector3(7.4, 0, -2.6)
	k.box(s + Vector3(0, 0.5, 0), Vector3(2.6, 1.0, 0.8), wood)
	k.box(s + Vector3(0, 1.04, 0), Vector3(2.8, 0.1, 1.0), wood.lightened(0.15))
	for q in [-1, 1]:
		k.cyl(s + Vector3(1.3 * q, 1.4, -0.7), 0.06, 0.06, 2.8, wood.darkened(0.2), Vector3.ZERO, 6)
	for i in 6:
		k.box(s + Vector3(-1.25 + i * 0.5, 2.75, -0.1), Vector3(0.5, 0.08, 1.7), Color("a8323a") if i % 2 else Color("e8dcc0"), Vector3(16, 0, 0))
	for i in 5:
		var c := [Color(1.0, 0.3, 0.3, 0.3), Color(0.35, 0.8, 1.0, 0.3), Color(0.5, 1.0, 0.5, 0.3), Color(1.0, 0.8, 0.3, 0.3), Color(0.8, 0.5, 1.0, 0.3)][i] as Color
		k.ball(s + Vector3(-1.0 + i * 0.5, 1.22, 0.1), Vector3(0.13, 0.14, 0.13), c, Vector3.ZERO, 4, 7)
		k.cyl(s + Vector3(-1.0 + i * 0.5, 1.4, 0.1), 0.05, 0.05, 0.12, Color("d8c9a8"), Vector3.ZERO, 6)
	for i in 3:
		k.box(s + Vector3(1.9, 0.35 + i * 0.05, 0.6 - i * 0.8), Vector3(0.75, 0.7, 0.7), wood.lightened(0.05 * i), Vector3(0, i * 14, 0))
	solids.append([s + Vector3(-0.6, 0, 0), 0.9])
	solids.append([s + Vector3(0.7, 0, 0), 0.9])
	stations.append({"id": "shop", "pos": s, "name": "行腳商人　補充物資", "r": 2.8})
	_npc(k, b + Vector3(0.2, 0, -1.0), Color("8a4a34"), Color("d8b08a"), Color("b0522a"), true)
	_npc(k, s + Vector3(0.0, 0, -0.95), Color("4a6b8a"), Color("e6bf9a"), Color("5a4a40"), false)
	# 上樓樓梯
	var g := Vector3(0, 0, -radius + 2.0)
	for i in 5:
		k.box(g + Vector3(0, 0.12 + i * 0.22, -0.4 - i * 0.42), Vector3(4.0 - i * 0.12, 0.24, 0.5), Color(th.wall as String).lightened(0.2))
	_mi(k.mesh(), MeshKit.toon(), true)
	open_portal(g + Vector3(0, 0, 0.2), acc)
	stations.append({"id": "up", "pos": g + Vector3(0, 0, 0.4), "name": "上樓　繼續爬塔", "r": 2.4})


func _npc(k: MeshKit, p: Vector3, cloth: Color, skin: Color, hair: Color, beard: bool) -> void:
	k.cyl(p + Vector3(0, 0.6, 0), 0.4, 0.3, 1.2, cloth, Vector3.ZERO, 9)
	k.box(p + Vector3(0, 0.7, 0.3), Vector3(0.44, 0.8, 0.08), Color("6b4a30") if beard else Color("efe6d2"), Vector3(-6, 0, 0))
	k.ball(p + Vector3(0, 1.2, 0), Vector3(0.42, 0.18, 0.28), cloth, Vector3.ZERO, 4, 9)
	k.ball(p + Vector3(0, 1.55, 0), Vector3(0.24, 0.26, 0.24), skin, Vector3.ZERO, 6, 10)
	k.ball(p + Vector3(0, 1.62, -0.04), Vector3(0.27, 0.24, 0.26), hair, Vector3(-14, 0, 0), 4, 9, 0.55)
	for q in [-1, 1]:
		k.box(p + Vector3(0.09 * q, 1.57, 0.23), Vector3(0.05, 0.07, 0.03), Color("241a18"))
		k.cyl(p + Vector3(0.42 * q, 0.95, 0.14), 0.09, 0.11, 0.6, cloth, Vector3(-24, 0, 8 * q), 7)
		k.ball(p + Vector3(0.46 * q, 0.65, 0.28), Vector3(0.09, 0.09, 0.09), skin, Vector3.ZERO, 3, 6)
	if beard:
		k.cyl(p + Vector3(0, 1.32, 0.16), 0.02, 0.2, 0.4, hair, Vector3(-8, 0, 0), 7)
	else:
		k.cyl(p + Vector3(0, 1.8, 0), 0.4, 0.38, 0.05, Color("a8323a"), Vector3.ZERO, 12)
		k.cyl(p + Vector3(0, 1.92, 0), 0.24, 0.2, 0.22, Color("a8323a"), Vector3.ZERO, 10)


func open_portal(at: Vector3, col: Color) -> void:
	portal = Node3D.new()
	portal.position = at
	_body.add_child(portal)
	var k := MeshKit.new()
	k.ring(Vector3(0, 1.7, 0), 1.6, 0.26, Color("8a8494"), Vector3.ZERO, 20)
	k.ring(Vector3(0, 1.7, 0), 1.4, 0.1, Color(col.r, col.g, col.b, 0.0), Vector3.ZERO, 20)
	for i in 6:
		var a := TAU * i / 6
		k.box(Vector3(sin(a) * 1.75, 1.7 + cos(a) * 1.75, 0), Vector3(0.3, 0.3, 0.4), Color("c9a45a"), Vector3(0, 0, 45 - rad_to_deg(a)))
	var mi := MeshInstance3D.new()
	mi.mesh = k.mesh()
	mi.material_override = MeshKit.toon()
	portal.add_child(mi)
	portal_ring = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.9, 2.9)
	portal_ring.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/portal.gdshader")
	m.set_shader_parameter("col", col)
	portal_ring.material_override = m
	portal_ring.position = Vector3(0, 1.7, 0)
	portal.add_child(portal_ring)
