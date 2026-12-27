class_name UI
extends RefCounted
## 介面共用樣式。

const INK := Color("16121c")
const PAPER := Color("efe4cf")
const EMBER := Color("ff8a3a")
const GOLD := Color("e6bd6a")
const DIM := Color("a99f93")

static var title_font: Font


static func tf() -> Font:
	if title_font == null:
		title_font = load("res://assets/fonts/title.ttf")
	return title_font


static func box(bg: Color, border := Color.TRANSPARENT, bw := 0, r := 4, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	return s


static func label(text: String, size := 20, col := PAPER, serif := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if serif:
		l.add_theme_font_override("font", tf())
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func button(text: String, f: Callable, size := 22, main := false, minw := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_font_override("font", tf())
	var bg := Color("c4552a") if main else Color("2c2433")
	b.add_theme_stylebox_override("normal", box(bg, bg.lightened(0.25), 1, 4, 12))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.12), GOLD, 1, 4, 12))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.2), GOLD, 1, 4, 12))
	b.add_theme_stylebox_override("disabled", box(Color("201b26"), Color("332c3a"), 1, 4, 12))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, GOLD, 2, 4, 12))
	b.add_theme_color_override("font_color", PAPER)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("6b6270"))
	b.custom_minimum_size = Vector2(minw, 52)
	b.pressed.connect(func():
		Snd.play("ui")
		f.call())
	return b


static func vbox(gap := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func hbox(gap := 10) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## 半透明遮罩加中央面板，回傳面板內的 VBox
static func modal(parent: Control, title: String, w: float, h: float, closer := Callable()) -> VBoxContainer:
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.02, 0.06, 0.72)
	full(shade)
	parent.add_child(shade)
	var cc := CenterContainer.new()
	full(cc)
	shade.add_child(cc)
	var pn := PanelContainer.new()
	pn.custom_minimum_size = Vector2(w, h)
	pn.add_theme_stylebox_override("panel", box(Color("1b1622f6"), Color("6b5134"), 2, 6, 20))
	cc.add_child(pn)
	var v := vbox(12)
	pn.add_child(v)
	var top := hbox()
	v.add_child(top)
	var t := label(title, 30, GOLD, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	if closer.is_valid():
		top.add_child(button("關閉", closer, 20))
	v.set_meta("root", shade)
	return v


static func scroll(v: Container) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(v)
	return s


static func slider(text: String, val: float, f: Callable) -> Control:
	var h := hbox(16)
	var l := label(text, 20)
	l.custom_minimum_size.x = 130
	h.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 1
	s.step = 0.05
	s.value = val
	s.custom_minimum_size = Vector2(300, 44)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(f)
	h.add_child(s)
	return h


static func settings(parent: Control, done: Callable) -> void:
	var v := modal(parent, "設定", 620, 0)
	v.add_child(slider("音樂", G.data.music, func(x):
		G.data.music = x
		Snd.apply_volume()))
	v.add_child(slider("音效", G.data.sfx, func(x):
		G.data.sfx = x
		Snd.play("hit")))
	var q := button("", func(): pass, 20)
	var qt := func(): q.text = "畫質：" + ("高（陰影與光暈）" if G.high() else "流暢（省電）") + "　下一次進塔生效"
	qt.call()
	q.pressed.connect(func():
		G.data.quality = 0 if G.high() else 1
		qt.call())
	v.add_child(q)
	var s := button("", func(): pass, 20)
	var st := func(): s.text = "畫面震動：" + ("開" if G.data.shake else "關")
	st.call()
	s.pressed.connect(func():
		G.data.shake = not G.data.shake
		st.call())
	v.add_child(s)
	if not G.is_mobile():
		v.add_child(button("切換全螢幕", func():
			var m := DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if m == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN), 20))
	v.add_child(button("完成", func():
		G.save_game()
		v.get_meta("root").queue_free()
		done.call(), 22, true))
