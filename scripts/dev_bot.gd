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
var back := false
var hold := 0.0
var only_gap := 0.0
var bias := 0.0
var limit := 900.0
var prep := 0
var plan_keys := "JJKK"
var plan_i := 0
var last_move := ""
var used := {}
var hit_sum := 0
var hit_n := 0
var counted := {}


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
			"--back": back = true
			"--gap": only_gap = float(q[1])
			"--god": god = true
			"--prep": prep = int(q[1])
			"--touch": G.touch_mode = true
	if shots != "":
		RenderingServer.render_loop_enabled = false
	G.data.sfx = 0.0
	G.data.music = 0.0
	if plan == "ui":
		_ui_tour()
	elif plan == "floors":
		_floor_tour()
	elif plan == "dolls":
		_doll_tour()
	elif plan == "moves":
		_move_tour()
	elif plan == "charge":
		_charge_check()
	elif plan == "foes":
		_foe_tour()
	elif plan == "combos":
		_combo_check()
	elif plan == "unique":
		_check_unique()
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
	h.close()
	h.open_moves()
	await _wait(0.4)
	await shot("moves")
	get_tree().quit(0)


## 檢查 90 個戰鬥樓層的場地配方沒有重複
func _check_unique() -> void:
	var seen := {}
	for n in range(1, 101):
		if Zones.is_rest(n):
			continue
		var r := Zones.recipe(n)
		var k := "%d %d %d %d" % [r.shape, r.mark, r.layout, r.wall]
		if seen.has(k):
			print("SMOKE FAIL 第 %d 層與第 %d 層場地相同" % [n, seen[k]])
			get_tree().quit(1)
			return
		seen[k] = n
	print("SMOKE OK 場地各不相同：%d 層" % seen.size())
	get_tree().quit(0)


## 各層俯瞰
func _floor_tour() -> void:
	main.start(hero_id, 2)
	var b: Battle = main.battle
	b.hud.visible = false
	b.set_process(false)
	for n in range(from, to + 1):
		if Zones.is_rest(n):
			continue
		b.floor_n = n
		b.world.build(n)
		b.hero.position = b.world.entry()
		b.cam.position = Vector3(0, 27, b.world.edge(0.0) + 11.0)
		b.cam.look_at(Vector3(0, 0, 1.5))
		b.world.env.fog_enabled = false
		await _wait(0.15)
		await shot("floor_%03d" % n)
	get_tree().quit(0)


## 紙娃娃：三職業各穿十區裝備
func _doll_tour() -> void:
	var st := Node3D.new()
	main.add_child(st)
	var w := World.new()
	st.add_child(w)
	w.build(1)
	var cam := Camera3D.new()
	cam.fov = 46
	st.add_child(cam)
	cam.position = Vector3(0, 2.3, 13.0)
	cam.rotation_degrees.x = -3
	cam.current = true
	for id in main.ORDER:
		var ms := []
		for z in 12:
			var lk := {}
			for s in Gear.SLOTS:
				if z == 1 and s in ["armor", "weapon"] or z > 1:   # 第一個全裸裝，第二個只穿身體和武器
					lk[s] = [maxi(0, z - 2), z % 5, 0]
			var m := HeroModel.create(id, lk)
			m.position = Vector3((z % 6 - 2.5) * 1.5, 2.25 if z < 6 else 0.0, 7.0)
			var piv := Node3D.new()      # 動作會改模型自己的轉向，所以轉外層
			piv.position = m.position
			piv.rotation.y = 0.35 if not back else PI - 0.5
			m.position = Vector3.ZERO
			piv.add_child(m)
			st.add_child(piv)
			ms.append(m)
		for i in 20:
			for m in ms:
				m.animate(0.05, 0.0)
		await _wait(0.2)
		await shot("doll_%s%s" % [id, "_back" if back else ""])
		for m in ms:
			m.get_parent().queue_free()
	get_tree().quit(0)


