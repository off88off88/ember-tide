class_name FoeData
extends RefCounted
## 敵人的數值與造型（皆為原創設計）。

enum { IMP, BONE, HOUND, CULT, BRUTE, CAPTAIN, SEAL, WARLORD, COLOSSUS, BELL, FROST, SMITH, THORN, MOON, STORM, ASTRAL, KING }

## hp, atk, 速度, 半徑, 攻擊距離, 蓄力秒數, 經驗
const T := {
	IMP: {"name": "燼灰小鬼", "hp": 105.0, "atk": 13.0, "spd": 3.3, "rad": 0.5, "rng": 1.6, "wind": 0.6, "xp": 2, "h": 1.2},
	BONE: {"name": "鏽骨兵", "hp": 185.0, "atk": 19.0, "spd": 2.7, "rad": 0.55, "rng": 2.2, "wind": 0.7, "xp": 3, "h": 1.8},
	HOUND: {"name": "霧棘犬", "hp": 128.0, "atk": 16.0, "spd": 5.6, "rad": 0.6, "rng": 1.9, "wind": 0.45, "xp": 3, "h": 1.1},
	CULT: {"name": "熄燈教徒", "hp": 140.0, "atk": 20.0, "spd": 2.4, "rad": 0.5, "rng": 11.0, "wind": 1.0, "xp": 4, "h": 1.8},
	BRUTE: {"name": "石殼巨怪", "hp": 760.0, "atk": 38.0, "spd": 2.0, "rad": 1.1, "rng": 3.0, "wind": 1.0, "xp": 18, "h": 2.9},
	CAPTAIN: {"name": "據點隊長", "hp": 1500.0, "atk": 34.0, "spd": 3.4, "rad": 0.9, "rng": 3.2, "wind": 0.75, "xp": 45, "h": 2.6},
	SEAL: {"name": "燼潮封印", "hp": 800.0, "atk": 0.0, "spd": 0.0, "rad": 1.0, "rng": 1.0, "wind": 1.0, "xp": 30, "h": 3.0},
	WARLORD: {"name": "裂角督軍・葛洛姆", "hp": 4420.0, "atk": 24.0, "spd": 3.2, "rad": 1.4, "rng": 4.0, "wind": 0.8, "xp": 200, "h": 4.0},
	COLOSSUS: {"name": "苔背巨像・奧倫", "hp": 5780.0, "atk": 28.0, "spd": 2.4, "rad": 1.9, "rng": 4.6, "wind": 1.0, "xp": 220, "h": 5.2},
	BELL: {"name": "沉鐘守墓者・摩恩", "hp": 5100.0, "atk": 27.0, "spd": 2.8, "rad": 1.4, "rng": 4.2, "wind": 0.85, "xp": 240, "h": 4.2},
	FROST: {"name": "霜頁司書・伊瑟", "hp": 4590.0, "atk": 26.0, "spd": 3.0, "rad": 1.2, "rng": 5.0, "wind": 0.8, "xp": 260, "h": 4.0},
	SMITH: {"name": "熔爐匠首・布拉格", "hp": 5950.0, "atk": 31.0, "spd": 3.0, "rad": 1.6, "rng": 4.2, "wind": 0.85, "xp": 280, "h": 4.6},
	THORN: {"name": "棘冠花主・薇洛", "hp": 5440.0, "atk": 28.0, "spd": 1.6, "rad": 1.7, "rng": 5.0, "wind": 0.8, "xp": 300, "h": 4.6},
	MOON: {"name": "赤月獵王・沃德", "hp": 5100.0, "atk": 29.0, "spd": 5.6, "rad": 1.7, "rng": 4.2, "wind": 0.6, "xp": 320, "h": 3.6},
	STORM: {"name": "雷翼騎士・卡斯圖", "hp": 5610.0, "atk": 30.0, "spd": 4.4, "rad": 1.4, "rng": 4.4, "wind": 0.65, "xp": 340, "h": 4.2},
	ASTRAL: {"name": "星骸賢者・諾克斯", "hp": 5610.0, "atk": 30.0, "spd": 3.0, "rad": 1.4, "rng": 5.0, "wind": 0.75, "xp": 360, "h": 4.4},
	KING: {"name": "燼冠之王・瓦爾薩", "hp": 8840.0, "atk": 34.0, "spd": 4.0, "rad": 1.5, "rng": 4.6, "wind": 0.65, "xp": 600, "h": 4.8},
}

static var _cache := {}


static func mesh(t: int) -> ArrayMesh:
	if not _cache.has(t):
		_cache[t] = _build(t)
	return _cache[t]


static func _glow(col: Color) -> Color:
	return Color(col.r, col.g, col.b, 0.0)


