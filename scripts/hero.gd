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

var state := "move"      # move act charge dodge hurt dead win
var move_id := ""
var mv: Dictionary
var mt := 0.0
var ev_i := 0
var seq := ""             # 目前連段按過的攻擊鍵
var seq_t := 0.0
var vy := 0.0
var air := false
var air_dash := false
var air_n := 0
var sprint := false
var sprint_hold := false   # 按住跑步鍵
var run_t := 0.0
var dive := {}
var look := ""
var blob: MeshInstance3D
var queue: Array[String] = []   # 先按好的攻擊鍵，依序接著出
var queue_t := 0.0
var cmd := ""             # 跳、閃、大招，優先於攻擊
var cmd_t := 0.0
var chain_air := false    # 因連段招式離地（不是自己跳的），落地前仍算同一套連段
var inv := 0.0
var cd := {"dodge": 0.0, "potion": 0.0}
var buff := 0.0
var flash := 0.0
var repeat := {}
var stick := Vector2.ZERO
var hold_key := ""
var hold_t := 0.0
var charge := 0.0         # K 蓄力秒數
var charge_n := 0         # 已到第幾段
var charge_keep := 0.0    # 被打斷時留下的一半蓄力
var keep_t := 0.0
var trace := []           # 出過的招，測試用
var step_t := 0.0


func setup(b: Battle, hid: String) -> void:
	battle = b
	id = hid
	info = Moves.INFO[id]
	refresh(true)
	var sh := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(1.7, 1.7)
	sh.mesh = q
	var bm := ShaderMaterial.new()
	bm.shader = load("res://shaders/blob.gdshader")
	sh.material_override = bm
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sh)
	blob = sh


func refresh(full := false) -> void:
	var p := G.prof()
	var lk := JSON.stringify(Gear.look(p))
	if lk != look:
		look = lk
		var old := model
		model = HeroModel.create(id, Gear.look(p))
		add_child(model)
		if old:
			old.queue_free()
	stat = Gear.total(p)
	level = int(p.lv)
	var ratio := hp / maxf(1.0, max_hp)
	max_hp = stat.hp * info.hp * (1.0 + battle.bless.get("hp", 0.0))
	hp = max_hp if full else max_hp * ratio
	battle.calc_mods()


## 清掉連段與動作，回到站姿
func reset() -> void:
	if state == "act":
		_end_act()
	state = "move"
	seq = ""
	queue.clear()
	cmd = ""
	air = false
	chain_air = false
	vy = 0.0
	position.y = 0.0


func power() -> float:
	return stat.atk * info.atk * (1.0 + battle.bless.get("atk", 0.0)) * (1.35 if buff > 0.0 else 1.0)


func targetable() -> bool:
	return state != "dead" and state != "win"


func ghost() -> bool:
	return state == "dodge" or air or (state == "act" and mv.get("inv", false))


func fwd() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func press(a: String) -> void:
	if not a in Moves.KEYS:
		cmd = a
		cmd_t = 0.28
		queue.clear()
		return
	if state != "act" and state != "charge":
		queue = [a]
		queue_t = 0.28
		return
	# 出招中連按會全部記住，最多記到這一套的第四下
	var room := 2 if seq == "" else 4 - seq.length()
	if queue.size() < maxi(1, room):
		queue.append(a)


