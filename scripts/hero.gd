class_name Hero
extends Node3D
## 玩家角色：移動、連段、技能與受傷。

var battle: Battle
var id := "knight"
var info: Dictionary
var model: HeroModel
var yaw := PI
var vel := Vector3.ZERO
var hp := 100.0
var max_hp := 100.0
var gauge := 0.0
var level := 1
var stat: Dictionary

var state := "move"      # move act dodge hurt dead win
var move_id := ""
var mv: Dictionary
var mt := 0.0
var ev_i := 0
var chain := 0
var chain_t := 0.0
var buffer := ""
var buffer_t := 0.0
var inv := 0.0
var cd := {"s1": 0.0, "s2": 0.0, "dodge": 0.0, "potion": 0.0}
var buff := 0.0
var flash := 0.0
var repeat := {}
var stick := Vector2.ZERO
var hold_light := false
var step_t := 0.0


func setup(b: Battle, hid: String) -> void:
	battle = b
	id = hid
	info = Moves.INFO[id]
	model = HeroModel.create(id)
	add_child(model)
	refresh(true)


func refresh(full := false) -> void:
	var p := G.prof()
	stat = Gear.total(p)
	level = int(p.lv)
	var ratio := hp / maxf(1.0, max_hp)
	max_hp = stat.hp * info.hp * (1.0 + battle.bless.get("hp", 0.0))
	hp = max_hp if full else max_hp * ratio
	battle.calc_mods()


func power() -> float:
	return stat.atk * info.atk * (1.0 + battle.bless.get("atk", 0.0)) * (1.35 if buff > 0.0 else 1.0)


func targetable() -> bool:
	return state != "dead" and state != "win"


func ghost() -> bool:
	return state == "dodge" or (state == "act" and mv.get("inv", false))


func fwd() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func press(a: String) -> void:
	buffer = a
	buffer_t = 0.28


func step(dt: float) -> void:
	for k in cd:
		cd[k] = maxf(0.0, cd[k] - dt)
	inv = maxf(0.0, inv - dt)
	buff = maxf(0.0, buff - dt)
	chain_t -= dt
	if chain_t <= 0.0 and state == "move":
		chain = 0
	buffer_t -= dt
	if buffer_t <= 0.0:
		buffer = "light" if hold_light else ""
	if state != "dead" and battle.mods.regen > 0.0:
		hp = minf(max_hp, hp + max_hp * battle.mods.regen * dt)
	flash = maxf(0.0, flash - dt * 5.0)
	model.set_flash(flash * 0.7, Color(1, 0.3, 0.2))
	var spd: float = info.spd * (1.0 + battle.mods.speed)
	var want := battle.stick_to_world(stick)
	match state:
		"move":
			vel = vel.lerp(want * spd, minf(1.0, dt * 14.0))
			if want.length() > 0.15:
				yaw = lerp_angle(yaw, atan2(want.x, want.z), minf(1.0, dt * 16.0))
			_consume()
		"act":
			mt += dt
			var u: float = mt / mv.dur
			while ev_i < mv.ev.size() and u >= mv.ev[ev_i][0]:
				var e: Array = mv.ev[ev_i]
				ev_i += 1
				_event(e[1], e[2])
			if repeat:
				repeat.t -= dt
				if repeat.t <= 0.0 and repeat.n > 0:
					repeat.t += repeat.every
					repeat.n -= 1
					repeat.f.call(repeat.n)
			# 招式中的位移
			var go: float = mv.go
			var k := clampf(1.0 - absf(u - 0.35) / 0.35, 0.0, 1.0)
			var v: float = go / mv.dur * k * 2.85
			if go > 0.0 and go < 5.0 and battle.horde.nearest(position + fwd() * 1.2, 0.9):
				v *= 0.25
			vel = fwd() * v + want * spd * (0.45 if move_id == "ult" else (0.3 if id == "elf" else 0.12))
			if u >= mv.can:
				if buffer != "":
					_end_act()
					_consume()
				elif want.length() > 0.3 and u >= minf(1.0, mv.can + 0.12):
					_end_act()
			if state == "act" and u >= 1.0:
				_end_act()
		"dodge":
			mt += dt
			vel = fwd() * lerpf(17.0, 6.0, mt / 0.32)
			if mt >= 0.32:
				state = "move"
				model.play("idle", 1.0, true)
				_consume()
		"hurt":
			mt += dt
			vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
			if mt > 0.32:
				state = "move"
				model.play("idle", 1.0, true)
		_:
			vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
	position += vel * dt
	position = battle.world.clamp_pos(position)
	rotation.y = yaw
	model.animate(dt, vel.length() if state == "move" else 0.0)
	if state == "move" and vel.length() > 4.0:
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.22
			battle.fx.mote(position + Vector3.UP * 0.1, Vector3(0, 0.6, 0), Color(0.35, 0.3, 0.28), 0.35, 0.5)


