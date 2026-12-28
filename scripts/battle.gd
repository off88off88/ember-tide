class_name Battle
extends Node3D
## 爬塔主流程：樓層任務、戰鬥結算、掉落、魔王招式與鏡頭。

signal quit_to_title

var hero: Hero
var horde: Horde
var fx: Fx
var hud: Hud
var world: World
var cam: Camera3D

var floor_n := 1
var quest := {}
var progress := 0.0
var cleared := false
var peace := false             # 休息樓層
var leaving := false
var foe_hp_mul := 1.0
var foe_atk_mul := 1.0
var weapon_plus := 0
var mods := {}
var bless := {}                # 祝福，抵達休息樓層時清空
var bless_taken: Array[String] = []

var kills := 0
var combo := 0
var combo_t := 0.0
var best_combo := 0
var floor_time := 0.0
var spawn_t := 0.0
var hitstop := 0.0
var boss: Foe

var shots: Array[Dictionary] = []
var areas: Array[Dictionary] = []
var warns: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var queue: Array[Dictionary] = []
var spikes: Array[Dictionary] = []
var run_loot: Array[String] = []

var cam_yaw := 0.0
var cam_pitch := 43.0
var cam_dist := 12.5
var cam_focus := Vector3.ZERO
var shake_v := 0.0
var zoom_t := 0.0
var zoom_at: Vector3
var brazier_t := 0.0
var near_station := {}
var tap_dir := ""
var tap_ms := 0
var last_key := ""

var _shot_mesh := {}
var _drop_mesh: ArrayMesh
var _spike_mesh: ArrayMesh

## 每命中一個敵人累積的大招量：快攻最快
const GAUGE := {"J": 0.55, "K": 0.4, "U": 0.13, "I": 0.07, "X": 0.05}
const BLESSINGS := {
	"atk": ["熾刃", "攻擊力 +20%", 0.2], "area": ["廣域", "攻擊範圍 +15%", 0.15],
	"crit": ["銳眼", "爆擊率 +12%", 0.12], "fin": ["疾咒", "收尾招與奧義傷害 +25%", 0.25],
	"ult": ["戰意", "大招蓄積 +35%", 0.35], "steal": ["噬火", "擊殺回復 0.6% 生命", 0.006],
	"speed": ["輕風", "移動速度 +10%", 0.1], "burn": ["餘燼", "攻擊有 15% 機率點燃", 0.15],
	"hp": ["石心", "生命上限 +20%", 0.2], "regen": ["甘泉", "每秒回復 0.6% 生命", 0.006],
}


func _ready() -> void:
	fx = Fx.new()
	add_child(fx)
	world = World.new()
	add_child(world)
	cam = Camera3D.new()
	cam.fov = 48
	cam.far = 140
	add_child(cam)
	cam.current = true
	calc_mods_base()
	hero = Hero.new()
	add_child(hero)
	horde = Horde.new()
	add_child(horde)
	hero.setup(self, G.hero_id)
	horde.setup(self, FoeData.T.keys())
	hud = Hud.new()
	hud.battle = self
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	_build_meshes()
	enter_floor(G.start_floor)


func calc_mods_base() -> void:
	mods = {"crit": 0.05, "speed": 0.0, "ult": 0.0, "fin": 0.0, "burn": 0.0, "steal": 0.0, "regen": 0.0, "area": 0.0}


func calc_mods() -> void:
	for k in mods:
		mods[k] = hero.stat.get(k, 0.0) + bless.get(k, 0.0)
	var p := G.prof()
	weapon_plus = int(p.bag[p.eq.weapon].plus) if p.eq.has("weapon") else 0