## 小怪造型一覽，以及每種特殊攻擊的預兆
func _foe_tour() -> void:
	G.hero_id = hero_id
	_prepare(15)
	main.start(hero_id, 12)
	var b: Battle = main.battle
	await _wait(0.6)
	b.quest.n = 99999.0
	b.spawn_t = 999.0
	b.horde.foes.clear()
	b.hud.visible = false
	var c := Vector3(0, 0, 3)
	b.hero.position = c + Vector3(0, 0, 2.5)
	b.hero.inv = 99.0
	for i in 12:
		var f := b.horde.spawn(i, c + Vector3((i % 6 - 2.5) * 2.0, 0, -1.0 - (i / 6) * 2.4))
		f.cd = 99.0
		f.yaw = 0.0
	b.cam_dist = 9.0
	await _wait(1.0)
	await shot("foes")
	b.hud.visible = true
	b.cam_dist = 12.5
	for t in [FoeData.SLING, FoeData.BOAR, FoeData.HOUND, FoeData.BAT, FoeData.MOLE, FoeData.BOMB, FoeData.GUARD, FoeData.PRIEST, FoeData.CAPTAIN]:
		b.horde.foes.clear()
		b.hero.inv = 99.0
		b.hero.position = c
		var gap := 2.0 if t in [FoeData.BOMB, FoeData.GUARD] else 5.5
		for i in 3:
			var f := b.horde.spawn(t, c + Vector3((i - 1) * 3.0, 0, -gap))
			f.cd = 0.5
			f.pattern = 1 if t == FoeData.CAPTAIN else 0
		if t == FoeData.GUARD:
			await _wait(0.5)
			b.hero.press("J")
			await _wait(0.2)
		else:
			await _wait(1.2)
		await shot("foe_%s_a" % FoeData.T[t].ai if t != FoeData.CAPTAIN else "foe_captain_a")
		await _wait(0.45)
		await shot("foe_%s_b" % FoeData.T[t].ai if t != FoeData.CAPTAIN else "foe_captain_b")
	b.horde.foes.clear()
	b.hero.position = c
	for i in 9:
		b.horde.spawn(FoeData.BONE, c + Vector3((i % 3 - 1) * 2.0, 0, -4.0 - (i / 3) * 1.4)).cd = 9.0
	b.hero.hold_key = "K"
	b.hero.press("K")
	await _wait(1.3)
	await shot("charge")
	b.hero.hold_key = ""
	await _wait(0.35)
	await shot("charge_c2")
	get_tree().quit(0)


## K 蓄力三段各放一次，再驗證輕攻擊打不斷、重擊打斷後留一半
func _charge_check() -> void:
	G.hero_id = hero_id
	_prepare(5)
	main.start(hero_id, 2)
	var b: Battle = main.battle
	await _wait(0.5)
	b.quest.n = 99999.0
	b.spawn_t = 999.0
	var h := b.hero
	var bad := 0
	for i in 4:
		b.horde.foes.clear()
		h.reset()
		h.trace.clear()
		h.hold_key = "K"
		h.press("K")
		await _wait(0.12 if i == 0 else Moves.CHARGE_T[i - 1] + 0.3)
		h.hold_key = ""
		await _wait(0.5)
		var want: String = ["K", "C1", "C2", "C3"][i]
		if h.trace.is_empty() or h.trace[-1] != want:
			bad += 1
			print("SMOKE FAIL %s 蓄力應為 %s 實得 %s" % [hero_id, want, h.trace])
		await _wait(1.5)
	b.horde.foes.clear()
	h.reset()
	h.inv = 0.0
	h.hold_key = "K"
	h.press("K")
	await _wait(1.0)
	h.take_hit(1.0, Vector3.BACK)
	if h.state != "charge":
		bad += 1
		print("SMOKE FAIL %s 輕攻擊打斷了蓄力" % hero_id)
	h.inv = 0.0
	var before := h.charge
	h.take_hit(1.0, Vector3.BACK, true)
	if h.state == "charge" or absf(h.charge_keep - before * 0.5) > 0.01:
		bad += 1
		print("SMOKE FAIL %s 重擊後 %s 蓄力 %.2f 留下 %.2f" % [hero_id, h.state, before, h.charge_keep])
	h.hold_key = ""
	print("SMOKE %s %s 蓄力測完，錯 %d 項" % ["OK" if bad == 0 else "FAIL", hero_id, bad])
	get_tree().quit(1 if bad else 0)


