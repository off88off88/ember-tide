class_name Gimmicks
extends Node3D
## 場地機關：爆燃桶、火柱、落雷、冰面、泥沼、治療泉、彈跳台、旋刃。
## 火柱、落雷與旋刃對敵我都有效，可以引怪去踩。

var items: Array[Dictionary] = []
var world: World
var bolt_t := 0.0
var bolts := false


func build(w: World, kinds: Array, rng: RandomNumberGenerator, acc: Color) -> void:
	world = w
	for k in kinds:
		match k:
			"barrel":
				for i in 7: _add("barrel", rng, 1.0, 0.7)
			"vent":
				for i in 6: _add("vent", rng, 1.6, 1.7)
			"bolt": bolts = true
			"ice":
				for i in 4: _patch("ice", rng, Color("a9bfc8"))
			"mud":
				for i in 4: _patch("mud", rng, Color("3a2e22"))
			"spring":
				for i in 2: _add("spring", rng, 1.4, 1.5)
			"pad":
				for i in 4: _add("pad", rng, 1.2, 1.1)
			"blade":
				for i in 2: _add("blade", rng, 3.0, 4.2)
	for q in items:
		var n := MeshInstance3D.new()
		n.mesh = _mesh(q.k, acc, q.r)
		n.material_override = MeshKit.prop()
		n.position = q.pos
		add_child(n)
		q["n"] = n


func _add(k: String, rng: RandomNumberGenerator, gap: float, r: float) -> void:
	var p := world.free_spot(rng, gap)
	if p == Vector3.INF:
		return
	for q in items:
		if q.pos.distance_to(p) < gap * 2.0:
			return
	items.append({"k": k, "pos": p, "r": r, "t": rng.randf() * 4.0, "n": null, "left": 3, "hit": 0.0, "cd": 0.0})