static func _build(t: int) -> ArrayMesh:
	var k := MeshKit.new()
	match t:
		IMP:
			var skin := Color("6b5a66")
			var dark := Color("3b303c")
			var eye := _glow(Color("ff8a2a"))
			k.ball(Vector3(0, 0.55, 0), Vector3(0.24, 0.28, 0.2), skin, Vector3.ZERO, 4, 7)
			k.cyl(Vector3(0, 0.36, 0), 0.3, 0.2, 0.22, Color("7a4a2c"), Vector3.ZERO, 7)
			k.limb(5, 0.78)
			k.ball(Vector3(0, 0.95, 0.03), Vector3(0.27, 0.23, 0.24), skin, Vector3.ZERO, 4, 7)
			k.cyl(Vector3(-0.3, 1.08, 0), 0.08, 0.0, 0.34, dark, Vector3(-10, 0, 50), 5)
			k.cyl(Vector3(0.3, 1.08, 0), 0.08, 0.0, 0.34, dark, Vector3(-10, 0, -50), 5)
			k.box(Vector3(-0.1, 0.97, 0.24), Vector3(0.1, 0.06, 0.05), eye, Vector3(0, 0, -18))
			k.box(Vector3(0.1, 0.97, 0.24), Vector3(0.1, 0.06, 0.05), eye, Vector3(0, 0, 18))
			_legs(k, 0.12, 0.34, 0.07, dark)
			k.limb(3, 0.68)
			k.cyl(Vector3(0.28, 0.5, 0.02), 0.05, 0.07, 0.4, skin, Vector3(0, 0, 12), 5)
			k.limb(4, 0.68)
			k.cyl(Vector3(-0.28, 0.5, 0.02), 0.05, 0.07, 0.4, skin, Vector3(0, 0, -12), 5)
			k.cyl(Vector3(-0.33, 0.34, 0.24), 0.05, 0.11, 0.56, Color("5a4028"), Vector3(90, 0, 0), 6)
		BONE:
			var bone := Color("cfc4a6")
			var rust := Color("7d4a35")
			var iron := Color("56525c")
			k.box(Vector3(0, 1.12, 0), Vector3(0.42, 0.44, 0.26), rust, Vector3.ZERO, Vector2(1.2, 1.1))
			k.box(Vector3(0, 0.84, 0), Vector3(0.34, 0.16, 0.22), Color("3a3038"))
			k.box(Vector3(0, 1.12, 0.15), Vector3(0.09, 0.4, 0.04), iron)
			k.ball(Vector3(-0.32, 1.3, 0), Vector3(0.16, 0.13, 0.16), iron, Vector3.ZERO, 3, 6)
			k.ball(Vector3(0.32, 1.3, 0), Vector3(0.16, 0.13, 0.16), iron, Vector3.ZERO, 3, 6)
			k.limb(5, 1.36)
			k.ball(Vector3(0, 1.57, 0.02), Vector3(0.19, 0.2, 0.19), bone, Vector3.ZERO, 4, 7)
			k.ball(Vector3(0, 1.63, 0), Vector3(0.23, 0.2, 0.23), iron, Vector3.ZERO, 3, 7, 0.55)
			k.box(Vector3(0, 1.84, -0.02), Vector3(0.04, 0.16, 0.26), rust)
			k.box(Vector3(-0.07, 1.56, 0.19), Vector3(0.06, 0.05, 0.04), _glow(Color("7dffb0")))
			k.box(Vector3(0.07, 1.56, 0.19), Vector3(0.06, 0.05, 0.04), _glow(Color("7dffb0")))
			_legs(k, 0.13, 0.78, 0.065, bone, iron)
			k.limb(3, 1.28)
			k.cyl(Vector3(0.36, 1.0, 0.04), 0.05, 0.06, 0.5, bone, Vector3(-12, 0, 6), 5)
			k.cyl(Vector3(0.42, 0.98, 0.2), 0.3, 0.3, 0.06, rust, Vector3(90, 0, 0), 8)
			k.ball(Vector3(0.42, 0.98, 0.24), Vector3(0.09, 0.09, 0.07), iron, Vector3.ZERO, 3, 6)
			k.limb(4, 1.28)
			k.cyl(Vector3(-0.36, 1.0, 0.04), 0.05, 0.06, 0.5, bone, Vector3(-12, 0, -6), 5)
			k.cyl(Vector3(-0.38, 0.78, 0.45), 0.025, 0.025, 1.5, Color("4b3626"), Vector3(90, 0, 0), 5)
			k.cyl(Vector3(-0.38, 0.78, 1.34), 0.08, 0.0, 0.34, Color("a9a6b0"), Vector3(90, 0, 0), 4)
		HOUND:
			var fur := Color("4a5563")
			var thorn := Color("2b3340")
			k.ball(Vector3(0, 0.66, 0), Vector3(0.24, 0.25, 0.5), fur, Vector3.ZERO, 5, 7)
			for i in 5:
				k.cyl(Vector3(0, 0.95 - absf(i - 1.5) * 0.02, 0.32 - i * 0.18), 0.07, 0.0, 0.34, thorn, Vector3(-35, 0, 0), 4)
			k.cyl(Vector3(0, 0.78, -0.62), 0.07, 0.0, 0.5, fur, Vector3(-60, 0, 0), 5)
			k.limb(5, 0.75, 0.4)
			k.ball(Vector3(0, 0.86, 0.58), Vector3(0.19, 0.18, 0.22), fur, Vector3.ZERO, 4, 7)
			k.box(Vector3(0, 0.78, 0.82), Vector3(0.17, 0.13, 0.28), fur, Vector3(8, 0, 0), Vector2(0.8, 0.8))
			k.box(Vector3(0, 0.7, 0.8), Vector3(0.13, 0.04, 0.24), Color("d9d2c4"))
			k.cyl(Vector3(-0.12, 1.06, 0.5), 0.07, 0.0, 0.24, thorn, Vector3(-15, 0, 12), 4)
			k.cyl(Vector3(0.12, 1.06, 0.5), 0.07, 0.0, 0.24, thorn, Vector3(-15, 0, -12), 4)
			k.box(Vector3(-0.12, 0.91, 0.74), Vector3(0.07, 0.05, 0.06), _glow(Color("6fd0ff")))
			k.box(Vector3(0.12, 0.91, 0.74), Vector3(0.07, 0.05, 0.06), _glow(Color("6fd0ff")))
			for q in [[1, 0.16, 0.34], [2, -0.16, 0.34], [2, 0.16, -0.34], [1, -0.16, -0.34]]:
				k.limb(q[0], 0.58, q[2])
				k.cyl(Vector3(q[1], 0.3, q[2]), 0.05, 0.09, 0.6, thorn, Vector3.ZERO, 5)
		CULT:
			var robe := Color("4a2f52")
			var trim := Color("b48a4a")
			k.cyl(Vector3(0, 0.62, 0), 0.4, 0.22, 1.24, robe, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 0.06, 0), 0.42, 0.4, 0.1, trim, Vector3.ZERO, 8)
			k.box(Vector3(0, 0.8, 0.27), Vector3(0.12, 0.8, 0.05), trim, Vector3(-9, 0, 0))
			k.ball(Vector3(0, 1.26, 0), Vector3(0.33, 0.15, 0.22), robe, Vector3.ZERO, 3, 8)
			k.limb(5, 1.3)
			k.cyl(Vector3(0, 1.62, -0.03), 0.24, 0.03, 0.56, robe, Vector3(-12, 0, 0), 8)
			k.ball(Vector3(0, 1.48, 0.08), Vector3(0.17, 0.17, 0.15), Color("120d18"), Vector3.ZERO, 4, 7)
			k.box(Vector3(0, 1.5, 0.23), Vector3(0.05, 0.16, 0.03), _glow(Color("d56bff")))
			k.limb(3, 1.22)
			k.cyl(Vector3(0.34, 1.0, 0.12), 0.11, 0.07, 0.5, robe, Vector3(-35, 0, 12), 6)
			k.limb(4, 1.22)
			k.cyl(Vector3(-0.34, 1.0, 0.12), 0.11, 0.07, 0.5, robe, Vector3(-35, 0, -12), 6)
			k.cyl(Vector3(-0.4, 0.86, 0.3), 0.03, 0.03, 1.7, Color("33241c"), Vector3.ZERO, 5)
			k.ring(Vector3(-0.4, 1.82, 0.3), 0.14, 0.04, trim, Vector3.ZERO, 8)
			k.ball(Vector3(-0.4, 1.82, 0.3), Vector3(0.09, 0.09, 0.09), _glow(Color("d56bff")), Vector3.ZERO, 3, 6)
		BRUTE:
			var rock := Color("6d6a62")
			var moss := Color("5d6b3e")
			var core := _glow(Color("ff6a1e"))
			k.ball(Vector3(0, 1.6, 0), Vector3(0.85, 0.8, 0.65), rock, Vector3.ZERO, 5, 8)
			k.ball(Vector3(0, 1.95, -0.2), Vector3(0.95, 0.6, 0.65), moss, Vector3(20, 0, 0), 4, 8)
			k.ball(Vector3(0, 1.45, 0.52), Vector3(0.22, 0.24, 0.16), core, Vector3.ZERO, 3, 6)
			for i in 4:
				k.cyl(Vector3(-0.6 + i * 0.4, 2.45, -0.3), 0.17, 0.0, 0.5, Color("4b4944"), Vector3(-20, 0, 24 - i * 16), 5)
			k.limb(5, 2.0, 0.35)
			k.box(Vector3(0, 2.15, 0.55), Vector3(0.5, 0.42, 0.42), rock, Vector3.ZERO, Vector2(0.8, 0.8))
			k.box(Vector3(-0.12, 2.17, 0.77), Vector3(0.12, 0.07, 0.05), core)
			k.box(Vector3(0.12, 2.17, 0.77), Vector3(0.12, 0.07, 0.05), core)
			k.limb(1, 1.0)
			k.cyl(Vector3(0.38, 0.45, 0), 0.32, 0.26, 0.95, rock, Vector3.ZERO, 6)
			k.limb(2, 1.0)
			k.cyl(Vector3(-0.38, 0.45, 0), 0.32, 0.26, 0.95, rock, Vector3.ZERO, 6)
			for s in [1, -1]:
				k.limb(3 if s > 0 else 4, 2.0)
				k.ball(Vector3(0.95 * s, 1.95, 0), Vector3(0.36, 0.34, 0.36), moss, Vector3.ZERO, 4, 7)
				k.cyl(Vector3(1.05 * s, 1.35, 0.1), 0.26, 0.2, 0.9, rock, Vector3(-8, 0, 4 * s), 6)
				k.ball(Vector3(1.1 * s, 0.8, 0.18), Vector3(0.36, 0.34, 0.36), Color("545149"), Vector3.ZERO, 4, 7)
		CAPTAIN:
			_knightish(k, 1.35, Color("35303c"), Color("a33a2a"), Color("d3a04a"), _glow(Color("ff7a2a")), 0)
		SEAL:
			var st := Color("55505e")
			var gl := _glow(Color("ff7a2a"))
			k.cyl(Vector3(0, 0.15, 0), 1.0, 0.85, 0.3, st, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 0.4, 0), 0.7, 0.6, 0.25, st.lightened(0.1), Vector3.ZERO, 8)
			k.cyl(Vector3(0, 1.35, 0), 0.0, 0.42, 1.3, gl, Vector3.ZERO, 6)
			k.cyl(Vector3(0, 2.4, 0), 0.42, 0.0, 0.8, gl, Vector3.ZERO, 6)
			for i in 4:
				var a := TAU * i / 4
				k.cyl(Vector3(sin(a) * 0.75, 1.1, cos(a) * 0.75), 0.13, 0.02, 1.7, st, Vector3(-rad_to_deg(cos(a)) * 0.35, 0, rad_to_deg(sin(a)) * 0.35), 5)
		WARLORD:
			_knightish(k, 2.0, Color("4b3a34"), Color("7c2320"), Color("c88b3a"), _glow(Color("ff5a1e")), 1)
		BELL:
			_bell(k)
		COLOSSUS:
			_colossus(k)
		FROST:
			_robed(k, Color("35577a"), Color("dfeaf5"), _glow(Color("7fd8ff")), 0)
		SMITH:
			_knightish(k, 2.2, Color("5a3b2c"), Color("33241f"), Color("b06a34"), _glow(Color("ffa12a")), 3)
		THORN:
			_flower(k)
		MOON:
			_moonwolf(k)
		STORM:
			_knightish(k, 2.05, Color("3a4c74"), Color("d7dcef"), Color("e8cf6a"), _glow(Color("a9c6ff")), 4)
		ASTRAL:
			_robed(k, Color("2a2350"), Color("c9a5ff"), _glow(Color("c79bff")), 1)
		KING:
			_knightish(k, 2.3, Color("1c1922"), Color("5b1430"), Color("e0b055"), _glow(Color("ff8a2a")), 2)
	return k.mesh()