## 每一招都實際放一次，確認沒有錯誤並量傷害
func _move_tour() -> void:
	G.hero_id = hero_id
	_prepare(5)
	main.start(hero_id, 2)
	var b: Battle = main.battle
	await _wait(0.5)
	b.quest.n = 99999.0
	for code in Moves.RAW[hero_id].keys() + Moves.CHARGE[hero_id].keys():
		b.horde.foes.clear()
		b.areas.clear()
		b.hero.position = Vector3(0, 0, b.world.edge(0.0) * 0.45)
		b.hero.yaw = PI
		if b.hero.state == "act":
			b.hero._end_act()
		b.hero.air = false
		b.hero.hp = b.hero.max_hp
		b.spawn_t = 9.0
		for i in 14:
			var f := b.horde.spawn(FoeData.BONE, b.hero.position + Vector3((i % 5 - 2) * 1.2, 0, -1.8 - (i / 5) * 1.3))
			f.max_hp = 1e6
			f.hp = 1e6
			f.state = Foe.CHASE
			f.cd = 99.0
		if code.begins_with("A"):
			b.hero.launch(10.0)
			await _wait(0.25)
		b.hero._start(code)
		await _wait(b.hero.mv.dur * 0.55)
		if shots != "":
			await shot("move_%s_%s" % [hero_id, code])
		await _wait(b.hero.mv.dur * 0.55 + 1.2)
		var sum := 0.0
		var hit := 0
		for f in b.horde.foes:
			if f.max_hp > 9e5 and f.hp < f.max_hp:
				hit += 1
				sum += f.max_hp - f.hp
		print("%s %-5s %s 命中 %2d 總倍率 %.1f 每秒 %.1f" % [hero_id, code, b.hero.mv.name, hit, sum / b.hero.power(), sum / b.hero.power() / b.hero.mv.dur])
	get_tree().quit(0)


## 256 種四鍵順序，用快、中、慢三種手速各按一次，確認每一下都接出對的招
func _combo_check() -> void:
	G.hero_id = hero_id
	_prepare(5)
	main.start(hero_id, 2)
	var b: Battle = main.battle
	await _wait(0.5)
	b.quest.n = 99999.0
	var h := b.hero
	var bad := 0
	for gap in ([only_gap] if only_gap > 0.0 else [0.08, 0.25, 0.6]):
		for i in 256:
			var keys := ""
			for q in 4:
				keys += Moves.KEYS[(i >> (q * 2)) & 3]
			b.horde.foes.clear()
			b.spawn_t = 9.0
			h.reset()
			h.inv = 9.0
			h.position = Vector3.ZERO
			h.trace.clear()
			for c in keys:
				h.press(c)
				await _wait(gap)
			var guard := 0
			while (h.state != "move" or h.air) and guard < 100:
				guard += 1
				await _wait(0.1)
			var want := []
			for q in 4:
				want.append(Moves.resolve(keys.substr(0, q + 1)))
			if h.trace != want:
				bad += 1
				if bad < 12:
					print("SMOKE FAIL %s 間隔 %.2f %s 應為 %s 實得 %s" % [hero_id, gap, keys, want, h.trace])
	print("SMOKE %s %s 連段測完，錯 %d 組" % ["OK" if bad == 0 else "FAIL", hero_id, bad])
	get_tree().quit(1 if bad else 0)


func _process(dt: float) -> void:
	var b: Battle = main.battle
	if plan != "play" or b == null or b.hero == null:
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
	for f in b.horde.foes:
		if f.hp <= 0.0 and not f.elite and not b.cleared and not counted.has(f):
			counted[f] = true
			hit_sum += f.hits
			hit_n += 1
	if b.floor_n != last_floor:
		print("樓層 %d 雜兵平均挨 %.1f 下才倒　招式 %d 種" % [last_floor, float(hit_sum) / maxf(1.0, hit_n), used.size()])
		hit_sum = 0
		hit_n = 0
		counted.clear()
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
	hold -= dt
	h.hold_key = "K" if hold > 0.0 else ""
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
			h.sprint_hold = r > 0.7
			var want := ""
			if tgt.shield:
				want = "K"
			elif tgt.fly and tgt.pos.y > 1.0:
				want = "U"
			if h.state == "charge":
				pass
			elif r < 0.04:
				h.press("jump")
			elif want != "" and randf() < 0.7:
				h.press(want)
			elif randf() < 0.12 and tgt.pos.distance_to(h.position) < 5.0:
				hold = randf_range(0.5, 1.9)      # 偶爾蓄力
				h.press("K")
			else:
				h.press(plan_keys[plan_i])
				if h.state == "act" and h.move_id != last_move:
					last_move = h.move_id
					used[h.move_id] = true
					plan_i += 1
				if plan_i >= plan_keys.length():
					plan_i = 0
					var ks := Moves.KEYS
					plan_keys = Moves.SECRET.pick_random() if randf() < 0.3 else ks.pick_random() + ks.pick_random() + ks.pick_random() + ks.pick_random()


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