func _patch(k: String, rng: RandomNumberGenerator, col: Color) -> void:
	var r := rng.randf_range(2.6, 4.2)
	var p := world.free_spot(rng, r * 0.55)
	if p == Vector3.INF:
		return
	world.patches.append({"k": k, "pos": p, "r": r})
	# 不規則的薄片
	var m := MeshKit.new()
	for i in 5:
		var a := TAU * i / 5 + rng.randf()
		var o := Vector3(sin(a), 0, cos(a)) * r * 0.42
		m.cyl(o + Vector3(0, 0.012 + i * 0.002, 0), r * 0.6, r * 0.57, 0.03, col.lightened(0.03 * i), Vector3.ZERO, 14)
	m.cyl(Vector3(0, 0.03, 0), r * 0.62, r * 0.6, 0.03, col.lightened(0.12 if k == "ice" else 0.05), Vector3.ZERO, 14)
	var n := MeshInstance3D.new()
	n.mesh = m.mesh()
	n.material_override = MeshKit.toon()
	n.position = p
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func _mesh(k: String, acc: Color, r: float) -> ArrayMesh:
	var m := MeshKit.new()
	var iron := Color("4a4650")
	match k:
		"barrel":
			m.cyl(Vector3(0, 0.3, 0), 0.4, 0.5, 0.6, Color("9a3a24"), Vector3.ZERO, 10)
			m.cyl(Vector3(0, 0.85, 0), 0.5, 0.4, 0.5, Color("9a3a24"), Vector3.ZERO, 10)
			for y in [0.25, 0.9]:
				m.cyl(Vector3(0, y, 0), 0.5, 0.5, 0.1, iron, Vector3.ZERO, 10)
			m.box(Vector3(0, 0.58, 0), Vector3(0.36, 0.36, 1.02), Color(1.0, 0.6, 0.15, 0.1), Vector3(0, 0, 45))
			m.cyl(Vector3(0, 1.2, 0), 0.05, 0.03, 0.25, Color(1.0, 0.7, 0.3, 0.0), Vector3(0, 0, 14), 5)
		"vent":
			m.ring(Vector3(0, 0.06, 0), r * 0.8, 0.14, iron, Vector3(90, 0, 0), 16)
			for i in 4:
				m.box(Vector3(0, 0.06, 0), Vector3(r * 1.5, 0.1, 0.12), iron, Vector3(0, i * 45, 0))
			m.cyl(Vector3(0, 0.02, 0), r * 0.75, r * 0.75, 0.03, Color(0.8, 0.25, 0.05, 0.4), Vector3.ZERO, 14)
		"spring":
			m.ring(Vector3(0, 0.14, 0), r, 0.2, Color("a9b4a8"), Vector3(90, 0, 0), 14)
			m.cyl(Vector3(0, 0.1, 0), r * 0.95, r * 0.95, 0.05, Color(0.35, 1.0, 0.6, 0.35), Vector3.ZERO, 14)
			for i in 5:
				var a := TAU * i / 5
				m.cyl(Vector3(sin(a) * r, 0.4, cos(a) * r), 0.13, 0.0, 0.7, Color(0.5, 1.0, 0.7, 0.2), Vector3.ZERO, 5)
		"pad":
			m.cyl(Vector3(0, 0.09, 0), r, r * 0.9, 0.18, iron.lightened(0.15), Vector3.ZERO, 8)
			m.ring(Vector3(0, 0.2, 0), r * 0.72, 0.08, Color(0.4, 0.9, 1.0, 0.0), Vector3(90, 0, 0), 16)
			for i in 3:
				m.box(Vector3(0, 0.2, 0.3 - i * 0.28), Vector3(0.5 - i * 0.1, 0.04, 0.12), Color(0.4, 0.9, 1.0, 0.0))
		"blade":
			m.cyl(Vector3(0, 0.35, 0), 0.5, 0.36, 0.7, iron, Vector3.ZERO, 8)
			m.cyl(Vector3(0, 0.75, 0), 0.24, 0.0, 0.4, Color(acc, 0.2), Vector3.ZERO, 6)
			for s in [-1, 1]:
				m.box(Vector3(r * 0.5 * s, 0.5, 0), Vector3(r, 0.07, 0.42), Color("b9c0cc"), Vector3.ZERO)
				m.box(Vector3(r * 0.5 * s, 0.5, 0.2 * s), Vector3(r, 0.09, 0.07), Color(1.0, 0.45, 0.25, 0.2))
	return m.mesh()


## 玩家攻擊掃到的範圍：引爆桶子
func struck(at: Vector3, r: float) -> void:
	for q in items:
		if q.k == "barrel" and q.left > 0 and q.hit <= 0.0 and Vector2(q.pos.x - at.x, q.pos.z - at.z).length() < r + 0.6:
			q.hit = 0.12