func _build_meshes() -> void:
	var k := MeshKit.new()
	k.ball(Vector3.ZERO, Vector3(0.34, 0.34, 0.42), Color(1.0, 0.5, 0.15, 0.0), Vector3.ZERO, 5, 8)
	k.cyl(Vector3(0, 0, -0.5), 0.0, 0.26, 0.7, Color(1.0, 0.3, 0.08, 0.1), Vector3(90, 0, 0), 7)
	_shot_mesh["fire"] = k.mesh()
	k = MeshKit.new()
	k.ball(Vector3.ZERO, Vector3(0.72, 0.72, 0.72), Color(1.0, 0.55, 0.2, 0.0), Vector3.ZERO, 6, 10)
	k.ring(Vector3.ZERO, 1.0, 0.09, Color(0.7, 0.6, 1.0, 0.0), Vector3(70, 0, 0), 14)
	k.ring(Vector3.ZERO, 1.0, 0.09, Color(0.7, 0.6, 1.0, 0.0), Vector3(20, 60, 0), 14)
	_shot_mesh["orb"] = k.mesh()
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, 0.3), 0.17, 0.0, 0.8, Color(0.55, 0.88, 1.0, 0.25), Vector3(90, 0, 0), 5)
	k.cyl(Vector3(0, 0, -0.3), 0.0, 0.17, 0.4, Color(0.75, 0.95, 1.0, 0.1), Vector3(90, 0, 0), 5)
	_shot_mesh["ice"] = k.mesh()
	k = MeshKit.new()
	k.cyl(Vector3.ZERO, 0.03, 0.03, 0.9, Color(0.6, 1.0, 0.75, 0.1), Vector3(90, 0, 0), 5)
	k.cyl(Vector3(0, 0, 0.55), 0.09, 0.0, 0.26, Color(0.7, 1.0, 0.8, 0.0), Vector3(90, 0, 0), 4)
	k.box(Vector3(0, 0, -0.42), Vector3(0.02, 0.18, 0.2), Color(0.4, 0.95, 0.6, 0.2))
	_shot_mesh["arrow"] = k.mesh()
	k = MeshKit.new()
	k.cyl(Vector3(0, 0, -0.4), 0.02, 0.12, 2.2, Color(0.5, 1.0, 0.7, 0.0), Vector3(90, 0, 0), 6)
	k.cyl(Vector3(0, 0, 0.95), 0.22, 0.0, 0.6, Color(0.8, 1.0, 0.9, 0.0), Vector3(90, 0, 0), 4)
	_shot_mesh["bolt"] = k.mesh()
	k = MeshKit.new()
	k.ring(Vector3(0, 0, -1.3), 1.7, 0.16, Color(0.45, 0.8, 1.0, 0.0), Vector3(-90, 0, 0), 14, 180.0)
	k.ring(Vector3(0, 0, -1.6), 1.6, 0.1, Color(0.8, 0.95, 1.0, 0.0), Vector3(-90, 0, 0), 14, 180.0)
	_shot_mesh["wave"] = k.mesh()
	k = MeshKit.new()
	k.ball(Vector3.ZERO, Vector3(0.28, 0.28, 0.28), Color(1.0, 0.35, 0.5, 0.0), Vector3.ZERO, 4, 7)
	k.ring(Vector3.ZERO, 0.42, 0.06, Color(1.0, 0.75, 0.5, 0.0), Vector3(70, 0, 0), 9)
	_shot_mesh["foe"] = k.mesh()
	k = MeshKit.new()
	k.ball(Vector3.ZERO, Vector3(0.26, 0.24, 0.26), Color("7a4a30"), Vector3.ZERO, 5, 8)
	k.cyl(Vector3(0, 0.24, 0), 0.12, 0.15, 0.1, Color("5a3422"), Vector3.ZERO, 8)
	k.cyl(Vector3(0, 0.36, 0), 0.12, 0.0, 0.26, Color(1.0, 0.5, 0.15, 0.0), Vector3.ZERO, 6)
	_shot_mesh["pot"] = k.mesh()
	k = MeshKit.new()
	k.ball(Vector3.ZERO, Vector3(0.9, 0.9, 0.9), Color("4a3a38"), Vector3.ZERO, 5, 7)
	k.ball(Vector3(0, -0.15, 0), Vector3(0.92, 0.85, 0.92), Color(1.0, 0.42, 0.12, 0.0), Vector3(180, 0, 0), 3, 7, 0.45)
	_shot_mesh["rock"] = k.mesh()
	k = MeshKit.new()
	k.cyl(Vector3(0, -0.13, 0), 0.0, 0.2, 0.26, Color(1, 1, 1, 0.45), Vector3.ZERO, 6)
	k.cyl(Vector3(0, 0.13, 0), 0.2, 0.0, 0.26, Color(1, 1, 1, 0.45), Vector3.ZERO, 6)
	_drop_mesh = k.mesh()
	k = MeshKit.new()
	k.cyl(Vector3(0, 0.8, 0), 0.32, 0.0, 1.8, Color(0.6, 0.88, 1.0, 0.55), Vector3(8, 0, 6), 5)
	k.cyl(Vector3(0.3, 0.45, 0.1), 0.2, 0.0, 1.0, Color(0.6, 0.88, 1.0, 0.55), Vector3(0, 0, -24), 5)
	k.cyl(Vector3(-0.25, 0.4, -0.1), 0.18, 0.0, 0.9, Color(0.6, 0.88, 1.0, 0.55), Vector3(-10, 0, 26), 5)
	_spike_mesh = k.mesh()


# ---------- 樓層 ----------
func _clear_field() -> void:
	for w in warns:
		fx.kill(w.n)
	warns.clear()
	for l in [shots, drops, spikes]:
		for d in l:
			if d.has("n") and is_instance_valid(d.n):
				d.n.queue_free()
		l.clear()
	areas.clear()
	queue.clear()
	horde.foes.clear()
	fx.clear()
	boss = null


func enter_floor(n: int) -> void:
	_clear_field()
	floor_n = n
	cleared = false
	leaving = false
	progress = 0.0
	floor_time = 0.0
	spawn_t = 0.0
	combo = 0
	var p := G.prof()
	p.best = maxi(int(p.best), n)
	peace = Zones.is_rest(n)
	foe_hp_mul = Zones.hp_mul(n)
	foe_atk_mul = Zones.atk_mul(n)
	world.build(n)
	quest = Zones.quest(n)
	hero.position = world.entry()
	hero.air = false
	hero.vy = 0.0
	hero.dive = {}
	hero.seq = ""
	hero.yaw = PI
	hero.vel = Vector3.ZERO
	hero.queue.clear()
	hero.cmd = ""
	if hero.state != "move":
		hero.state = "move"
		hero.model.play("idle", 1.0, true)
	cam_focus = hero.position
	cam_yaw = 0.0
	var z := Zones.zone(n)
	if peace:
		bless.clear()
		bless_taken.clear()
		hero.refresh(true)
		p.floor = n
		p.unlocked = maxi(int(p.unlocked), n)
		G.save_game()
		Snd.music("rest")
		hud.banner("第 %d 層　休息處" % n, "進度已存檔　·　前方是「%s」" % Zones.LIST[z].name, 3.2)
	elif quest.kind == "boss":
		Snd.music("boss")
		later(0.8, func():
			boss = horde.spawn(Zones.LIST[z].boss, Vector3(0, 0, -world.radius * 0.35))
			boss.cd = 2.2
			zoom_at = boss.pos + Vector3.UP * 2.0
			zoom_t = 2.0
			Snd.play("roar")
			shake(0.6)
			hud.banner(boss.d.name, Zones.LIST[z].sub, 3.0, Color("ff8a5a")))
	else:
		Snd.music("battle%d" % (z % 2))
		hud.banner("第 %d 層　%s" % [n, Zones.place(n)], quest.text + _quest_tail(), 2.6)
		_start_quest()
	if not peace:
		var tips := PackedStringArray()
		for q in world.recipe.gims:
			tips.append(Zones.GIMS[q])
		hud.note = "機關：" + "　／　".join(tips)
		hud.note_t = 7.0
	hud.fade_in()


func _quest_tail() -> String:
	match quest.kind:
		"slay": return "　%d 名" % quest.n
		"seal": return "　%d 座" % quest.n
		"captain": return "　%d 名" % quest.n
		"survive": return "　%d 秒" % int(quest.n)
	return ""


