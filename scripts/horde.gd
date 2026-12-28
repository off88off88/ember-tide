class_name Horde
extends Node3D
## 敵群：AI、推擠、受擊物理與 MultiMesh 繪製。

const CELL := 1.8
const GRID := 80
const HALF := GRID / 2
const CAP := 340
const FLY_H := 2.5
const BOOM_R := 3.0
## 每一倍率的攻擊能削掉多少架勢（滿 100）；控制技最多
const POISE := {"J": 4.0, "K": 6.4, "U": 23.0, "I": 6.0, "X": 5.0}
const DIRT := Color(0.42, 0.33, 0.24)
const CHAMP := Color(1.5, 0.62, 0.55)

var battle: Battle
var foes: Array[Foe] = []
var head := PackedInt32Array()
var nxt := PackedInt32Array()
var mms := {}
var blobs: MultiMesh
var frame := 0
var attackers := 0
var special := 0           # 正在使用特殊攻擊的數量
var src := ""              # 目前結算的攻擊屬於哪個鍵（J K U I，X 為大招與奧義，空字串為機關）
var airborne := false      # 玩家從空中出招
var clank_t := 0.0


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
		mm.instance_count = CAP if t <= FoeData.CULT else (110 if t < FoeData.BRUTE else 40)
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
	f.max_hp = f.d.hp * battle.foe_hp_mul * (0.78 if f.boss else 1.0 if f.elite else randf_range(0.8, 1.2))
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
	f.fly = type == FoeData.BAT
	f.shield = type == FoeData.GUARD
	if f.fly:
		f.pos.y = FLY_H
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
		if f.state == Foe.DEAD or f.state == Foe.AIR or f.state == Foe.BURROW or f.fly:
			continue
		var ci := _cell(f.pos.x) + _cell(f.pos.z) * GRID
		nxt[i] = head[ci]
		head[ci] = i
	attackers = 0
	special = 0
	clank_t -= dt
	for f in foes:
		if f.state in [Foe.WINDUP, Foe.SWING, Foe.RUSH, Foe.BURROW] and not f.elite:
			if f.d.ai == "melee":
				attackers += 1
			else:
				special += 1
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
			elif f.d.has("near"):
				# 會保持距離的：遠程、衝撞、飛行、祭司
				if f.fly:
					f.pos.y = move_toward(f.pos.y, FLY_H + sin(f.phase) * 0.25, dt * 3.5)
				if dist > rng:
					want = dir * spd
				elif dist < f.d.near:
					want = -dir * spd * 0.8
				else:
					want = Vector3(dir.z, 0, -dir.x) * f.side * spd * (0.7 if f.fly else 0.4)
				if dist < rng + 2.0 and f.cd <= 0.0 and hero_ok and special < 4 + battle.floor_n / 16 and (not f.fly or f.pos.y > 2.0):
					_begin(f)
			elif f.type == FoeData.MOLE and f.cd <= 0.0 and dist > 3.0 and hero_ok and special < 5 + battle.floor_n / 16:
				f.state = Foe.BURROW
				f.t = 0.0
				battle.fx.burst(f.pos, DIRT, 10, 5.0, 0.35)
			else:
				var ready := f.cd <= 0.0 and (f.elite or (attackers < max_att if f.d.ai == "melee" else special < 5 + battle.floor_n / 16)) and hero_ok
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
			if f.d.ai == "bomb" and int(f.t * 12.0) % 2 == 0:
				f.flash = 0.5
			f.swing = minf(1.0, f.t / w * 1.15)
			f.glow = minf(1.0, f.t / w)
			if f.t < w * 0.7 and not f.d.ai in ["charge", "dive", "pounce"]:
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
		Foe.RUSH:
			_rush(f, dt, hp)
			return
		Foe.BURROW:
			f.pos += dir * 6.5 * dt
			_bound(f)
			if randf() < 0.5:
				battle.fx.mote(f.pos + Vector3(randf_range(-0.3, 0.3), 0.15, randf_range(-0.3, 0.3)), Vector3(0, 1.4, 0), DIRT, 0.4, 0.55)
			if dist < 1.0 or f.t > 3.0:
				# 鑽出：腳下冒出預警圈
				f.state = Foe.WINDUP
				f.t = 0.0
				f.aim = f.pos
				battle.warn(f.pos, 1.9, f.d.wind, f.atk, f)
			return
		Foe.BROKEN:
			f.glow = 0.0
			f.swing = 0.2
			f.vel = f.vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.0))
			var left := f.broken_t - f.t
			f.pitch = lerpf(f.pitch, -1.15 if left > 0.35 and f.d.ai != "charge" else 0.0, minf(1.0, dt * 9.0))
			if randf() < 0.25:
				var a := battle.floor_time * 5.0 + f.phase
				battle.fx.mote(f.pos + Vector3(sin(a) * 0.5, f.d.h * f.size * 0.8 + 0.4, cos(a) * 0.5), Vector3.ZERO, Color(1, 0.9, 0.4), 0.35, 0.32)
			if left <= 0.0:
				f.state = Foe.CHASE
				f.t = 0.0
				f.pitch = 0.0
				f.poise = 100.0
				f.cd = 0.8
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
			if f.t > (1.05 if not f.fly else 2.4):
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
	var hp := battle.hero.position
	var to := Vector3(hp.x - f.pos.x, 0, hp.z - f.pos.z)
	var far := to.length()
	if not f.elite:
		if f.d.ai == "melee":
			attackers += 1
		else:
			special += 1
	if f.boss:
		battle.boss_begin(f)
		return
	match f.d.ai:
		"charge", "dive":
			f.yaw = atan2(to.x, to.z)
			var run := 13.0 if f.d.ai == "charge" else far + 4.0
			f.aim = battle.world.limit(f.pos + to / maxf(far, 0.01) * run, f.d.rad)
			f.aim.y = 0.0
			battle.fx.lane(Vector3(f.pos.x, 0, f.pos.z), f.aim, f.d.rad * f.size + 0.35, f.d.wind + 0.1)
			Snd.play("warn", 0.25)
		"pounce":
			f.yaw = atan2(to.x, to.z)
			f.aim = battle.world.limit(Vector3(hp.x, 0, hp.z) + battle.hero.vel * 0.25, f.d.rad)
			f.aim.y = 0.0
			battle.warn(f.aim, 1.7, f.d.wind + 0.42, f.atk, f)
		"bomb":
			battle.fx.warn(f.pos, BOOM_R, f.d.wind)
			Snd.play("warn", 0.3)
		"priest":
			battle.fx.pillar(f.pos, 0.9, 5.0, Color(0.5, 1.0, 0.6), f.d.wind)
		"melee":
			if f.type == FoeData.BRUTE and f.pattern % 2 == 1:
				# 石殼巨怪：往前捶出一整排地裂
				for i in 5:
					battle.warn(f.pos + to / maxf(far, 0.01) * (2.0 + i * 2.1), 1.6, f.d.wind + 0.2 + i * 0.1, f.atk, f)
				f.pattern += 1
				return
			if f.type == FoeData.CAPTAIN:
				_captain(f, to / maxf(far, 0.01), far)
				f.pattern += 1
				return
	f.pattern += 1
	if f.elite and f.d.ai == "melee":
		var fwd := Vector3(sin(f.yaw), 0, cos(f.yaw))
		battle.warn(f.pos + fwd * f.d.rng * 0.65, f.d.rng * 0.85, f.d.wind, f.atk, f)


