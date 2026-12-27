class_name Landmarks
extends RefCounted
## 每層的地標與障礙物。地標 16 種、排列 9 種，障礙物外觀跟著區域走。


static func build(w: World, n: int, th: Dictionary, acc: Color, rng: RandomNumberGenerator) -> void:
	var k := MeshKit.new()
	var stone := Color(th.wall as String).lightened(0.1)
	var glow := Color(acc.r, acc.g, acc.b, 0.0)
	if Zones.is_boss(n):
		# 魔王房保持開闊，地標縮到兩側角落
		for s in [-1, 1]:
			var a: float = PI / 2.0 * s
			var at := Vector3(sin(a), 0, cos(a)) * (w.edge(a) - 2.6)
			k.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.62), at)
			_mark(k, w.recipe.mark, stone, glow, acc, rng)
			w.solids.append([at, 1.2])
	else:
		var c := Vector3(rng.randf_range(-2.0, 2.0), 0, rng.randf_range(-2.0, 1.0))
		k.xf = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.6, 0.6)), c)
		w.solids.append([c, _mark(k, w.recipe.mark, stone, glow, acc, rng)])
		for p in _spots(w, w.recipe.layout, rng):
			if not w.inside(p, 2.2) or w.blocked(p, 1.9) or p.distance_to(w.entry()) < 5.5 or p.distance_to(w.exit_pos()) < 5.0:
				continue
			k.xf = Transform3D(Basis(Vector3.UP, atan2(p.x, p.z)), p)
			w.solids.append([p, _block(k, th.prop, stone, glow, rng)])
	k.xf = Transform3D.IDENTITY
	w._mi(k.mesh(), MeshKit.prop(), true)


static func _spots(w: World, layout: int, rng: RandomNumberGenerator) -> Array[Vector3]:
	var o: Array[Vector3] = []
	var R := w.radius
	match layout:
		1:
			for i in 8:
				var a := TAU * (i + 0.5) / 8
				o.append(Vector3(sin(a), 0, cos(a)) * w.edge(a) * 0.62)
		2:
			for i in 5:
				for s in [-1, 1]:
					o.append(Vector3(w.edge(PI / 2.0) * 0.52 * s, 0, (i - 2) * R * 0.3))
		3:
			for x in [-1, 1]:
				for z in [-1, 1]:
					for q in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1)]:
						o.append(Vector3(x * (R * 0.34 + q.x * 2.3), 0, z * (R * 0.34 + q.y * 2.3)))
		4:
			for i in 11:
				var a := rng.randf() * TAU
				o.append(Vector3(sin(a), 0, cos(a)) * w.edge(a) * rng.randf_range(0.3, 0.86))
		5:
			for i in 11:
				var a := i * 0.95
				o.append(Vector3(sin(a), 0, cos(a)) * (5.0 + i * R * 0.065))
		6:
			for i in range(3, 6):
				for q in 4:
					var a := q * PI / 2.0 + PI / 4.0
					o.append(Vector3(sin(a), 0, cos(a)) * i * 2.3)
		7:
			for i in 7:
				for s in [-1, 1]:
					o.append(Vector3(4.6 * s, 0, (i - 3) * R * 0.22))
		8:
			for i in 6:
				var a := TAU * i / 6
				o.append(Vector3(sin(a), 0, cos(a)) * w.edge(a) * 0.4)
			for i in 9:
				var a := TAU * (i + 0.5) / 9
				o.append(Vector3(sin(a), 0, cos(a)) * w.edge(a) * 0.78)
		9:
			for x in range(-3, 4):
				for z in range(-3, 4):
					if (x + z) % 2 == 0 and rng.randf() < 0.62:
						o.append(Vector3(x * 5.0, 0, z * 5.0))
	return o


