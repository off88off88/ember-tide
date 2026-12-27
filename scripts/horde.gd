class_name Horde
extends Node3D
## 敵群：AI、推擠、受擊物理與 MultiMesh 繪製。

const CELL := 1.8
const GRID := 80
const HALF := GRID / 2
const CAP := 340
const CHAMP := Color(1.5, 0.62, 0.55)

var battle: Battle
var foes: Array[Foe] = []
var head := PackedInt32Array()
var nxt := PackedInt32Array()
var mms := {}
var blobs: MultiMesh
var frame := 0
var attackers := 0


func setup(b: Battle, types: Array) -> void:
	battle = b
	head.resize(GRID * GRID)
	nxt.resize(CAP + 8)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/foe.gdshader")
	for t in types:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true      # 相容模式下若不開，頂點色會被乘成黑色
		mm.use_custom_data = true
		mm.mesh = FoeData.mesh(t)
		mm.instance_count = CAP if t <= FoeData.CULT else 40
		for i in mm.instance_count:
			mm.set_instance_color(i, Color.WHITE)
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-90, -5, -90), Vector3(180, 40, 180))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.high() else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mms[t] = mm
	blobs = MultiMesh.new()
	blobs.transform_format = MultiMesh.TRANSFORM_3D
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	blobs.mesh = q
	blobs.instance_count = CAP + 8
	blobs.visible_instance_count = 0
	blobs.custom_aabb = AABB(Vector3(-90, -5, -90), Vector3(180, 40, 180))
	var bi := MultiMeshInstance3D.new()
	bi.multimesh = blobs
	var bm := ShaderMaterial.new()
	bm.shader = load("res://shaders/blob.gdshader")
	bi.material_override = bm
	bi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bi)


func spawn(type: int, pos: Vector3, champ := false) -> Foe:
	if foes.size() >= CAP:
		return null
	var f := Foe.new()
	f.type = type
	f.d = FoeData.T[type]
	f.pos = Vector3(pos.x, 0, pos.z)
	f.boss = type >= FoeData.WARLORD
	f.elite = type >= FoeData.BRUTE
	f.max_hp = f.d.hp * battle.foe_hp_mul * (1.0 if f.elite else randf_range(0.8, 1.2))
	f.hp = f.max_hp
	f.atk = f.d.atk * battle.foe_atk_mul
	if champ and not f.elite:
		# 強化種：大一號、扛得住打、不會被輕易擊飛
		f.champ = true
		f.elite = true
		f.max_hp *= 4.0
		f.hp = f.max_hp
		f.atk *= 1.4
	f.phase = randf() * TAU
	f.size = 1.45 if f.champ else 1.0 if f.elite else randf_range(0.92, 1.12)
	f.side = 1.0 if randf() < 0.5 else -1.0
	f.ring = randf_range(2.6, 5.5)
	f.cd = randf_range(0.4, 2.2)
	f.poise = 100.0
	var to := battle.hero.position - f.pos
	f.yaw = atan2(to.x, to.z)
	f.id = frame + foes.size()
	foes.append(f)
	return f


func alive_count() -> int:
	var k := 0
	for f in foes:
		if f.state != Foe.DEAD:
			k += 1
	return k


func _cell(v: float) -> int:
	return clampi(int(v / CELL) + HALF, 0, GRID - 1)


func step(dt: float) -> void:
	frame += 1
	var hp := battle.hero.position
	var hero_ok := battle.hero.targetable()
	var cnt := foes.size()
	if nxt.size() < cnt:
		nxt.resize(cnt + 16)
	head.fill(-1)
	for i in cnt:
		var f := foes[i]
		if f.state == Foe.DEAD or f.state == Foe.AIR:
			continue
		var ci := _cell(f.pos.x) + _cell(f.pos.z) * GRID
		nxt[i] = head[ci]
		head[ci] = i
	attackers = 0
	for f in foes:
		if (f.state == Foe.WINDUP or f.state == Foe.SWING) and not f.elite:
			attackers += 1
	var max_att := 6 + battle.floor_n / 14
	var i := 0
	while i < foes.size():
		var f := foes[i]
		if f.state == Foe.DEAD and f.burn_out >= 1.0:
			foes[i] = foes[-1]
			foes.pop_back()
			continue
		_step_foe(f, i, dt, hp, hero_ok, max_att, cnt)
		i += 1
	_draw_all()