static func _legs(k: MeshKit, x: float, top: float, r: float, col: Color, boot := Color.TRANSPARENT) -> void:
	if boot == Color.TRANSPARENT:
		boot = col.darkened(0.3)
	for s in [1, -1]:
		k.limb(1 if s > 0 else 2, top)
		k.cyl(Vector3(x * s, top * 0.55, 0), r, r * 1.3, top * 0.9, col, Vector3.ZERO, 5)
		k.box(Vector3(x * s, 0.07, 0.05), Vector3(r * 2.4, 0.14, r * 4.0), boot)


## 重甲人形：隊長、督軍、燼冠之王共用骨架，以頭飾和武器區分
static func _knightish(k: MeshKit, s: float, armor: Color, cloth: Color, gold: Color, glow: Color, kind: int) -> void:
	k.xf = Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO)
	var P := s  # UV2 存的是放大後的座標，關節位置要跟著放大
	k.box(Vector3(0, 1.2, 0), Vector3(0.5, 0.5, 0.32), armor, Vector3.ZERO, Vector2(1.35, 1.15))
	k.box(Vector3(0, 1.22, 0.19), Vector3(0.2, 0.24, 0.05), gold, Vector3(-6, 0, 45))
	k.box(Vector3(0, 1.22, 0.215), Vector3(0.11, 0.11, 0.05), glow, Vector3(-6, 0, 45))
	k.box(Vector3(0, 0.92, 0), Vector3(0.44, 0.12, 0.3), gold)
	k.cyl(Vector3(0, 0.72, 0), 0.36, 0.25, 0.4, cloth, Vector3.ZERO, 8)
	k.box(Vector3(0, 0.85, -0.3), Vector3(0.75, 1.25, 0.05), cloth, Vector3(14, 0, 0), Vector2(0.72, 1))
	for q in [-1, 1]:
		k.ball(Vector3(0.42 * q, 1.45, 0), Vector3(0.25, 0.2, 0.23), armor, Vector3(0, 0, -15 * q), 4, 7)
		k.ring(Vector3(0.42 * q, 1.42, 0), 0.22, 0.045, gold, Vector3(90, 0, 0), 9)
		if kind > 0:
			k.cyl(Vector3(0.55 * q, 1.68, 0), 0.08, 0.0, 0.36, gold, Vector3(0, 0, -28 * q), 5)
	k.limb(5, 1.5 * P)
	k.ball(Vector3(0, 1.7, 0.01), Vector3(0.2, 0.23, 0.22), armor, Vector3.ZERO, 5, 8)
	k.box(Vector3(0, 1.7, 0.2), Vector3(0.26, 0.05, 0.06), glow)
	k.box(Vector3(0, 1.62, 0.21), Vector3(0.05, 0.2, 0.05), gold)
	match kind:
		0:
			k.box(Vector3(0, 1.98, -0.05), Vector3(0.06, 0.2, 0.42), cloth)
		1:
			# 一邊完整、一邊斷裂的巨角
			k.cyl(Vector3(0.3, 1.86, 0), 0.09, 0.06, 0.3, Color("d8c9a8"), Vector3(0, 0, -65), 6)
			k.cyl(Vector3(0.5, 2.06, 0), 0.06, 0.0, 0.4, Color("d8c9a8"), Vector3(0, 0, -15), 6)
			k.cyl(Vector3(-0.29, 1.85, 0), 0.09, 0.07, 0.24, Color("d8c9a8"), Vector3(0, 0, 65), 6)
			k.box(Vector3(-0.41, 1.91, 0), Vector3(0.09, 0.05, 0.09), glow, Vector3(0, 0, 40))
		2:
			for i in 7:
				var a := TAU * i / 7
				k.cyl(Vector3(sin(a) * 0.21, 2.0, cos(a) * 0.21), 0.05, 0.0, 0.34, glow if i % 2 else gold, Vector3(rad_to_deg(cos(a)) * 0.3, 0, -rad_to_deg(sin(a)) * 0.3), 4)
		3:
			k.box(Vector3(0, 1.62, 0.26), Vector3(0.24, 0.34, 0.08), Color("8a4a26"), Vector3(6, 0, 0), Vector2(1.3, 1))
			for q in [-1, 1]:
				k.cyl(Vector3(0.22 * q, 1.75, -0.36), 0.1, 0.08, 0.8, armor.darkened(0.2), Vector3(-12, 0, -14 * q), 7)
				k.cyl(Vector3(0.31 * q, 2.16, -0.44), 0.11, 0.09, 0.08, glow, Vector3(-12, 0, -14 * q), 7)
		4:
			for q in [-1, 1]:
				k.box(Vector3(0.2 * q, 1.86, -0.05), Vector3(0.04, 0.34, 0.16), gold, Vector3(-30, 0, -22 * q), Vector2(1, 0.2))
				for i in 4:
					k.box(Vector3((0.5 + i * 0.25) * q, 1.55 - i * 0.13, -0.32 - i * 0.05), Vector3(0.2, 0.95 - i * 0.12, 0.05), cloth if i % 2 else glow, Vector3(8, 0, (-28 - i * 13) * q), Vector2(1.2, 1))
	_scaled_leg(k, P, armor, gold)
	k.limb(3, 1.42 * P)
	k.cyl(Vector3(0.47, 1.12, 0.05), 0.09, 0.11, 0.55, armor, Vector3(-10, 0, 8), 6)
	k.ball(Vector3(0.5, 0.83, 0.1), Vector3(0.11, 0.12, 0.11), gold, Vector3.ZERO, 3, 6)
	k.limb(4, 1.42 * P)
	k.cyl(Vector3(-0.47, 1.12, 0.05), 0.09, 0.11, 0.55, armor, Vector3(-10, 0, -8), 6)
	k.ball(Vector3(-0.5, 0.83, 0.1), Vector3(0.11, 0.12, 0.11), gold, Vector3.ZERO, 3, 6)
	var h := Vector3(-0.5, 0.83, 0.1)
	k.cyl(h + Vector3(0, 0, 0.35), 0.035, 0.035, 1.3, Color("3a2a22"), Vector3(90, 0, 0), 6)
	if kind == 2:
		k.box(h + Vector3(0, 0, 0.25), Vector3(0.08, 0.5, 0.1), gold)
		k.box(h + Vector3(0, 0, 1.05), Vector3(0.05, 0.26, 1.5), Color("2a2530"))
		k.box(h + Vector3(0, 0, 1.05), Vector3(0.065, 0.09, 1.45), glow)
		k.cyl(h + Vector3(0, 0, 1.92), 0.13, 0.0, 0.3, Color("2a2530"), Vector3(90, 0, 0), 4, Vector2(0.3, 1))
	elif kind == 3:
		k.box(h + Vector3(0, 0, 0.95), Vector3(0.34, 0.6, 0.34), Color("6b6672"))
		k.box(h + Vector3(0, 0, 0.95), Vector3(0.36, 0.14, 0.36), glow)
	elif kind == 4:
		k.cyl(h + Vector3(0, 0, 1.05), 0.12, 0.0, 1.1, Color("e6ebff"), Vector3(90, 0, 0), 5, Vector2(0.4, 1))
		k.box(h + Vector3(0, 0, 0.5), Vector3(0.3, 0.3, 0.1), glow, Vector3(0, 0, 45))
	else:
		# 雙刃戰斧
		for q in [-1, 1]:
			k.box(h + Vector3(0, 0.22 * q, 0.85), Vector3(0.05, 0.34, 0.3), Color("8f8c98"), Vector3(0 if q > 0 else 180, 0, 0), Vector2(1, 1.7))
		k.box(h + Vector3(0, 0, 0.85), Vector3(0.09, 0.16, 0.2), glow if kind == 1 else gold)