func _start_quest() -> void:
	match quest.kind:
		"seal":
			for i in int(quest.n):
				var a: float = TAU * i / quest.n + PI
				var at := world.clamp_pos(Vector3(sin(a), 0, cos(a)) * world.edge(a) * 0.6, 1.4)
				horde.spawn(FoeData.SEAL, at)
				for j in 6:
					var b := TAU * j / 6
					horde.spawn(Zones.pick(floor_n), at + Vector3(sin(b), 0, cos(b)) * 2.6)
		"captain":
			later(3.0, func():
				for i in int(quest.n):
					var f := horde.spawn(FoeData.CAPTAIN, spawn_point(9.0, 15.0))
					if f:
						fx.pillar(f.pos, 1.6, 7.0, Color(1, 0.4, 0.2), 0.9)
				Snd.play("horn")
				hud.callout("樓層隊長現身", Color("ff9a6a")))


func spawn_point(lo: float, hi: float) -> Vector3:
	for i in 8:
		var a := randf() * TAU
		var p := hero.position + Vector3(sin(a), 0, cos(a)) * randf_range(lo, hi)
		p.y = 0.0
		if world.inside(p, 1.5) and not world.blocked(p, 0.8):
			return p
	var q := -hero.position.normalized() * world.radius * 0.6 if hero.position.length() > 1.0 else Vector3(0, 0, -world.radius * 0.6)
	return world.clamp_pos(q + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)), 0.8)


func _spawn_tick(dt: float) -> void:
	if cleared or peace or hero.state == "dead":
		return
	spawn_t -= dt
	if spawn_t > 0.0:
		return
	var z := Zones.zone(floor_n)
	var cap := 46 + (floor_n % 10) * 5 + z * 6
	if G.high():
		cap += 26
	if quest.kind == "boss":
		cap = 10 + z
	elif quest.kind == "survive":
		cap += 24
	var alive := horde.alive_count()
	if quest.kind == "boss" and boss == null:
		return
	spawn_t = 0.5 if quest.kind != "boss" else 2.5
	if alive >= cap:
		horde.recycle(hero.position, 26.0)
		return
	# 成群出現，讓玩家一刀掃到一片
	var n := mini(cap - alive, 14 if alive < cap / 2 else 8)
	if quest.kind == "boss":
		n = mini(n, 4)
	var at := spawn_point(8.0, 16.0)
	var kind := Zones.pick(floor_n)
	var few := 0
	for i in n:
		var t := kind if randf() < 0.55 else Zones.pick(floor_n)
		if FoeData.T[t].has("few"):
			# 特殊怪一群只出幾隻，其餘補上步兵
			few += 1
			if few > FoeData.T[t].few:
				t = FoeData.IMP if randf() < 0.6 else FoeData.BONE
		_meet(t)
		var q := at + Vector3(randf_range(-3.2, 3.2), 0, randf_range(-3.2, 3.2))
		var champ: bool = quest.kind != "boss" and floor_n >= 3 and i == 0 and FoeData.T[t].ai == "melee" and randf() < 0.42
		horde.spawn(t, world.clamp_pos(q, 0.7), champ)
	fx.ring(at, 3.5, Color(1.0, 0.35, 0.12), 0.5)


## 第一次遇到的怪，提示怎麼對付
func _meet(t: int) -> void:
	var p := G.prof()
	var met: Array = p.get_or_add("met", [])
	var tip: String = FoeData.T[t].get("tip", "")
	if tip == "" or met.has(t) or met.has(float(t)) or hud.note_t > 1.0:
		return
	met.append(t)
	hud.note = "新敵人　%s：%s" % [FoeData.T[t].name, tip]
	hud.note_t = 7.0


func _check_quest(dt: float) -> void:
	if cleared or peace:
		return
	if quest.kind == "survive" and floor_time > 1.5:
		progress += dt
	if quest.kind == "boss":
		if boss and boss.state == Foe.DEAD:
			_clear_floor()
	elif progress >= quest.n:
		_clear_floor()


