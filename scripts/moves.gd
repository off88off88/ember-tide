class_name Moves
extends RefCounted
## 三職業招式表。
## ev: [時間比例, 種類, 參數]；dmg 為攻擊力倍率；can 為可接下一招的時間比例。

const BLUE := Color(0.35, 0.7, 1.0)
const GOLD := Color(1.0, 0.75, 0.3)
const FIRE := Color(1.0, 0.42, 0.12)
const ICE := Color(0.45, 0.85, 1.0)
const VOLT := Color(0.7, 0.6, 1.0)
const WIND := Color(0.4, 1.0, 0.6)

const INFO := {
	"knight": {"name": "雷昂", "title": "霜誓騎士", "desc": "劍盾近戰。範圍大、耐打，最好上手。", "col": Color("5fb0ff"),
		"hp": 1.25, "atk": 1.0, "spd": 6.6, "aim": 5.0,
		"s1": "破陣衝鋒", "s2": "誓約戰吼", "ult": "霜誓・千軍斬", "stars": [4, 5, 3, 2]},
	"mage": {"name": "賽勒斯", "title": "星燼法師", "desc": "遠程範圍魔法。火力最高，但身板薄。", "col": Color("a98bff"),
		"hp": 0.85, "atk": 1.15, "spd": 6.2, "aim": 13.0,
		"s1": "凍星環", "s2": "連鎖雷", "ult": "群星墜落", "stars": [5, 2, 5, 3]},
	"elf": {"name": "伊爾文", "title": "風葉遊俠", "desc": "高速弓手。邊跑邊打，連射貫穿整排敵人。", "col": Color("6fe39a"),
		"hp": 0.95, "atk": 1.0, "spd": 7.5, "aim": 14.0,
		"s1": "迴風步", "s2": "藤縛陣", "ult": "翠嵐箭雨", "stars": [4, 3, 4, 5]},
}

