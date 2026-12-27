extends Node
## 全域狀態：存檔、設定、螢幕與輸入判斷。

const SAVE_PATH := "user://save.json"
const VERSION := "2.0"

const MAX_LV := 99
const MAX_POTION := 5

var hero_id := "knight"
var start_floor := 1
var touch_mode := false
var smoke := false             # 自動測試模式，不寫入存檔

var data := {
	"profiles": {},
	"music": 0.7,
	"sfx": 0.9,
	"quality": -1,
	"shake": true,
	"seen_help": false,
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Boot.active != int(Boot.app.get("build", 0)):
		_adopt_update()
	touch_mode = DisplayServer.is_touchscreen_available()
	_load()
	if data.quality < 0:
		data.quality = 0 if is_mobile() else 1
	_setup_input()


## 專案設定在更新包掛上之前就讀完了，要跟著改版的部分在這裡重新套用
func _adopt_update() -> void:
	var f: Font = ResourceLoader.load("res://assets/fonts/body.ttf", "", ResourceLoader.CACHE_MODE_REPLACE)
	if f:
		ThemeDB.get_default_theme().default_font = f


func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func high() -> bool:
	return int(data.quality) >= 1


func new_profile(id: String) -> Dictionary:
	var w := Gear.key(0, "weapon", 0)
	var a := Gear.key(0, "armor", 0)
	return {
		"id": id, "lv": 1, "xp": 0, "gold": 60,
		"floor": 1,          # 目前存檔的休息樓層
		"unlocked": 1,       # 到過最高的休息樓層
		"best": 1, "kills": 0, "bosses": [],
		"potion": 3, "charm": 0,
		"bag": {w: {"n": 1, "plus": 0}, a: {"n": 1, "plus": 0}},
		"eq": {"weapon": w, "armor": a},
	}


## 目前職業的進度
func prof() -> Dictionary:
	if not data.profiles.has(hero_id):
		data.profiles[hero_id] = new_profile(hero_id)
	return data.profiles[hero_id]


func has_profile(id: String) -> bool:
	return data.profiles.has(id)


func xp_need(lv: int) -> int:
	return int(70 + 45 * lv + 5.5 * lv * lv)


## 回傳升了幾級
func gain_xp(amount: int) -> int:
	var p := prof()
	var ups := 0
	p.xp = int(p.xp) + amount
	while int(p.lv) < MAX_LV and int(p.xp) >= xp_need(int(p.lv)):
		p.xp = int(p.xp) - xp_need(int(p.lv))
		p.lv = int(p.lv) + 1
		ups += 1
	return ups


func save_game() -> void:
	if smoke:
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if d is Dictionary:
		for k in data:
			if d.has(k) and typeof(data[k]) == TYPE_DICTIONARY and d[k] is Dictionary:
				data[k].merge(d[k], true)
			elif d.has(k) and typeof(data[k]) != TYPE_DICTIONARY:
				data[k] = d[k]


func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not touch_mode:
		touch_mode = true
	elif touch_mode and (e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed():
		touch_mode = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _setup_input() -> void:
	var keys := {
		"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
		"up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
		"J": [KEY_J], "K": [KEY_K], "U": [KEY_U, KEY_Q], "I": [KEY_I, KEY_E],
		"jump": [KEY_SPACE], "dodge": [KEY_L, KEY_SHIFT], "run": [KEY_SHIFT], "ult": [KEY_O, KEY_R],
		"pause": [KEY_ESCAPE, KEY_P],
	}
	var pads := {
		"J": JOY_BUTTON_X, "K": JOY_BUTTON_Y, "U": JOY_BUTTON_LEFT_SHOULDER, "I": JOY_BUTTON_RIGHT_SHOULDER,
		"jump": JOY_BUTTON_A, "dodge": JOY_BUTTON_B, "run": JOY_BUTTON_B, "pause": JOY_BUTTON_START,
	}
	var axes := {"left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0],
		"up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0], "ult": [JOY_AXIS_TRIGGER_RIGHT, 1.0]}
	for a in keys:
		InputMap.add_action(a, 0.25)
		for k in keys[a]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(a, ev)
		if pads.has(a):
			var jb := InputEventJoypadButton.new()
			jb.button_index = pads[a]
			InputMap.action_add_event(a, jb)
		if axes.has(a):
			var jm := InputEventJoypadMotion.new()
			jm.axis = axes[a][0]
			jm.axis_value = axes[a][1]
			InputMap.action_add_event(a, jm)