func _step_foe(f: Foe, i: int, dt: float, hp: Vector3, hero_ok: bool, max_att: int, cnt: int) -> void:
	f.t += dt
	f.flash = maxf(0.0, f.flash - dt * 6.0)
	if f.burning > 0.0 and f.state != Foe.DEAD:
		f.burning -= dt
		f.burn_tick -= dt
		if f.burn_tick <= 0.0:
			f.burn_tick = 0.5
			battle.fx.burst(f.pos + Vector3.UP * 0.8, Color(1, 0.45, 0.1), 2, 1.5, 0.22)
			hurt(f, battle.hero.power() * 0.22, Vector3.ZERO, 0.0, {"dot": true})
	if f.frozen > 0.0:
		f.frozen -= dt
		if f.state != Foe.DEAD and f.state != Foe.AIR:
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 5.0))
			f.pos += f.vel * dt
			_bound(f)
			return
	var to := hp - f.pos
	to.y = 0.0
	var dist := to.length()
	var dir := to / maxf(dist, 0.001)
	match f.state:
		Foe.SPAWN:
			f.burn_out = clampf(1.0 - f.t * 2.5, 0.0, 1.0)
			if f.t > 0.45:
				f.burn_out = 0.0
				f.state = Foe.CHASE
				f.t = 0.0
		Foe.CHASE:
			f.cd -= dt
			f.swing = move_toward(f.swing, 0.0, dt * 4.0)
			f.glow = 0.0
			var want := Vector3.ZERO
			var rng: float = f.d.rng
			var spd: float = f.d.spd
			if f.type == FoeData.SEAL:
				f.pitch = 0.0
				f.phase = 0.0
				f.vel = Vector3.ZERO
				return
			elif f.type == FoeData.CULT:
				if dist > rng:
					want = dir * spd
				elif dist < 6.0:
					want = -dir * spd * 0.8
				else:
					want = Vector3(dir.z, 0, -dir.x) * f.side * spd * 0.4
				if dist < rng + 2.0 and f.cd <= 0.0 and hero_ok and attackers < max_att + 2:
					_begin(f)
			else:
				var ready := f.cd <= 0.0 and (f.elite or attackers < max_att) and hero_ok
				var stop := rng * 0.8 if ready else (f.ring + (1.5 if f.elite else 0.0))
				if f.boss:
					stop = rng * 0.75
				if dist > stop:
					want = dir * spd
					if dist > 14.0:
						want *= 1.35
				elif not ready:
					want = Vector3(dir.z, 0, -dir.x) * f.side * spd * 0.35
					if dist < stop - 1.0:
						want -= dir * spd * 0.4
				if ready and dist < rng:
					_begin(f)
				elif f.boss and f.cd <= 0.0 and hero_ok and dist < 20.0:
					_begin(f)
			f.vel = f.vel.lerp(want, minf(1.0, dt * 7.0))
			var tgt := atan2(dir.x, dir.z)
			f.yaw = lerp_angle(f.yaw, tgt, minf(1.0, dt * 8.0))
			var sp := f.vel.length()
			f.phase += dt * (sp * 3.2 / sqrt(f.d.h / 1.6) + 0.6)
		Foe.WINDUP:
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 9.0))
			var w: float = f.d.wind * (0.75 if f.enraged else 1.0)
			f.swing = minf(1.0, f.t / w * 1.15)
			f.glow = minf(1.0, f.t / w)
			if f.t < w * 0.7:
				f.yaw = lerp_angle(f.yaw, atan2(dir.x, dir.z), minf(1.0, dt * 6.0))
			if f.t >= w:
				f.state = Foe.SWING
				f.t = 0.0
				_strike(f, dir, dist)
		Foe.SWING:
			f.swing = lerpf(1.0, -0.55, minf(1.0, f.t / 0.14))
			f.glow = maxf(0.0, f.glow - dt * 5.0)
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.0))
			if f.t > 0.5:
				f.state = Foe.CHASE
				f.t = 0.0
				f.cd = randf_range(1.6, 3.6)
				if f.boss:
					f.cd = randf_range(0.7, 1.4) if f.enraged else randf_range(1.3, 2.2)
				elif f.elite:
					f.cd = randf_range(1.2, 2.2)
		Foe.HURT:
			f.glow = 0.0
			f.swing = lerpf(f.swing, 0.25, minf(1.0, dt * 12.0))
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.5))
			f.pitch = -0.35 * maxf(0.0, 1.0 - f.t / 0.35)
			if f.t > (0.4 if not f.boss else 1.6):
				f.state = Foe.CHASE
				f.t = 0.0
				f.pitch = 0.0
		Foe.AIR:
			f.glow = 0.0
			f.vel.y -= 24.0 * dt
			f.pitch += f.spin * dt
			f.pos += f.vel * dt
			if f.pos.y <= 0.0 and f.vel.y < 0.0:
				f.pos.y = 0.0
				if f.hp <= 0.0:
					_die(f)
				elif f.vel.y < -7.0 and f.spin != 0.0:
					f.vel.y *= -0.32
				else:
					f.state = Foe.DOWN
					f.t = 0.0
					f.vel.y = 0.0
					f.pitch = -PI / 2.0
			_bound(f)
			return
		Foe.DOWN:
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 5.0))
			if f.t > 0.7:
				f.pitch = lerpf(f.pitch, 0.0, minf(1.0, dt * 10.0))
			if f.t > 1.05:
				f.pitch = 0.0
				f.state = Foe.CHASE
				f.t = 0.0
				f.cd = maxf(f.cd, 0.6)
		Foe.DEAD:
			f.burn_out = clampf((f.t - 0.12) / 0.55, 0.0, 1.0)
			f.pitch = lerpf(f.pitch, -PI / 2.0, minf(1.0, dt * 9.0))
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 4.0))
			f.pos += f.vel * dt
			return
	# 推擠：每隔一幀輪流計算
	if (i + frame) % 2 == 0:
		var cx := _cell(f.pos.x)
		var cz := _cell(f.pos.z)
		var push := Vector3.ZERO
		var r: float = f.d.rad
		var seen := 0
		for gz in range(maxi(0, cz - 1), mini(GRID, cz + 2)):
			for gx in range(maxi(0, cx - 1), mini(GRID, cx + 2)):
				var j := head[gx + gz * GRID]
				while j >= 0 and seen < 14:
					if j != i and j < foes.size():
						var o := foes[j]
						var dx := f.pos.x - o.pos.x
						var dz := f.pos.z - o.pos.z
						var rr: float = r + o.d.rad
						var q := dx * dx + dz * dz
						if q < rr * rr and q > 0.0001:
							var l := sqrt(q)
							var m := (rr - l) / l * (0.15 if f.elite and not o.elite else 0.5)
							push.x += dx * m
							push.z += dz * m
							seen += 1
					j = nxt[j]
		f.pos += push.limit_length(0.35)
		if dist < r + 0.45 and not battle.hero.ghost():
			f.pos -= dir * (r + 0.45 - dist)
	f.pos += f.vel * dt
	_bound(f)


