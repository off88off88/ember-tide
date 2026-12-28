class_name Hud
extends Control
## 戰鬥介面：狀態列、觸控搖桿與按鍵、提示文字，以及休息樓層的各種面板。

var battle: Battle
var stick := Vector2.ZERO
var stick_id := -1
var stick_at := Vector2.ZERO
var stick_pos := Vector2.ZERO
var look_id := -1
var held := {}            # 觸控 index -> 動作
var pops: Array[Dictionary] = []
var loots: Array[Dictionary] = []
var ban := {}
var call_ := {}
var hurt_flash := 0.0
var ult_flash := 0.0
var fade := 1.0
var fade_dir := -1.0
var fade_cb := Callable()
var root: Control          # 目前開啟的面板
var hp_lag := 1.0
var t := 0.0

var stick_full := 0.0      # 搖桿推到底多久了
var move_name := ""
var move_t := 0.0
var note := ""
var note_t := 0.0
var _spin := -0.4

const LABEL := {"J": "J", "K": "K", "U": "U", "I": "I", "jump": "空白", "dodge": "L", "ult": "O", "potion": "H", "pause": "Esc"}
const COMMON := {"jump": "躍", "dodge": "閃", "ult": "絕"}
const KCOL := {"J": Color("ff9a5a"), "K": Color("ffd36a"), "U": Color("c0a0ff"), "I": Color("7fd8ff")}