func step(dt: float) -> void:
	for k in cd:
		cd[k] = maxf(0.0, cd[k] - dt)
	inv = maxf(0.0, inv - dt)
	buff = maxf(0.0, buff - dt)
	seq_t -= dt
	if seq_t <= 0.0 and state == "move":
		seq = ""
	cmd_t -= dt
	if cmd_t <= 0.0:
		cmd = ""
	keep_t -= dt
	if state != "act" and state != "charge":
		queue_t -= dt
		if queue_t <= 0.0:
			queue.clear()
	# 按住不放才會自動連打，免得點得慢一點就多出一招
	hold_t = hold_t + dt if hold_key != "" else 0.0
	if state != "dead" and battle.mods.regen > 0.0:
		hp = minf(max_hp, hp + max_hp * battle.mods.regen * dt)
	flash = maxf(0.0, flash - dt * 5.0)
	model.set_flash(flash * 0.7, Color(1, 0.3, 0.2))
	var spd: float = info.spd * (1.0 + battle.mods.speed)
	var want := battle.stick_to_world(stick)
	match state:
		"move":
			if want.length() < 0.3:
				sprint = false
			elif sprint_hold or want.length() > 0.3 and run_t > 0.0:
				sprint = true
			run_t -= dt
			var grip: float = battle.world.grip(position) if not air else 0.45
			vel = vel.lerp(want * spd * (1.5 if sprint else 1.0) * battle.world.pace(position, air), minf(1.0, dt * 14.0 * grip))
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
			if go > 0.0 and go < 3.5 and battle.horde.nearest(position + fwd() * 1.2, 0.9):
				v *= 0.25
			vel = fwd() * v + want * spd * (0.45 if move_id == "ult" else (0.3 if id == "elf" else 0.12))
			if dive:
				vel *= 0.4
			if u >= mv.can and dive.is_empty():
				if _pending():
					_end_act()
					_consume()
				elif u >= 1.0 or want.length() > 0.3 and u >= mv.can + 0.12:
					_end_act()
		"charge":
			_charging(dt, want, spd)
		"dodge":
			mt += dt
			vel = fwd() * lerpf(17.0, 8.0, mt / 0.32)
			if mt >= 0.32:
				state = "move"
				if want.length() > 0.3:
					run_t = 0.2   # 閃避後繼續推方向就接跑步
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
	_vertical(dt)
	var flat := position + vel * dt
	flat = battle.world.clamp_pos(flat)
	position = Vector3(flat.x, position.y, flat.z)
	blob.position.y = 0.05 - position.y
	blob.scale = Vector3.ONE / (1.0 + position.y * 0.25)
	rotation.y = yaw
	if state == "move" and air:
		model.air_pose = 1 if vy > 0.0 else 2
	else:
		model.air_pose = 0
	model.animate(dt, vel.length() if state == "move" else 0.0)
	if state == "move" and vel.length() > 4.0 and not air:
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.09 if sprint else 0.22
			battle.fx.mote(position + Vector3.UP * 0.1, Vector3(0, 0.6, 0), Color(0.35, 0.3, 0.28), 0.35, 0.5)


## 跳躍、下墜與落地
func _vertical(dt: float) -> void:
	if not air:
		position.y = 0.0
		return
	vy -= (70.0 if dive else 27.0) * dt
	if state == "dodge":
		vy = 0.0
	position.y += vy * dt
	if position.y <= 0.0 and vy <= 0.0:
		position.y = 0.0
		air = false
		air_dash = false
		air_n = 0
		chain_air = false
		vy = 0.0
		battle.fx.mote(position, Vector3(1.5, 0.4, 0), Color(0.4, 0.36, 0.33), 0.35, 0.7)
		battle.fx.mote(position, Vector3(-1.5, 0.4, 0), Color(0.4, 0.36, 0.33), 0.35, 0.7)
		if dive:
			var d := dive
			dive = {}
			var o := d.duplicate()
			o["f"] = 0.6
			o["dmg"] = d.dmg * (1.0 + minf(1.0, d.h * 0.12))   # 越高砸得越重
			_event("quake", o)
			mt = mv.dur * 0.7


func launch(v: float) -> void:
	air = true
	vy = v
	position.y = maxf(position.y, 0.02)


func jump() -> void:
	if air or state in ["dead", "win", "hurt"]:
		return
	if state == "act" and (move_id == "ult" or mt / mv.dur < 0.45):
		return
	if state == "act":
		_end_act()
	launch(11.0)
	chain_air = false
	Snd.play("dash", 0.35)


func _pending() -> bool:
	return cmd != "" or not queue.is_empty() or (hold_key != "" and hold_t > 0.4)


func _consume() -> void:
	if not _pending() or state == "dead" or state == "win":
		return
	var b := hold_key
	if state == "charge" and cmd == "" :
		return
	if cmd != "":
		b = cmd
		cmd = ""
	elif not queue.is_empty():
		b = queue.pop_front()
	match b:
		"dodge":
			if cd.dodge <= 0.0 and not (air and air_dash):
				_dodge()
			return
		"jump":
			jump()
			return
	if battle.peace:
		return
	if b == "ult":
		if gauge < 100.0:
			return
		gauge = 0.0
		seq = ""
		vy = 0.0
		_start("ult")
		battle.on_ult(mv.name)
		return
	if air and not (chain_air and seq != ""):
		if air_n >= 5 and b != "K":
			return
		air_n += 1
		chain_air = false
		_start("A" + b)
		seq = ""
	elif sprint and vel.length() > info.spd * 1.15:
		_start("R" + b)
		seq = b
	else:
		if seq.length() >= 4:
			seq = ""
		seq += b
		if air:
			vy = minf(vy, -20.0)   # 挑空後接招：很快落地，招式不斷
		if b == "K" and hold_key == "K" and queue.is_empty() and not seq in Moves.SECRET:
			_charge_start()        # 按著不放才蓄力，點一下就是普通重擊
			return
		_start(Moves.resolve(seq))
	_announce()