static func _scaled_leg(k: MeshKit, P: float, armor: Color, gold: Color) -> void:
	for s in [1, -1]:
		k.limb(1 if s > 0 else 2, 0.85 * P)
		k.cyl(Vector3(0.16 * s, 0.45, 0), 0.1, 0.13, 0.8, armor, Vector3.ZERO, 6)
		k.ball(Vector3(0.16 * s, 0.48, 0.07), Vector3(0.1, 0.1, 0.09), gold, Vector3.ZERO, 3, 6)
		k.box(Vector3(0.16 * s, 0.08, 0.06), Vector3(0.22, 0.16, 0.36), armor.darkened(0.25))


## 以巨鐘為軀幹的飄浮守墓者
static func _bell(k: MeshKit) -> void:
	var bronze := Color("5f7a6c")
	var dark := Color("27343a")
	var glow := _glow(Color("63f0d0"))
	k.cyl(Vector3(0, 1.25, 0), 1.05, 0.72, 1.3, bronze, Vector3.ZERO, 12)
	k.ball(Vector3(0, 1.9, 0), Vector3(0.72, 0.6, 0.72), bronze, Vector3.ZERO, 5, 12, 0.5)
	k.cyl(Vector3(0, 0.62, 0), 1.18, 1.05, 0.16, Color("8c9a6a"), Vector3.ZERO, 12)
	k.cyl(Vector3(0, 1.72, 0), 0.8, 0.77, 0.1, Color("8c9a6a"), Vector3.ZERO, 12)
	for i in 6:
		var a := TAU * i / 6 + 0.5
		k.box(Vector3(sin(a) * 0.93, 1.2, cos(a) * 0.93), Vector3(0.16, 0.42, 0.06), glow, Vector3(-14, rad_to_deg(a), 0))
	k.ball(Vector3(0, 0.45, 0), Vector3(0.26, 0.3, 0.26), glow, Vector3.ZERO, 4, 8)
	k.limb(5, 2.5)
	k.cyl(Vector3(0, 2.85, -0.05), 0.42, 0.05, 0.95, dark, Vector3(-10, 0, 0), 9)
	k.ball(Vector3(0, 2.68, 0.14), Vector3(0.27, 0.29, 0.25), Color("d9d6c2"), Vector3.ZERO, 5, 8)
	k.box(Vector3(-0.1, 2.72, 0.37), Vector3(0.1, 0.12, 0.06), glow)
	k.box(Vector3(0.1, 2.72, 0.37), Vector3(0.1, 0.12, 0.06), glow)
	k.ring(Vector3(0, 3.05, -0.35), 0.62, 0.06, Color("b89c5a"), Vector3.ZERO, 16)
	for s in [1, -1]:
		k.limb(3 if s > 0 else 4, 2.2)
		k.ball(Vector3(0.88 * s, 2.2, 0), Vector3(0.32, 0.26, 0.3), dark, Vector3.ZERO, 4, 7)
		k.cyl(Vector3(1.05 * s, 1.75, 0.12), 0.24, 0.12, 0.95, dark, Vector3(-15, 0, 10 * s), 7)
		k.ball(Vector3(1.14 * s, 1.25, 0.26), Vector3(0.17, 0.17, 0.17), Color("d9d6c2"), Vector3.ZERO, 3, 6)
	k.cyl(Vector3(-1.14, 1.25, 0.75), 0.05, 0.05, 2.6, Color("3a2f28"), Vector3(90, 0, 0), 6)
	k.box(Vector3(-1.14, 1.25, 2.0), Vector3(0.5, 0.8, 0.5), bronze)
	k.box(Vector3(-1.14, 1.25, 2.0), Vector3(0.54, 0.2, 0.54), glow)