func _strike(f: Foe, dir: Vector3, dist: float) -> void:
	if f.boss:
		return
	var fwd := Vector3(sin(f.yaw), 0, cos(f.yaw))
	match f.d.ai:
		"orb":
			f.pattern += 1
			if f.pattern % 3 == 0:
				# 第三次改成腳下火柱
				battle.warn(battle.hero.position, 2.1, 1.0, f.atk * 1.2, null)
			else:
				battle.foe_shot(f.pos + Vector3.UP * 1.3, dir, 8.5, f.atk)
			return
		"lob":
			battle.lob(f.pos + Vector3.UP * 1.4, battle.hero.position + battle.hero.vel * 0.45, 2.0, f.atk)
			return
		"charge", "dive", "pounce":
			f.state = Foe.RUSH
			f.from = f.pos
			f.touched = false
			Snd.play("dash", 0.5)
			return
		"mole":
			battle.fx.burst(f.pos, DIRT, 14, 8.0, 0.4)
			return   # 傷害由預警圈結算
		"bomb":
			f.hp = 0.0
			_die(f)
			battle.on_kill(f)
			return
		"priest":
			_pray(f)
			return
	if f.elite and not f.champ or f.champ and f.d.ai == "melee":
		f.vel = fwd * 3.0
		return   # 傷害由預警圈結算
	f.vel = fwd * (8.0 if f.type == FoeData.BONE else 4.0)
	if dist < f.d.rng + 0.7 and fwd.dot(dir) > 0.35 and battle.hero.position.y < 1.4:
		battle.hero.take_hit(f.atk, dir)