func _ready() -> void:
	UI.full(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func modal() -> bool:
	return root != null and is_instance_valid(root)


# ---------- 版面 ----------
func _safe() -> Rect2:
	var r := Rect2(Vector2.ZERO, size)
	if G.is_mobile() and DisplayServer.has_method("get_display_safe_area"):
		var sa := DisplayServer.get_display_safe_area()
		var win := DisplayServer.window_get_size()
		if sa.size.x > 0 and win.x > 0 and sa.size.x <= win.x:
			var k := size.x / win.x
			var l := clampf(sa.position.x * k, 0, 90)
			var rr := clampf((win.x - sa.end.x) * k, 0, 90)
			r = Rect2(l, 0, size.x - l - rr, size.y)
	return r


func buttons() -> Dictionary:
	var s := _safe()
	var e := s.end
	if G.touch_mode:
		return {
			"J": [Vector2(e.x - 122, e.y - 116), 68.0], "K": [Vector2(e.x - 258, e.y - 72), 50.0],
			"U": [Vector2(e.x - 244, e.y - 194), 50.0], "I": [Vector2(e.x - 140, e.y - 262), 50.0],
			"jump": [Vector2(e.x - 44, e.y - 232), 42.0], "dodge": [Vector2(e.x - 368, e.y - 60), 44.0],
			"ult": [Vector2(e.x - 356, e.y - 172), 46.0],
			"potion": [Vector2(e.x - 470, e.y - 48), 34.0], "pause": [Vector2(e.x - 40, 40), 28.0]}
	var o := {}
	var x := e.x - 46.0
	for k in ["ult", "dodge", "jump", "I", "U", "K", "J", "potion"]:
		o[k] = [Vector2(x, e.y - 58), 32.0]
		x -= 86.0 if k in ["ult", "jump", "J"] else 74.0
	o["pause"] = [Vector2(e.x - 36, 36), 24.0]
	return o


func holding(a: String) -> bool:
	return a in held.values()


func _press(a: String) -> void:
	match a:
		"pause": open_pause()
		"potion": battle.hero.drink()
		_: battle.act(a)


func _hit_button(p: Vector2) -> String:
	var b := buttons()
	for k in b:
		if p.distance_to(b[k][0]) < b[k][1] * 1.18:
			return k
	return ""


func _input(e: InputEvent) -> void:
	if modal():
		stick = Vector2.ZERO
		stick_id = -1
		held.clear()
		if e.is_action_pressed("pause") and root.has_meta("esc"):
			close()
			get_viewport().set_input_as_handled()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			var k := _hit_button(e.position)
			if k != "":
				held[e.index] = k
				_press(k)
			elif _interact_rect().has_point(e.position) and not battle.near_station.is_empty():
				battle.interact()
			elif e.position.x < size.x * 0.45 and stick_id < 0:
				stick_id = e.index
				stick_at = e.position
				stick_pos = e.position
				stick = Vector2.ZERO
			elif look_id < 0:
				look_id = e.index
		else:
			held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == stick_id:
			stick_pos = e.position
			var d: Vector2 = e.position - stick_at
			if d.length() > 92:
				stick_at = e.position - d.normalized() * 92
				d = d.limit_length(92)
			stick = d / 78.0
			if stick.length() > 1.0:
				stick = stick.normalized()
			if stick.length() < 0.16:
				stick = Vector2.ZERO
		elif e.index == look_id:
			battle.cam_yaw -= e.relative.x * 0.006
	elif e is InputEventMouseButton and e.pressed and not G.touch_mode:
		if e.button_index == MOUSE_BUTTON_LEFT:
			var k := _hit_button(e.position)
			if k != "":
				_press(k)
			elif _interact_rect().has_point(e.position) and not battle.near_station.is_empty():
				battle.interact()
			else:
				held[-1] = "J"
				battle.act("J")
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			held[-2] = "K"
			battle.act("K")
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			battle.cam_dist = maxf(9.0, battle.cam_dist - 0.7)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			battle.cam_dist = minf(17.0, battle.cam_dist + 0.7)
	elif e is InputEventMouseButton and not e.pressed:
		held.erase({MOUSE_BUTTON_LEFT: -1, MOUSE_BUTTON_RIGHT: -2}.get(e.button_index, -9))
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		battle.cam_yaw -= e.relative.x * 0.006
	elif e.is_action_pressed("pause"):
		open_pause()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_H or e.physical_keycode == KEY_1:
			battle.hero.drink()
		elif e.physical_keycode == KEY_F:
			battle.interact()
	elif e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_UP:
		battle.hero.drink()


# ---------- 訊息 ----------
func popup(at: Vector3, text: String, col: Color, sz: int) -> void:
	if pops.size() > 46:
		pops.pop_front()
	pops.append({"at": at, "s": text, "c": col, "z": sz, "t": 0.0, "x": randf_range(-26, 26)})


func banner(a: String, b: String, d: float, col := UI.PAPER) -> void:
	ban = {"a": a, "b": b, "t": 0.0, "d": d, "c": col}


func callout(s: String, col: Color, sz := 30) -> void:
	call_ = {"s": s, "c": col, "t": 0.0, "z": sz}


func loot(k: String) -> void:
	loots.append({"k": k, "t": 0.0})
	if loots.size() > 6:
		loots.pop_front()


func fade_in() -> void:
	fade_dir = -1.0
	fade = 1.0


func fade_out(cb: Callable) -> void:
	fade_dir = 1.0
	fade_cb = cb


func _process(dt: float) -> void:
	t += dt
	hurt_flash = maxf(0.0, hurt_flash - dt * 3.0)
	ult_flash = maxf(0.0, ult_flash - dt * 1.6)
	fade = clampf(fade + fade_dir * dt * 2.6, 0.0, 1.0)
	if fade_dir > 0.0 and fade >= 1.0 and fade_cb.is_valid():
		var cb := fade_cb
		fade_cb = Callable()
		cb.call()
	for l in [pops, loots]:
		for d in l:
			d.t += dt
	while not pops.is_empty() and pops[0].t > 0.75:
		pops.pop_front()
	while not loots.is_empty() and loots[0].t > 3.6:
		loots.pop_front()
	for d in [ban, call_]:
		if not d.is_empty():
			d.t += dt
	var h := battle.hero
	hp_lag = move_toward(hp_lag, h.hp / h.max_hp, dt * 0.35) if hp_lag > h.hp / h.max_hp else h.hp / h.max_hp
	stick_full = stick_full + dt if stick.length() > 0.93 else 0.0
	move_t -= dt
	note_t -= dt
	queue_redraw()


# ---------- 繪製 ----------
func _txt(p: Vector2, s: String, sz: int, col: Color, align := 0, serif := false, a := 1.0) -> void:
	var f: Font = UI.tf() if serif else get_theme_default_font()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var q := p
	if align == 1: q.x -= w * 0.5
	elif align == 2: q.x -= w
	draw_string_outline(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, maxi(4, sz / 5), Color(0.05, 0.03, 0.07, 0.85 * a))
	draw_string(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(col, col.a * a))


## 斜切邊的狀態條
func _bar(p: Vector2, w: float, h: float, v: float, col: Color, lag := -1.0) -> void:
	var sk := h * 0.6
	var poly := func(x0: float, x1: float, g: float) -> PackedVector2Array:
		return PackedVector2Array([p + Vector2(x0 + sk - g, -g), p + Vector2(x1 + sk + g, -g), p + Vector2(x1 + g, h + g), p + Vector2(x0 - g, h + g)])
	draw_colored_polygon(poly.call(0.0, w, 2.0), Color(0.05, 0.03, 0.07, 0.85))
	if lag > v:
		draw_colored_polygon(poly.call(0.0, maxf(1.0, w * lag), 0.0), Color(1, 0.9, 0.75, 0.8))
	if v > 0.003:
		draw_colored_polygon(poly.call(0.0, maxf(1.0, w * v), 0.0), col)
		draw_line(p + Vector2(sk, 1.5), p + Vector2(sk + w * v, 1.5), Color(1, 1, 1, 0.35), 2.0)


func _draw() -> void:
	if battle == null or battle.hero == null:
		return
	var h := battle.hero
	var s := _safe()
	var W := size.x
	# 傷害數字
	for d in pops:
		if battle.cam.is_position_behind(d.at):
			continue
		var p := battle.cam.unproject_position(d.at)
		var u: float = d.t / 0.75
		var pop: float = 1.0 + 0.7 * maxf(0.0, 1.0 - d.t * 9.0)
		_txt(p + Vector2(d.x, -46.0 * (1.0 - pow(1.0 - u, 2.0))), d.s, int(d.z * pop), d.c, 1, false, clampf((1.0 - u) * 2.5, 0, 1))
	if hurt_flash > 0.0 or h.hp < h.max_hp * 0.25 and h.hp > 0.0:
		var a := maxf(hurt_flash * 0.55, 0.22 + 0.1 * sin(t * 6.0) if h.hp < h.max_hp * 0.25 else 0.0)
		for i in 6:
			draw_rect(Rect2(i * 9, i * 9, W - i * 18, size.y - i * 18), Color(0.85, 0.08, 0.05, a * (1.0 - i / 6.0)), false, 10.0)
	if ult_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.95, 0.85, maxf(0.0, ult_flash - 0.55) * 1.3))
		var bh := 70.0 * minf(1.0, ult_flash * 3.0)
		draw_rect(Rect2(0, 0, W, bh), Color(0, 0, 0, 0.85))
		draw_rect(Rect2(0, size.y - bh, W, bh), Color(0, 0, 0, 0.85))
	_status(h, s)
	_objective(s)
	_buttons(h)
	if not battle.peace:
		_charge_bar(h)
		_combo_line(h)
		if note_t > 0.0:
			_txt(Vector2(size.x * 0.5, 108), note, 18, Color("9fd8ff"), 1, false, clampf(note_t, 0, 1))
	if stick_id >= 0:
		draw_circle(stick_at, 92, Color(0.05, 0.03, 0.08, 0.32))
		draw_arc(stick_at, 92, 0, TAU, 48, Color(UI.GOLD, 0.5), 2.0, true)
		draw_circle(stick_at + (stick_pos - stick_at).limit_length(80), 36, Color(UI.PAPER, 0.5))
	elif G.touch_mode:
		var c := Vector2(s.position.x + 150, size.y - 140)
		draw_arc(c, 70, 0, TAU, 40, Color(UI.PAPER, 0.18), 2.0, true)
		draw_circle(c, 28, Color(UI.PAPER, 0.12))
	_loots(s)
	_messages()
	if not battle.near_station.is_empty() and not modal():
		var r := _interact_rect()
		draw_style_box(UI.box(Color("c4552a"), UI.GOLD, 2, 6), r)
		_txt(r.get_center() + Vector2(0, 9), battle.near_station.name + ("" if G.touch_mode else "　[F]"), 25, Color.WHITE, 1, true)
	if fade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05, fade))


