extends Node
## 自動測試機器人：godot -- --smoke [--hero=knight] [--from=1] [--to=11] [--shots=目錄] [--plan=ui|play]
## 會自己走位、出招、喝藥、換裝、強化並上樓；失敗時以代碼 1 結束。

var main: Node
var hero_id := "knight"
var from := 1
var to := 11
var shots := ""
var plan := "play"
var speed := 1.0
var t := 0.0
var last_floor := 0
var floor_real := 0.0
var shot_i := 0
var next_shot := 2.0
var act_t := 0.0
var deaths := 0
var lines := PackedStringArray()
var god := false
var bias := 0.0
var limit := 900.0
var prep := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var q := a.split("=")
		match q[0]:
			"--hero": hero_id = q[1]
			"--from": from = int(q[1])
			"--to": to = int(q[1])
			"--shots": shots = q[1]
			"--plan": plan = q[1]
			"--limit": limit = float(q[1])
			"--god": god = true
			"--prep": prep = int(q[1])
			"--touch": G.touch_mode = true
	if shots != "":
		RenderingServer.render_loop_enabled = false
	G.data.sfx = 0.0
	G.data.music = 0.0
	if plan == "ui":
		_ui_tour()
	else:
		if prep > 0:
			_prepare(prep)
		main.start(hero_id, from)
		last_floor = from


## 給測試角色一套符合進度的裝備
func _prepare(n: int) -> void:
	G.hero_id = hero_id
	var p := G.prof()
	var z := maxi(0, Zones.zone(n) - 1) if n % 10 < 5 else Zones.zone(n)
	p.lv = maxi(1, int(n * 0.55))
	for s in Gear.SLOTS:
		var k := Gear.key(z, s, 2)
		p.bag[k] = {"n": 3, "plus": 3}
		p.eq[s] = k
	p.potion = 5
	p.gold = 500 * n


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func shot(n: String) -> void:
	if shots == "":
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, n])
	# 平時不繪圖以加快測試；需搭配 --fixed-fps，若日後加入 GPU 粒子要拿掉
	RenderingServer.render_loop_enabled = false


func _ui_tour() -> void:
	main.title()
	await _wait(2.5)
	await shot("title")
	for i in 3:
		main.mode = "select"
		G.hero_id = main.ORDER[i]
		main.select()
		await _wait(1.7)
		await shot("select_%s" % main.ORDER[i])
	_prepare(35)
	main.start(hero_id, 31)
	await _wait(3.0)
	await shot("rest")
	var h: Hud = main.battle.hud
	h.open_smith()
	await _wait(0.4)
	await shot("smith")
	h.open_shop()
	await _wait(0.4)
	await shot("shop")
	h.open_travel()
	await _wait(0.4)
	await shot("travel")
	h.close()
	h.open_blessing(main.battle._roll_bless())
	await _wait(0.4)
	await shot("bless")
	h.close()
	h.open_pause()
	await _wait(0.4)
	await shot("pause")
	h.close()
	h.open_help()
	await _wait(0.4)
	await shot("help")
	get_tree().quit(0)


func _process(dt: float) -> void:
	var b: Battle = main.battle
	if plan == "ui" or b == null or b.hero == null:
		return
	t += dt
	floor_real += dt
	act_t -= dt
	var h := b.hero
	if god:
		h.hp = h.max_hp
	if shots != "" and t > next_shot:
		next_shot = t + 2.3
		shot_i += 1
		shot("play_%s_%03d_f%d" % [hero_id, shot_i, b.floor_n])
	if b.floor_n != last_floor:
		lines.append("樓層 %d 用時 %.0f 秒 Lv.%d 攻擊 %d 生命 %d/%d 藥水 %d" % [last_floor, floor_real, h.level, int(h.power()), int(h.hp), int(h.max_hp), int(G.prof().potion)])
		print(lines[-1])
		last_floor = b.floor_n
		floor_real = 0.0
		if b.floor_n >= to:
			print("SMOKE OK hero=%s floors=%d-%d deaths=%d fps=%d" % [hero_id, from, to, deaths, Engine.get_frames_per_second()])
			get_tree().quit(0)
			set_process(false)
			return
	if t > limit:
		print("SMOKE FAIL 逾時 樓層 %d 任務 %s 進度 %s 敵 %d" % [b.floor_n, b.quest, b.progress, b.horde.alive_count()])
		get_tree().quit(1)
		set_process(false)
		return
	if b.hud.modal():
		var bb := b.hud.root.find_children("*", "Button", true, false)
		if h.state == "dead":
			deaths += 1
			print("死亡 於 %d 層 Lv.%d 攻擊 %d 生命 %d" % [b.floor_n, h.level, int(h.power()), int(h.max_hp)])
			if deaths > 12:
				print("SMOKE FAIL 死太多次")
				get_tree().quit(1)
				set_process(false)
				return
		if h.state == "win":
			print("SMOKE OK 登頂 hero=%s deaths=%d Lv.%d" % [hero_id, deaths, h.level])
			get_tree().quit(0)
			set_process(false)
			return
		bb[0].pressed.emit()
		return
	if h.state == "dead":
		return
	if b.peace:
		_rest(b)
		b.go_up()
		return
	var goal := Vector3.ZERO
	var tgt := b.horde.nearest(h.position, 60.0)
	for f in b.horde.foes:
		if f.alive() and (f.type == FoeData.SEAL or f.type == FoeData.CAPTAIN or f.boss):
			if h.position.distance_to(f.pos) > 3.0 and randf() < 0.98:
				tgt = f if b.quest.kind in ["seal", "captain", "boss"] else tgt
	if b.cleared and b.world.portal:
		goal = b.world.portal.position - h.position
	elif tgt:
		goal = tgt.pos - h.position
		var keep: float = {"knight": 2.0, "mage": 6.0, "elf": 7.0}[hero_id] + tgt.d.rad
		if goal.length() < keep:
			goal = Vector3.ZERO if hero_id == "knight" else -goal
	# 躲開預警圈
	var danger := false
	for w in b.warns:
		var d: Vector3 = h.position - w.at
		if d.length() < w.r + 0.6 and w.t < 0.6:
			goal = d if d.length() > 0.2 else Vector3.RIGHT
			danger = true
	h.stick = Vector2(goal.x, goal.z).normalized() if goal.length() > 0.3 else Vector2.ZERO
	if h.hp < h.max_hp * 0.4:
		h.drink()
	if act_t <= 0.0:
		act_t = 0.11
		if danger:
			h.press("dodge")
		elif b.cleared:
			pass
		elif h.gauge >= 100.0 and tgt and tgt.pos.distance_to(h.position) < 9.0:
			h.press("ult")
		elif tgt and tgt.pos.distance_to(h.position) < h.info.aim + 1.0:
			var r := randf()
			h.press("s1" if r < 0.06 else ("s2" if r < 0.12 else ("heavy" if r < 0.27 else "light")))


func _rest(b: Battle) -> void:
	var p := G.prof()
	for s in Gear.SLOTS:
		var best := ""
		for k in p.bag:
			if Gear.parse(k).slot == s and (best == "" or Gear.score(k, int(p.bag[k].plus)) > Gear.score(best, int(p.bag[best].plus))):
				best = k
		if best != "":
			p.eq[s] = best
			while Gear.enhance(p, best):
				pass
	while int(p.potion) < G.MAX_POTION and int(p.gold) >= int(28 * pow(1.3, Zones.zone(b.floor_n))):
		p.gold = int(p.gold) - int(28 * pow(1.3, Zones.zone(b.floor_n)))
		p.potion = int(p.potion) + 1
	b.hero.refresh(true)