func _bound(f: Foe) -> void:
	var flat := Vector2(f.pos.x, f.pos.z)
	if flat.length() > battle.world._inner - f.d.rad:
		f.pos = battle.world.limit(f.pos, f.d.rad)
	if f.boss or f.type == FoeData.SEAL or (frame + f.id) % 2 == 0:
		return
	# 繞過障礙物：推出去的同時往側邊滑
	for s in battle.world.solids:
		var dx: float = f.pos.x - s[0].x
		var dz: float = f.pos.z - s[0].z
		var rr: float = s[1] + f.d.rad * 0.7
		var q := dx * dx + dz * dz
		if q < rr * rr and q > 0.0001:
			var l := sqrt(q)
			var k := rr / l
			f.pos.x = s[0].x + dx * k + dz / l * 0.07 * f.side
			f.pos.z = s[0].z + dz * k - dx / l * 0.07 * f.side


func _begin(f: Foe) -> void:
	f.state = Foe.WINDUP
	f.t = 0.0
	if not f.elite:
		attackers += 1
	if f.boss:
		battle.boss_begin(f)
	elif f.elite:
		var fwd := Vector3(sin(f.yaw), 0, cos(f.yaw))
		battle.warn(f.pos + fwd * f.d.rng * 0.65, f.d.rng * 0.85, f.d.wind, f.atk, f)