func _interact_rect() -> Rect2:
	return Rect2(size.x * 0.5 - 170, size.y - 180, 340, 58)


func _status(h: Hero, s: Rect2) -> void:
	var o := s.position + Vector2(22, 20)
	var col: Color = h.info.col
	# 職業徽記
	var c := o + Vector2(38, 38)
	var dia := PackedVector2Array([c + Vector2(0, -42), c + Vector2(42, 0), c + Vector2(0, 42), c + Vector2(-42, 0)])
	draw_colored_polygon(dia, Color(0.08, 0.05, 0.1, 0.9))
	draw_polyline(dia + PackedVector2Array([dia[0]]), UI.GOLD, 2.5, true)
	_txt(c + Vector2(0, 12), {"knight": "騎", "mage": "法", "elf": "妖"}[h.id], 34, col, 1, true)
	var x := o.x + 88
	_txt(Vector2(x, o.y + 17), h.info.name, 21, UI.PAPER, 0, true)
	_txt(Vector2(x + 100, o.y + 17), "Lv.%d" % h.level, 18, UI.GOLD)
	var r := h.hp / h.max_hp
	_bar(Vector2(x, o.y + 26), 270, 19, r, Color("e0503c") if r > 0.25 else Color("ff2f2f"), hp_lag)
	_txt(Vector2(x + 262, o.y + 42), "%d / %d" % [mini(ceili(h.hp), int(h.max_hp)), int(h.max_hp)], 15, Color.WHITE, 2)
	var g := h.gauge / 100.0
	var gc := Color("ffb03a") if g < 1.0 else Color("ffb03a").lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 9.0))
	_bar(Vector2(x - 8, o.y + 52), 230, 11, g, gc)
	var p := G.prof()
	_bar(Vector2(x - 14, o.y + 69), 170, 5, float(p.xp) / G.xp_need(int(p.lv)), Color("7fb8ff"))
	_txt(Vector2(o.x, o.y + 104), "燼晶 %d" % int(p.gold), 17, UI.GOLD)
	if h.buff > 0.0:
		_txt(Vector2(o.x + 130, o.y + 104), "戰吼 %d 秒" % ceili(h.buff), 17, Color("ffd98a"))
	var bx := o.x
	for b in battle.bless_taken:
		draw_style_box(UI.box(Color("3a2a44d0"), UI.GOLD, 1, 3), Rect2(bx, o.y + 114, 46, 25))
		_txt(Vector2(bx + 23, o.y + 132), Battle.BLESSINGS[b][0], 16, UI.PAPER, 1)
		bx += 51


