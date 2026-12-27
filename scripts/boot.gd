extends Node
## 最早執行的自動載入：先掛上已下載的新版內容，其他程式才開始載入。
## 這支程式永遠以安裝檔裡的版本執行，更新包換不掉它，所以保持精簡，
## 也不要引用任何其他遊戲程式。檢查與下載在 updater.gd，那支可以跟著更新。

const WATCH := 12.0            # 新版開了這麼多秒還到不了標題畫面，就當作壞掉
const DIR := "user://update/"
const STATE := DIR + "state.json"
const PACK := ["build", "base", "file", "sha256", "tries"]
const MAX_TRIES := 3           # 連續這麼多次沒能走到標題畫面，就退回上一個可用版本

var app := {}                  # 安裝檔本身的 build.json
var state := {}                # {build, base, file, sha256, tries, bad, prev}；prev 是上一個可用的更新包
var active := 0                # 目前實際執行的版本編號
var rolled_back := false
var waiting := false           # 掛了更新包，還在等它證明自己可用
var waited := 0.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	app = _read("res://build.json")
	active = int(app.get("build", 0))
	_mount()
	print("執行版本 %d（安裝檔 %d）" % [active, int(app.get("build", 0))])


func _mount() -> void:
	if OS.has_feature("editor") or OS.has_feature("web"):
		return
	state = _read(STATE)
	# 目前的更新包不能用就退回上一個，都不能用就跑安裝檔的版本
	while state.has("file"):
		var path: String = DIR + str(state.file)
		var tries := int(state.get("tries", 0))
		if int(state.build) <= active or int(state.get("base", 0)) != int(app.get("base", 0)):
			drop(false)      # 重裝過更新的安裝檔，或引擎基底不同：舊包作廢
		elif tries >= MAX_TRIES:
			rolled_back = true
			drop(true)
		elif FileAccess.get_sha256(path) != state.sha256:
			drop(false)
		else:
			state["tries"] = tries + 1
			save()
			if ProjectSettings.load_resource_pack(path, true):
				active = int(state.build)
				waiting = true
				return
			drop(true)


func _process(dt: float) -> void:
	if not waiting:
		set_process(false)
		return
	waited += minf(dt, 0.25)
	if waited > WATCH:
		waiting = false
		print("版本 %d 開不起來，退回上一版" % active)
		drop(true)
		if not OS.has_feature("mobile"):
			OS.set_restart_on_exit(true)
		get_tree().quit()


## 遊戲順利走到標題畫面後由 updater 呼叫，代表這個版本可以用
func healthy() -> void:
	waiting = false
	if state.has("file") and int(state.get("tries", 0)) > 0:
		state["tries"] = 0
		save()


## 移除目前的更新包，換回上一個。bad 為 true 時記住這個版本，不再下載
func drop(bad: bool) -> void:
	if bad:
		state["bad"] = int(state.build)
	DirAccess.remove_absolute(DIR + str(state.file))
	for k in PACK:
		state.erase(k)
	if state.get("prev") is Dictionary:
		state.merge(state.prev)
	state.erase("prev")
	save()


func save() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	# 先寫到旁邊再換名，寫到一半斷電也不會壞掉
	var f := FileAccess.open(STATE + ".new", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))
		f.close()
		DirAccess.rename_absolute(STATE + ".new", STATE)


func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}