func _consume() -> void:
	if buffer == "" or state == "dead" or state == "win" or battle.peace and buffer != "dodge":
		return
	var b := buffer
	match b:
		"light":
			chain = chain % 5 + 1
			_start("l%d" % chain)
		"heavy":
			_start("h%d" % mini(chain, 4))
			chain = 0
		"dodge":
			if cd.dodge > 0.0:
				return
			_dodge()
		"s1", "s2":
			if cd[b] > 0.0:
				buffer = ""
				return
			cd[b] = Moves.M[id][b].cd * (1.0 - battle.mods.cdr)
			_start(b)
			battle.hud.callout(info[b], info.col)
		"ult":
			if gauge < 100.0:
				buffer = ""
				return
			gauge = 0.0
			_start("ult")
			battle.on_ult(info.ult)
	buffer = ""


func _start(m: String) -> void:
	state = "act"
	move_id = m
	mv = Moves.M[id][m]
	mt = 0.0
	ev_i = 0
	repeat = {}
	chain_t = mv.dur + 0.45
	var want := battle.stick_to_world(stick)
	# 自動瞄準：有推搖桿就優先往那個方向找目標
	var aim_yaw := atan2(want.x, want.z) if want.length() > 0.3 else yaw
	var t := battle.horde.nearest(position, info.aim, aim_yaw, 1.6 if want.length() > 0.3 else 0.5)
	if t:
		var d := t.pos - position
		var ty := atan2(d.x, d.z)
		if want.length() <= 0.3 or absf(angle_difference(ty, aim_yaw)) < 0.9:
			aim_yaw = ty
	yaw = aim_yaw
	model.play(mv.anim, mv.dur)


func _end_act() -> void:
	if move_id in ["h0", "h1", "h2", "h3", "h4", "s1", "s2", "ult", "l5"]:
		chain = 0
	chain_t = 0.4
	state = "move"
	repeat = {}
	model.play("idle", 1.0, true)


func _dodge() -> void:
	var want := battle.stick_to_world(stick)
	if want.length() > 0.2:
		yaw = atan2(want.x, want.z)
	state = "dodge"
	mt = 0.0
	inv = 0.42
	cd.dodge = 0.7
	chain = 0
	model.play("dodge", 0.34)
	Snd.play("dash", 0.6)
	for i in 6:
		battle.fx.mote(position + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.4), randf_range(-0.3, 0.3)), -fwd() * 2.0, info.col, 0.4, 0.4)