func step(dt: float, b: Battle) -> void:
	var h := b.hero
	var hp := h.position
	var foe := b.foe_atk_mul
	var pw := h.power()
	for q in items:
		q.t += dt
		q.cd = maxf(0.0, q.cd - dt)
		var d := Vector2(hp.x - q.pos.x, hp.z - q.pos.z).length()
		match q.k:
			"barrel":
				if q.left > 0 and q.hit > 0.0:
					q.hit -= dt
					if q.hit <= 0.0:
						q.left = 0
						q.n.visible = false
						b.fx.ring(q.pos, 5.0, Moves.FIRE)
						b.fx.pillar(q.pos, 2.0, 5.5, Moves.FIRE, 0.5)
						b.fx.burst(q.pos + Vector3.UP, Moves.FIRE, 22, 11.0, 0.5)
						Snd.play("boom", 0.9)
						b.on_swing(b.horde.hit_arc(q.pos, 0, 4.6, PI, pw * 3.2, 12.0, {"up": 10.0, "burn": true}), true)
			"vent":
				var c: float = fmod(q.t, 4.6)
				if c > 2.6 and c < 3.6 and randf() < 0.35:
					b.fx.mote(q.pos + Vector3(randf_range(-0.8, 0.8), 0.2, randf_range(-0.8, 0.8)), Vector3(0, 2.4, 0), Color(1, 0.5, 0.2), 0.5, 0.35)
				if c >= 3.6 and q.cd <= 0.0:
					q.cd = 1.5
					b.fx.pillar(q.pos, q.r * 0.9, 6.0, Moves.FIRE, 0.8, 5.0)
					b.horde.hit_arc(q.pos, 0, q.r, PI, pw * 1.6, 2.0, {"up": 9.0, "burn": true})
					if d < q.r + 0.2:
						h.take_hit(12.0 * foe, Vector3(hp.x - q.pos.x, 0, hp.z - q.pos.z).normalized())
					if d < 14.0:
						Snd.play("fire", 0.4)
			"spring":
				if q.left > 0 and d < q.r and not h.air and h.hp < h.max_hp * 0.92 and q.cd <= 0.0 and h.targetable():
					q.left -= 1
					q.cd = 5.0
					h.heal(0.22)
					b.fx.pillar(q.pos, 1.5, 4.0, Color(0.4, 1.0, 0.55), 0.9)
					Snd.play("level", 0.5)
					if q.left == 0:
						q.n.scale = Vector3(1, 0.25, 1)
			"pad":
				if d < q.r and hp.y < 0.3 and q.cd <= 0.0 and h.state in ["move", "act", "dodge"] and h.move_id != "ult":
					q.cd = 0.8
					h.launch(17.5)
					b.fx.ring(q.pos, 2.6, Color(0.4, 0.9, 1.0), 0.4)
					b.fx.pillar(q.pos, 0.9, 5.0, Color(0.4, 0.9, 1.0), 0.4)
					Snd.play("wind", 0.7)
			"blade":
				q.n.rotation.y += dt * 2.6
				if q.cd <= 0.0:
					q.cd = 0.1
					var dir := Vector3(cos(q.n.rotation.y), 0, -sin(q.n.rotation.y))
					for s in [-1.0, 1.0]:
						var yaw := atan2(dir.x * s, dir.z * s)
						if fmod(q.t, 0.4) < 0.12:
							b.horde.hit_line(q.pos, yaw, q.r, 0.35, pw * 0.7, 5.0, {"up": 3.0, "trap": true})
						if hp.y < 0.7 and d < q.r + 0.2:
							var rel := Vector3(hp.x - q.pos.x, 0, hp.z - q.pos.z)
							var along := rel.dot(dir * s)
							if along > 0.3 and absf(rel.x * dir.z - rel.z * dir.x) < 0.5:
								h.take_hit(9.0 * foe, rel.normalized())
	if bolts and not b.cleared and b.hero.targetable():
		bolt_t -= dt
		if bolt_t <= 0.0:
			bolt_t = randf_range(1.6, 3.0)
			var a := randf() * TAU
			var at := world.limit(hp + Vector3(sin(a), 0, cos(a)) * randf_range(0.0, 8.0), 1.0)
			at.y = 0.0
			b.fx.warn(at, 2.4, 0.95)
			b.later(0.95, func():
				b.fx.bolt(at + Vector3(randf_range(-2, 2), 16, 0), at, Moves.VOLT)
				b.fx.ring(at, 2.8, Moves.VOLT, 0.35)
				b.fx.burst(at + Vector3.UP * 0.3, Moves.VOLT, 10, 8.0, 0.35)
				Snd.play("thunder", 0.5)
				b.horde.hit_arc(at, 0, 2.4, PI, pw * 2.2, 3.0, {"up": 8.0})
				if hero_near(b, at, 2.4) and b.hero.position.y < 0.9:
					b.hero.take_hit(14.0 * foe, Vector3.BACK))


func hero_near(b: Battle, at: Vector3, r: float) -> bool:
	return Vector2(b.hero.position.x - at.x, b.hero.position.z - at.z).length() < r + 0.2