static func _colossus(k: MeshKit) -> void:
	var stone := Color("7b8076")
	var moss := Color("56763f")
	var eye := _glow(Color("a6ff6a"))
	k.box(Vector3(0, 2.7, 0), Vector3(1.9, 1.7, 1.3), stone, Vector3.ZERO, Vector2(1.35, 1.15))
	k.box(Vector3(0, 1.65, 0), Vector3(1.3, 0.6, 1.0), stone.darkened(0.2))
	k.ball(Vector3(0, 3.5, -0.4), Vector3(1.6, 0.85, 1.05), moss, Vector3(18, 0, 0), 5, 10)
	k.box(Vector3(0, 2.8, 0.72), Vector3(0.6, 0.6, 0.12), eye, Vector3(0, 0, 45))
	for q in [[-0.8, 4.2, -0.5, 0.5], [0.5, 4.35, -0.6, 0.7], [1.0, 4.0, -0.3, 0.4]]:
		k.cyl(Vector3(q[0], q[1], q[2]), 0.09, 0.06, q[3], Color("5a4028"), Vector3.ZERO, 5)
		k.cyl(Vector3(q[0], q[1] + q[3] * 0.8, q[2]), q[3] * 0.65, 0.0, q[3] * 1.2, moss.lightened(0.12), Vector3.ZERO, 6)
	k.limb(5, 3.4, 0.6)
	k.box(Vector3(0, 3.6, 0.95), Vector3(0.8, 0.7, 0.7), stone.lightened(0.08), Vector3.ZERO, Vector2(0.85, 0.85))
	k.box(Vector3(0, 3.65, 1.31), Vector3(0.52, 0.12, 0.06), eye)
	for s in [1, -1]:
		k.limb(1 if s > 0 else 2, 1.5)
		k.box(Vector3(0.6 * s, 0.75, 0), Vector3(0.65, 1.5, 0.75), stone, Vector3.ZERO, Vector2(0.8, 0.8))
		k.limb(3 if s > 0 else 4, 3.2)
		k.ball(Vector3(1.55 * s, 3.2, 0), Vector3(0.6, 0.55, 0.6), moss, Vector3.ZERO, 4, 8)
		k.box(Vector3(1.75 * s, 2.35, 0.1), Vector3(0.55, 1.3, 0.6), stone, Vector3(-6, 0, 5 * s))
		k.box(Vector3(1.85 * s, 1.4, 0.25), Vector3(0.95, 0.85, 0.95), stone.darkened(0.15), Vector3(-6, 0, 5 * s))
		k.box(Vector3(1.85 * s, 1.4, 0.74), Vector3(0.5, 0.12, 0.05), eye)