func _objective(s: Rect2) -> void:
	var W := size.x
	var b := battle.boss
	if b and b.state != Foe.DEAD:
		var w := minf(560.0, W - 800.0)
		var bx := s.position.x + 420.0 + (W - 800.0 - w) * 0.5
		_txt(Vector2(bx + w * 0.5, 34), b.d.name, 24, Color("ffb08a"), 1, true)
		_bar(Vector2(bx, 44), w, 17, b.hp / b.max_hp, Color("c8324a") if not b.enraged else Color("ff5a2a"))
		var br := b.state == Foe.BROKEN
		_bar(Vector2(bx - 4, 66), w * 0.6, 6, 1.0 - b.poise / 100.0 if not br else 1.0 - b.t / b.broken_t, Color("c0a0ff") if not br else Color("ffe28a"))
		_txt(Vector2(bx + w * 0.6 + 8, 76), "破防中" if br else "破防", 15, Color("ffe28a") if br else UI.DIM)
	else:
		_txt(Vector2(W * 0.5, 38), "%d 層" % battle.floor_n, 30, UI.PAPER, 1, true)
		var line := ""
		var v := -1.0
		if battle.peace:
			line = "休息處　補給、強化後再上樓"
		elif battle.cleared:
			line = "前往傳送門上樓"
		elif battle.quest.has("n"):
			v = battle.progress / battle.quest.n
			line = "%s　%d / %d" % [battle.quest.text, int(battle.progress), int(battle.quest.n)]
		_txt(Vector2(W * 0.5, 64), line, 19, UI.GOLD if not battle.cleared else Color("ffd98a"), 1)
		if v >= 0.0:
			_bar(Vector2(W * 0.5 - 130, 73), 260, 8, minf(1.0, v), UI.EMBER)
	# 傳送門方向
	if battle.cleared and battle.world.portal:
		var to := battle.world.portal.position - battle.hero.position
		if to.length() > 9.0:
			var d := Vector2(to.x, to.z).rotated(-battle.cam_yaw * -1.0).normalized()
			var c := size * 0.5 + d * 170.0
			var n := d.orthogonal()
			var k := 10.0 * sin(t * 6.0)
			draw_colored_polygon(PackedVector2Array([c + d * (26 + k), c + n * 16 + d * k, c - n * 16 + d * k]), Color(UI.GOLD, 0.85))
	var rx := s.end.x - 90
	if not battle.peace:
		_txt(Vector2(rx, 46), "%d" % battle.kills, 38, UI.PAPER, 2, true)
		_txt(Vector2(rx, 68), "擊破", 17, UI.DIM, 2)
		if battle.combo > 4:
			var pop := 1.0 + 0.25 * maxf(0.0, battle.combo_t - 2.85) * 6.0
			var c := UI.PAPER.lerp(UI.EMBER, minf(1.0, battle.combo / 150.0))
			_txt(Vector2(rx, 126), "%d" % battle.combo, int(52 * pop), c, 2, true)
			_txt(Vector2(rx, 148), "連擊", 18, c, 2)
			_bar(Vector2(rx - 96, 156), 90, 4, battle.combo_t / 3.0, c)


func _buttons(h: Hero) -> void:
	var b := buttons()
	var p := G.prof()
	for k in b:
		var c: Vector2 = b[k][0]
		var r: float = b[k][1]
		var on := holding(k)
		if k == "pause":
			draw_circle(c, r, Color(0.06, 0.04, 0.08, 0.6))
			for q in [-1, 1]:
				draw_rect(Rect2(c.x + q * r * 0.3 - r * 0.12, c.y - r * 0.4, r * 0.24, r * 0.8), UI.PAPER)
			continue
		if battle.peace and not k in ["dodge", "jump"]:
			continue
		var ready := true
		var frac := 0.0
		var col: Color = UI.PAPER
		var txt := ""
		match k:
			"ult":
				frac = 1.0 - h.gauge / 100.0
				ready = frac <= 0.0
				col = Color("ffb03a")
				txt = COMMON[k]
			"potion":
				frac = h.cd.potion / 6.0
				ready = int(p.potion) > 0 and frac <= 0.0
				col = Color("ff7a6a")
			_:
				txt = {"J": "快", "K": "重", "U": "控", "I": "範"}.get(k, COMMON.get(k, ""))
				col = KCOL.get(k, UI.PAPER)
		draw_circle(c, r, Color(0.07, 0.05, 0.1, 0.62) if not on else Color(0.45, 0.2, 0.1, 0.8))
		if k == "ult" and ready:
			draw_circle(c, r * (1.12 + 0.06 * sin(t * 8.0)), Color(1, 0.6, 0.15, 0.3))
			draw_circle(c, r, Color("a8401e"))
		if frac > 0.0:
			var pts := PackedVector2Array([c])
			for i in 25:
				var a := -PI / 2.0 - TAU * minf(1.0, frac) * i / 24.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			if frac > 0.02:
				draw_colored_polygon(pts, Color(0, 0, 0, 0.5))
		draw_arc(c, r, 0, TAU, 40, Color(col if ready else UI.DIM, 0.95 if ready else 0.45), 3.0, true)
		if k == "potion":
			var q := r * 0.42
			var bc := col if int(p.potion) > 0 else UI.DIM
			draw_circle(c + Vector2(0, q * 0.35), q, bc)
			draw_rect(Rect2(c.x - q * 0.35, c.y - q * 1.35, q * 0.7, q * 0.9), bc)
			draw_rect(Rect2(c.x - q * 0.5, c.y - q * 1.55, q, q * 0.3), UI.GOLD)
			_txt(c + Vector2(r * 0.72, r * 0.85), str(int(p.potion)), 20, UI.PAPER, 1)
		else:
			_txt(c + Vector2(0, r * 0.32), txt, int(r * 0.9), col if ready else UI.DIM, 1, true)
		if G.touch_mode:
			if KCOL.has(k):
				_txt(c + Vector2(r * 0.66, -r * 0.5), k, 17, UI.PAPER, 1)
		else:
			_txt(c + Vector2(0, -r - 6), LABEL[k], 15, UI.PAPER if KCOL.has(k) else UI.DIM, 1)