## 蓄力：K 按住不放，放開時依段數出招
func _charge_start() -> void:
	state = "charge"
	charge = charge_keep if keep_t > 0.0 else 0.0
	charge_keep = 0.0
	charge_n = 0
	mt = 0.0
	sprint = false
	repeat = {}
	model.play("charge", 0.3)


func _charging(dt: float, want: Vector3, spd: float) -> void:
	charge += dt
	mt += dt
	vel = vel.lerp(want * spd * 0.32, minf(1.0, dt * 12.0))
	if want.length() > 0.2:
		yaw = lerp_angle(yaw, atan2(want.x, want.z), minf(1.0, dt * 10.0))
	var n := 0
	for t in Moves.CHARGE_T:
		n += int(charge >= t)
	var col: Color = [info.col, Color("ffe28a"), Color("ff9a3a"), Color("ff5a3a")][n]
	if n > charge_n:
		charge_n = n
		battle.fx.ring(position, 1.6 + n * 0.7, col, 0.35)
		battle.fx.burst(position + Vector3.UP, col, 8 + n * 5, 5.0, 0.25)
		Snd.play("capture" if n < 3 else "level", 0.6)
	if randf() < 0.35 + n * 0.15:
		var a := randf() * TAU
		var d := Vector3(sin(a), 0, cos(a)) * randf_range(1.2, 2.0)
		battle.fx.mote(position + d + Vector3.UP * randf_range(0.2, 1.6), -d * 2.6, col, 0.35, 0.3 + n * 0.08)
	if hold_key == "K" and charge < 3.2:
		if cmd in ["dodge", "jump"]:
			state = "move"
			seq = ""
			_consume()
		return
	if n == 0:
		_start(Moves.resolve(seq))
	else:
		_start("C%d" % n)
	hold_t = 0.0
	_announce()


func _announce() -> void:
	var c: bool = move_id.begins_with("C")
	if mv.fin or c:
		battle.hud.callout(mv.name, Color("ffd36a") if mv.secret else info.col, 40 if mv.secret or move_id == "C3" else 30)
		if mv.secret:
			battle.fx.pillar(position, 1.6, 6.0, info.col, 0.5)
			Snd.play("ult", 0.5)
			battle.on_secret(seq)
	battle.hud.move_name = mv.name
	battle.hud.move_t = 1.1


func _start(m: String) -> void:
	state = "act"
	move_id = m
	if G.smoke:
		trace.append(m)
	mv = Moves.find(id, m)
	sprint = false
	run_t = 0.0
	battle.hud.stick_full = 0.0
	dive = {}
	mt = 0.0
	ev_i = 0
	repeat = {}
	seq_t = mv.dur + 0.55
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
	seq_t = 0.5
	if mv.fin or seq.length() >= 4:
		seq = ""
	state = "move"
	repeat = {}
	dive = {}
	model.play("idle", 1.0, true)


func _dodge() -> void:
	var want := battle.stick_to_world(stick)
	if want.length() > 0.2:
		yaw = atan2(want.x, want.z)
	state = "dodge"
	mt = 0.0
	inv = 0.42
	cd.dodge = 0.6
	seq = ""
	air_dash = air
	repeat = {}
	model.play("dodge", 0.34)
	Snd.play("dash", 0.6)
	for i in 6:
		battle.fx.mote(position + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.4), randf_range(-0.3, 0.3)), -fwd() * 2.0, info.col, 0.4, 0.4)