## 長袍術者：霜頁司書（書本環繞）與星骸賢者（星環環繞）
static func _robed(k: MeshKit, robe: Color, pale: Color, glow: Color, kind: int) -> void:
	k.cyl(Vector3(0, 1.3, 0), 1.0, 0.45, 2.3, robe, Vector3.ZERO, 12)
	k.cyl(Vector3(0, 0.2, 0), 1.06, 0.98, 0.14, pale, Vector3.ZERO, 12)
	k.box(Vector3(0, 1.4, 0.66), Vector3(0.3, 2.0, 0.06), pale, Vector3(-13, 0, 0), Vector2(0.6, 1))
	for i in 4:
		k.box(Vector3(0, 0.7 + i * 0.42, 0.88 - i * 0.1), Vector3(0.12, 0.12, 0.05), glow, Vector3(-13, 0, 45))
	k.ball(Vector3(0, 2.5, 0), Vector3(0.75, 0.32, 0.5), robe.darkened(0.25), Vector3.ZERO, 4, 10)
	if kind == 0:
		for i in 6:
			var a := TAU * i / 6
			var p := Vector3(sin(a) * 1.55, 2.1 + 0.3 * sin(a * 2.0), cos(a) * 1.55)
			k.box(p, Vector3(0.42, 0.55, 0.12), Color("7a3a34") if i % 2 else Color("3b4f86"), Vector3(12, rad_to_deg(a), 8))
			k.box(p, Vector3(0.36, 0.49, 0.14), pale, Vector3(12, rad_to_deg(a), 8))
	else:
		k.ring(Vector3(0, 2.2, 0), 1.7, 0.09, Color("d8b869"), Vector3(78, 0, 0), 22)
		k.ring(Vector3(0, 2.2, 0), 1.4, 0.06, glow, Vector3(60, 40, 0), 20)
		for i in 5:
			var a := TAU * i / 5
			k.ball(Vector3(sin(a) * 1.7, 2.2 + 0.35 * cos(a), cos(a) * 1.7), Vector3.ONE * (0.12 + 0.05 * (i % 3)), glow, Vector3.ZERO, 4, 7)
	k.limb(5, 2.7)
	k.ball(Vector3(0, 3.0, 0.03), Vector3(0.36, 0.42, 0.36), pale if kind == 0 else Color("151026"), Vector3.ZERO, 6, 10)
	k.box(Vector3(-0.13, 3.02, 0.36), Vector3(0.12, 0.08, 0.06), glow, Vector3(0, 0, -12))
	k.box(Vector3(0.13, 3.02, 0.36), Vector3(0.12, 0.08, 0.06), glow, Vector3(0, 0, 12))
	if kind == 0:
		for i in 7:
			var a := PI * (i / 6.0) - PI / 2.0
			k.cyl(Vector3(sin(a) * 0.36, 3.5 + 0.12 * cos(a), -0.05), 0.09, 0.0, 0.5 + 0.35 * cos(a), glow, Vector3(0, 0, -rad_to_deg(a) * 0.6), 5)
	else:
		k.cyl(Vector3(0, 3.3, -0.08), 0.5, 0.1, 0.85, robe.darkened(0.2), Vector3(-10, 0, 0), 10)
		k.ring(Vector3(0, 3.35, -0.45), 0.7, 0.07, Color("d8b869"), Vector3.ZERO, 18)
	for s in [1, -1]:
		k.limb(3 if s > 0 else 4, 2.45)
		k.cyl(Vector3(0.8 * s, 2.0, 0.2), 0.3, 0.16, 1.05, robe, Vector3(-28, 0, 14 * s), 8)
		k.ball(Vector3(0.9 * s, 1.5, 0.5), Vector3(0.15, 0.17, 0.15), pale, Vector3.ZERO, 4, 7)
	k.cyl(Vector3(-0.9, 1.9, 0.6), 0.05, 0.05, 3.4, Color("bfae86"), Vector3.ZERO, 6)
	k.cyl(Vector3(-0.9, 3.75, 0.6), 0.0, 0.26, 0.4, glow, Vector3.ZERO, 6)
	k.cyl(Vector3(-0.9, 4.2, 0.6), 0.26, 0.0, 0.55, glow, Vector3.ZERO, 6)


