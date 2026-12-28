class_name Style
extends RefCounted
## 紙娃娃配色：十個區域各有一組顏色，稀有度決定鑲邊、光澤與寶石亮度。造型在 wear.gd。

## 金屬, 深色金屬, 布料, 深色布料, 鑲邊, 寶石
const PAL := [
	["b7a98a", "6d5f48", "8a6a35", "5a4526", "d8b565", "ffb84a"],
	["d4cbb0", "5a5a44", "4d6b3a", "2f4428", "9fb56a", "9be36a"],
	["6f8f80", "34474a", "2f5560", "1c333c", "b89c5a", "63f0d0"],
	["cfe0f0", "5a7fa6", "3a6ea8", "24477a", "e8f4ff", "7fd8ff"],
	["6a5552", "2f2628", "a8401e", "5a2014", "d98a3a", "ffa12a"],
	["8fae7a", "3f5a38", "b03a6a", "6a2244", "ffd25a", "ff7ab0"],
	["5a4452", "2a1e28", "8c2036", "4a1020", "c9a0a8", "ff4a5a"],
	["9fb2e0", "44548a", "e8ecfa", "6f82b8", "e8cf6a", "a9c6ff"],
	["6a58aa", "2a2250", "3a2a78", "1c1440", "d8b869", "c79bff"],
	["3a3242", "15111a", "7a1622", "2f0a12", "ffb03a", "ff7a1a"],
]
## 第一區沿用各職業原本的代表色
const BASE := {
	"knight": ["aeb9cc", "4a566e", "274b86", "1c3560", "e3b457", "59bfff"],
	"mage": ["8f8ac0", "241f4d", "3b3478", "241f4d", "e8c069", "8ca6ff"],
	"elf": ["c9b98a", "21503c", "3f8a55", "21503c", "d9b65e", "73ffa6"],
}

var z := 0
var r := 0
var plus := 0
var metal: Color
var dark: Color
var cloth: Color
var deep: Color
var trim: Color
var gem: Color
var on := false       # 是否真的有穿


static func of(id: String, look: Dictionary, slot: String) -> Style:
	var s := Style.new()
	var a: Array = look.get(slot, [])
	s.on = not a.is_empty()
	if s.on:
		s.z = a[0]
		s.r = a[1]
		s.plus = a[2]
	var p: Array = BASE[id] if s.z == 0 else PAL[s.z]
	s.metal = Color(p[0] as String)
	s.dark = Color(p[1] as String)
	s.cloth = Color(p[2] as String)
	s.deep = Color(p[3] as String)
	s.trim = Color(p[4] as String)
	s.gem = Color(p[5] as String)
	match s.r:
		0:
			s.trim = s.trim.lerp(Color("7a746e"), 0.75)
			s.metal = s.metal.darkened(0.16)
			s.cloth = s.cloth.lerp(Color("6a625a"), 0.3)
		1: s.trim = s.trim.lerp(Color("8f8478"), 0.35)
		3: s.trim = Color(s.trim, 0.8)
		4: s.trim = Color(s.trim.lightened(0.1), 0.55)
	s.gem = Color(s.gem, [0.6, 0.4, 0.2, 0.05, 0.0][s.r])
	return s
