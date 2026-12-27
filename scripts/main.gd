extends Node
## 進入點：標題、選角與遊戲切換。

var battle: Battle
var stage: Node3D          # 標題與選角的 3D 舞台
var cam: Camera3D
var models := {}
var ui: Control
var layer: CanvasLayer
var sel := 0
var mode := ""
var t := 0.0
var world: World
var updater: Node

const ORDER := ["knight", "mage", "elf"]


func _ready() -> void:
	layer = CanvasLayer.new()
	add_child(layer)
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--smoke"):
			G.smoke = true
			var bot: Node = load("res://scripts/dev_bot.gd").new()
			bot.main = self
			add_child(bot)
			return
	updater = load("res://scripts/updater.gd").new()
	add_child(updater)
	title()
	# 標題畫面穩定跑了一下，這個版本就算可用
	get_tree().create_timer(2.0).timeout.connect(Boot.healthy)


func _clear() -> void:
	if ui:
		ui.queue_free()
		ui = null
	if battle:
		battle.queue_free()
		battle = null


func _build_stage() -> void:
	if stage:
		return
	stage = Node3D.new()
	add_child(stage)
	world = World.new()
	stage.add_child(world)
	world.build(1)
	cam = Camera3D.new()
	cam.fov = 38
	stage.add_child(cam)
	cam.current = true
	var k := MeshKit.new()
	for i in 3:
		var p := Vector3((i - 1) * 2.7, 0, 5.2 + absf(i - 1) * -0.5)
		k.cyl(p + Vector3(0, 0.12, 0), 1.15, 1.05, 0.24, Color("4a3f48"), Vector3.ZERO, 16)
		k.ring(p + Vector3(0, 0.24, 0), 0.98, 0.05, Color("d9b05a"), Vector3(90, 0, 0), 24)
		var pf = G.data.profiles.get(ORDER[i])
		var m := HeroModel.create(ORDER[i], Gear.look(pf) if pf else {})
		m.position = p + Vector3(0, 0.24, 0)
		stage.add_child(m)
		models[ORDER[i]] = m
	var pd := MeshInstance3D.new()
	pd.mesh = k.mesh()
	pd.material_override = MeshKit.toon()
	stage.add_child(pd)


func _process(dt: float) -> void:
	t += dt
	if stage == null:
		return
	for k in models:
		models[k].animate(dt, 0.0)
	var want: Vector3
	var look: Vector3
	if mode == "title":
		want = Vector3(-2.3 + sin(t * 0.2) * 0.5, 1.8, 16.2)
		look = Vector3(-2.3, 1.3, 4.8)
	else:
		var m: HeroModel = models[ORDER[sel]]
		want = m.position + Vector3(1.05, 1.35, 5.6)
		look = m.position + Vector3(1.05, 1.0, 0)
	cam.position = cam.position.lerp(want, minf(1.0, dt * 4.5)) if cam.position != Vector3.ZERO else want
	var b := Basis.looking_at(look - cam.position)
	cam.basis = cam.basis.slerp(b, minf(1.0, dt * 6.0)).orthonormalized()


func title() -> void:
	_clear()
	get_tree().paused = false
	Engine.time_scale = 1.0
	_build_stage()
	mode = "title"
	if updater and updater.is_inside_tree():
		updater.check()   # 上次沒連上的話，回標題時再試一次
		if OS.has_feature("web") and updater.status == updater.READY:
			updater.apply()
	cam.position = Vector3.ZERO
	cam.basis = Basis.looking_at(Vector3(0, -0.1, -1))
	cam.current = true
	Snd.music("title")
	ui = UI.full(Control.new())
	layer.add_child(ui)
	var grad := TextureRect.new()
	var g := GradientTexture2D.new()
	var gg := Gradient.new()
	gg.colors = PackedColorArray([Color(0.04, 0.02, 0.05, 0.9), Color(0.04, 0.02, 0.05, 0.0)])
	g.gradient = gg
	g.fill_to = Vector2(1, 0)
	grad.texture = g
	grad.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	grad.offset_right = 760
	ui.add_child(grad)
	var v := UI.vbox(12)
	v.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	v.offset_left = 84
	v.offset_top = -250
	v.offset_right = 520
	ui.add_child(v)
	var tt := UI.label("燼潮戰記", 92, UI.PAPER, true)
	tt.add_theme_color_override("font_shadow_color", Color("c4552a"))
	tt.add_theme_constant_override("shadow_offset_y", 5)
	v.add_child(tt)
	v.add_child(UI.label("燼霄塔有一百層。上去的人很多，火還沒熄。", 21, UI.GOLD))
	var sp := Control.new()
	sp.custom_minimum_size.y = 18
	v.add_child(sp)
	var start := UI.button("進塔", select, 30, true, 300)
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(start)
	var inst := UI.button("安裝到這台裝置", _install, 22, false, 300)
	inst.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	inst.visible = OS.has_feature("web") and _js("window.emberCanInstall ? 1 : 0") == 1
	v.add_child(inst)
	var st := UI.button("設定", func(): UI.settings(ui, func(): pass), 22, false, 300)
	st.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(st)
	if not OS.has_feature("web"):
		var q := UI.button("離開遊戲", func():
			G.save_game()
			get_tree().quit(), 22, false, 300)
		q.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(q)
	_update_box()
	start.grab_focus()
	if OS.has_feature("web"):
		# 瀏覽器稍後才會通知可以安裝
		var tm := Timer.new()
		tm.wait_time = 1.0
		tm.autostart = true
		tm.timeout.connect(func(): inst.visible = _js("window.emberCanInstall ? 1 : 0") == 1)
		ui.add_child(tm)