func _clear_floor() -> void:
	cleared = true
	var p := G.prof()
	queue.clear()
	for w in warns:
		fx.kill(w.n)
	warns.clear()
	for s in shots:
		if s.foe:
			s.life = 0.0
	for f in horde.foes:
		if f.state != Foe.DEAD:
			f.hp = 0.0
			horde._die(f)
	var z := Zones.zone(floor_n)
	var gold := int((18 + floor_n * 5) * (4.0 if quest.kind == "boss" else 1.0))
	p.gold = int(p.gold) + gold
	var lead := hero.position + Vector3(0, 0, -2.0)
	if quest.kind == "boss":
		var first: bool = not p.bosses.has(float(floor_n)) and not p.bosses.has(floor_n)
		if first:
			p.bosses.append(floor_n)
		drop_item(boss.pos, Gear.roll(z, 0.6, 4 if first else 3))
		for i in 4:
			drop_item(boss.pos, Gear.roll(z, 0.35))
		Engine.time_scale = 0.3
		get_tree().create_timer(0.9, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
		zoom_at = boss.pos + Vector3.UP
		zoom_t = 1.0
		shake(1.0)
		Snd.play("boom")
	else:
		for i in 2:
			drop_item(lead, Gear.roll(z, 0.08))
	Snd.play("victory")
	if floor_n >= 100:
		hero.state = "win"
		hero.model.play("win", 0.8)
		G.save_game()
		get_tree().create_timer(3.5).timeout.connect(func(): hud.open_ending())
		return
	hud.banner("第 %d 層突破" % floor_n, "獲得 %d 燼晶　·　前往傳送門上樓" % gold, 2.6, Color("ffd98a"))
	if floor_n % 10 in [4, 7]:
		get_tree().create_timer(1.4).timeout.connect(func():
			if cleared and not leaving:
				hud.open_blessing(_roll_bless()))
	world.open_portal(world.exit_pos(), Color(Zones.info(floor_n).acc as String))


func _roll_bless() -> Array:
	var k := BLESSINGS.keys()
	k.shuffle()
	return k.slice(0, 3)


func take_bless(k: String) -> void:
	bless[k] = bless.get(k, 0.0) + BLESSINGS[k][2]
	bless_taken.append(k)
	hero.refresh()
	Snd.play("level")
	fx.pillar(hero.position, 1.6, 6.0, Moves.GOLD, 0.9)


func go_up() -> void:
	if leaving:
		return
	leaving = true
	for d in drops:
		_collect(d)
	drops.clear()
	Snd.play("wind")
	hud.fade_out(func(): enter_floor(floor_n + 1))


func on_dead() -> void:
	Snd.play("defeat")
	Snd.music("")
	G.save_game()
	get_tree().create_timer(1.8).timeout.connect(func(): hud.open_defeat())


func later(t: float, f: Callable, owner_foe: Foe = null) -> void:
	queue.append({"t": t, "f": f, "o": owner_foe})


# ---------- 每幀 ----------
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_input_tick()
	var g := dt
	if hitstop > 0.0:
		hitstop -= dt
		g = dt * 0.08
	floor_time += g
	combo_t -= g
	if combo_t <= 0.0:
		combo = 0
	hero.step(g)
	_shots_tick(g)
	_areas_tick(g)
	_spikes_tick(g)
	horde.src = ""             # 之後的傷害來自機關與爆炸，不算玩家的鍵
	horde.airborne = false
	horde.step(g)
	_queue_tick(g)
	_warns_tick(g)
	_drops_tick(g)
	if not peace:
		world.gim.step(g, self)
	_spawn_tick(g)
	_check_quest(g)
	_station_tick()
	brazier_t -= dt
	if brazier_t <= 0.0:
		brazier_t = 0.12
		var acc := Color(Zones.info(floor_n).acc as String)
		for b in world.braziers:
			if randf() < 0.4 and b.distance_squared_to(hero.position) < 500.0:
				fx.mote(b + Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2)), Vector3(0, 1.6, 0), acc, 0.7, 0.7)
		if peace:
			fx.mote(Vector3(randf_range(-0.25, 0.25), 0.5, randf_range(-0.25, 0.25)), Vector3(0, 1.9, 0), Color(1, 0.5, 0.15), 0.8, 0.9)
		fx.mote(hero.position + Vector3(randf_range(-10, 10), 0.2, randf_range(-10, 8)), Vector3(randf_range(-0.3, 0.3), 1.0, 0), acc, 1.6, 0.14)
	RenderingServer.global_shader_parameter_set("hero_at", hero.position)
	if world.grass_mat:
		world.grass_mat.set_shader_parameter("hero", hero.position)
	_camera(dt)


func _input_tick() -> void:
	var s := Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	if s.length() > 1.0:
		s = s.normalized()
	if hud.stick.length() > 0.05:
		s = hud.stick
	if G.smoke:
		return
	hero.stick = Vector2.ZERO if hud.modal() else s
	if hud.modal():
		hero.hold_key = ""
		hero.sprint_hold = false
		return
	# 跑步：按住 Shift、快速點兩下方向，或把觸控搖桿推到底一會兒
	hero.sprint_hold = Input.is_action_pressed("run") or hud.stick_full > 0.4
	for a in ["left", "right", "up", "down"]:
		if Input.is_action_just_pressed(a):
			var now := Time.get_ticks_msec()
			if a == tap_dir and now - tap_ms < 280:
				hero.run_t = 0.25
			tap_dir = a
			tap_ms = now
	for a in ["J", "K", "U", "I", "jump", "dodge", "ult"]:
		if Input.is_action_just_pressed(a):
			act(a)
	var hold := ""
	for a in Moves.KEYS:
		if (Input.is_action_pressed(a) or hud.holding(a)) and (hold == "" or a == last_key):
			hold = a
	hero.hold_key = hold


## 玩家按下動作鍵（鍵盤、手把與觸控共用）
func act(a: String) -> void:
	if peace and a in ["J", "I"]:
		interact()
		return
	last_key = a
	hero.press(a)


func on_secret(_seq: String) -> void:
	hero.gauge = minf(100.0, hero.gauge + 6.0)
	hitstop = 0.1
	shake(0.35)


func stick_to_world(s: Vector2) -> Vector3:
	return Vector3(s.x, 0, s.y).rotated(Vector3.UP, cam_yaw)


func _camera(dt: float) -> void:
	var aspect_k := 1.0
	var tgt := hero.position + hero.vel * 0.18
	tgt.y *= 0.5
	var dist := cam_dist * aspect_k
	if peace:
		dist = 13.5
	if boss and boss.state != Foe.DEAD:
		tgt = tgt.lerp(boss.pos, 0.25)
		dist += 2.0
	if zoom_t > 0.0:
		zoom_t -= dt
		tgt = zoom_at
		dist = 9.5
	cam_focus = cam_focus.lerp(tgt, minf(1.0, dt * 6.0))
	var b := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, -deg_to_rad(cam_pitch))
	cam.position = cam_focus + Vector3.UP * 1.0 + b * Vector3(0, 0, dist)
	cam.basis = b
	shake_v = maxf(0.0, shake_v - dt * 2.4)
	if shake_v > 0.0 and G.data.shake:
		var k := shake_v * shake_v * 0.6
		cam.position += Vector3(randf_range(-k, k), randf_range(-k, k), randf_range(-k, k))


func shake(v: float) -> void:
	shake_v = minf(1.0, maxf(shake_v, v))


func _queue_tick(dt: float) -> void:
	var i := 0
	while i < queue.size():
		var q := queue[i]
		q.t -= dt
		if q.t <= 0.0:
			queue.remove_at(i)
			if q.o == null or q.o.alive():
				q.f.call()
		else:
			i += 1