func take_hit(dmg: float, dir: Vector3) -> void:
	if inv > 0.0 or ghost() or not targetable() or battle.peace:
		return
	dmg *= randf_range(0.9, 1.1) * (0.6 if buff > 0.0 and id == "knight" else 1.0)
	hp -= dmg
	flash = 1.0
	gauge = minf(100.0, gauge + 2.5)
	battle.shake(0.25)
	Snd.play("hurt", 0.8)
	battle.hud.popup(position + Vector3.UP * 2.1, str(int(dmg)), Color("ff6b5e"), 26)
	battle.hud.hurt_flash = 1.0
	if hp <= 0.0:
		if int(G.prof().charm) > 0:
			G.prof().charm = int(G.prof().charm) - 1
			hp = max_hp * 0.6
			inv = 2.5
			battle.fx.pillar(position, 2.5, 8.0, Moves.GOLD, 1.2)
			battle.horde.hit_arc(position, 0, 8.0, PI, power(), 14.0, {"up": 8.0})
			battle.hud.callout("餘燼護符替你擋下一死", Moves.GOLD)
			Snd.play("level")
			return
		hp = 0.0
		state = "dead"
		repeat = {}
		model.play("dead", 1.3)
		battle.on_dead()
		return
	inv = 0.55
	if state == "act" and (id == "knight" or move_id.begins_with("s")) and dmg < max_hp * 0.16:
		return   # 出招中霸體，小傷害不中斷
	if dmg < max_hp * 0.05:
		return
	state = "hurt"
	mt = 0.0
	repeat = {}
	vel = dir * 5.0
	model.play("hurt", 0.34)


func drink() -> void:
	var p := G.prof()
	if state == "dead" or cd.potion > 0.0 or int(p.potion) <= 0 or hp >= max_hp:
		return
	p.potion = int(p.potion) - 1
	cd.potion = 6.0
	heal(0.5)
	battle.fx.pillar(position, 1.2, 3.5, Color(0.4, 1.0, 0.5), 0.8)
	Snd.play("level", 0.6)


func heal(r: float) -> void:
	var v := max_hp * r
	hp = minf(max_hp, hp + v)
	battle.hud.popup(position + Vector3.UP * 2.2, "+%d" % int(v), Color("7dff9a"), 26)