## 蓄力計量：角色腳邊三格
func _charge_bar(h: Hero) -> void:
	if h.state != "charge" or battle.cam.is_position_behind(h.position):
		return
	var c := battle.cam.unproject_position(h.position) + Vector2(0, 34)
	var x := c.x - 78.0
	var from := 0.0
	for i in 3:
		var to: float = Moves.CHARGE_T[i]
		var v := clampf((h.charge - from) / (to - from), 0.0, 1.0)
		var col: Color = [Color("ffe28a"), Color("ff9a3a"), Color("ff5a3a")][i]
		draw_rect(Rect2(x - 1, c.y - 1, 50, 12), Color(0.05, 0.03, 0.08, 0.85))
		draw_rect(Rect2(x, c.y, 48.0 * v, 10), col if v >= 1.0 else Color(col, 0.55))
		from = to
		x += 54.0
	if h.charge_n > 0:
		_txt(c + Vector2(0, 32), "%s段蓄力" % ["", "一", "二", "三"][h.charge_n], 18, UI.PAPER, 1)


## 目前連段：按過的鍵與招式名
func _combo_line(h: Hero) -> void:
	var y := size.y - (54.0 if G.touch_mode else 128.0)
	var x := size.x * (0.44 if G.touch_mode else 0.5)
	if h.seq != "":
		for i in 4:
			var c := Vector2(x - 60 + i * 40, y)
			var dia := PackedVector2Array([c + Vector2(0, -17), c + Vector2(17, 0), c + Vector2(0, 17), c + Vector2(-17, 0)])
			if i < h.seq.length():
				draw_colored_polygon(dia, Color(KCOL[h.seq[i]], 0.9))
				_txt(c + Vector2(0, 7), h.seq[i], 20, Color.WHITE, 1)
			else:
				draw_colored_polygon(dia, Color(0.06, 0.04, 0.09, 0.5))
	if move_t > 0.0 and move_name != "":
		_txt(Vector2(x, y - 28), move_name, 23, UI.PAPER, 1, true, clampf(move_t * 3.0, 0, 1))


func _loots(s: Rect2) -> void:
	var y := size.y * 0.36
	for d in loots:
		var a := clampf(minf(d.t * 6.0, (3.6 - d.t) * 2.0), 0.0, 1.0)
		var info := Gear.parse(d.k)
		var x := s.position.x + 22 - 40 * (1.0 - a)
		draw_rect(Rect2(x, y - 21, 236, 29), Color(0.06, 0.04, 0.09, 0.72 * a))
		draw_rect(Rect2(x, y - 21, 4, 29), Color(Gear.RCOL[info.r], a))
		_txt(Vector2(x + 14, y), "%s　%s" % [Gear.RARITY[info.r], Gear.label(d.k)], 18, Gear.RCOL[info.r], 0, false, a)
		y += 33


func _messages() -> void:
	var c := Vector2(size.x * 0.5, size.y * 0.3)
	if not ban.is_empty() and ban.t < ban.d:
		var a := clampf(minf(ban.t * 4.0, (ban.d - ban.t) * 2.5), 0, 1)
		var w := 420.0 * (0.6 + 0.4 * a)
		for i in 2:
			var y := c.y - 52 + i * 104
			draw_line(Vector2(c.x - w, y), Vector2(c.x + w, y), Color(UI.GOLD, 0.6 * a), 1.5)
		draw_rect(Rect2(c.x - w, c.y - 52, w * 2, 104), Color(0.05, 0.03, 0.08, 0.55 * a))
		_txt(c + Vector2(0, 4), ban.a, 44, ban.c, 1, true, a)
		_txt(c + Vector2(0, 38), ban.b, 21, UI.PAPER, 1, false, a)
	if not call_.is_empty() and call_.t < 1.5:
		var a := clampf(minf(call_.t * 8.0, (1.5 - call_.t) * 3.0), 0, 1)
		_txt(Vector2(size.x * 0.5, size.y * 0.66), call_.s, int(call_.z * (1.0 + 0.5 * maxf(0.0, 0.12 - call_.t) * 8.0)), call_.c, 1, true, a)


# ---------- 面板 ----------
func close() -> void:
	if modal():
		root.queue_free()
	root = null
	get_tree().paused = false
	battle.hero.refresh()


func _open(title: String, w: float, h: float, closable := true) -> VBoxContainer:
	if modal():
		root.queue_free()
	var v := UI.modal(self, title, w, h, close if closable else Callable())
	root = v.get_meta("root")
	if closable:
		root.set_meta("esc", true)
	return v


