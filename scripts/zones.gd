class_name Zones
extends RefCounted
## 燼霄塔的十個區域。每區 10 層：第 1 層休息、第 10 層魔王。

const F := preload("res://scripts/foe_data.gd")

const LIST := [
	{"name": "灰穗前庭", "sub": "塔腳的荒田還記得收成的季節", "boss": F.WARLORD, "prop": "wheat",
		"floor": ["6a6048", "857a58", "4c4636"], "wall": "5c5548", "light": "ffe0b0", "amb": "8a83a0", "sky": ["e39a5b", "5a4a6e"], "glow": "000000", "acc": "ff9a3a"},
	{"name": "苔骨迴廊", "sub": "藤蔓長進了石頭，石頭長進了骨頭", "boss": F.COLOSSUS, "prop": "moss",
		"floor": ["4d5a45", "64754f", "39443a"], "wall": "4c5a4c", "light": "e4f2c4", "amb": "6f8f8a", "sky": ["8fb48a", "2f4a50"], "glow": "000000", "acc": "9be36a"},
	{"name": "沉鐘地窖", "sub": "鐘聲停止的那天，沒有人下葬", "boss": F.BELL, "prop": "bell",
		"floor": ["3f4a52", "50606a", "2f373f"], "wall": "44525a", "light": "bfe6e4", "amb": "5a7a94", "sky": ["3f6f78", "141f2c"], "glow": "123a38", "acc": "63f0d0"},
	{"name": "霜晶書庫", "sub": "翻開的書頁都結了冰", "boss": F.FROST, "prop": "ice",
		"floor": ["5a7088", "7c95ab", "45596f"], "wall": "6d86a0", "light": "e6f3ff", "amb": "8aa8d0", "sky": ["bfe0f5", "4a6a9a"], "glow": "0c2c48", "acc": "7fd8ff"},
	{"name": "熔爐機房", "sub": "巨錘替早已無人的王國趕工", "boss": F.SMITH, "prop": "forge",
		"floor": ["453a38", "5a4640", "2f2829"], "wall": "4a3a36", "light": "ffc890", "amb": "8a5a58", "sky": ["a8401e", "1e1014"], "glow": "ff4a10", "acc": "ffa12a"},
	{"name": "千棘溫室", "sub": "花開得越豔，園丁就越少", "boss": F.THORN, "prop": "flower",
		"floor": ["4a5f3c", "6b7f45", "5a4630"], "wall": "4f6a58", "light": "fff0c8", "amb": "8f7fa8", "sky": ["f0c8a8", "5f7f9a"], "glow": "000000", "acc": "ff7ab0"},
	{"name": "赤月獵苑", "sub": "月亮從未落下，獵人從未離開", "boss": F.MOON, "prop": "thorn",
		"floor": ["4a3440", "5f4048", "33242e"], "wall": "4f3642", "light": "ff9a94", "amb": "7a5078", "sky": ["b8303c", "22101e"], "glow": "3a0610", "acc": "ff4a5a"},
	{"name": "雷翼橋廊", "sub": "風暴在這一層才算得上天氣", "boss": F.STORM, "prop": "storm",
		"floor": ["525c78", "6b7694", "3c4460"], "wall": "4c587c", "light": "dfe6ff", "amb": "6a74b0", "sky": ["6f82b8", "1a2040"], "glow": "1c2a66", "acc": "a9c6ff"},
	{"name": "星骸觀測所", "sub": "望遠鏡對準的那顆星，也在看著你", "boss": F.ASTRAL, "prop": "star",
		"floor": ["37305a", "4c4276", "272244"], "wall": "3e3668", "light": "e0ccff", "amb": "6a58a8", "sky": ["3a2a78", "0a0820"], "glow": "3a1c78", "acc": "c79bff"},
	{"name": "燼冠王座", "sub": "最後的火，坐在最高的椅子上", "boss": F.KING, "prop": "throne",
		"floor": ["2f2a34", "443a46", "1f1b24"], "wall": "3a3040", "light": "ffc8a0", "amb": "7a4a60", "sky": ["c8501e", "120a14"], "glow": "ff5a1a", "acc": "ff8a2a"},
]


static func zone(n: int) -> int:
	return clampi((n - 1) / 10, 0, 9)


static func is_rest(n: int) -> bool:
	return n % 10 == 1


static func is_boss(n: int) -> bool:
	return n % 10 == 0


static func info(n: int) -> Dictionary:
	return LIST[zone(n)]