func _event(kind: String, p) -> void:
	var fx := battle.fx
	var h := battle.horde
	var area: float = 1.0 + battle.mods.area
	var pw := power()
	var up := Vector3.UP
	match kind:
		"sfx":
			Snd.play(p)
		"arc":
			var r: float = p.r * area
			var col: Color = Moves.BLUE if id == "knight" else info.col
			if buff > 0.0 or battle.weapon_plus >= 7:
				col = Moves.GOLD
			var at := position + up * 1.0
			if p.get("vert", false):
				fx.vslash(at, yaw, r, col, p.get("rise", false))
			else:
				fx.slash(at, yaw, r, mini(340, int(p.a) * 2), col, p.get("tilt", 0.0), p.get("rev", false))
			Snd.play("swing2" if p.a >= 100 or p.get("vert", false) else "swing", 0.7)
			var n := h.hit_arc(position, yaw, r, deg_to_rad(p.a), pw * p.dmg, p.kb, p)
			battle.on_swing(n, p.get("up", 0.0) > 0.0)
		"line":
			var at := position
			fx.ring(at + fwd() * 1.6, 2.4 * area, Moves.BLUE, 0.3)
			fx.burst(at + fwd() * 1.5 + up, Moves.GOLD, 10, 8.0, 0.25)
			Snd.play("heavy", 0.8)
			battle.on_swing(h.hit_line(at, yaw, p.len * area, p.w * area, pw * p.dmg, p.kb, p), true)
		"ram":
			fx.slash(position + up * 0.9 + fwd() * 0.8, yaw, 2.6, 150, Moves.BLUE, 0, false, 0.2)
			battle.on_swing(h.hit_line(position, yaw, 3.0 * area, 1.7 * area, pw * 0.8, 10.0, {"up": 5.0}), false)
		"quake":
			var at := position + fwd() * float(p.f)
			var r: float = p.r * area
			fx.ring(at, r, p.col)
			fx.pillar(at, r * 0.45, 3.5 if not p.has("big") else 9.0, p.col, 0.5)
			fx.burst(at + up * 0.3, p.col, 40 if p.has("big") else 18, 10.0, 0.34)
			if p.has("big"):
				fx.ring(at, r * 0.65, Color.WHITE, 0.6)
			Snd.play("boom", 1.0 if p.has("big") else 0.75)
			battle.shake(0.8 if p.has("big") else 0.4)
			battle.on_swing(h.hit_arc(at, 0, r, PI, pw * p.dmg, p.kb, p), true)
		"wave":
			battle.shoot("wave", p.n, p.spread, 20.0, pw * p.dmg, {"pierce": 99, "kb": p.kb, "up": p.up, "rad": 1.5 * area, "life": 0.7})
			Snd.play("wind")
		"proj":
			var o := {"pierce": p.get("pierce", 1), "kb": 3.0 if p.kind == "arrow" else 6.0, "up": p.get("up", 0.0), "boom": p.get("boom", 0.0) * area,
				"rad": {"fire": 0.6, "orb": 1.0, "arrow": 0.45, "bolt": 0.9}[p.kind] * area, "life": 0.62 if p.kind != "bolt" else 0.75}
			if p.kind == "fire" or p.kind == "orb":
				o.life = 0.85
			battle.shoot(p.kind, p.n, p.get("spread", 0.0), p.spd, pw * p.dmg, o)
			Snd.play("fire" if id == "mage" else "bow", 0.7)
		"nova":
			fx.ring(position, p.r * area, p.col)
			fx.slash(position + up, yaw, p.r * area * 0.9, 340, p.col)
			Snd.play("wind")
			battle.on_swing(h.hit_arc(position, 0, p.r * area, PI, pw * p.dmg, p.kb, p), true)
		"cone":
			for i in 14:
				var a := yaw + deg_to_rad(randf_range(-p.a, p.a) * 0.8)
				var d := Vector3(sin(a), 0, cos(a))
				fx.mote(position + up * 1.1 + d * 0.8, d * randf_range(8, 15) + up * randf_range(-1, 1), Moves.FIRE, 0.42, randf_range(0.6, 1.3))
			Snd.play("fire", 0.6)
			battle.on_swing(h.hit_arc(position, yaw, p.r * area, deg_to_rad(p.a), pw * p.dmg, 3.0, {"up": p.get("up", 0.0), "burn": true}), false)
		"pillars":
			for i in int(p.n):
				var at := position
				if p.has("ring"):
					var a: float = TAU * i / p.n + yaw
					at += Vector3(sin(a), 0, cos(a)) * p.ring
				else:
					at += fwd() * p.dist
				fx.pillar(at, p.r * area * 0.8, 6.0, p.col, 0.6, 5.0)
				fx.ring(at, p.r * area * 1.2, p.col, 0.4)
				var o := {"up": p.up}
				if p.has("burn"):
					o["burn"] = true
				battle.on_swing(h.hit_arc(at, 0, p.r * area, PI, pw * p.dmg, 2.0, o), true)
			Snd.play("boom", 0.6)
			battle.shake(0.3)
		"chain":
			_chain(int(p.n), pw * p.dmg)
		"meteor":
			var t := h.nearest(position + fwd() * float(p.dist), 7.0)
			battle.meteor(t.pos if t else position + fwd() * float(p.dist), p.r * area, pw * p.dmg)
		"meteors":
			repeat = {"t": 0.0, "n": p.n, "every": p.every * mv.dur, "f": func(_n):
				var a := randf() * TAU
				var t := h.nearest(position + Vector3(sin(a), 0, cos(a)) * randf_range(2, 9), 5.0)
				battle.meteor(t.pos if t else position + Vector3(sin(a), 0, cos(a)) * randf_range(3, 10), p.r * area, pw * p.dmg)}
		"frost":
			var r: float = p.r * area
			fx.ring(position, r, Moves.ICE, 0.6)
			for i in 14:
				var a := TAU * i / 14
				var q := position + Vector3(sin(a), 0, cos(a)) * r * randf_range(0.35, 0.9)
				battle.ice_spike(q)
			fx.burst(position + up * 0.5, Moves.ICE, 26, 9.0, 0.3)
			Snd.play("ice")
			battle.shake(0.35)
			battle.on_swing(h.hit_arc(position, 0, r, PI, pw * p.dmg, 1.0, {"freeze": p.freeze}), true)
		"vines":
			var at := position + fwd() * 4.0
			var r: float = p.r * area
			fx.ring(at, r, Moves.WIND, 0.7)
			for i in 12:
				var a := TAU * i / 12
				fx.pillar(at + Vector3(sin(a), 0, cos(a)) * r * randf_range(0.2, 0.9), 0.5, 3.2, Color(0.3, 0.9, 0.35), 1.1, 6.0)
			Snd.play("wind")
			battle.on_swing(h.hit_arc(at, 0, r, PI, pw * p.dmg, 5.0, {"freeze": p.freeze, "pull": true}), true)
		"storm":
			battle.area("storm", position + fwd() * float(p.f), p.r * area, p.life, pw * p.dmg)
			Snd.play("wind", 0.7)
		"rain":
			battle.area("rain", position + fwd() * float(p.f), p.r * area, p.life, pw * p.dmg)
			Snd.play("bow")
		"volley":
			repeat = {"t": 0.0, "n": p.n, "every": p.every * mv.dur, "f": func(n):
				battle.shoot("bolt", 8, 45.0, 32.0, pw * 0.9, {"pierce": 99, "kb": 5.0, "up": 4.0, "rad": 0.9 * area, "life": 0.6, "off": n * 17.0})
				Snd.play("bow", 0.6)}
		"spin":
			repeat = {"t": 0.0, "n": p.n, "every": p.every * mv.dur, "f": func(n):
				var r: float = (5.0 + (11 - n) * 0.45) * area
				fx.slash(position + up * randf_range(0.6, 1.5), randf() * TAU, r, 340, Moves.BLUE, randf_range(-9, 9), n % 2 == 0, 0.34)
				Snd.play("swing2", 0.7)
				battle.on_swing(h.hit_arc(position, 0, r, PI, pw * 1.1, 1.0, {"pull": true, "up": 3.0}), false)}
		"cry":
			buff = 9.0
			fx.ring(position, 8.0 * area, Moves.GOLD, 0.6)
			fx.pillar(position, 1.8, 7.0, Moves.GOLD, 0.9)
			heal(0.18)
			Snd.play("horn")
			battle.shake(0.4)
			battle.on_swing(h.hit_arc(position, 0, 8.0 * area, PI, pw * 1.6, 15.0, {"up": 6.0}), true)


func _chain(n: int, dmg: float) -> void:
	var at := position + Vector3.UP * 2.2
	var from := position
	var seen := {}
	Snd.play("thunder", 0.8)
	battle.shake(0.25)
	var hits := 0
	for i in n:
		var best: Foe = null
		var bq := 81.0 if i > 0 else 196.0
		for f in battle.horde.foes:
			if f.state == Foe.DEAD or f.hp <= 0.0 or seen.has(f):
				continue
			var q := f.pos.distance_squared_to(from)
			if q < bq:
				bq = q
				best = f
		if best == null:
			break
		seen[best] = true
		var to: Vector3 = best.pos + Vector3.UP * best.d.h * 0.5
		battle.fx.bolt(at, to, Moves.VOLT)
		battle.fx.burst(to, Moves.VOLT, 5, 5.0, 0.3)
		battle.horde.hurt(best, dmg, (best.pos - from).normalized(), 2.0, {"up": 4.0})
		battle.horde.hit_arc(best.pos, 0, 1.6, PI, dmg * 0.5, 3.0, {})
		at = to
		from = best.pos
		hits += 1
	battle.on_swing(hits, false)