## 隊長：橫掃、突進、號令三招輪流
func _captain(f: Foe, dir: Vector3, far: float) -> void:
	match f.pattern % 3:
		0:
			battle.warn(f.pos + dir * f.d.rng * 0.65, f.d.rng * 0.85, f.d.wind, f.atk, f)
		1:
			var length := minf(far + 3.0, 12.0)
			var start := f.pos
			battle.fx.lane(f.pos, f.pos + dir * length, 1.3, f.d.wind + 0.15)
			for i in 6:
				battle.later(f.d.wind + 0.1 + i * 0.045, func():
					f.pos = battle.world.limit(start + dir * length * (i + 1) / 6.0, f.d.rad)
					if f.pos.distance_to(battle.hero.position) < 1.9:
						battle.hero.take_hit(f.atk, dir, true), f)
		2:
			battle.fx.ring(f.pos, 6.0, Color(1, 0.5, 0.2), f.d.wind)
			Snd.play("horn", 0.6)
			battle.later(f.d.wind, func():
				for i in 4:
					var a := TAU * i / 4.0
					spawn(FoeData.GUARD if i % 2 else FoeData.SLING, battle.world.clamp_pos(f.pos + Vector3(sin(a), 0, cos(a)) * 2.6, 0.7)), f)


## 祭司：替附近同伴補血，隔次改召喚小鬼
func _pray(f: Foe) -> void:
	var g := Color(0.5, 1.0, 0.6)
	if f.pattern % 2 == 0 and foes.size() < CAP - 20:
		for i in 3:
			var a := TAU * i / 3.0
			spawn(FoeData.IMP, battle.world.clamp_pos(f.pos + Vector3(sin(a), 0, cos(a)) * 1.8, 0.7))
		battle.fx.ring(f.pos, 3.0, Color(1.0, 0.5, 0.25), 0.6)
		return
	battle.fx.ring(f.pos, 8.0, g, 0.7)
	for o in foes:
		if o != f and o.alive() and o.hp > 0.0 and o.hp < o.max_hp and o.pos.distance_squared_to(f.pos) < 64.0:
			o.hp = minf(o.max_hp, o.hp + o.max_hp * (0.05 if o.boss else 0.35))
			battle.fx.pillar(o.pos, 0.5, 2.4, g, 0.5)


## 衝刺、俯衝、跳撲的移動
func _rush(f: Foe, dt: float, hp: Vector3) -> void:
	var kind: String = f.d.ai
	var span := Vector3(f.aim.x - f.from.x, 0, f.aim.z - f.from.z)
	var dur := 0.42 if kind == "pounce" else span.length() / (15.0 if kind == "charge" else 13.0)
	var u := minf(1.0, f.t / maxf(0.1, dur))
	var last := f.pos
	f.pos = f.from + span * u
	f.phase += dt * 16.0
	match kind:
		"pounce": f.pos.y = 4.0 * u * (1.0 - u) * 1.7
		"dive": f.pos.y = lerpf(f.from.y, 0.25, sin(minf(1.0, u * 1.35) * PI / 2.0))
	if kind != "pounce":
		if randf() < 0.6:
			battle.fx.mote(f.pos + Vector3.UP * 0.3, -span.normalized() * 2.0, DIRT if kind == "charge" else Color(1, 0.5, 0.25), 0.35, 0.5)
		var to := Vector3(hp.x - f.pos.x, 0, hp.z - f.pos.z)
		if not f.touched and to.length() < f.d.rad * f.size + 0.5 and hp.y < 1.3:
			f.touched = true
			battle.hero.take_hit(f.atk, span.normalized(), kind == "charge")
		if kind == "charge" and battle.world.blocked(f.pos, f.d.rad * 0.5):
			f.pos = last
			_break(f, 2.2)      # 撞上柱子會昏
			battle.fx.burst(f.pos + Vector3.UP, Color(1, 0.9, 0.5), 10, 6.0, 0.3)
			Snd.play("heavy", 0.6)
			return
	if u >= 1.0:
		f.t = 0.0
		f.cd = randf_range(2.6, 4.6)
		if kind == "charge":
			_break(f, 0.9)          # 衝過頭要喘一下，是反擊的機會
		else:
			f.pos.y = 0.0 if kind == "pounce" else f.pos.y
			f.state = Foe.SWING


func _break(f: Foe, t: float) -> void:
	f.state = Foe.BROKEN
	f.t = 0.0
	f.broken_t = t
	f.vel = Vector3.ZERO
	f.pos.y = 0.0
	battle.cancel_warn(f)