## heavy：隊長、魔王與衝撞類的重攻擊，會打斷蓄力
func take_hit(dmg: float, dir: Vector3, heavy := false) -> void:
	if inv > 0.0 or state == "dodge" or (state == "act" and mv.inv) or not targetable() or battle.peace:
		return
	dmg *= randf_range(0.9, 1.1) * (0.6 if buff > 0.0 and id == "knight" else 1.0) * (0.7 if state == "charge" else 1.0)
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
		dive = {}
		model.play("dead", 1.3)
		battle.on_dead()
		return
	inv = 0.55
	if state == "charge" or state == "act" and mv.key == "K":
		if not heavy:
			return   # 重擊只怕重攻擊
		if state == "charge":
			charge_keep = charge * 0.5
			keep_t = 4.0
			battle.hud.callout("蓄力被打斷", Color("ff8a7a"), 26)
	elif state == "act" and (id == "knight" or mv.fin) and dmg < max_hp * 0.16:
		return   # 出招中霸體，小傷害不中斷
	if dmg < max_hp * 0.05 and state != "charge":
		return
	state = "hurt"
	seq = ""
	queue.clear()
	dive = {}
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
	if state == "act" and (mv.fin or move_id.begins_with("C") and seq.length() == 4):
		pw *= 1.0 + battle.mods.fin + (0.25 if move_id.begins_with("C") else 0.0)
	h.src = mv.key if state == "act" else "X"
	h.airborne = air and not chain_air
	var up := Vector3.UP
	match kind:
		"sfx":
			Snd.play(p)
		"leap", "hop":
			launch(maxf(vy, p) if kind == "hop" else p)
			if kind == "leap":
				chain_air = true
		"dive":
			launch(4.0)
			dive = p.duplicate()
			dive["h"] = position.y + 1.0
		"arc":
			var r: float = p.r * area
			var col: Color = Moves.BLUE if id == "knight" else info.col
			if p.has("col"):
				col = p.col
			elif buff > 0.0 or battle.weapon_plus >= 7:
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
		"beam":
			var at := position + fwd() * 0.8
			for i in 6:
				var q: Vector3 = at + fwd() * (p.len * area * (i + 0.5) / 6.0)
				fx.ring(q, p.w * area * 1.3, p.col, 0.3 + i * 0.03)
				fx.pillar(q, p.w * area * 0.7, 3.4, p.col, 0.35 + i * 0.03, 6.0)
			fx.bolt(at + up, at + up + fwd() * p.len * area, p.col, 0.4)
			Snd.play("boom", 0.8)
			battle.shake(0.4)
			battle.on_swing(h.hit_line(position, yaw, p.len * area, p.w * area, pw * p.dmg, p.kb, p), true)
		"ram":
			fx.slash(position + up * 0.9 + fwd() * 0.8, yaw, 2.6, 150, p.get("col", Moves.BLUE), 0, false, 0.2)
			battle.on_swing(h.hit_line(position, yaw, 3.0 * area, 1.7 * area, pw * p.get("dmg", 0.45), 10.0, {"up": 11.0 if mv.key == "U" else 5.0}), false)
		"quake":
			var at := _ground() + fwd() * float(p.f)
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
			battle.shoot("wave", p.n, p.get("spread", 0.0), 20.0, pw * p.dmg, {"pierce": p.get("max", 99), "kb": p.kb, "up": p.up, "rad": 1.5 * area, "life": 0.7})
			Snd.play("wind")
		"proj":
			var o := {"pierce": p.get("pierce", 1), "kb": 3.0 if p.kind == "arrow" else 6.0, "up": p.get("up", 0.0), "boom": p.get("boom", 0.0) * area,
				"freeze": p.get("freeze", 0.0), "down": p.get("down", false), "max": p.get("max", 0),
				"rad": {"fire": 0.6, "orb": 1.0, "arrow": 0.45, "bolt": 0.9, "ice": 0.5}[p.kind] * area, "life": 0.62 if p.kind != "bolt" else 0.75}
			if p.kind == "fire" or p.kind == "orb":
				o.life = 0.85
			battle.shoot(p.kind, p.n, p.get("spread", 0.0), p.spd, pw * p.dmg, o)
			Snd.play("ice" if p.kind == "ice" else ("fire" if id == "mage" else "bow"), 0.6)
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
			battle.on_swing(h.hit_arc(position, yaw, p.r * area, deg_to_rad(p.a), pw * p.dmg, 3.0, {"up": p.get("up", 0.0), "burn": true, "max": p.get("max", 0)}), false)
		"pillars":
			for i in int(p.n):
				var at := _ground()
				if p.has("line"):
					at += fwd() * (2.0 + i * p.line)
				elif p.has("ring"):
					var a: float = TAU * i / p.n + yaw
					at += Vector3(sin(a), 0, cos(a)) * p.ring
				else:
					at += fwd() * p.dist
				fx.pillar(at, p.r * area * 0.8, 6.0, p.col, 0.6, 5.0)
				fx.ring(at, p.r * area * 1.2, p.col, 0.4)
				var o := {"up": p.up, "max": p.get("max", 0)}
				if p.has("burn"):
					o["burn"] = true
				battle.on_swing(h.hit_arc(at, 0, p.r * area, PI, pw * p.dmg, 2.0, o), true)
			Snd.play("boom", 0.6)
			battle.shake(0.3)
		"chain":
			_chain(mini(int(p.n), p.get("max", 99)), pw * p.dmg)
		"meteor":
			var t := h.nearest(position + fwd() * float(p.dist), 7.0)
			battle.meteor(t.pos if t else position + fwd() * float(p.dist), p.r * area, pw * p.dmg, p.get("max", 0))
		"meteors":
			repeat = {"t": 0.0, "n": p.n, "every": p.every, "f": func(_n):
				var a := randf() * TAU
				var t := h.nearest(position + Vector3(sin(a), 0, cos(a)) * randf_range(2, 9), 5.0)
				battle.meteor(t.pos if t else position + Vector3(sin(a), 0, cos(a)) * randf_range(3, 10), p.r * area, pw * p.dmg)}
		"frost":
			var r: float = p.r * area
			var c := _ground() + fwd() * float(p.get("f", 0.0))
			fx.ring(c, r, Moves.ICE, 0.6)
			for i in int(4 + r * 1.3):
				var a := randf() * TAU
				var q := c + Vector3(sin(a), 0, cos(a)) * r * randf_range(0.35, 0.9)
				battle.ice_spike(q)
			fx.burst(c + up * 0.5, Moves.ICE, 16, 8.0, 0.3)
			Snd.play("ice")
			battle.shake(0.35)
			battle.on_swing(h.hit_arc(c, 0, r, PI, pw * p.dmg, 1.0, {"freeze": p.freeze, "max": p.get("max", 0)}), true)
		"vines":
			var at := _ground() + fwd() * float(p.get("f", 4.0))
			var r: float = p.r * area
			fx.ring(at, r, Moves.WIND, 0.7)
			for i in 12:
				var a := TAU * i / 12
				fx.pillar(at + Vector3(sin(a), 0, cos(a)) * r * randf_range(0.2, 0.9), 0.5, 3.2, Color(0.3, 0.9, 0.35), 1.1, 6.0)
			Snd.play("wind")
			battle.on_swing(h.hit_arc(at, 0, r, PI, pw * p.dmg, 5.0, {"freeze": p.freeze, "pull": true, "max": p.get("max", 0)}), true)
		"storm":
			battle.area("storm", _ground() + fwd() * float(p.f), p.r * area, p.life, pw * p.dmg, p.get("col", Moves.WIND))
			Snd.play("wind", 0.7)
		"rain":
			battle.area("rain", _ground() + fwd() * float(p.f), p.r * area, p.life, pw * p.dmg, p.get("col", Moves.WIND))
			Snd.play("bow")
		"volley":
			repeat = {"t": 0.0, "n": p.n, "every": p.every, "f": func(n):
				battle.shoot("bolt" if p.gap > 20.0 else "arrow", p.fan, p.gap, 32.0, pw * p.dmg, {"pierce": p.get("max", 99), "kb": 5.0, "up": 4.0, "rad": 0.9 * area, "life": 0.6, "off": n * 17.0 if p.gap > 20.0 else 0.0})
				Snd.play("bow", 0.6)}
		"spin":
			repeat = {"t": 0.0, "n": p.n, "every": p.every, "f": func(n):
				var r: float = (p.r if p.r > 0.0 else 5.0 + (11 - n) * 0.45) * area
				fx.slash(position + up * randf_range(0.6, 1.5), randf() * TAU, r, 340, Moves.BLUE, randf_range(-9, 9), n % 2 == 0, 0.34)
				Snd.play("swing2", 0.7)
				battle.on_swing(h.hit_arc(position, 0, r, PI, pw * p.dmg, 1.0, {"pull": true, "up": 3.0, "max": p.get("max", 0)}), false)}
		"cry":
			buff = 12.0
			fx.ring(position, 8.0 * area, Moves.GOLD, 0.6)
			fx.pillar(position, 1.8, 7.0, Moves.GOLD, 0.9)
			heal(0.18)
			Snd.play("horn")
			battle.shake(0.4)
			battle.on_swing(h.hit_arc(position, 0, 8.0 * area, PI, pw * 1.6, 15.0, {"up": 6.0}), true)


func _ground() -> Vector3:
	return Vector3(position.x, 0, position.z)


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
		battle.horde.hurt(best, dmg, (best.pos - from).normalized(), 2.0, {"up": 11.0 if battle.horde.src == "U" else 4.0})
		battle.horde.hit_arc(best.pos, 0, 1.6, PI, dmg * 0.5, 3.0, {"up": 9.0 if battle.horde.src == "U" else 0.0})
		at = to
		from = best.pos
		hits += 1
	battle.on_swing(hits, false)
