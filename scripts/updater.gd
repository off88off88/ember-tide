extends Node
## 背景更新：開遊戲時檢查有沒有新版，下載並核對後交給 boot.gd 在下次開啟時套用。
## 沒網路、下載失敗或檔案不對，都只是維持現在的版本，不影響遊戲。

signal changed

enum { IDLE, CHECKING, LATEST, LOADING, READY, OFFLINE, REINSTALL }

const PAGE := "https://off88off88.github.io/ember-tide/"
const TOTAL := 32 * 1024 * 1024    # 更新包大小上限，超過就當作不正常

var status := IDLE
var version := ""                  # 準備好或下載中的新版
var info := {}
var src: Array = []
var src_i := 0
var http: HTTPRequest
var tmp := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		JavaScriptBridge.pwa_update_available.connect(_web_ready)
		if JavaScriptBridge.pwa_needs_update():
			_web_ready()
		return
	if OS.has_feature("editor"):
		return
	# 讀目前生效的 build.json，日後搬家時更新包可以帶來新網址
	src = Boot._read("res://build.json").get("src", [])
	http = HTTPRequest.new()
	http.use_threads = true
	add_child(http)
	http.request_completed.connect(_done)
	check()


func _set(s: int) -> void:
	status = s
	print("更新：", text())
	changed.emit()


## 網頁版由瀏覽器在背景抓好新版，回到標題畫面時重新載入即可
func _web_ready() -> void:
	_set(READY)
	if get_parent().mode == "title":
		apply()


func check() -> void:
	if src.is_empty() or status in [CHECKING, LOADING, READY]:
		return
	src_i = 0
	_set(CHECKING)
	_ask()


func _ask() -> void:
	http.download_file = ""
	http.timeout = 12.0
	http.body_size_limit = 65536
	# 加上時間避免拿到快取的舊資料
	if http.request("%slatest.json?t=%d" % [src[src_i], int(Time.get_unix_time_from_system() / 60)]) != OK:
		_next()


## 這個來源不行就換下一個
func _next() -> void:
	src_i += 1
	if src_i < src.size():
		_ask.call_deferred() if status == CHECKING else _fetch.call_deferred()
	else:
		_set(OFFLINE)


func _done(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	var ok := result == HTTPRequest.RESULT_SUCCESS and code == 200
	if status == CHECKING:
		var d = JSON.parse_string(body.get_string_from_utf8()) if ok else null
		if not d is Dictionary or not d.has("build"):
			_next()
			return
		_compare(d)
	elif status == LOADING:
		http.download_file = ""
		if ok and FileAccess.get_sha256(tmp) == info.sha256:
			_install()
		else:
			DirAccess.remove_absolute(tmp)
			_next()


func _compare(d: Dictionary) -> void:
	var n := int(d.build)
	var pack = d.get("pack")
	if n <= Boot.active or n == int(Boot.state.get("bad", -1)):
		_set(LATEST)
		return
	version = str(d.get("version", n))
	if int(d.get("base", 0)) != int(Boot.app.get("base", 0)):
		_set(REINSTALL)      # 引擎或權限有變，更新包裝不下，得重裝一次
		return
	if not pack is Dictionary or int(pack.get("size", 0)) > TOTAL:
		_set(OFFLINE)
		return
	info = {"build": n, "base": int(d.base), "file": str(pack.file).get_file(), "sha256": str(pack.sha256), "size": int(pack.size)}
	src_i = 0
	_set(LOADING)
	_fetch()


func _fetch() -> void:
	DirAccess.make_dir_recursive_absolute(Boot.DIR)
	tmp = Boot.DIR + "download.part"
	http.download_file = tmp
	http.timeout = 180.0
	http.body_size_limit = TOTAL
	if http.request(src[src_i] + info.file) != OK:
		_next()


func _install() -> void:
	var name_ := "game-%d.pck" % info.build
	if DirAccess.rename_absolute(tmp, Boot.DIR + name_) != OK:
		_set(OFFLINE)
		return
	# 留著正在用的那一包當退路，更早的才刪
	var st: Dictionary = Boot.state
	var now := {"build": info.build, "base": info.base, "file": name_, "sha256": info.sha256, "tries": 0, "bad": st.get("bad", -1)}
	if st.has("file") and int(st.build) == Boot.active:
		now["prev"] = {"build": st.build, "base": st.base, "file": st.file, "sha256": st.sha256, "tries": 0}
	Boot.state = now
	Boot.save()
	for f in DirAccess.get_files_at(Boot.DIR):
		if f.ends_with(".pck") and f != name_ and f != now.get("prev", {}).get("file", ""):
			DirAccess.remove_absolute(Boot.DIR + f)
	_set(READY)


func progress() -> float:
	return clampf(float(http.get_downloaded_bytes()) / maxf(1.0, info.get("size", 1)), 0.0, 1.0) if status == LOADING else 0.0


func can_restart() -> bool:
	return not G.is_mobile()


## 套用新版：電腦與網頁會自己重開，手機關掉後由玩家再點開
func apply() -> void:
	G.save_game()
	if OS.has_feature("web"):
		JavaScriptBridge.pwa_update()
		return
	if can_restart():
		OS.set_restart_on_exit(true)
	get_tree().quit()


func text() -> String:
	match status:
		CHECKING: return "正在檢查更新"
		LATEST: return "已是最新版"
		LOADING: return "正在下載 v%s　%d%%" % [version, int(progress() * 100)]
		READY: return "新版 v%s 已準備好" % version if version != "" else "新版已準備好"
		OFFLINE: return "暫時無法檢查更新，可以照常玩"
		REINSTALL: return "v%s 需要重新安裝一次" % version
	return ""
