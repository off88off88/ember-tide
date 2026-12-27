class_name Style
extends RefCounted
## 紙娃娃外觀：十個區域各有配色與紋飾，稀有度決定鑲邊、發光與紋飾大小。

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
	else:
		s.r = 2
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


## 紋飾大小
func big() -> float:
	return 0.62 + 0.16 * r


## 以 b 的 +Y 為上，在 p 放一個區域紋飾，s 約為高度
func motif(k: MeshKit, p: Vector3, b: Basis, s: float) -> void:
	var keep := k.xf
	k.xf = keep * Transform3D(b.scaled(Vector3(s, s, s)), p)
	match z:
		0:
			for i in 3:
				var a := (i - 1) * 26.0
				k.cyl(Vector3(-(i - 1) * 0.16, 0.35, 0), 0.035, 0.03, 0.7, trim, Vector3(0, 0, a), 4)
				k.ball(Vector3(-(i - 1) * 0.36, 0.76, 0), Vector3(0.1, 0.24, 0.1), trim, Vector3(0, 0, a), 4, 6)
		1:
			k.cyl(Vector3(0.05, 0.3, 0), 0.1, 0.075, 0.6, metal, Vector3(0, 0, -14), 6)
			k.cyl(Vector3(0.25, 0.7, 0), 0.07, 0.0, 0.5, metal, Vector3(0, 0, -32), 5)
			k.cyl(Vector3(-0.08, 0.68, 0), 0.06, 0.0, 0.42, metal, Vector3(0, 0, 24), 5)
			k.cyl(Vector3(0.26, 0.38, 0), 0.05, 0.0, 0.32, metal, Vector3(0, 0, -72), 5)
		2:
			k.cyl(Vector3(0, 0.38, 0), 0.34, 0.2, 0.4, trim, Vector3.ZERO, 9)
			k.ball(Vector3(0, 0.58, 0), Vector3(0.2, 0.16, 0.2), trim, Vector3.ZERO, 4, 9)
			k.ball(Vector3(0, 0.16, 0), Vector3(0.09, 0.09, 0.09), gem, Vector3.ZERO, 3, 6)
			k.ring(Vector3(0, 0.82, 0), 0.13, 0.05, metal, Vector3.ZERO, 8)
		3:
			for q in [[0.0, 1.0, 0.0], [0.2, 0.68, -24.0], [-0.2, 0.68, 24.0]]:
				k.cyl(Vector3(q[0], q[1] * 0.14, 0), 0.05, 0.13, q[1] * 0.3, gem, Vector3(0, 0, q[2]), 5)
				k.cyl(Vector3(q[0] * 1.5, q[1] * 0.62, 0), 0.13, 0.0, q[1] * 0.72, gem, Vector3(0, 0, q[2]), 5)
		4:
			k.box(Vector3(0, 0.14, 0), Vector3(0.44, 0.26, 0.26), dark)
			for q in [[0.0, 0.8, 0.0], [0.17, 0.5, -16.0], [-0.17, 0.5, 16.0]]:
				k.cyl(Vector3(q[0], 0.25 + q[1] * 0.45, 0), 0.11, 0.0, q[1], gem, Vector3(0, 0, q[2]), 5)
		5:
			for i in 6:
				var a := TAU * i / 6
				k.ball(Vector3(sin(a) * 0.2, 0.45 + cos(a) * 0.2, 0.02), Vector3(0.13, 0.19, 0.07), cloth.lightened(0.18), Vector3(0, 0, -rad_to_deg(a)), 4, 6)
			k.ball(Vector3(0, 0.45, 0.07), Vector3(0.12, 0.12, 0.08), trim, Vector3.ZERO, 4, 7)
			for q in [-1, 1]:
				k.cyl(Vector3(0.3 * q, 0.2, 0), 0.08, 0.0, 0.5, dark, Vector3(0, 0, -62 * q), 5)
		6:
			k.ring(Vector3(0, 0.55, 0), 0.36, 0.1, gem, Vector3(0, 0, 160), 14, 220.0)
			k.cyl(Vector3(0, 0.12, 0), 0.1, 0.05, 0.24, metal, Vector3.ZERO, 6)
		7:
			for i in 4:
				k.box(Vector3(0.05 + i * 0.13, 0.5 - i * 0.09, -0.02 * i), Vector3(0.13, 0.95 - i * 0.14, 0.05), cloth if i % 2 == 0 else trim, Vector3(0, 0, -12 - i * 17), Vector2(0.5, 1))
		8:
			k.ring(Vector3(0, 0.5, 0), 0.4, 0.045, trim, Vector3.ZERO, 16)
			for i in 4:
				k.cyl(Vector3(0, 0.5, 0) + Basis(Vector3.BACK, i * PI / 2.0) * Vector3(0, 0.18, 0), 0.09, 0.0, 0.38, gem, Vector3(0, 0, i * 90.0), 4)
		9:
			k.box(Vector3(0, 0.1, 0), Vector3(0.66, 0.16, 0.14), trim)
			for i in 5:
				var h := 0.8 - absf(i - 2) * 0.2
				k.cyl(Vector3((i - 2) * 0.15, 0.16 + h * 0.5, 0), 0.08, 0.0, h, gem if i % 2 == 0 else dark, Vector3(0, 0, -(i - 2) * 9.0), 4)
	k.xf = keep