# ---------- 每層變化 ----------
const SHAPES := ["圓形", "方形", "六角", "花瓣", "長廊", "四葉", "三角", "窄橋", "橫廳", "崩塌"]
const MARKS := ["乾涸噴泉", "枯死大樹", "斷首石像", "方尖碑", "墜鐘", "深井", "祭壇", "碑中劍", "渾天儀", "空囚籠", "巨獸遺骨", "斷拱", "石棺", "晶簇", "破風車", "地火口"]
const LAYOUTS := ["空曠", "環柱", "雙列柱", "四方陣", "散落", "螺旋", "十字牆", "大道", "雙環", "迷陣"]
const GIMS := {
	"barrel": "爆燃桶　打破會炸傷敵人", "vent": "火柱噴口　冒煙時快離開", "bolt": "落雷　敵我都會被劈中",
	"ice": "冰面　跑動會打滑", "mud": "泥沼　踩進去會變慢，可以跳過", "spring": "治療泉　每座回復 3 次",
	"pad": "彈跳台　踩上去衝上高空", "blade": "旋刃　跳起來就能躲開",
}
const MOODS := ["", "夜", "暮", "霧", "晴", "異光"]
const WEATHER := [
	["dust", "leaf", "ember"], ["firefly", "rain", "leaf"], ["rain", "firefly", "dust"], ["snow", "blizzard", "star"], ["ember", "ash", "ember"],
	["petal", "leaf", "firefly"], ["petal", "ash", "rain"], ["rain", "storm", "star"], ["star", "firefly", "star"], ["ember", "ash", "star"],
]


## 這一層的場地配方。固定由樓層數算出，同一層每次都一樣，沒有兩層相同
static func recipe(n: int) -> Dictionary:
	var z := zone(n)
	var i := (n - 1) % 10
	var g := GIMS.keys()
	var a := (i * 3 + z) % 8
	var b := (a + 1 + (i + z * 2) % 7) % 8
	var gim := [g[a]]
	if i % 3 != 1 and n > 3 and not is_boss(n):
		gim.append(g[b])
	return {
		"shape": (i * 3 + z * 7) % 10, "pat": (i * 4 + z) % 9, "wall": (i + z * 2) % 5, "mark": (i * 5 + z * 9) % 16,
		"layout": 0 if is_boss(n) else 1 + (i * 2 + z * 5 + i / 5) % 9, "gims": gim, "mood": (i + z) % 6,
		"weather": WEATHER[z][(i + i / 3) % 3],
	}


static func place(n: int) -> String:
	var r := recipe(n)
	return "%s的%s" % [SHAPES[r.shape], MARKS[r.mark]]


static func hp_mul(n: int) -> float:
	return (1.0 + 0.07 * (n - 2)) * pow(1.029, n - 2)


static func atk_mul(n: int) -> float:
	return (1.0 + 0.08 * (n - 2)) * pow(1.016, n - 2)


## 樓層任務：slay 擊破數、seal 破壞封印、captain 討伐隊長、survive 撐過時間
static func quest(n: int) -> Dictionary:
	var z := zone(n)
	if is_boss(n):
		return {"kind": "boss", "text": "擊敗 " + F.T[LIST[z].boss].name}
	match n % 10:
		4, 7:
			return {"kind": "seal", "n": 3, "text": "破壞燼潮封印"}
		5:
			return {"kind": "captain", "n": 1 + z / 4, "text": "討伐樓層隊長"}
		8:
			return {"kind": "captain", "n": 2 + z / 4, "text": "討伐樓層隊長"}
		6:
			return {"kind": "survive", "n": 40.0, "text": "撐過燼潮"}
		_:
			return {"kind": "slay", "n": 48 + (n % 10) * 6 + z * 5, "text": "擊破敵人"}


## 各種怪從第幾層開始出現
const FROM := {F.IMP: 1, F.BONE: 2, F.SLING: 2, F.HOUND: 3, F.BOAR: 4, F.BOMB: 5, F.GUARD: 6, F.BAT: 7, F.CULT: 8, F.PRIEST: 9, F.BRUTE: 12, F.MOLE: 13}
## 每區偏好的兩種特殊怪
const FAVOR := [[F.SLING, F.BOAR], [F.MOLE, F.GUARD], [F.GUARD, F.CULT], [F.CULT, F.BAT], [F.BOMB, F.SLING], [F.HOUND, F.MOLE], [F.HOUND, F.BOAR], [F.BAT, F.GUARD], [F.CULT, F.PRIEST], [F.BRUTE, F.PRIEST]]

static var _mix := {}


## 這一層的怪物組合：兩種步兵加上三到五種特殊怪，每層不同
static func mix(n: int) -> Dictionary:
	if _mix.has(n):
		return _mix[n]
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 11
	var o := {F.IMP: 3.0, F.BONE: 1.0 + minf(2.0, n * 0.08)}
	var pool := []
	for t in FROM:
		if FROM[t] <= n and not o.has(t):
			pool.append(t)
	for t in pool:
		if FROM[t] == n:
			o[t] = 2.2           # 新登場的這層一定看得到
	for t in FAVOR[zone(n)]:
		if t in pool:
			o[t] = 1.5
	var want := mini(pool.size(), 3 + zone(n) / 4)
	while o.size() - 2 < want:
		var t: int = pool[rng.randi() % pool.size()]
		if not o.has(t):
			o[t] = rng.randf_range(0.8, 1.4)
	for t in o:
		if t in [F.PRIEST, F.BRUTE]:
			o[t] *= 0.45
	_mix[n] = o
	return o


static func pick(n: int) -> int:
	var m := mix(n)
	var sum := 0.0
	for k in m:
		sum += m[k]
	var x := randf() * sum
	for k in m:
		x -= m[k]
		if x <= 0.0:
			return k
	return F.IMP