# ---------- 命中回饋 ----------
func on_damage(f: Foe, dmg: float, crit: bool, dot: bool) -> void:
	if not dot:
		combo += 1
		best_combo = maxi(best_combo, combo)
		combo_t = 3.0
		hero.gauge = minf(100.0, hero.gauge + GAUGE.get(horde.src, 0.03) * (1.0 + mods.ult) * (1.8 if f.elite else 1.0))
	if f.elite or crit or randf() < 0.3:
		hud.popup(f.pos + Vector3.UP * (f.d.h + 0.2), str(maxi(1, int(dmg))), Color("ffcf4a") if crit else Color.WHITE, 30 if crit else 21)


func on_swing(hits: int, heavy: bool) -> void:
	if hits <= 0:
		return
	Snd.play("heavy" if heavy else ("hit" if randf() < 0.5 else "hit2"), 0.75)
	hitstop = maxf(hitstop, 0.055 if heavy else 0.028)
	shake(0.32 if heavy else 0.16)


func on_ult(n: String) -> void:
	hud.ult_flash = 1.0
	hud.callout(n, Color("ffe08a"), 44)
	Snd.play("ult")
	shake(0.6)
	hitstop = 0.18


func on_kill(f: Foe) -> void:
	kills += 1
	var p := G.prof()
	p.kills = int(p.kills) + 1
	if mods.steal > 0.0 and hero.hp > 0.0:
		hero.hp = minf(hero.max_hp, hero.hp + hero.max_hp * mods.steal)
	var ups := G.gain_xp(int(f.d.xp * (1.0 + 0.2 * floor_n)))
	if ups > 0:
		hero.refresh()
		hero.hp = minf(hero.max_hp, hero.hp + hero.max_hp * 0.35)
		fx.pillar(hero.position, 1.8, 7.0, Moves.GOLD, 1.0)
		fx.ring(hero.position, 5.0, Moves.GOLD, 0.6)
		hud.callout("等級提升　Lv.%d" % int(p.lv), Color("ffe08a"))
		Snd.play("level")
	p.gold = int(p.gold) + (1 if randf() < 0.35 else 0) * (1 + floor_n / 12)
	match quest.get("kind", ""):
		"slay":
			progress += 1
		"seal":
			if f.type == FoeData.SEAL:
				progress += 1
				fx.pillar(f.pos, 2.4, 10.0, Color(1, 0.5, 0.2), 1.0)
				Snd.play("capture")
				shake(0.6)
				hud.callout("封印破壞 %d / %d" % [progress, quest.n], Color("ffb36a"))
		"captain":
			if f.type == FoeData.CAPTAIN:
				progress += 1
				hud.callout("隊長討伐 %d / %d" % [progress, quest.n], Color("ffb36a"))
	var z := Zones.zone(floor_n)
	if f.type == FoeData.CAPTAIN:
		drop_item(f.pos, Gear.roll(z, 0.25, 1))
	elif not f.boss and f.type != FoeData.SEAL:
		var x := randf()
		if x < (0.4 if f.champ else (0.18 if f.elite else 0.03)):
			drop_item(f.pos, Gear.roll(z))
		elif x > 0.985:
			_add_drop(f.pos, "", Color(0.35, 1.0, 0.45))


# ---------- 掉落 ----------
func drop_item(at: Vector3, k: String) -> void:
	_add_drop(at, k, Gear.color(k))


func _add_drop(at: Vector3, k: String, col: Color) -> void:
	var n := MeshInstance3D.new()
	n.mesh = _drop_mesh
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/gem.gdshader")
	m.set_shader_parameter("col", col)
	n.material_override = m
	add_child(n)
	var a := randf() * TAU
	n.position = at + Vector3(0, 0.6, 0)
	drops.append({"n": n, "k": k, "col": col, "t": 0.0, "v": Vector3(sin(a) * randf_range(1, 3.5), 6.0, cos(a) * randf_range(1, 3.5))})


func _drops_tick(dt: float) -> void:
	var i := 0
	while i < drops.size():
		var d := drops[i]
		d.t += dt
		var n: MeshInstance3D = d.n
		n.rotation.y += dt * 3.0
		var to := hero.position + Vector3.UP - n.position
		if d.t > 0.7 and (to.length() < 4.5 or cleared or d.t > 9.0) and hero.state != "dead":
			n.position += to.normalized() * minf(to.length(), dt * (10.0 + d.t * 6.0))
			if to.length() < 0.8:
				_collect(d)
				drops.remove_at(i)
				continue
		else:
			d.v.y -= 16.0 * dt
			n.position += d.v * dt
			if n.position.y < 0.45:
				n.position.y = 0.45
				d.v = Vector3.ZERO
			n.position = world.limit(n.position, 0.5)
			if d.k != "" and Gear.parse(d.k).r >= 2 and randf() < 0.25:
				fx.mote(n.position, Vector3(0, 3.0, 0), d.col, 0.7, 0.35)
		i += 1


func _collect(d: Dictionary) -> void:
	if is_instance_valid(d.n):
		d.n.queue_free()
	if d.k == "":
		hero.heal(0.12)
		return
	Gear.add(G.prof(), d.k)
	run_loot.append(d.k)
	hud.loot(d.k)
	Snd.play("capture" if Gear.parse(d.k).r >= 3 else "ui", 0.6)


# ---------- 投射物 ----------
func shoot(kind: String, n: int, spread: float, spd: float, dmg: float, o: Dictionary) -> void:
	for i in n:
		var a := hero.yaw + deg_to_rad((i - (n - 1) / 2.0) * spread + o.get("off", 0.0))
		_add_shot(kind, hero.position + Vector3.UP * 1.0 + Vector3(sin(a), 0, cos(a)) * 0.7, a, spd, dmg, o, false)
		if hero.position.y > 0.8 and not shots.is_empty():
			# 從空中射出時往下傾，約 7 步外落地
			var s := shots[-1]
			s.v.y = -hero.position.y * spd / 7.0
			(s.n as Node3D).rotation.x = atan2(-s.v.y, spd)


func foe_shot(at: Vector3, dir: Vector3, spd: float, dmg: float, life := 2.6) -> void:
	_add_shot("foe", at, atan2(dir.x, dir.z), spd, dmg, {"rad": 0.55, "life": life}, true)