const M := {
	"knight": {
		"l1": {"anim": "l1", "dur": 0.42, "can": 0.6, "go": 1.3, "ev": [[0.3, "arc", {"r": 3.5, "a": 75, "dmg": 0.9, "kb": 4.0, "tilt": 8}]]},
		"l2": {"anim": "l2", "dur": 0.4, "can": 0.6, "go": 1.3, "ev": [[0.28, "arc", {"r": 3.5, "a": 75, "dmg": 0.95, "kb": 4.0, "tilt": -10, "rev": true}]]},
		"l3": {"anim": "l3", "dur": 0.46, "can": 0.62, "go": 1.6, "ev": [[0.36, "arc", {"r": 3.9, "a": 50, "dmg": 1.15, "kb": 5.0, "vert": true}]]},
		"l4": {"anim": "l4", "dur": 0.58, "can": 0.7, "go": 1.6, "ev": [[0.25, "arc", {"r": 3.7, "a": 180, "dmg": 1.0, "kb": 6.0}], [0.5, "arc", {"r": 3.9, "a": 180, "dmg": 1.0, "kb": 7.0, "up": 5.0}]]},
		"l5": {"anim": "l5", "dur": 0.8, "can": 0.78, "go": 2.4, "ev": [[0.5, "quake", {"r": 5.2, "f": 1.8, "dmg": 2.4, "kb": 9.0, "up": 8.0, "col": BLUE}]]},
		"h0": {"anim": "bash", "dur": 0.5, "can": 0.68, "go": 3.0, "ev": [[0.38, "line", {"len": 4.2, "w": 1.5, "dmg": 1.6, "kb": 13.0, "up": 3.0}]]},
		"h1": {"anim": "up", "dur": 0.55, "can": 0.66, "go": 1.6, "ev": [[0.34, "arc", {"r": 4.2, "a": 80, "dmg": 1.7, "kb": 2.5, "up": 12.0, "vert": true, "rise": true}]]},
		"h2": {"anim": "l4", "dur": 0.62, "can": 0.74, "go": 0.6, "ev": [[0.2, "arc", {"r": 4.8, "a": 180, "dmg": 1.2, "kb": 5.0}], [0.45, "arc", {"r": 5.2, "a": 180, "dmg": 1.7, "kb": 11.0, "up": 6.0, "tilt": 5}]]},
		"h3": {"anim": "l1", "dur": 0.56, "can": 0.7, "go": 0.8, "ev": [[0.34, "wave", {"n": 3, "spread": 22, "dmg": 1.7, "kb": 8.0, "up": 4.0}], [0.3, "arc", {"r": 4.4, "a": 90, "dmg": 1.2, "kb": 5.0}]]},
		"h4": {"anim": "l5", "dur": 0.85, "can": 0.8, "go": 3.0, "ev": [[0.5, "quake", {"r": 7.0, "f": 1.5, "dmg": 3.4, "kb": 11.0, "up": 11.0, "col": GOLD}]]},
		"s1": {"anim": "dashatk", "dur": 0.62, "can": 0.9, "go": 12.0, "inv": true, "cd": 7.0, "ev": [[0.02, "sfx", "dash"], [0.05, "ram", {}], [0.2, "ram", {}], [0.35, "ram", {}], [0.5, "ram", {}], [0.65, "ram", {}], [0.8, "quake", {"r": 4.2, "f": 1.5, "dmg": 2.2, "kb": 12.0, "up": 9.0, "col": BLUE}]]},
		"s2": {"anim": "cry", "dur": 0.75, "can": 0.85, "go": 0.0, "inv": true, "cd": 14.0, "ev": [[0.42, "cry", {}]]},
		"ult": {"anim": "ult", "dur": 3.0, "can": 1.0, "go": 0.0, "inv": true, "ev": [[0.18, "spin", {"n": 11, "every": 0.045}], [0.83, "quake", {"r": 13.0, "f": 0.0, "dmg": 9.0, "kb": 16.0, "up": 15.0, "col": BLUE, "big": true}]]},
	},
	"mage": {
		"l1": {"anim": "l1", "dur": 0.42, "can": 0.62, "go": 0.3, "ev": [[0.3, "proj", {"kind": "fire", "n": 1, "dmg": 1.1, "spd": 19.0, "boom": 2.3}]]},
		"l2": {"anim": "l2", "dur": 0.42, "can": 0.62, "go": 0.3, "ev": [[0.3, "proj", {"kind": "fire", "n": 2, "spread": 14, "dmg": 0.8, "spd": 19.0, "boom": 2.1}]]},
		"l3": {"anim": "l3", "dur": 0.5, "can": 0.64, "go": 0.4, "ev": [[0.36, "proj", {"kind": "fire", "n": 3, "spread": 16, "dmg": 0.8, "spd": 19.0, "boom": 2.1}]]},
		"l4": {"anim": "l4", "dur": 0.58, "can": 0.7, "go": 0.4, "ev": [[0.35, "nova", {"r": 4.6, "dmg": 1.3, "kb": 8.0, "up": 4.0, "col": VOLT}]]},
		"l5": {"anim": "l3", "dur": 0.75, "can": 0.78, "go": 0.0, "ev": [[0.4, "proj", {"kind": "orb", "n": 1, "dmg": 2.6, "spd": 14.0, "boom": 4.6, "up": 9.0}]]},
		"h0": {"anim": "l2", "dur": 0.6, "can": 0.72, "go": 0.0, "ev": [[0.28, "cone", {"r": 6.0, "a": 38, "dmg": 0.8}], [0.42, "cone", {"r": 6.5, "a": 38, "dmg": 0.8}], [0.56, "cone", {"r": 7.0, "a": 38, "dmg": 1.0, "up": 3.0}]]},
		"h1": {"anim": "slam", "dur": 0.62, "can": 0.7, "go": 0.0, "ev": [[0.42, "pillars", {"n": 1, "dist": 3.0, "r": 3.0, "dmg": 1.9, "up": 13.0, "col": VOLT}]]},
		"h2": {"anim": "slam", "dur": 0.66, "can": 0.74, "go": 0.0, "ev": [[0.42, "pillars", {"n": 7, "ring": 4.6, "r": 1.9, "dmg": 1.6, "up": 8.0, "col": FIRE, "burn": true}]]},
		"h3": {"anim": "cast", "dur": 0.7, "can": 0.76, "go": 0.0, "ev": [[0.32, "chain", {"n": 9, "dmg": 1.8}]]},
		"h4": {"anim": "cast", "dur": 0.85, "can": 0.8, "go": 0.0, "ev": [[0.34, "meteor", {"n": 1, "r": 6.0, "dmg": 4.4, "dist": 5.5}]]},
		"s1": {"anim": "slam", "dur": 0.6, "can": 0.8, "go": 0.0, "inv": true, "cd": 8.0, "ev": [[0.42, "frost", {"r": 7.5, "dmg": 1.8, "freeze": 2.8}]]},
		"s2": {"anim": "cast", "dur": 0.7, "can": 0.8, "go": 0.0, "cd": 9.0, "ev": [[0.3, "chain", {"n": 14, "dmg": 2.4}], [0.55, "chain", {"n": 14, "dmg": 2.0}]]},
		"ult": {"anim": "ult", "dur": 3.4, "can": 1.0, "go": 0.0, "inv": true, "ev": [[0.16, "meteors", {"n": 16, "every": 0.036, "dmg": 2.6, "r": 4.0}], [0.86, "quake", {"r": 14.0, "f": 0.0, "dmg": 8.0, "kb": 14.0, "up": 15.0, "col": VOLT, "big": true}]]},
	},
	"elf": {
		"l1": {"anim": "l1", "dur": 0.34, "can": 0.6, "go": 0.4, "ev": [[0.3, "proj", {"kind": "arrow", "n": 3, "spread": 9, "dmg": 0.62, "spd": 30.0, "pierce": 3}]]},
		"l2": {"anim": "l2", "dur": 0.32, "can": 0.6, "go": 0.4, "ev": [[0.3, "proj", {"kind": "arrow", "n": 3, "spread": 9, "dmg": 0.62, "spd": 30.0, "pierce": 3}]]},
		"l3": {"anim": "l1", "dur": 0.34, "can": 0.6, "go": 0.5, "ev": [[0.3, "proj", {"kind": "arrow", "n": 5, "spread": 10, "dmg": 0.6, "spd": 30.0, "pierce": 3}]]},
		"l4": {"anim": "kick", "dur": 0.48, "can": 0.68, "go": 1.6, "ev": [[0.4, "arc", {"r": 3.9, "a": 100, "dmg": 1.3, "kb": 9.0, "up": 5.0, "vert": true, "rise": true}]]},
		"l5": {"anim": "spin", "dur": 0.62, "can": 0.76, "go": 0.0, "ev": [[0.3, "proj", {"kind": "arrow", "n": 18, "spread": 20, "dmg": 0.9, "spd": 26.0, "pierce": 4, "up": 5.0}]]},
		"h0": {"anim": "l1", "dur": 0.52, "can": 0.7, "go": -0.6, "ev": [[0.32, "proj", {"kind": "bolt", "n": 1, "dmg": 2.4, "spd": 38.0, "pierce": 99, "up": 3.0}]]},
		"h1": {"anim": "kick", "dur": 0.55, "can": 0.68, "go": 1.6, "ev": [[0.4, "arc", {"r": 4.4, "a": 120, "dmg": 1.6, "kb": 2.0, "up": 13.0, "vert": true, "rise": true}], [0.42, "storm", {"r": 2.6, "life": 1.6, "dmg": 0.45, "f": 2.6}]]},
		"h2": {"anim": "sky", "dur": 0.6, "can": 0.72, "go": 0.0, "ev": [[0.44, "rain", {"r": 3.8, "life": 1.3, "dmg": 0.6, "f": 6.0}]]},
		"h3": {"anim": "spin", "dur": 0.66, "can": 0.76, "go": 0.0, "ev": [[0.2, "proj", {"kind": "arrow", "n": 16, "spread": 22.5, "dmg": 1.0, "spd": 26.0, "pierce": 5, "up": 4.0}], [0.5, "proj", {"kind": "arrow", "n": 16, "spread": 22.5, "dmg": 1.0, "spd": 26.0, "pierce": 5, "up": 4.0}]]},
		"h4": {"anim": "l2", "dur": 0.72, "can": 0.78, "go": -1.0, "ev": [[0.32, "proj", {"kind": "bolt", "n": 7, "spread": 9, "dmg": 1.9, "spd": 36.0, "pierce": 99, "up": 5.0}]]},
		"s1": {"anim": "back", "dur": 0.6, "can": 0.8, "go": -7.0, "inv": true, "cd": 5.5, "ev": [[0.02, "sfx", "dash"], [0.05, "storm", {"r": 3.6, "life": 2.6, "dmg": 0.7, "f": 0.0}], [0.5, "proj", {"kind": "bolt", "n": 5, "spread": 10, "dmg": 1.6, "spd": 36.0, "pierce": 99, "up": 4.0}]]},
		"s2": {"anim": "sky", "dur": 0.6, "can": 0.8, "go": 0.0, "cd": 11.0, "ev": [[0.42, "vines", {"r": 6.5, "dmg": 2.0, "freeze": 2.6}]]},
		"ult": {"anim": "ult", "dur": 3.2, "can": 1.0, "go": 0.0, "inv": true, "ev": [[0.14, "volley", {"n": 12, "every": 0.045}], [0.72, "rain", {"r": 13.0, "life": 2.4, "dmg": 1.5, "f": 0.0, "big": true}], [0.86, "quake", {"r": 12.0, "f": 0.0, "dmg": 5.0, "kb": 13.0, "up": 14.0, "col": WIND, "big": true}]]},
	},
}