func open_pause() -> void:
	if modal() or battle.leaving or battle.hero.state in ["dead", "win"]:
		return
	get_tree().paused = true
	var v := _open("暫停　第 %d 層" % battle.floor_n, 620, 0, false)
	root.set_meta("esc", true)
	v.add_child(_stat_label())
	v.add_child(button_row([["繼續", close, true], ["招式表", open_moves, false], ["裝備", func(): open_smith(false), false]]))
	v.add_child(UI.label(_help_text(), 17, UI.DIM))
	v.add_child(button_row([["設定", func():
			var r := root
			UI.settings(self, func(): root = r), false],
		["離開塔", func():
			get_tree().paused = false
			G.save_game()
			battle.quit_to_title.emit(), false]]))
	v.add_child(UI.label("離開後會從第 %d 層休息處繼續，裝備與等級都會保留。" % int(G.prof().floor), 16, UI.DIM))


func _help_text() -> String:
	if G.touch_mode:
		return "左半邊拖曳移動，推到底一會兒就會跑步；右半邊空白處拖曳可轉視角。\nJ 快攻　K 重擊（按住蓄力三段）　U 打上天　I 範圍，四鍵交叉出招，第四下是收尾招。\n跑步中、跳起來（躍）再按，又是另外四種。集滿後按「絕」放大招。"
	return "WASD 移動　按住 Shift 或快點兩下方向 跑步　空白 跳躍　L 或點一下 Shift 閃避\n攻擊也可以用左鍵、右鍵、Q、E　O 大招　H 藥水　F 互動\nJ 快攻　K 重擊（按住蓄力三段）　U 打上天　I 範圍；四鍵交叉出招，第四下是收尾招，跑步中和空中也各有四招。"