func _add_shot(kind: String, at: Vector3, a: float, spd: float, dmg: float, o: Dictionary, foe: bool) -> void:
	if shots.size() > 130:
		return
	var n := MeshInstance3D.new()
	n.mesh = _shot_mesh[kind]
	n.material_override = MeshKit.toon()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.position = at
	n.rotation.y = a
	if kind in ["wave", "bolt"]:
		n.scale = Vector3.ONE * clampf(o.rad, 0.8, 1.8)
	shots.append({"n": n, "kind": kind, "v": Vector3(sin(a), 0, cos(a)) * spd, "yaw": a, "dmg": dmg, "life": o.life, "rad": o.rad,
		"pierce": o.get("pierce", 1), "kb": o.get("kb", 4.0), "up": o.get("up", 0.0), "boom": o.get("boom", 0.0), "freeze": o.get("freeze", 0.0), "foe": foe, "seen": {}, "max": o.get("max", 0), "src": horde.src, "airborne": horde.airborne})


func _shots_tick(dt: float) -> void:
	var i := 0
	while i < shots.size():
		var s := shots[i]
		var n: MeshInstance3D = s.n
		s.life -= dt
		n.position += s.v * dt
		var done: bool = s.life <= 0.0 or not world.inside(n.position, -1.0)
		if not s.foe and s.v.y < 0.0 and n.position.y <= 0.7:
			n.position.y = 0.7
			s.v.y = 0.0
			n.rotation.x = 0.0
			done = s.boom > 0.0
		if s.foe:
			var d := hero.position - n.position
			d.y = 0.0
			if world.blocked(n.position):
				done = true
			elif d.length() < s.rad + 0.35 and absf(hero.position.y + 1.0 - n.position.y) < 1.3:
				hero.take_hit(s.dmg, s.v.normalized())
				done = true
		else:
			world.gim.struck(n.position, s.rad * 0.6)
			horde.src = s.src
			horde.airborne = s.airborne
			if s.kind == "fire" or s.kind == "orb":
				if randf() < 0.7:
					fx.mote(n.position, -s.v * 0.1, Moves.FIRE, 0.3, 0.6 if s.kind == "fire" else 1.1)
			for f in horde.foes:
				if f.state == Foe.DEAD or f.hp <= 0.0 or s.seen.has(f) or f.hidden():
					continue
				var dx: float = f.pos.x - n.position.x
				var dz: float = f.pos.z - n.position.z
				var rr: float = f.d.rad + s.rad
				if dx * dx + dz * dz > rr * rr or f.pos.y > maxf(3.5, n.position.y + 1.5):
					continue
				s.seen[f] = true
				if s.boom > 0.0:
					done = true
					break
				var ho := {"up": s.up}
				if s.freeze > 0.0:
					ho["freeze"] = s.freeze
				horde.hurt(f, s.dmg, Vector3(s.v.x, 0, s.v.z).normalized(), s.kb, ho)
				Snd.play("hit" if randf() < 0.5 else "hit2", 0.45)
				hitstop = maxf(hitstop, 0.012)
				s.pierce -= 1
				if s.pierce <= 0:
					done = true
					break
			if done and s.boom > 0.0:
				var at := Vector3(n.position.x, 0, n.position.z)
				var big: bool = s.boom > 3.5
				fx.ring(at, s.boom * 1.15, Moves.FIRE, 0.35)
				fx.burst(at + Vector3.UP, Moves.FIRE, 22 if big else 9, 8.0, 0.55)
				var c := horde.hit_arc(at, 0, s.boom, PI, s.dmg, s.kb, {"up": s.up if s.up > 0.0 else (2.5 if s.src != "J" else 0.0), "max": s.max})
				Snd.play("boom", 0.8 if big else 0.4)
				on_swing(c, big)
		if done:
			n.queue_free()
			shots.remove_at(i)
		else:
			i += 1


func meteor(at: Vector3, r: float, dmg: float, cap := 0) -> void:
	at.y = 0.0
	var n := MeshInstance3D.new()
	n.mesh = _shot_mesh["rock"]
	n.material_override = MeshKit.toon()
	add_child(n)
	n.scale = Vector3.ONE * (r / 4.0)
	n.position = at + Vector3(-5, 15, -3)
	fx.ring(at, r * 0.8, Moves.FIRE, 0.45)
	spikes.append({"n": n, "t": 0.42, "kind": "meteor", "at": at, "r": r, "dmg": dmg, "src": horde.src, "max": cap})


