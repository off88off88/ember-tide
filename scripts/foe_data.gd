class_name FoeData
extends RefCounted
## 敵人的數值與造型（皆為原創設計）。

enum { IMP, BONE, HOUND, CULT, SLING, BOAR, BOMB, GUARD, GUARD_BARE, BAT, PRIEST, MOLE, BRUTE, CAPTAIN, SEAL, WARLORD, COLOSSUS, BELL, FROST, SMITH, THORN, MOON, STORM, ASTRAL, KING }

## hp, atk, 速度, 半徑, 攻擊距離, 蓄力秒數, 經驗
## ai：melee 近戰、pounce 跳撲、orb 法球、lob 拋投、charge 衝撞、bomb 自爆、dive 俯衝、priest 補血召喚、mole 鑽地
## near：會保持的最近距離；few：一群最多幾隻；tip：第一次遇到時的提示
const T := {
	IMP: {"ai": "melee", "name": "燼灰小鬼", "hp": 105.0, "atk": 13.0, "spd": 3.3, "rad": 0.5, "rng": 1.6, "wind": 0.6, "xp": 2, "h": 1.2},
	BONE: {"ai": "melee", "name": "鏽骨兵", "hp": 185.0, "atk": 19.0, "spd": 2.7, "rad": 0.55, "rng": 2.2, "wind": 0.7, "xp": 3, "h": 1.8},
	HOUND: {"ai": "pounce", "few": 5, "tip": "會跳起來撲人，看到腳下紅圈就走開", "name": "霧棘犬", "hp": 128.0, "atk": 16.0, "spd": 5.6, "rad": 0.6, "rng": 6.5, "wind": 0.5, "xp": 3, "h": 1.1},
	CULT: {"ai": "orb", "near": 6.0, "few": 3, "tip": "遠遠丟法球，每三次會在你腳下點火", "name": "熄燈教徒", "hp": 140.0, "atk": 20.0, "spd": 2.4, "rad": 0.5, "rng": 11.0, "wind": 1.0, "xp": 4, "h": 1.8},
	SLING: {"ai": "lob", "near": 7.0, "few": 3, "tip": "躲在後面丟火罐，先衝過去解決", "name": "投燼手", "hp": 120.0, "atk": 18.0, "spd": 2.8, "rad": 0.5, "rng": 12.0, "wind": 0.8, "xp": 4, "h": 1.5},
	BOAR: {"ai": "charge", "near": 5.0, "few": 2, "tip": "沿紅線直衝，閃開後趁牠喘氣反擊；引牠撞柱子會昏倒", "name": "鐵鬃獸", "hp": 300.0, "atk": 24.0, "spd": 3.6, "rad": 0.8, "rng": 10.0, "wind": 0.95, "xp": 6, "h": 1.5},
	BOMB: {"ai": "bomb", "few": 3, "tip": "靠近就會自爆，引到怪堆裡能炸倒一片", "name": "爆燼殼", "hp": 90.0, "atk": 28.0, "spd": 4.2, "rad": 0.5, "rng": 2.0, "wind": 1.05, "xp": 4, "h": 1.1},
	GUARD: {"ai": "melee", "few": 3, "tip": "正面會擋招，用 K 重擊破盾，或繞到背後", "name": "塔盾兵", "hp": 230.0, "atk": 21.0, "spd": 2.2, "rad": 0.65, "rng": 2.2, "wind": 0.75, "xp": 6, "h": 1.9},
	GUARD_BARE: {"ai": "melee", "name": "塔盾兵", "hp": 230.0, "atk": 21.0, "spd": 3.0, "rad": 0.6, "rng": 2.2, "wind": 0.65, "xp": 6, "h": 1.9},
	BAT: {"ai": "dive", "near": 4.5, "few": 4, "tip": "飛在半空，用 U 或跳起來攻擊可以擊落", "name": "燼翼蝠", "hp": 100.0, "atk": 17.0, "spd": 4.6, "rad": 0.5, "rng": 9.0, "wind": 0.75, "xp": 4, "h": 1.0},
	PRIEST: {"ai": "priest", "near": 9.0, "few": 1, "tip": "會替同伴補血、召喚小鬼，優先解決", "name": "燭祭司", "hp": 210.0, "atk": 10.0, "spd": 2.6, "rad": 0.5, "rng": 13.0, "wind": 1.3, "xp": 10, "h": 1.9},
	MOLE: {"ai": "mole", "few": 3, "tip": "會鑽到你腳下再冒出來；用 U 可以把牠挖出來", "name": "鑽岩蟲", "hp": 190.0, "atk": 22.0, "spd": 2.4, "rad": 0.6, "rng": 2.0, "wind": 0.7, "xp": 6, "h": 1.3},
	BRUTE: {"ai": "melee", "few": 1, "tip": "會往前捶出一排地裂，繞到側面打", "name": "石殼巨怪", "hp": 760.0, "atk": 38.0, "spd": 2.0, "rad": 1.1, "rng": 3.0, "wind": 1.0, "xp": 18, "h": 2.9},
	CAPTAIN: {"ai": "melee", "name": "據點隊長", "hp": 1500.0, "atk": 34.0, "spd": 3.4, "rad": 0.9, "rng": 3.2, "wind": 0.75, "xp": 45, "h": 2.6},
	SEAL: {"ai": "melee", "name": "燼潮封印", "hp": 800.0, "atk": 0.0, "spd": 0.0, "rad": 1.0, "rng": 1.0, "wind": 1.0, "xp": 30, "h": 3.0},
	WARLORD: {"ai": "melee", "name": "裂角督軍・葛洛姆", "hp": 4420.0, "atk": 24.0, "spd": 3.2, "rad": 1.4, "rng": 4.0, "wind": 0.8, "xp": 200, "h": 4.0},
	COLOSSUS: {"ai": "melee", "name": "苔背巨像・奧倫", "hp": 5780.0, "atk": 28.0, "spd": 2.4, "rad": 1.9, "rng": 4.6, "wind": 1.0, "xp": 220, "h": 5.2},
	BELL: {"ai": "melee", "name": "沉鐘守墓者・摩恩", "hp": 5100.0, "atk": 27.0, "spd": 2.8, "rad": 1.4, "rng": 4.2, "wind": 0.85, "xp": 240, "h": 4.2},
	FROST: {"ai": "melee", "name": "霜頁司書・伊瑟", "hp": 4590.0, "atk": 26.0, "spd": 3.0, "rad": 1.2, "rng": 5.0, "wind": 0.8, "xp": 260, "h": 4.0},
	SMITH: {"ai": "melee", "name": "熔爐匠首・布拉格", "hp": 5950.0, "atk": 31.0, "spd": 3.0, "rad": 1.6, "rng": 4.2, "wind": 0.85, "xp": 280, "h": 4.6},
	THORN: {"ai": "melee", "name": "棘冠花主・薇洛", "hp": 5440.0, "atk": 28.0, "spd": 1.6, "rad": 1.7, "rng": 5.0, "wind": 0.8, "xp": 300, "h": 4.6},
	MOON: {"ai": "melee", "name": "赤月獵王・沃德", "hp": 5100.0, "atk": 29.0, "spd": 5.6, "rad": 1.7, "rng": 4.2, "wind": 0.6, "xp": 320, "h": 3.6},
	STORM: {"ai": "melee", "name": "雷翼騎士・卡斯圖", "hp": 5610.0, "atk": 30.0, "spd": 4.4, "rad": 1.4, "rng": 4.4, "wind": 0.65, "xp": 340, "h": 4.2},
	ASTRAL: {"ai": "melee", "name": "星骸賢者・諾克斯", "hp": 5610.0, "atk": 30.0, "spd": 3.0, "rad": 1.4, "rng": 5.0, "wind": 0.75, "xp": 360, "h": 4.4},
	KING: {"ai": "melee", "name": "燼冠之王・瓦爾薩", "hp": 8840.0, "atk": 34.0, "spd": 4.0, "rad": 1.5, "rng": 4.6, "wind": 0.65, "xp": 600, "h": 4.8},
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
		SLING:
			var cloak := Color("6a5a3a")
			var skin := Color("6b5a66")
			var ember := _glow(Color("ff8a2a"))
			k.cyl(Vector3(0, 0.62, 0), 0.34, 0.2, 0.8, cloak, Vector3.ZERO, 7)
			k.ball(Vector3(0, 1.0, -0.02), Vector3(0.3, 0.14, 0.22), cloak.darkened(0.2), Vector3.ZERO, 3, 7)
			# 背上一簍火罐
			k.cyl(Vector3(0, 0.85, -0.32), 0.2, 0.26, 0.5, Color("7a5030"), Vector3(-8, 0, 0), 8)
			for q in [[-0.1, -0.3], [0.1, -0.36], [0.0, -0.22]]:
				k.ball(Vector3(q[0], 1.14, q[1]), Vector3(0.1, 0.1, 0.1), Color("8a4a2c"), Vector3.ZERO, 3, 6)
				k.cyl(Vector3(q[0], 1.26, q[1]), 0.05, 0.0, 0.14, ember, Vector3.ZERO, 4)
			k.limb(5, 1.08)
			k.ball(Vector3(0, 1.24, 0.04), Vector3(0.2, 0.2, 0.19), skin, Vector3.ZERO, 4, 7)
			k.cyl(Vector3(0, 1.4, 0), 0.36, 0.06, 0.22, cloak.darkened(0.3), Vector3(8, 0, 0), 9)
			for s in [-1, 1]:
				k.box(Vector3(0.08 * s, 1.25, 0.21), Vector3(0.07, 0.045, 0.04), ember)
			_legs(k, 0.12, 0.34, 0.07, Color("3b303c"))
			k.limb(3, 0.98)
			k.cyl(Vector3(0.3, 0.8, 0.06), 0.06, 0.08, 0.42, cloak, Vector3(-16, 0, 12), 5)
			k.limb(4, 0.98)
			k.cyl(Vector3(-0.3, 0.8, 0.06), 0.06, 0.08, 0.42, cloak, Vector3(-16, 0, -12), 5)
			k.ball(Vector3(-0.35, 0.58, 0.2), Vector3(0.14, 0.14, 0.14), Color("8a4a2c"), Vector3.ZERO, 4, 7)
			k.cyl(Vector3(-0.35, 0.76, 0.2), 0.07, 0.0, 0.18, ember, Vector3.ZERO, 5)
		BOAR:
			var hide := Color("5a4338")
			var plate := Color("7d7a80")
			k.ball(Vector3(0, 0.85, -0.05), Vector3(0.48, 0.5, 0.8), hide, Vector3.ZERO, 6, 9)
			for i in 5:
				k.box(Vector3(0, 1.28 - absf(i - 1.5) * 0.05, 0.42 - i * 0.24), Vector3(0.42, 0.16, 0.2), plate, Vector3(-26, 0, 0), Vector2(0.5, 1))
			k.cyl(Vector3(0, 0.95, -0.9), 0.05, 0.0, 0.4, hide, Vector3(-70, 0, 0), 4)
			k.limb(5, 0.9, 0.55)
			k.ball(Vector3(0, 0.85, 0.75), Vector3(0.36, 0.36, 0.36), hide, Vector3.ZERO, 5, 8)
			k.box(Vector3(0, 1.0, 0.85), Vector3(0.5, 0.34, 0.36), plate, Vector3(24, 0, 0), Vector2(0.7, 0.8))
			k.box(Vector3(0, 0.72, 1.12), Vector3(0.3, 0.24, 0.24), hide.lightened(0.15))
			for s in [-1, 1]:
				k.cyl(Vector3(0.24 * s, 0.68, 1.16), 0.07, 0.05, 0.24, Color("e6dcc0"), Vector3(74, 0, 20 * s), 5)
				k.cyl(Vector3(0.29 * s, 0.8, 1.32), 0.05, 0.0, 0.3, Color("e6dcc0"), Vector3(16, 0, -6 * s), 5)
				k.box(Vector3(0.2 * s, 0.93, 1.07), Vector3(0.1, 0.05, 0.05), _glow(Color("ff5a2a")), Vector3(0, 0, 16 * s))
			for q in [[1, 0.28, 0.42], [2, -0.28, 0.42], [2, 0.28, -0.45], [1, -0.28, -0.45]]:
				k.limb(q[0], 0.6, q[2])
				k.cyl(Vector3(q[1], 0.28, q[2]), 0.09, 0.14, 0.56, hide.darkened(0.25), Vector3.ZERO, 6)
		BOMB:
			var shell := Color("4a3a38")
			var hot := _glow(Color("ff6a1e"))
			k.ball(Vector3(0, 0.62, 0), Vector3(0.4, 0.42, 0.4), hot, Vector3.ZERO, 5, 8)
			for i in 6:
				var ta := TAU * i / 6.0
				k.box(Vector3(sin(ta) * 0.34, 0.64, cos(ta) * 0.34), Vector3(0.27, 0.5, 0.14), shell, Vector3(0, rad_to_deg(ta), 0), Vector2(0.7, 0.7))
			k.cyl(Vector3(0, 1.06, 0), 0.2, 0.1, 0.12, shell, Vector3.ZERO, 7)
			k.cyl(Vector3(0.03, 1.2, 0), 0.03, 0.02, 0.2, Color("c9b48a"), Vector3(0, 0, -16), 4)
			k.ball(Vector3(0.07, 1.33, 0), Vector3(0.07, 0.09, 0.07), _glow(Color("ffd25a")), Vector3.ZERO, 3, 5)
			for s in [-1, 1]:
				k.box(Vector3(0.12 * s, 0.72, 0.42), Vector3(0.1, 0.12, 0.05), _glow(Color("ffe9a0")), Vector3(0, 0, 20 * s))
			_legs(k, 0.18, 0.28, 0.08, shell)
		GUARD, GUARD_BARE:
			var iron := Color("5b6472")
			var cloth := Color("6a3a34")
			k.cyl(Vector3(0, 0.78, 0), 0.34, 0.24, 0.46, cloth, Vector3.ZERO, 8)
			k.box(Vector3(0, 1.15, 0), Vector3(0.5, 0.5, 0.32), iron, Vector3.ZERO, Vector2(1.25, 1.1))
			for s in [-1, 1]:
				k.ball(Vector3(0.4 * s, 1.36, 0), Vector3(0.2, 0.17, 0.2), iron.darkened(0.15), Vector3.ZERO, 4, 7)
			k.limb(5, 1.42)
			k.cyl(Vector3(0, 1.62, 0), 0.2, 0.22, 0.36, iron, Vector3.ZERO, 8)
			k.cyl(Vector3(0, 1.84, 0), 0.24, 0.05, 0.12, iron.darkened(0.2), Vector3.ZERO, 8)
			k.box(Vector3(0, 1.63, 0.2), Vector3(0.28, 0.05, 0.05), _glow(Color("ffb04a")))
			_legs(k, 0.15, 0.7, 0.09, iron.darkened(0.2))
			k.limb(4, 1.3)
			k.cyl(Vector3(-0.42, 1.0, 0.05), 0.07, 0.08, 0.5, cloth, Vector3(-14, 0, -8), 6)
			k.cyl(Vector3(-0.44, 0.8, 0.42), 0.03, 0.03, 0.8, Color("4b3626"), Vector3(90, 0, 0), 5)
			k.box(Vector3(-0.44, 0.8, 0.86), Vector3(0.2, 0.24, 0.24), Color("8f8c98"))
			k.limb(3, 1.3)
			k.cyl(Vector3(0.42, 1.02, 0.12), 0.07, 0.08, 0.5, cloth, Vector3(-30, 0, 8), 6)
			if t == GUARD:
				k.limb(0)
				k.box(Vector3(0.08, 0.95, 0.52), Vector3(1.0, 1.55, 0.1), Color("7f8796"), Vector3.ZERO, Vector2(0.86, 1))
				k.box(Vector3(0.08, 0.95, 0.58), Vector3(0.14, 1.45, 0.05), Color("d3a04a"))
				k.box(Vector3(0.08, 1.05, 0.58), Vector3(0.86, 0.13, 0.05), Color("d3a04a"))
				k.ball(Vector3(0.08, 1.05, 0.6), Vector3(0.16, 0.16, 0.1), Color("d3a04a"), Vector3.ZERO, 4, 8)
		BAT:
			var fur := Color("4a2c36")
			var skin2 := Color("a8401e")
			k.ball(Vector3(0, 0.5, 0), Vector3(0.24, 0.3, 0.24), fur, Vector3.ZERO, 5, 8)
			k.limb(5, 0.62)
			k.ball(Vector3(0, 0.82, 0.08), Vector3(0.21, 0.19, 0.2), fur.lightened(0.08), Vector3.ZERO, 4, 7)
			for s in [-1, 1]:
				k.cyl(Vector3(0.13 * s, 1.05, 0.04), 0.09, 0.0, 0.3, fur, Vector3(0, 0, -16 * s), 4)
				k.box(Vector3(0.08 * s, 0.85, 0.26), Vector3(0.08, 0.06, 0.04), _glow(Color("ffd25a")), Vector3(0, 0, 18 * s))
				k.cyl(Vector3(0.05 * s, 0.68, 0.25), 0.0, 0.025, 0.1, Color("f0e6d0"), Vector3.ZERO, 4)
			for s in [1, -1]:
				k.limb(6 if s > 0 else 7, 0.6)
				k.cyl(Vector3(0.55 * s, 0.68, -0.02), 0.035, 0.02, 0.75, fur, Vector3(0, 0, -86 * s), 4)
				k.box(Vector3(0.45 * s, 0.6, -0.18), Vector3(0.5, 0.03, 0.42), skin2, Vector3(6, 0, 0), Vector2(1, 1))
				k.box(Vector3(0.85 * s, 0.62, -0.12), Vector3(0.34, 0.03, 0.28), Color("ff7a2a", 0.4), Vector3(6, 24 * s, 0))
		PRIEST:
			var robe2 := Color("4a3b56")
			var wax := Color("d8b77a")
			var flame := _glow(Color("3fd067"))
			k.cyl(Vector3(0, 0.62, 0), 0.46, 0.2, 1.24, robe2, Vector3.ZERO, 9)
			k.cyl(Vector3(0, 0.05, 0), 0.48, 0.46, 0.1, Color("5a8a5a"), Vector3.ZERO, 9)
			k.box(Vector3(0, 0.75, 0.32), Vector3(0.16, 0.95, 0.04), Color("5a8a5a"), Vector3(-12, 0, 0), Vector2(0.7, 1))
			k.ball(Vector3(0, 1.24, 0), Vector3(0.36, 0.14, 0.24), Color("5a8a5a"), Vector3.ZERO, 3, 8)
			k.limb(5, 1.3)
			# 頭是一根融化的蠟燭
			k.cyl(Vector3(0, 1.31, 0), 0.3, 0.36, 0.06, Color("b48a4a"), Vector3.ZERO, 10)
			k.cyl(Vector3(0, 1.5, 0), 0.22, 0.2, 0.36, wax, Vector3.ZERO, 9)
			for i in 5:
				var t2 := TAU * i / 5.0
				k.ball(Vector3(sin(t2) * 0.19, 1.5 - 0.06 * (i % 3), cos(t2) * 0.19), Vector3(0.05, 0.13, 0.05), wax.darkened(0.06), Vector3.ZERO, 3, 5)
			k.ball(Vector3(0, 1.78, 0), Vector3(0.12, 0.15, 0.12), flame, Vector3.ZERO, 4, 6)
			k.cyl(Vector3(0.04, 1.97, 0), 0.07, 0.0, 0.2, flame, Vector3(0, 0, -18), 5)
			for s in [-1, 1]:
				k.box(Vector3(0.07 * s, 1.5, 0.2), Vector3(0.05, 0.09, 0.04), Color("2a2420"))
			k.limb(3, 1.2)
			k.cyl(Vector3(0.36, 1.0, 0.12), 0.12, 0.07, 0.5, robe2, Vector3(-35, 0, 14), 6)
			k.limb(4, 1.2)
			k.cyl(Vector3(-0.36, 1.0, 0.12), 0.12, 0.07, 0.5, robe2, Vector3(-35, 0, -14), 6)
			k.cyl(Vector3(-0.42, 0.95, 0.32), 0.03, 0.03, 1.9, Color("b48a4a"), Vector3.ZERO, 5)
			for q in [-0.16, 0.0, 0.16]:
				k.cyl(Vector3(-0.42 + q, 1.98 + (0.1 if q == 0.0 else 0.0), 0.32), 0.05, 0.04, 0.2, wax, Vector3.ZERO, 6)
				k.cyl(Vector3(-0.42 + q, 2.14 + (0.1 if q == 0.0 else 0.0), 0.32), 0.04, 0.0, 0.14, flame, Vector3.ZERO, 4)
		MOLE:
			var chitin := Color("6a5a78")
			var pale := Color("b9a98e")
			for i in 5:
				k.ball(Vector3(0, 0.42 + i * 0.06, -0.55 + i * 0.25), Vector3(0.24 + i * 0.045, 0.24 + i * 0.045, 0.2), chitin if i % 2 else chitin.darkened(0.2), Vector3.ZERO, 4, 8)
			k.limb(5, 0.65, 0.4)
			k.ball(Vector3(0, 0.72, 0.62), Vector3(0.38, 0.36, 0.3), chitin.lightened(0.1), Vector3.ZERO, 5, 8)
			k.cyl(Vector3(0, 0.72, 0.98), 0.22, 0.0, 0.5, pale, Vector3(90, 0, 0), 6)
			for i in 4:
				var t3 := TAU * i / 4.0 + PI / 4.0
				k.cyl(Vector3(sin(t3) * 0.27, 0.72 + cos(t3) * 0.27, 0.86), 0.07, 0.0, 0.34, pale, Vector3(90 - 20 * cos(t3), 0, -20 * sin(t3)), 4)
			for s in [-1, 1]:
				k.box(Vector3(0.24 * s, 0.94, 0.74), Vector3(0.09, 0.07, 0.07), _glow(Color("c79bff")))
			for s in [1, -1]:
				k.limb(3 if s > 0 else 4, 0.55, 0.3)
				k.box(Vector3(0.42 * s, 0.4, 0.42), Vector3(0.16, 0.12, 0.42), pale, Vector3(24, 12 * s, 0), Vector2(0.6, 1))
				k.limb(1 if s > 0 else 2, 0.35, -0.2)
				k.cyl(Vector3(0.3 * s, 0.18, -0.2), 0.04, 0.07, 0.36, chitin.darkened(0.3), Vector3(0, 0, 14 * s), 4)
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