## 招式表
func open_moves() -> void:
	var id: String = battle.hero.id
	get_tree().paused = true
	var v := _open("招式表　%s" % battle.hero.info.name, 1080, 610)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 5)
	var cell := func(txt: String, col: Color, sz := 18, serif := false) -> void:
		var l := UI.label(txt, sz, col, serif)
		l.custom_minimum_size = Vector2(196, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g.add_child(l)
	cell.call("上一鍵＼這一鍵", UI.DIM, 16)
	for k in Moves.KEYS:
		cell.call("%s　%s" % [k, Moves.ROLE_NAME[k]], KCOL[k], 20, true)
	cell.call("起手", UI.PAPER)
	for k in Moves.KEYS:
		cell.call(Moves.find(id, k).name, UI.PAPER)
	for a in Moves.KEYS:
		cell.call("%s 之後" % a, KCOL[a])
		for k in Moves.KEYS:
			cell.call(Moves.find(id, a + k).name, UI.PAPER)
	for row in [["第四下收尾", "4", Color("ffd36a")], ["跑步中", "R", Color("9fe0a0")], ["空中", "A", Color("a9c6ff")]]:
		cell.call(row[0], row[2])
		for k in Moves.KEYS:
			cell.call(Moves.find(id, row[1] + k).name, row[2])
	var all := UI.vbox(12)
	all.add_child(UI.label("最後一鍵決定收尾效果：J 快攻打前方少數敵人，大招集得最快　K 重擊傷害高、能破盾\nU 控制把小怪打上天（浮空多受三成傷害）、累積破防　I 範圍每下較輕，但掃一大片", 18, UI.PAPER))
	var cn := PackedStringArray()
	for i in 3:
		cn.append("%s段 %s" % ["一二三"[i], Moves.CHARGE[id]["C%d" % (i + 1)][4]])
	all.add_child(UI.label("按住 K 蓄力　%s　（單體／直線／周圍）" % "　".join(cn), 19, KCOL["K"], true))
	all.add_child(g)
	all.add_child(UI.label("奧義：四下照這個順序按，威力最大，出招時無敵", 19, Color("ffb36a"), true))
	var sg := GridContainer.new()
	sg.columns = 3
	sg.add_theme_constant_override("h_separation", 40)
	sg.add_theme_constant_override("v_separation", 6)
	for q in Moves.SECRET:
		sg.add_child(UI.label("%s　%s" % [" ".join(q.split("")), Moves.find(id, q).name], 20, UI.PAPER))
	all.add_child(sg)
	v.add_child(UI.scroll(all))


func button_row(a: Array) -> HBoxContainer:
	var h := UI.hbox(12)
	for q in a:
		var b := UI.button(q[0], q[1], 22, q[2])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return h


func _stat_label() -> Label:
	var s := battle.hero.stat
	return UI.label("Lv.%d　攻擊 %d　生命 %d　爆擊 %d%%　收尾 +%d%%　移動 +%d%%" % [battle.hero.level, int(battle.hero.power()), int(battle.hero.max_hp),
		roundi(battle.mods.crit * 100), roundi(battle.mods.fin * 100), roundi(battle.mods.speed * 100)], 19, UI.PAPER)


func open_travel() -> void:
	var p := G.prof()
	var v := _open("營火　已存檔、生命全滿", 760, 0)
	v.add_child(UI.label("可以前往到過的休息處，回頭刷裝備。", 18, UI.DIM))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for i in 10:
		var n := i * 10 + 1
		var ok := n <= int(p.unlocked)
		var b := UI.button("%d 層　%s" % [n, Zones.LIST[i].name] if ok else "%d 層　尚未抵達" % n, func():
			close()
			battle.leaving = true
			fade_out(func(): battle.enter_floor(n)), 20, n == battle.floor_n)
		b.disabled = not ok or n == battle.floor_n
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 350
		g.add_child(b)


func open_shop() -> void:
	var p := G.prof()
	var z := Zones.zone(battle.floor_n)
	var v := _open("行腳商人", 760, 0)
	v.add_child(UI.label("燼晶 %d" % int(p.gold), 24, UI.GOLD, true))
	var pr := pow(1.3, z)
	var goods := [
		["回復藥水", "立刻回復一半生命，最多帶 %d 瓶　持有 %d" % [G.MAX_POTION, int(p.potion)], int(28 * pr), int(p.potion) < G.MAX_POTION, func(): p.potion = int(p.potion) + 1],
		["餘燼護符", "倒下時自動復活一次，最多帶 1 個　持有 %d" % int(p.charm), int(240 * pr), int(p.charm) < 1, func(): p.charm = int(p.charm) + 1],
		["區域補給箱", "隨機 1 件「%s」裝備，至少精良" % Gear.PREFIX[z], int(150 * pr), true, func():
			var k := Gear.roll(z, 0.12, 1)
			Gear.add(p, k)
			loot(k)],
	]
	for q in goods:
		var h := UI.hbox(14)
		var t_ := UI.vbox(2)
		t_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_.add_child(UI.label(q[0], 23, UI.PAPER, true))
		t_.add_child(UI.label(q[1], 17, UI.DIM))
		h.add_child(t_)
		var b := UI.button("%d 燼晶" % q[2], func():
			p.gold = int(p.gold) - q[2]
			q[4].call()
			G.save_game()
			open_shop(), 20, true, 150)
		b.disabled = not q[3] or int(p.gold) < q[2]
		h.add_child(b)
		v.add_child(h)


var _sel_slot := "weapon"


## can 為 false 時（戰鬥中查看）只能換裝，不能強化
func open_smith(can := true) -> void:
	var p := G.prof()
	var v := _open("鐵匠台" if can else "裝備", 1060, 610)
	v.add_child(_stat_label())
	var tabs := UI.hbox(8)
	v.add_child(tabs)
	for s in Gear.SLOTS:
		var b := UI.button(Gear.SLOT_NAME[s], func():
			_sel_slot = s
			open_smith(can), 19, s == _sel_slot)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	var keys := []
	for k in p.bag:
		if Gear.parse(k).slot == _sel_slot:
			keys.append(k)
	keys.sort_custom(func(a, b): return Gear.score(a, int(p.bag[a].plus)) > Gear.score(b, int(p.bag[b].plus)))
	var body := UI.hbox(14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	body.add_child(_preview(p))
	var list := UI.vbox(8)
	var sc := UI.scroll(list)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(sc)
	if keys.is_empty():
		list.add_child(UI.label("還沒有這個部位的裝備。打倒敵人、突破樓層都會掉落。", 19, UI.DIM))
	for k in keys:
		list.add_child(_gear_row(p, k, can))
	var foot := UI.hbox(12)
	var gl := UI.label("燼晶 %d" % int(p.gold), 22, UI.GOLD, true)
	gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gl)
	foot.add_child(UI.button("全部換成最強", func():
		for s in Gear.SLOTS:
			var best := ""
			for k in p.bag:
				if Gear.parse(k).slot == s and (best == "" or Gear.score(k, int(p.bag[k].plus)) > Gear.score(best, int(p.bag[best].plus))):
					best = k
			if best != "":
				p.eq[s] = best
		p["bare"] = []
		battle.hero.refresh()
		G.save_game()
		open_smith(can), 20))
	if can:
		var all := UI.button("賣掉未裝備的多餘重複品", func():
			var g := 0
			for k in p.bag:
				if not k in p.eq.values():
					g += Gear.sell_spare(p, k)
			callout("獲得 %d 燼晶" % g, UI.GOLD)
			G.save_game()
			open_smith(can), 20)
		foot.add_child(all)
	v.add_child(foot)


## 穿上目前裝備的角色，會慢慢轉
func _preview(p: Dictionary) -> Control:
	var c := SubViewportContainer.new()
	c.stretch = true
	c.custom_minimum_size = Vector2(250, 0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	c.add_child(vp)
	var we := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color("241c2c")
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color("a99fc0")
	en.ambient_light_energy = 1.1
	we.environment = en
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 34
	cam.position = Vector3(0, 1.15, 4.6)
	vp.add_child(cam)
	var m := HeroModel.create(battle.hero.id, Gear.look(p))
	var piv := Node3D.new()      # 動作會改模型自己的轉向，所以轉外層
	piv.rotation.y = _spin
	piv.add_child(m)
	vp.add_child(piv)
	var tm := Timer.new()
	tm.wait_time = 0.016
	tm.autostart = true
	tm.process_mode = Node.PROCESS_MODE_ALWAYS
	c.add_child(tm)
	tm.timeout.connect(func():
		_spin += 0.012
		piv.rotation.y = _spin
		m.animate(0.016, 0.0))
	return c


func _gear_row(p: Dictionary, k: String, can: bool) -> Control:
	var it: Dictionary = p.bag[k]
	var plus := int(it.plus)
	var on: bool = p.eq.get(_sel_slot, "") == k
	var info := Gear.parse(k)
	var pn := PanelContainer.new()
	pn.add_theme_stylebox_override("panel", UI.box(Color("2a2130") if not on else Color("3b2a2a"), Gear.RCOL[info.r] if on else Color("3b3142"), 2 if on else 1, 4, 10))
	var h := UI.hbox(10)
	pn.add_child(h)
	var tx := UI.vbox(1)
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tx)
	tx.add_child(UI.label("%s　%s%s" % [Gear.label(k, plus), Gear.RARITY[info.r], "　裝備中" if on else ""], 21, Gear.RCOL[info.r], true))
	tx.add_child(UI.label(Gear.describe(k, plus), 16, UI.PAPER))
	if can:
		var need := "已達最高強化" if plus >= Gear.MAX_PLUS else "下一級需要 %d 件相同裝備、%d 燼晶" % [Gear.need_copies(plus), Gear.need_gold(k, plus)]
		tx.add_child(UI.label("多餘 %d 件　%s" % [Gear.spare(p, k), need], 15, UI.DIM))
		var e := UI.button("強化", func():
			if Gear.enhance(p, k):
				Snd.play("capture")
				callout("%s 強化成功" % Gear.label(k, int(p.bag[k].plus)), Gear.RCOL[info.r])
				battle.hero.refresh()
				G.save_game()
				open_smith(can), 19, true, 84)
		e.disabled = not Gear.can_enhance(p, k)
		h.add_child(e)
		if info.r < 4:
			var fu := UI.button("合成 %d/%d" % [mini(Gear.spare(p, k), Gear.FUSE_N), Gear.FUSE_N], func():
				var up := Gear.fuse(p, k)
				if up != "":
					Snd.play("level")
					callout("合成出 %s %s" % [Gear.RARITY[Gear.parse(up).r], Gear.label(up)], Gear.color(up))
					G.save_game()
					open_smith(can), 19, false, 118)
			fu.disabled = not Gear.can_fuse(p, k)
			h.add_child(fu)
	var w := UI.button("脫下" if on else "穿上", func():
		var bare: Array = p.get_or_add("bare", [])
		bare.erase(_sel_slot)
		if on:
			p.eq.erase(_sel_slot)
			bare.append(_sel_slot)
		else:
			p.eq[_sel_slot] = k
		battle.hero.refresh()
		G.save_game()
		open_smith(can), 19, false, 84)
	h.add_child(w)
	return pn


func open_blessing(opts: Array) -> void:
	if modal():
		return
	get_tree().paused = true
	var v := _open("燼火祝福　選擇一項", 900, 0, false)
	v.add_child(UI.label("效果持續到下一個休息處。", 18, UI.DIM))
	var h := UI.hbox(14)
	v.add_child(h)
	for k in opts:
		var q: Array = Battle.BLESSINGS[k]
		var b := UI.button("%s\n\n%s" % [q[0], q[1]], func():
			close()
			battle.take_bless(k), 24)
		b.custom_minimum_size = Vector2(275, 190)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(b)


func open_defeat() -> void:
	var p := G.prof()
	var v := _open("倒在第 %d 層" % battle.floor_n, 640, 0, false)
	v.add_child(UI.label("擊破 %d　最高連擊 %d　這趟撿到 %d 件裝備" % [battle.kills, battle.best_combo, battle.run_loot.size()], 20))
	v.add_child(UI.label("等級、裝備與燼晶都保留。回休息處強化一下再來。", 18, UI.DIM))
	v.add_child(button_row([["回第 %d 層休息處" % int(p.floor), func():
			close()
			battle.kills = 0
			battle.run_loot.clear()
			battle.hero.state = "move"
			battle.hero.model.play("idle", 1.0, true)
			battle.enter_floor(int(p.floor)), true],
		["回到標題", func(): battle.quit_to_title.emit(), false]]))


func open_ending() -> void:
	var p := G.prof()
	Snd.music("rest")
	var v := _open("燼霄塔　登頂", 720, 0, false)
	v.add_child(UI.label("王座上的火熄了。塔外第一次下起不帶灰的雨。\n%s把燼冠放回地上，轉身下樓。" % battle.hero.info.name, 21))
	v.add_child(UI.label("等級 %d　累計擊破 %d　最高連擊 %d" % [int(p.lv), int(p.kills), battle.best_combo], 19, UI.GOLD))
	v.add_child(button_row([["回第 91 層繼續刷裝備", func():
			close()
			battle.hero.state = "move"
			battle.enter_floor(91), true],
		["回到標題", func(): battle.quit_to_title.emit(), false]]))


func open_help() -> void:
	var v := _open("怎麼玩", 760, 0, false)
	v.add_child(UI.label(_help_text(), 20))
	v.add_child(UI.label("每 10 層的第 1 層是休息處：營火存檔、鐵匠強化、商人補給。\n每 10 層的最後一層有魔王。相同的裝備會疊在一起，多的拿來強化。", 20, UI.GOLD))
	v.add_child(UI.button("知道了", close, 24, true))