func ice_spike(at: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.mesh = _spike_mesh
	n.material_override = MeshKit.toon()
	add_child(n)
	n.position = at
	n.rotation.y = randf() * TAU
	n.scale = Vector3.ONE * 0.1
	spikes.append({"n": n, "t": 1.1, "kind": "ice", "s": randf_range(0.8, 1.5)})


func _spikes_tick(dt: float) -> void:
	var i := 0
	while i < spikes.size():
		var s := spikes[i]
		s.t -= dt
		var n: MeshInstance3D = s.n
		if s.kind == "ice":
			var k := minf(1.0, (1.1 - s.t) * 9.0) * clampf(s.t * 4.0, 0.05, 1.0)
			n.scale = Vector3.ONE * maxf(0.05, k) * s.s
		elif s.kind == "lob":
			var u := clampf(1.0 - s.t, 0.0, 1.0)
			n.position = (s.from as Vector3).lerp(s.at, u) + Vector3.UP * 4.0 * u * (1.0 - u) * 4.5
			n.rotation += Vector3(7, 2, 0) * dt
			if randf() < 0.4:
				fx.mote(n.position, Vector3(0, 0.6, 0), Moves.FIRE, 0.3, 0.4)
		else:
			n.position = s.at + Vector3(-5, 15, -3) * maxf(0.0, s.t / 0.42)
			n.rotation += Vector3(5, 3, 0) * dt
			fx.mote(n.position, Vector3(0, 1, 0), Moves.FIRE, 0.35, 1.2)
			if s.t <= 0.0:
				horde.src = s.src
				horde.airborne = false
				fx.ring(s.at, s.r * 1.15, Moves.FIRE)
				fx.pillar(s.at, s.r * 0.45, 5.0, Moves.FIRE, 0.45)
				fx.burst(s.at + Vector3.UP * 0.4, Moves.FIRE, 16, 11.0, 0.5)
				Snd.play("boom", 0.7)
				on_swing(horde.hit_arc(s.at, 0, s.r, PI, s.dmg, 8.0, {"up": 9.0, "burn": true, "max": s.max}), true)
		if s.t <= 0.0:
			n.queue_free()
			spikes.remove_at(i)
		else:
			i += 1


## 持續範圍：storm 旋風、rain 箭雨
func area(kind: String, at: Vector3, r: float, life: float, dmg: float, col := Moves.WIND) -> void:
	areas.append({"kind": kind, "at": at, "r": r, "life": life, "dmg": dmg, "t": 0.0, "col": col, "src": horde.src})


func _areas_tick(dt: float) -> void:
	var i := 0
	while i < areas.size():
		var a := areas[i]
		a.life -= dt
		a.t -= dt
		if a.kind == "rain":
			for q in mini(6, 1 + int(a.r * 0.5)):
				var p: Vector3 = a.at + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * a.r * 0.8
				fx.mote(p + Vector3(-1.4, 7.5, 0), Vector3(6, -34, 0), a.col, 0.22, 0.5)
		if a.t <= 0.0:
			a.t = 0.22
			horde.src = a.src
			horde.airborne = false
			if a.kind == "storm":
				fx.pillar(a.at, a.r * 0.55, 4.6, a.col, 0.42, 7.0)
				fx.slash(a.at + Vector3.UP * 0.7, randf() * TAU, a.r, 300, a.col)
				on_swing(horde.hit_arc(a.at, 0, a.r, PI, a.dmg, 2.5, {"pull": true, "up": 8.0 if a.src == "U" else 3.0}), false)
			else:
				fx.ring(a.at + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * a.r * 0.6, 1.8, a.col, 0.3)
				on_swing(horde.hit_arc(a.at, 0, a.r, PI, a.dmg, 1.0, {"up": 2.5 if randf() < 0.3 else 0.0}), false)
		if a.life <= 0.0:
			areas.remove_at(i)
		else:
			i += 1


# ---------- 敵方預警與魔王 ----------
## 拋物線投擲：先畫落點再落下
func lob(from: Vector3, to: Vector3, r: float, dmg: float) -> void:
	to = world.limit(Vector3(to.x, 0, to.z), 0.6)
	warn(to, r, 1.0, dmg, null)
	var n := MeshInstance3D.new()
	n.mesh = _shot_mesh["pot"]
	n.material_override = MeshKit.toon()
	add_child(n)
	n.position = from
	spikes.append({"n": n, "t": 1.0, "kind": "lob", "from": from, "at": to})


## 自爆：玩家和附近的怪都會被炸到
func explode(at: Vector3, r: float, dmg: float) -> void:
	at.y = 0.0
	fx.ring(at, r * 1.15, Moves.FIRE)
	fx.pillar(at, r * 0.5, 4.5, Moves.FIRE, 0.4)
	fx.burst(at + Vector3.UP * 0.5, Moves.FIRE, 14, 9.0, 0.45)
	Snd.play("boom", 0.6)
	shake(0.35)
	var d := hero.position - at
	d.y = 0.0
	if d.length() < r and hero.position.y < 1.2:
		hero.take_hit(dmg, d.normalized())
	# 晚一點再炸到別人，連鎖時才看得清楚
	later(0.12, func(): horde.hit_arc(at, 0, r + 0.6, PI, hero.power() * 2.4, 9.0, {"up": 9.0, "burn": true}))


func warn(at: Vector3, r: float, life: float, dmg: float, who: Foe) -> void:
	at.y = 0.0
	warns.append({"n": fx.warn(at, r, life + 0.02), "at": at, "r": r, "t": life, "dmg": dmg, "o": who})


func cancel_warn(who: Foe) -> void:
	for i in range(warns.size() - 1, -1, -1):
		if warns[i].o == who:
			fx.kill(warns[i].n)
			warns.remove_at(i)
	for i in range(queue.size() - 1, -1, -1):
		if queue[i].o == who:
			queue.remove_at(i)


func _warns_tick(dt: float) -> void:
	var i := 0
	while i < warns.size():
		var w := warns[i]
		w.t -= dt
		if w.t > 0.0:
			i += 1
			continue
		warns.remove_at(i)
		if w.o and not w.o.alive():
			continue
		var col := Color(1.0, 0.4, 0.15)
		fx.ring(w.at, w.r * 1.1, col, 0.4)
		fx.burst(w.at + Vector3.UP * 0.3, col, 8, 7.0, 0.4)
		Snd.play("heavy", 0.5)
		shake(0.25)
		var d := hero.position - (w.at as Vector3)
		d.y = 0.0
		if d.length() < w.r + 0.2 and hero.position.y < 0.9:
			hero.take_hit(w.dmg, d.normalized() if d.length() > 0.1 else Vector3.BACK, w.o != null and w.o.elite)


const BOSS_SET := {
	FoeData.WARLORD: ["swipe", "slam", "charge", "swipe"],
	FoeData.COLOSSUS: ["swipe", "quake", "rain", "slam"],
	FoeData.BELL: ["ringshot", "swipe", "quake", "summon"],
	FoeData.FROST: ["fan", "rain", "ringshot", "blink"],
	FoeData.SMITH: ["slam", "rain", "swipe", "cross"],
	FoeData.THORN: ["cross", "spiral", "rain", "summon"],
	FoeData.MOON: ["charge", "charge", "slam", "fan"],
	FoeData.STORM: ["blink", "cross", "charge", "ringshot"],
	FoeData.ASTRAL: ["spiral", "rain", "blink", "ringshot"],
	FoeData.KING: ["swipe", "blink", "spiral", "cross", "slam", "rain", "charge"],
}


func boss_begin(f: Foe) -> void:
	if not f.enraged and f.hp < f.max_hp * 0.5:
		f.enraged = true
		fx.ring(f.pos, 9.0, Color(1, 0.2, 0.1), 0.8)
		fx.pillar(f.pos, 2.4, 9.0, Color(1, 0.25, 0.1), 1.0)
		hud.callout("魔王狂化", Color("ff5a4a"), 36)
		Snd.play("roar")
	var set_: Array = BOSS_SET[f.type]
	var pat: String = set_[f.pattern % set_.size()]
	f.pattern += 1
	var w: float = f.d.wind * (0.75 if f.enraged else 1.0)
	var hp := hero.position
	var dir := (hp - f.pos)
	dir.y = 0.0
	var dist := dir.length()
	dir = dir / maxf(dist, 0.01)
	if pat == "swipe" and dist > f.d.rng + 2.0:
		pat = "charge"
	Snd.play("warn", 0.5)
	var more := 1.4 if f.enraged else 1.0
	match pat:
		"swipe":
			warn(f.pos + dir * f.d.rng * 0.6, f.d.rng, w, f.atk, f)
			if f.enraged:
				warn(f.pos - dir * f.d.rng * 0.5, f.d.rng, w + 0.45, f.atk, f)
		"slam":
			var at := hp
			warn(at, 4.2, w + 0.25, f.atk * 1.25, f)
			later(w, func():
				f.pos = at - dir * 1.5
				fx.burst(f.pos + Vector3.UP, Color(1, 0.6, 0.3), 14, 8.0, 0.4), f)
		"charge":
			var length := minf(dist + 5.0, 18.0)
			var k := int(length / 2.4)
			for i in k:
				warn(f.pos + dir * (1.5 + i * 2.4), 1.9, w + i * 0.05, f.atk, f)
			var start := f.pos
			for i in 8:
				later(w + i * 0.045, func(): f.pos = start + dir * length * (i + 1) / 8.0, f)
		"quake":
			for i in 3:
				later(i * 0.45, func(): warn(f.pos, 4.0 + i * 2.6, w, f.atk, f), f)
		"rain":
			for i in int(9 * more):
				var p := hp + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7)) if i > 0 else hp
				later(i * 0.09, func(): warn(p, 2.2, w + 0.1, f.atk * 0.9, f), f)
		"cross":
			var a0 := randf() * PI
			for q in 4:
				for i in range(1, 6):
					var a := a0 + q * PI / 2.0
					warn(f.pos + Vector3(sin(a), 0, cos(a)) * i * 2.7, 1.7, w + i * 0.07, f.atk, f)
			if f.enraged:
				later(0.55, func():
					for q in 4:
						for i in range(1, 6):
							var a := a0 + PI / 4.0 + q * PI / 2.0
							warn(f.pos + Vector3(sin(a), 0, cos(a)) * i * 2.7, 1.7, w + i * 0.07, f.atk, f), f)
		"fan":
			for v in (2 if f.enraged else 1):
				later(w + v * 0.4, func():
					var d := (hero.position - f.pos).normalized()
					for i in 7:
						foe_shot(f.pos + Vector3.UP * 1.4, d.rotated(Vector3.UP, deg_to_rad((i - 3) * 11.0)), 10.0, f.atk * 0.7)
					Snd.play("ice", 0.6), f)
		"ringshot":
			for v in (3 if f.enraged else 2):
				later(w + v * 0.5, func():
					for i in 16:
						var a := TAU * (i + v * 0.5) / 16
						foe_shot(f.pos + Vector3.UP * 1.2, Vector3(sin(a), 0, cos(a)), 7.0, f.atk * 0.7, 3.2)
					Snd.play("wind", 0.8), f)
		"spiral":
			var n := 26 if f.enraged else 18
			for i in n:
				later(w + i * 0.07, func():
					for q in 2:
						var a := i * 0.42 + q * PI
						foe_shot(f.pos + Vector3.UP * 1.2, Vector3(sin(a), 0, cos(a)), 7.5, f.atk * 0.6, 3.0), f)
		"blink":
			fx.pillar(f.pos, 1.8, 6.0, Color(0.7, 0.6, 1.0), 0.5)
			var a := randf() * TAU
			var to := hp + Vector3(sin(a), 0, cos(a)) * 3.0
			f.pos = to
			fx.pillar(to, 1.8, 6.0, Color(0.7, 0.6, 1.0), 0.5)
			warn(to, 5.0, w + 0.2, f.atk, f)
		"summon":
			var z := Zones.zone(floor_n)
			for i in int(8 * more):
				var a := TAU * i / (8 * more)
				horde.spawn(Zones.pick(floor_n), f.pos + Vector3(sin(a), 0, cos(a)) * 3.5)
			fx.ring(f.pos, 5.0, Color(0.6, 1.0, 0.8), 0.6)
			warn(f.pos, 4.0, w, f.atk, f)


# ---------- 休息樓層 ----------
func _station_tick() -> void:
	near_station = {}
	if leaving:
		return
	if peace:
		var best := 99.0
		for s in world.stations:
			var d := hero.position.distance_to(s.pos)
			if d < s.r and d < best:
				best = d
				near_station = s
	elif cleared and world.portal and hero.position.distance_to(world.portal.position) < 1.9 and not hud.modal() and floor_time > 1.0:
		go_up()


func interact() -> void:
	if near_station.is_empty() or hud.modal():
		return
	Snd.play("ui")
	match near_station.id:
		"fire":
			hero.refresh(true)
			G.prof().floor = floor_n
			G.save_game()
			fx.pillar(hero.position, 1.6, 5.0, Color(1, 0.7, 0.3), 1.0)
			Snd.play("level", 0.7)
			hud.open_travel()
		"smith": hud.open_smith()
		"shop": hud.open_shop()
		"up": go_up()