static func _flower(k: MeshKit) -> void:
	var stem := Color("3f6a3c")
	var petal := Color("c43a6a")
	var glow := _glow(Color("ffd25a"))
	k.cyl(Vector3(0, 0.45, 0), 1.35, 0.6, 0.9, stem.darkened(0.3), Vector3.ZERO, 9)
	k.cyl(Vector3(0, 1.7, 0), 0.5, 0.36, 1.9, stem, Vector3.ZERO, 9)
	for i in 8:
		var a := TAU * i / 8
		k.cyl(Vector3(sin(a) * 1.3, 0.55, cos(a) * 1.3), 0.17, 0.0, 1.3, stem.darkened(0.2), Vector3(rad_to_deg(cos(a)) * 0.8, 0, -rad_to_deg(sin(a)) * 0.8), 5)
	k.box(Vector3(0, 2.3, 0.1), Vector3(0.75, 0.8, 0.5), stem.lightened(0.15), Vector3.ZERO, Vector2(1.2, 1.1))
	k.ball(Vector3(0, 2.35, 0.38), Vector3(0.18, 0.18, 0.1), glow, Vector3.ZERO, 4, 7)
	k.limb(5, 2.8)
	for ring_i in 2:
		for i in 8:
			var a := TAU * (i + ring_i * 0.5) / 8
			var r := 0.75 - ring_i * 0.22
			k.ball(Vector3(sin(a) * r, 3.3 + cos(a) * r, -0.05 + ring_i * 0.12), Vector3(0.26, 0.5, 0.09), petal if ring_i == 0 else petal.lightened(0.25), Vector3(0, 0, -rad_to_deg(a)), 4, 7)
	k.ball(Vector3(0, 3.3, 0.15), Vector3(0.42, 0.42, 0.28), Color("4a2436"), Vector3.ZERO, 5, 10)
	k.box(Vector3(-0.15, 3.36, 0.4), Vector3(0.15, 0.1, 0.06), glow, Vector3(0, 0, -20))
	k.box(Vector3(0.15, 3.36, 0.4), Vector3(0.15, 0.1, 0.06), glow, Vector3(0, 0, 20))
	k.box(Vector3(0, 3.12, 0.4), Vector3(0.3, 0.05, 0.06), glow)
	for s in [1, -1]:
		k.limb(3 if s > 0 else 4, 2.6)
		k.cyl(Vector3(0.85 * s, 2.35, 0.1), 0.14, 0.17, 1.0, stem, Vector3(-10, 0, 62 * s), 6)
		k.cyl(Vector3(1.35 * s, 1.75, 0.4), 0.1, 0.15, 1.1, stem, Vector3(-30, 0, 8 * s), 6)
		for i in 3:
			k.cyl(Vector3(1.4 * s, 1.95 - i * 0.3, 0.3 + i * 0.13), 0.08, 0.0, 0.34, petal, Vector3(0, 0, -80 * s), 4)
		k.cyl(Vector3(1.42 * s, 1.0, 0.8), 0.0, 0.2, 0.9, petal, Vector3(-30, 0, 0), 5)