## 區域障礙物，回傳阻擋半徑
static func _block(k: MeshKit, kind: String, stone: Color, glow: Color, rng: RandomNumberGenerator) -> float:
	var h := rng.randf_range(1.5, 2.6)
	match kind:
		"wheat":
			if rng.randf() < 0.5:
				k.cyl(Vector3(0, 0.7, 0), 0.95, 0.65, 1.4, Color("c39a4e"), Vector3.ZERO, 10)
				k.cyl(Vector3(0, 1.65, 0), 0.8, 0.05, 0.8, Color("d8b565"), Vector3.ZERO, 10)
			else:
				k.box(Vector3(0, 0.75, 0), Vector3(1.8, 0.7, 1.1), Color("6b4a30"))
				k.box(Vector3(0, 1.2, 0), Vector3(1.6, 0.5, 0.9), Color("d8b565"), Vector3.ZERO, Vector2(0.7, 0.7))
				for s in [-1, 1]:
					k.ring(Vector3(0.5, 0.5, 0.62 * s), 0.45, 0.07, Color("4a3322"), Vector3.ZERO, 12)
			return 0.95
		"bell":
			k.box(Vector3(0, 0.25, 0), Vector3(1.6, 0.5, 0.9), stone.darkened(0.1))
			k.box(Vector3(0, 0.5 + h * 0.45, 0), Vector3(1.2, h * 0.9, 0.3), stone.lightened(0.15), Vector3.ZERO, Vector2(0.75, 1))
			k.box(Vector3(0, 0.6 + h * 0.4, 0), Vector3(0.12, h * 0.45, 0.36), glow)
			return 0.9
		"ice":
			for q in 4:
				var s := h * rng.randf_range(0.6, 1.1)
				k.cyl(Vector3(rng.randf_range(-0.5, 0.5), s * 0.45, rng.randf_range(-0.5, 0.5)), s * 0.26, 0.0, s, Color(0.55, 0.82, 1.0, 0.75), Vector3(rng.randf_range(-18, 18), 0, rng.randf_range(-18, 18)), 5)
			return 0.9
		"forge":
			k.cyl(Vector3(0, h * 0.5, 0), 0.85, 0.75, h, Color("5a3f34"), Vector3.ZERO, 10)
			for q in 2:
				k.cyl(Vector3(0, h * (0.25 + q * 0.5), 0), 0.9, 0.9, 0.16, Color("a8683a"), Vector3.ZERO, 10)
			k.cyl(Vector3(0, h, 0), 0.6, 0.6, 0.1, glow, Vector3.ZERO, 10)
			return 0.95
		"flower":
			k.cyl(Vector3(0, 0.45, 0), 0.75, 0.95, 0.9, Color("a3623e"), Vector3.ZERO, 10)
			k.ball(Vector3(0, 1.3, 0), Vector3(1.0, 0.85, 1.0), Color("4f8a45"), Vector3.ZERO, 5, 9)
			for q in 7:
				var a := q * 2.4
				k.ball(Vector3(sin(a) * 0.75, 1.2 + 0.1 * (q % 4), cos(a) * 0.75), Vector3(0.2, 0.2, 0.2), [Color("ff7ab0"), Color("ffd25a"), Color("b48bff")][q % 3], Vector3.ZERO, 3, 6)
			return 0.95
		"thorn":
			k.cyl(Vector3(0, h * 0.5, 0), 0.4, 0.14, h, Color("2a1c24"), Vector3(6, 0, 4), 6)
			for q in 6:
				k.cyl(Basis(Vector3.UP, q * 1.05) * Vector3(0, 0.5 + q * h * 0.12, 0.45), 0.11, 0.0, 1.1, Color("3a2430"), Vector3(58, q * 60, 0), 5)
			return 0.8
		"storm":
			k.box(Vector3(0, 0.3, 0), Vector3(1.2, 0.6, 1.2), stone.darkened(0.1))
			k.cyl(Vector3(0, 0.6 + h * 0.5, 0), 0.14, 0.09, h, Color("b9a55e"), Vector3.ZERO, 6)
			for q in 3:
				k.ring(Vector3(0, 0.9 + q * h * 0.25, 0), 0.42 - q * 0.08, 0.07, Color("d6c477"), Vector3(90, 0, 0), 10)
			k.ball(Vector3(0, 0.7 + h, 0), Vector3(0.26, 0.26, 0.26), glow, Vector3.ZERO, 4, 8)
			return 0.8
		"star":
			k.cyl(Vector3(0, 0.3, 0), 0.8, 0.6, 0.6, stone, Vector3.ZERO, 6)
			k.cyl(Vector3(0, 0.95, 0), 0.0, 0.42, 0.7, glow, Vector3.ZERO, 5)
			k.cyl(Vector3(0, 0.6 + h * 0.65, 0), 0.42, 0.0, h * 0.7, glow, Vector3.ZERO, 5)
			return 0.85
		"throne":
			k.box(Vector3(0, 0.2, 0), Vector3(1.4, 0.4, 1.4), Color("2c2632"))
			k.cyl(Vector3(0, 0.4 + h * 0.5, 0), 0.55, 0.42, h, Color("3a3242"), Vector3.ZERO, 8)
			k.cyl(Vector3(0, 0.4 + h * 0.55, 0), 0.54, 0.52, 0.14, glow, Vector3.ZERO, 8)
			return 0.85
		_:
			k.box(Vector3(0, 0.18, 0), Vector3(1.4, 0.36, 1.4), stone.darkened(0.15))
			k.cyl(Vector3(0, 0.36 + h * 0.5, 0), 0.52, 0.44, h, stone.lightened(0.1), Vector3.ZERO, 10)
			k.cyl(Vector3(0.08, 0.4 + h, 0), 0.5, 0.25, 0.24, Color("5f7f3e"), Vector3(6, 0, 10), 10)
			return 0.85