func _strike(f: Foe, dir: Vector3, dist: float) -> void:
	if f.boss:
		return
	if f.elite:
		f.vel = Vector3(sin(f.yaw), 0, cos(f.yaw)) * 3.0
		return   # 傷害由預警圈結算
	if f.type == FoeData.CULT:
		battle.foe_shot(f.pos + Vector3.UP * 1.3, dir, 8.5, f.atk)
		return
	var fwd := Vector3(sin(f.yaw), 0, cos(f.yaw))
	f.vel = fwd * (9.0 if f.type == FoeData.HOUND else 4.0)
	if dist < f.d.rng + 0.7 and fwd.dot(dir) > 0.35 and battle.hero.position.y < 1.4:
		battle.hero.take_hit(f.atk, dir)


## 對單一敵人造成傷害。o: up 擊飛高度, dot 持續傷害, freeze, burn
func hurt(f: Foe, dmg: float, dir: Vector3, kb: float, o := {}) -> bool:
	if f.state == Foe.DEAD or f.state == Foe.SPAWN and f.boss:
		return false
	if f.hp <= 0.0:
		return false
	var crit := false
	var dot: bool = o.get("dot", false)
	if not dot:
		f.hits += 1
		crit = randf() < battle.mods.crit
		dmg *= randf_range(0.9, 1.1) * (2.0 if crit else 1.0)
		if f.frozen > 0.0:
			dmg *= 1.25
	f.hp -= dmg
	f.flash = 0.35 if dot else 1.0
	if o.has("freeze") and not f.boss:
		f.frozen = maxf(f.frozen, o.freeze * (0.5 if f.elite else 1.0))
	if o.has("burn") or (not dot and battle.mods.burn > 0.0 and randf() < battle.mods.burn):
		f.burning = maxf(f.burning, 3.0)
	battle.on_damage(f, dmg, crit, dot)
	var up: float = o.get("up", 0.0)
	if f.hp <= 0.0:
		f.hp = 0.0
		f.frozen = 0.0
		battle.on_kill(f)
		if f.boss or dot or f.type == FoeData.SEAL:
			_die(f)
		else:
			# 擊殺一定會飛出去，這是無雙的手感來源
			f.state = Foe.AIR
			f.t = 0.0
			f.vel = dir * (kb + randf_range(2.0, 6.0)) * (0.5 if f.elite else 1.0)
			f.vel.y = maxf(up, 4.0) + randf_range(0.0, 3.5)
			f.spin = -randf_range(5.0, 11.0)
		return true
	if dot:
		return false
	if f.elite:
		f.poise -= (8.0 + kb * 1.5 + up * 2.0) * (0.35 if f.boss else 1.0)
		if f.poise <= 0.0 and f.type != FoeData.SEAL:
			f.poise = 100.0
			f.state = Foe.HURT
			f.t = 0.0
			f.vel = dir * 5.0
			battle.cancel_warn(f)
			battle.fx.ring(f.pos + Vector3.UP * 0.2, 4.0, Color(1, 0.9, 0.5))
			battle.hud.popup(f.pos + Vector3.UP * f.d.h, "破防！", Color("ffe28a"), 30)
		return false
	if up > 0.5:
		f.state = Foe.AIR
		f.t = 0.0
		f.vel = dir * kb
		f.vel.y = up * randf_range(0.85, 1.15)
		f.spin = -randf_range(3.0, 7.0)
		f.pos.y = maxf(f.pos.y, 0.05)
	elif f.state == Foe.AIR:
		f.vel = dir * kb * 0.6
		f.vel.y = 4.5
	else:
		f.state = Foe.HURT
		f.t = 0.0
		f.vel = dir * kb
	return false


func _die(f: Foe) -> void:
	f.state = Foe.DEAD
	f.t = 0.0
	f.vel *= 0.4
	f.vel.y = 0.0
	f.frozen = 0.0
	battle.fx.burst(f.pos + Vector3.UP * 0.5, Color(1.0, 0.42, 0.12), 40 if f.elite else 5, 7.0 if f.elite else 3.0, 0.34 if f.elite else 0.26)


## 範圍判定，回傳命中數。half 是半角（弧度），PI 代表整圈
func hit_arc(at: Vector3, yaw: float, r: float, half: float, dmg: float, kb: float, o := {}) -> int:
	var hits := 0
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var cosh_ := cos(half)
	battle.world.gim.struck(at, r)
	for f in foes:
		if f.state == Foe.DEAD or f.hp <= 0.0 or f.pos.y > maxf(5.0, at.y + 3.5):
			continue
		var dx := f.pos.x - at.x
		var dz := f.pos.z - at.z
		var rr: float = r + f.d.rad
		var q := dx * dx + dz * dz
		if q > rr * rr:
			continue
		var l := sqrt(q)
		var dd := Vector3(dx / maxf(l, 0.001), 0, dz / maxf(l, 0.001))
		if half < PI and l > 0.9 and dd.dot(fwd) < cosh_:
			continue
		var k := dd if not o.has("pull") else -dd * minf(1.0, l * 0.4)
		if not o.has("pull") and half < PI:
			k = (dd + fwd).normalized()
		hurt(f, dmg, k, kb, o)
		hits += 1
	return hits