static func _moonwolf(k: MeshKit) -> void:
	var fur := Color("3a2f3d")
	var mane := Color("8c2036")
	var glow := _glow(Color("ff4a5a"))
	k.ball(Vector3(0, 1.75, 0.1), Vector3(0.8, 0.85, 1.35), fur, Vector3(-6, 0, 0), 7, 10)
	k.ball(Vector3(0, 2.05, 0.75), Vector3(0.95, 0.95, 0.75), mane, Vector3.ZERO, 5, 9)
	for i in 6:
		k.cyl(Vector3(0, 2.75 - i * 0.07, 0.6 - i * 0.34), 0.2, 0.0, 0.8, mane, Vector3(-42, 0, 0), 5)
	k.cyl(Vector3(0, 2.0, -1.75), 0.32, 0.0, 1.7, fur, Vector3(-60, 0, 0), 7)
	k.ring(Vector3(0, 2.7, -0.55), 0.85, 0.1, glow, Vector3(0, 90, 20), 14, 230.0)
	k.limb(5, 2.2, 1.0)
	k.ball(Vector3(0, 2.6, 1.55), Vector3(0.58, 0.54, 0.6), fur, Vector3.ZERO, 6, 9)
	k.box(Vector3(0, 2.4, 2.2), Vector3(0.5, 0.36, 0.8), fur, Vector3(8, 0, 0), Vector2(0.75, 0.85))
	k.box(Vector3(0, 2.14, 2.12), Vector3(0.4, 0.12, 0.7), Color("d9cfc4"), Vector3(12, 0, 0))
	for s in [1, -1]:
		k.cyl(Vector3(0.36 * s, 3.2, 1.35), 0.2, 0.0, 0.7, fur, Vector3(-12, 0, -14 * s), 5)
		k.box(Vector3(0.3 * s, 2.72, 1.98), Vector3(0.2, 0.1, 0.12), glow, Vector3(0, 0, 18 * s))
		k.cyl(Vector3(0.17 * s, 2.1, 2.5), 0.0, 0.06, 0.28, Color("f4ead8"), Vector3.ZERO, 4)
	for q in [[1, 0.5, 0.85], [2, -0.5, 0.85], [2, 0.5, -0.8], [1, -0.5, -0.8]]:
		k.limb(q[0], 1.5, q[2])
		k.cyl(Vector3(q[1], 0.8, q[2]), 0.17, 0.32, 1.6, fur, Vector3.ZERO, 7)
		k.box(Vector3(q[1], 0.12, q[2] + 0.12), Vector3(0.42, 0.24, 0.6), mane.darkened(0.4))