## 地標，回傳阻擋半徑
static func _mark(k: MeshKit, id: int, stone: Color, glow: Color, acc: Color, rng: RandomNumberGenerator) -> float:
	var dark := stone.darkened(0.3)
	var lite := stone.lightened(0.2)
	var wood := Color("5a4030")
	var gold := Color("c9a45a")
	match id:
		0:
			k.cyl(Vector3(0, 0.35, 0), 2.6, 2.5, 0.7, stone, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 0.68, 0), 2.2, 2.2, 0.08, dark, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 1.5, 0), 0.4, 0.3, 1.8, lite, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 2.35, 0), 0.4, 1.2, 0.4, stone, Vector3.ZERO, 8)
			k.ball(Vector3(0, 2.75, 0), Vector3(0.3, 0.3, 0.3), glow, Vector3.ZERO, 4, 8)
			return 2.6
		1:
			k.cyl(Vector3(0, 1.6, 0), 0.95, 0.5, 3.2, Color("4a3a34"), Vector3(3, 0, -4), 8)
			for i in 7:
				var a := i * 51.0
				k.cyl(Basis(Vector3.UP, deg_to_rad(a)) * Vector3(0, 3.2 + 0.18 * (i % 3), 0.95), 0.2, 0.04, 2.3, Color("4a3a34"), Vector3(56 - 6 * (i % 3), a, 0), 5)
				k.cyl(Basis(Vector3.UP, deg_to_rad(a + 20)) * Vector3(0, 0.16, 1.1), 0.24, 0.05, 1.5, Color("3e302c"), Vector3(82, a + 20, 0), 5)
			for i in 6:
				k.ball(Basis(Vector3.UP, i * 1.05) * Vector3(0, 3.7 + 0.2 * (i % 2), 1.7), Vector3(0.5, 0.3, 0.5), acc.darkened(0.25), Vector3.ZERO, 3, 6)
			return 1.15
		2:
			k.box(Vector3(0, 0.45, 0), Vector3(2.6, 0.9, 2.6), dark)
			k.box(Vector3(0, 1.0, 0), Vector3(2.1, 0.24, 2.1), lite)
			k.cyl(Vector3(0, 2.0, 0), 0.8, 0.55, 1.9, stone, Vector3.ZERO, 8)
			k.ball(Vector3(0, 3.0, 0), Vector3(0.85, 0.4, 0.5), stone, Vector3.ZERO, 5, 9)
			for s in [-1, 1]:
				k.cyl(Vector3(0.75 * s, 2.4, 0.3), 0.22, 0.18, 1.2, stone, Vector3(-30, 0, 12 * s), 7)
			k.box(Vector3(0, 2.0, 0.75), Vector3(0.18, 2.0, 0.1), lite)
			k.ball(Vector3(1.9, 0.45, 1.2), Vector3(0.5, 0.55, 0.5), lite, Vector3(60, 30, 0), 5, 9)
			return 1.9
		3:
			k.box(Vector3(0, 0.3, 0), Vector3(2.4, 0.6, 2.4), dark)
			k.box(Vector3(0, 2.4, 0), Vector3(1.2, 3.8, 1.2), stone, Vector3.ZERO, Vector2(0.62, 0.62))
			k.cyl(Vector3(0, 4.6, 0), 0.54, 0.0, 0.7, glow, Vector3(0, 45, 0), 4)
			for i in 4:
				k.box(Vector3(0, 1.2 + i * 0.75, 0), Vector3(0.5, 0.16, 1.3 - i * 0.1), glow)
			return 1.55
		4:
			k.cyl(Vector3(0, 1.3, 0), 1.9, 1.15, 2.3, Color("6f8a72"), Vector3(0, 0, -16), 14)
			k.ball(Vector3(0.33, 2.45, 0), Vector3(1.1, 0.7, 1.1), Color("6f8a72"), Vector3(0, 0, -16), 5, 14)
			k.cyl(Vector3(-0.2, 0.45, 0), 2.02, 1.9, 0.3, gold, Vector3(0, 0, -16), 14)
			k.ring(Vector3(0.6, 3.2, 0), 0.4, 0.12, gold, Vector3.ZERO, 12)
			return 2.1
		5:
			k.cyl(Vector3(0, 0.45, 0), 1.5, 1.5, 0.9, stone, Vector3.ZERO, 12)
			k.cyl(Vector3(0, 0.91, 0), 1.15, 1.15, 0.05, glow.darkened(0.35), Vector3.ZERO, 12)
			for s in [-1, 1]:
				k.box(Vector3(1.35 * s, 1.7, 0), Vector3(0.2, 2.6, 0.2), wood)
			k.cyl(Vector3(0, 2.9, 0), 0.1, 0.1, 3.0, wood, Vector3(0, 0, 90), 6)
			for s in [-1, 1]:
				k.box(Vector3(0, 3.2, 0.6 * s), Vector3(3.3, 0.12, 1.5), wood.lightened(0.1), Vector3(28 * s, 0, 0))
			return 1.65
		6:
			for i in 3:
				k.cyl(Vector3(0, 0.15 + i * 0.3, 0), 2.7 - i * 0.55, 2.7 - i * 0.55, 0.3, stone.lightened(0.07 * i), Vector3.ZERO, 6)
			k.box(Vector3(0, 1.35, 0), Vector3(1.9, 0.9, 1.0), lite, Vector3.ZERO, Vector2(1.12, 1.12))
			k.box(Vector3(0, 1.83, 0), Vector3(0.6, 0.06, 1.15), acc.darkened(0.45))
			for s in [-1, 1]:
				k.cyl(Vector3(0.8 * s, 2.05, 0), 0.08, 0.08, 0.45, Color("e8dcc0"), Vector3.ZERO, 6)
				k.ball(Vector3(0.8 * s, 2.4, 0), Vector3(0.1, 0.17, 0.1), Color(1, 0.6, 0.2, 0.0), Vector3.ZERO, 4, 6)
			return 2.3
		7:
			k.ball(Vector3(0, 0.3, 0), Vector3(1.9, 1.0, 1.6), dark, Vector3(0, 20, 0), 4, 8)
			k.box(Vector3(0, 2.6, 0), Vector3(0.55, 3.4, 0.14), Color("a9b2c4"), Vector3(5, 0, 8))
			k.box(Vector3(-0.3, 4.3, 0.15), Vector3(1.9, 0.26, 0.32), gold, Vector3(5, 0, 8))
			k.cyl(Vector3(-0.42, 5.0, 0.2), 0.13, 0.13, 1.1, wood, Vector3(5, 0, 8), 7)
			k.box(Vector3(0, 2.4, 0.08), Vector3(0.14, 2.6, 0.08), glow, Vector3(5, 0, 8))
			return 1.6
		8:
			k.cyl(Vector3(0, 0.35, 0), 1.6, 1.2, 0.7, stone, Vector3.ZERO, 10)
			k.cyl(Vector3(0, 1.0, 0), 0.25, 0.25, 0.8, gold, Vector3.ZERO, 8)
			for q in [[1.7, 0, 0], [1.5, 60, 30], [1.3, 90, 0], [1.1, 25, 80]]:
				k.ring(Vector3(0, 2.8, 0), q[0], 0.09, gold, Vector3(q[1], q[2], 0), 24)
			k.ball(Vector3(0, 2.8, 0), Vector3(0.45, 0.45, 0.45), glow, Vector3.ZERO, 6, 10)
			return 1.5
		9:
			k.cyl(Vector3(0, 0.2, 0), 1.9, 1.9, 0.4, dark, Vector3.ZERO, 10)
			for i in 10:
				var a := TAU * i / 10
				if i != 2:
					k.cyl(Vector3(sin(a) * 1.6, 1.8, cos(a) * 1.6), 0.07, 0.07, 3.0, Color("3c3a44"), Vector3.ZERO, 5)
			for y in [1.4, 3.2]:
				k.ring(Vector3(0, y, 0), 1.6, 0.09, Color("3c3a44"), Vector3(90, 0, 0), 20)
			k.cyl(Vector3(0, 3.7, 0), 1.75, 0.2, 0.9, Color("4a4652"), Vector3.ZERO, 10)
			k.ball(Vector3(0, 0.6, 0), Vector3(0.35, 0.3, 0.35), glow, Vector3.ZERO, 4, 7)
			return 2.0
		10:
			var bone := Color("d8cfb4")
			for i in 5:
				for s in [-1, 1]:
					k.ring(Vector3(0.0, 0.7, -2.0 + i * 0.95), 1.45 - absf(i - 1.5) * 0.16, 0.12, bone, Vector3(0, 0, 90 * s + 45), 10, 80.0)
			for i in 9:
				k.ball(Vector3(0, 2.1 - absf(i - 3.5) * 0.1, -2.4 + i * 0.6), Vector3(0.2, 0.22, 0.26), bone, Vector3.ZERO, 4, 6)
			k.box(Vector3(0, 1.3, 3.2), Vector3(0.9, 0.7, 1.3), bone, Vector3(18, 0, 0), Vector2(0.8, 0.7))
			for s in [-1, 1]:
				k.cyl(Vector3(0.5 * s, 2.1, 2.7), 0.16, 0.0, 1.3, bone, Vector3(-40, 0, -24 * s), 6)
				k.ball(Vector3(0.3 * s, 1.5, 3.65), Vector3(0.14, 0.14, 0.1), glow, Vector3.ZERO, 4, 6)
			return 1.9
		11:
			for s in [-1, 1]:
				k.box(Vector3(2.3 * s, 1.5, 0), Vector3(1.1, 3.0, 1.2), stone)
				k.box(Vector3(2.3 * s, 3.1, 0), Vector3(1.3, 0.25, 1.4), lite)
			for i in 6:
				if i == 3:
					continue
				var a := deg_to_rad(-78 + i * 31.0)
				k.box(Vector3(sin(a) * 2.2, 3.1 + cos(a) * 1.7, 0), Vector3(0.95, 0.75, 1.1), stone.lightened(0.04 * i), Vector3(0, 0, -rad_to_deg(a)))
			k.box(Vector3(0.7, 0.35, 0.8), Vector3(1.0, 0.7, 1.0), stone, Vector3(12, 30, 18))
			return 2.4
		12:
			k.box(Vector3(0, 0.2, 0), Vector3(2.2, 0.4, 3.8), dark)
			k.box(Vector3(0, 0.8, 0), Vector3(1.6, 0.9, 3.2), stone)
			k.box(Vector3(0.35, 1.4, 0.2), Vector3(1.7, 0.28, 3.3), lite, Vector3(0, 12, 6))
			k.box(Vector3(-0.62, 1.22, 0), Vector3(0.12, 0.1, 2.6), glow)
			for s in [-1, 1]:
				k.cyl(Vector3(1.3 * s, 0.9, -2.0), 0.18, 0.14, 1.8, stone, Vector3.ZERO, 6)
				k.ball(Vector3(1.3 * s, 1.95, -2.0), Vector3(0.22, 0.28, 0.22), Color(1, 0.6, 0.25, 0.0), Vector3.ZERO, 4, 6)
			return 1.85
		13:
			k.ball(Vector3(0, 0.1, 0), Vector3(2.0, 0.6, 2.0), dark, Vector3.ZERO, 4, 9)
			for i in 8:
				var a := i * 47.0
				var s := 3.9 if i == 0 else rng.randf_range(1.4, 2.8)
				var t := 0.0 if i == 0 else rng.randf_range(18, 40)
				k.cyl(Basis(Vector3.UP, deg_to_rad(a)) * Vector3(0, s * 0.46, 0.0 if i == 0 else 0.9), s * 0.17, 0.0, s, Color(acc.r, acc.g, acc.b, 0.45).lightened(0.1), Vector3(t, a, 0), 5)
			return 1.7
		14:
			k.cyl(Vector3(0, 1.7, 0), 1.3, 0.85, 3.4, stone.lightened(0.1), Vector3.ZERO, 8)
			k.cyl(Vector3(0, 3.8, 0), 1.05, 0.0, 1.0, Color("7a4a34"), Vector3.ZERO, 8)
			k.box(Vector3(0, 0.7, 1.15), Vector3(0.7, 1.4, 0.2), wood)
			for i in 4:
				if i == 1:
					continue
				var r := i * 90.0 + 24.0
				var d := Basis(Vector3.BACK, deg_to_rad(r)) * Vector3(0, 1.1, 0)
				k.box(Vector3(0, 3.0, 1.15) + d, Vector3(0.12, 2.2, 0.08), wood, Vector3(0, 0, r))
				k.box(Vector3(0, 3.0, 1.1) + d * 1.15, Vector3(0.6, 1.5, 0.04), Color("d8cdb0"), Vector3(0, 0, r))
			return 1.45
		_:
			k.cyl(Vector3(0, 0.3, 0), 2.5, 1.9, 0.6, Color("2e2628"), Vector3.ZERO, 9)
			k.cyl(Vector3(0, 0.58, 0), 1.6, 1.6, 0.1, Color(1.0, 0.45, 0.1, 0.0), Vector3.ZERO, 9)
			for i in 9:
				var a := TAU * i / 9
				k.cyl(Vector3(sin(a) * 1.95, 0.9, cos(a) * 1.95), 0.36, 0.0, 1.0 + 0.5 * (i % 3), Color("3a2e30"), Vector3(-14 * cos(a), 0, 14 * sin(a)), 5)
			return 2.4