func hit_line(at: Vector3, yaw: float, length: float, width: float, dmg: float, kb: float, o := {}) -> int:
	var hits := 0
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	battle.world.gim.struck(at + fwd * length * 0.5, length * 0.5)
	for f in foes:
		if f.state == Foe.DEAD or f.hp <= 0.0:
			continue
		var rel := f.pos - at
		var along := rel.x * fwd.x + rel.z * fwd.z
		if along < -0.6 or along > length + f.d.rad:
			continue
		var off := rel.x * fwd.z - rel.z * fwd.x
		if absf(off) > width + f.d.rad:
			continue
		hurt(f, dmg, (fwd + Vector3(fwd.z, 0, -fwd.x) * signf(off) * 0.4).normalized(), kb, o)
		hits += 1
	return hits


func nearest(at: Vector3, r: float, yaw := 0.0, bias := 0.0) -> Foe:
	var best: Foe = null
	var bq := r * r
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	for f in foes:
		if f.state == Foe.DEAD or f.hp <= 0.0 or f.state == Foe.SPAWN:
			continue
		var rel := f.pos - at
		rel.y = 0
		var q := rel.length_squared()
		if q > r * r:
			continue
		if bias > 0.0:
			q *= 1.0 + bias * (1.0 - rel.normalized().dot(fwd))
		if q < bq:
			bq = q
			best = f
	return best


## 把落後太遠的雜兵移到玩家附近，維持包圍感
func recycle(hp: Vector3, far: float) -> void:
	for f in foes:
		if not f.elite and f.state == Foe.CHASE and f.pos.distance_squared_to(hp) > far * far:
			f.pos = battle.spawn_point(12.0, 20.0)
			f.state = Foe.SPAWN
			f.t = 0.0


func _draw_all() -> void:
	var count := {}
	for t in mms:
		count[t] = 0
	var bi := 0
	for f in foes:
		if not mms.has(f.type):
			continue
		var idx: int = count[f.type]
		var mm: MultiMesh = mms[f.type]
		if idx >= mm.instance_count:
			continue
		var s := f.size
		if f.state == Foe.DEAD or f.state == Foe.SPAWN:
			s *= maxf(0.02, 1.0 - f.burn_out)
		var b := Basis(Vector3.UP, f.yaw)
		var p := f.pos
		if f.pitch != 0.0:
			b = b * Basis(Vector3.RIGHT, f.pitch)
			if f.state == Foe.AIR:
				p += Vector3.UP * f.d.h * 0.45 - b.y * f.d.h * 0.45
			else:
				p.y += 0.22 * minf(1.0, absf(f.pitch))
		mm.set_instance_color(idx, CHAMP if f.champ else Color.WHITE)
		mm.set_instance_transform(idx, Transform3D(b.scaled(Vector3(s, s, s)), p))
		var z := f.flash
		if z < 0.02:
			z = -2.0 if f.frozen > 0.0 else -minf(f.glow, 1.0)
		mm.set_instance_custom_data(idx, Color(f.phase, f.swing, z, f.burn_out if f.state == Foe.DEAD else 0.0))
		count[f.type] = idx + 1
		if f.champ and randf() < 0.05:
			battle.fx.mote(f.pos + Vector3(randf_range(-0.4, 0.4), f.d.h * 1.2, randf_range(-0.4, 0.4)), Vector3(0, 1.5, 0), Color(1, 0.3, 0.1), 0.6, 0.35)
		var bs: float = f.d.rad * 1.35 * s / (1.0 + f.pos.y * 0.25)
		blobs.set_instance_transform(bi, Transform3D(Basis().scaled(Vector3(bs, 1, bs)), Vector3(f.pos.x, 0.03, f.pos.z)))
		bi += 1
	for t in mms:
		mms[t].visible_instance_count = count[t]
	blobs.visible_instance_count = bi