## 對單一敵人造成傷害。o: up 擊飛高度, dot 持續傷害, freeze, burn
func hurt(f: Foe, dmg: float, dir: Vector3, kb: float, o := {}) -> bool:
	if f.state == Foe.DEAD or f.state == Foe.SPAWN and f.boss:
		return false
	if f.hp <= 0.0 or f.hidden() and src != "U":
		return false
	var crit := false
	var dot: bool = o.get("dot", false)
	var raw := dmg / maxf(1.0, battle.hero.power())     # 換算成倍率，用來算破防
	if not dot and src != "":
		if f.shield:
			var to := battle.hero.position - f.pos
			if src in ["K", "X"]:
				_shatter(f)
			elif Vector2(sin(f.yaw), cos(f.yaw)).dot(Vector2(to.x, to.z).normalized()) > 0.1 and f.state != Foe.BROKEN and f.state != Foe.DOWN:
				if clank_t <= 0.0:
					clank_t = 0.25
					battle.fx.burst(f.pos + Vector3.UP + Vector3(sin(f.yaw), 0, cos(f.yaw)) * 0.6, Color(0.8, 0.9, 1.0), 5, 5.0, 0.22)
					battle.hud.popup(f.pos + Vector3.UP * 2.0, "擋", Color("b9d4ff"), 24)
					Snd.play("hit2", 0.4)
				f.vel = dir * 1.5
				dmg *= 0.12
				o = {}
				kb = 0.0
		if f.fly and f.pos.y > 1.0 and f.state != Foe.AIR:
			if src in ["U", "X"] or airborne:
				battle.cancel_warn(f)
				f.state = Foe.AIR
				f.t = 0.0
				f.vel = Vector3(0, -14.0, 0)
				f.spin = -6.0
				battle.hud.popup(f.pos, "擊落！", Color("c0a0ff"), 24)
				o = {}
			else:
				dmg *= 0.4      # 飛在半空，地面招式只能擦到
		elif f.state == Foe.AIR:
			dmg *= 1.3          # 浮空加傷
		if f.state == Foe.BROKEN:
			dmg *= 1.4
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
		elif f.d.ai == "bomb":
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
	if f.shield and kb == 0.0 or f.fly and f.pos.y > 1.0 and f.state != Foe.AIR:
		return false      # 擋下或擦過，不會停手
	if f.state == Foe.RUSH and src != "K" and src != "X" and src != "U":
		return false
	if f.elite:
		if f.state == Foe.BROKEN or f.type == FoeData.SEAL:
			return false
		f.poise -= raw * POISE.get(src, 4.0) * (0.62 if f.boss else 2.0)
		if f.poise <= 0.0:
			f.vel = dir * 5.0
			_break(f, 3.6 if f.boss else 1.8)
			battle.fx.ring(f.pos + Vector3.UP * 0.2, 4.0, Color(1, 0.9, 0.5))
			battle.hud.popup(f.pos + Vector3.UP * f.d.h, "破防！", Color("ffe28a"), 30)
		return false
	if f.state == Foe.WINDUP:
		battle.cancel_warn(f)
	if f.state == Foe.BROKEN and up <= 0.5:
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


## 盾被重擊打碎，之後就是普通步兵
func _shatter(f: Foe) -> void:
	f.shield = false
	f.type = FoeData.GUARD_BARE
	f.d = FoeData.T[f.type]
	battle.fx.burst(f.pos + Vector3.UP * 1.2, Color(0.75, 0.8, 0.95), 16, 9.0, 0.35)
	battle.hud.popup(f.pos + Vector3.UP * 2.2, "破盾！", Color("ffe28a"), 28)
	Snd.play("heavy", 0.8)
	_break(f, 1.6)


func _die(f: Foe) -> void:
	if f.d.ai == "bomb" and f.state != Foe.DEAD:
		battle.explode(f.pos, BOOM_R, f.atk)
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
	var cap: int = o.get("max", 0)     # 只打最近的幾個
	var core: int = o.get("core", 0)   # 最近的幾個吃滿傷害，外圍只剩四成五
	var near := []
	battle.world.gim.struck(at, r)
	for f in foes:
		if f.state == Foe.DEAD or f.hp <= 0.0 or f.pos.y > maxf(5.0, at.y + 3.5) or f.hidden() and src != "U":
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
		if cap > 0 or core > 0:
			near.append([q, f, k])
			continue
		hurt(f, dmg, k, kb, o)
		hits += 1
	if cap > 0 or core > 0:
		near.sort_custom(func(a, b): return a[0] < b[0])
		for e in near.slice(0, cap) if cap > 0 else near:
			hurt(e[1], dmg if core <= 0 or hits < core else dmg * 0.45, e[2], kb, o)
			hits += 1
	return hits


func hit_line(at: Vector3, yaw: float, length: float, width: float, dmg: float, kb: float, o := {}) -> int:
	var hits := 0
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	battle.world.gim.struck(at + fwd * length * 0.5, length * 0.5)
	var cap: int = o.get("max", 0)
	for f in foes:
		if f.state == Foe.DEAD or f.hp <= 0.0 or f.hidden() and src != "U" or cap > 0 and hits >= cap:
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
		if f.state == Foe.DEAD or f.hp <= 0.0 or f.state == Foe.SPAWN or f.hidden():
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
		if not mms.has(f.type) or f.hidden():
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