## 右下角的版本與更新狀態
func _update_box() -> void:
	var v := UI.vbox(6)
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	v.offset_left = -360
	v.offset_right = -24
	v.offset_top = -130
	v.offset_bottom = -14
	v.alignment = BoxContainer.ALIGNMENT_END
	ui.add_child(v)
	var b := UI.button("", func(): pass, 20, true, 300)
	b.visible = false
	v.add_child(b)
	var l := UI.label("", 16, UI.DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(l)
	if updater == null:
		l.text = "v" + G.VERSION
		return
	var U: Script = updater.get_script()
	b.pressed.connect(func():
		if updater.status == U.REINSTALL:
			OS.shell_open(U.PAGE)
		else:
			updater.apply())
	var show := func():
		var s: String = updater.text()
		l.text = "v" + G.VERSION + ("　" + s if s != "" else "")
		b.visible = updater.status in [U.READY, U.REINSTALL]
		if updater.status == U.REINSTALL:
			b.text = "開啟下載頁"
		else:
			b.text = "重新開啟，套用新版" if updater.can_restart() or OS.has_feature("web") else "關閉遊戲，再打開就是新版"
	show.call()
	var tm := Timer.new()
	tm.wait_time = 0.25
	tm.autostart = true
	tm.timeout.connect(show)
	v.add_child(tm)


func _js(code: String):
	return JavaScriptBridge.eval(code, true) if OS.has_feature("web") else null


func _install() -> void:
	_js("window.emberInstall && window.emberInstall()")


func select() -> void:
	if ui:
		ui.queue_free()
	mode = "select"
	sel = maxi(0, ORDER.find(G.hero_id))
	ui = UI.full(Control.new())
	layer.add_child(ui)
	_select_ui()


func _select_ui() -> void:
	for c in ui.get_children():
		c.queue_free()
	var id: String = ORDER[sel]
	var info: Dictionary = Moves.INFO[id]
	models[id].play({"knight": "cry", "mage": "cast", "elf": "l1"}[id], 1.0)
	get_tree().create_timer(1.3).timeout.connect(func():
		if is_instance_valid(models[id]):
			models[id].play("idle", 1.0, true))
	var pn := PanelContainer.new()
	pn.add_theme_stylebox_override("panel", UI.box(Color("1b1622e6"), Color("6b5134"), 2, 6, 22))
	pn.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	pn.offset_left = -560
	pn.offset_right = -50
	pn.offset_top = -310
	pn.offset_bottom = 130
	ui.add_child(pn)
	var v := UI.vbox(9)
	pn.add_child(v)
	v.add_child(UI.label(info.title, 20, info.col))
	v.add_child(UI.label(info.name, 48, UI.PAPER, true))
	v.add_child(UI.label(info.desc, 19, UI.PAPER))
	for i in 4:
		v.add_child(UI.label("%s　%s%s" % [["火力", "耐久", "範圍", "機動"][i], "◆".repeat(info.stars[i]), "◇".repeat(5 - info.stars[i])], 20, UI.GOLD))
	v.add_child(UI.label("J %s　K %s　U %s　I %s\n四鍵交叉連出 40 種招式　大招　%s" % [Moves.ROLE[id].J, Moves.ROLE[id].K, Moves.ROLE[id].U, Moves.ROLE[id].I, info.ult], 19, UI.PAPER))
	var has := G.has_profile(id)
	var ln := "全新的旅程，從第 1 層開始"
	if has:
		var p: Dictionary = G.data.profiles[id]
		ln = "Lv.%d　存檔在第 %d 層　最高到過 %d 層" % [int(p.lv), int(p.floor), int(p.best)]
	v.add_child(UI.label(ln, 19, Color("9fd0ff")))
	var row := UI.hbox(12)
	var go := UI.button("繼續爬塔" if has else "踏進塔門", func(): start(id), 27, true)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(go)
	v.add_child(row)
	go.grab_focus()
	var bar := UI.hbox(12)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -92
	bar.offset_bottom = -30
	bar.offset_left = 50
	bar.offset_right = -50
	ui.add_child(bar)
	bar.add_child(UI.button("返回", title, 22, false, 120))
	for i in 3:
		var b := UI.button({"knight": "男騎士", "mage": "男法師", "elf": "男妖精"}[ORDER[i]], func():
			sel = i
			_select_ui(), 24, i == sel)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.add_child(b)


func start(id: String, floor_n := 0) -> void:
	G.hero_id = id
	var p := G.prof()
	G.start_floor = floor_n if floor_n > 0 else int(p.floor)
	_clear()
	if stage:
		stage.queue_free()
		stage = null
		models.clear()
	battle = Battle.new()
	add_child(battle)
	battle.quit_to_title.connect(func(): title.call_deferred())
	if not G.data.seen_help and not G.smoke:
		G.data.seen_help = true
		battle.hud.open_help.call_deferred()
