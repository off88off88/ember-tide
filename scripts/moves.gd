class_name Moves
extends RefCounted
## 三職業招式表。
## 四個攻擊鍵 J K U I 依「上一鍵、這一鍵」接出不同招式，第四鍵是收尾，特定順序則是奧義。
## 傷害由分工決定，表內的 dmg 只代表同一招各段之間的比例：
##   J 快攻：打前方少數敵人、集氣最快　　K 重擊：傷害高，按住可蓄力三段
##   U 控制：打上天、累積破防　　　　　　I 範圍：每下輕，但掃一大片
## 每招：[動作, 秒數, 位移, 事件, 名稱]；事件：[時間比例, 種類, 參數]，dmg 為攻擊力倍率。

const BLUE := Color(0.35, 0.7, 1.0)
const GOLD := Color(1.0, 0.75, 0.3)
const FIRE := Color(1.0, 0.42, 0.12)
const ICE := Color(0.45, 0.85, 1.0)
const VOLT := Color(0.7, 0.6, 1.0)
const WIND := Color(0.4, 1.0, 0.6)

const INFO := {
	"knight": {"name": "雷昂", "title": "霜誓騎士", "desc": "劍盾近戰。範圍大、耐打，最好上手。", "col": Color("5fb0ff"),
		"hp": 1.25, "atk": 1.0, "spd": 6.6, "aim": 5.0,
		"ult": "霜誓・千軍斬", "stars": [4, 5, 3, 2]},
	"mage": {"name": "賽勒斯", "title": "星燼法師", "desc": "遠程範圍魔法。火力最高，但身板薄。", "col": Color("a98bff"),
		"hp": 0.85, "atk": 1.15, "spd": 6.2, "aim": 13.0,
		"ult": "群星墜落", "stars": [5, 2, 5, 3]},
	"elf": {"name": "伊爾文", "title": "風葉遊俠", "desc": "高速弓手。邊跑邊打，連射貫穿整排敵人。", "col": Color("6fe39a"),
		"hp": 0.95, "atk": 1.0, "spd": 7.5, "aim": 14.0,
		"ult": "翠嵐箭雨", "stars": [4, 3, 4, 5]},
}

const KEYS := ["J", "K", "U", "I"]
## 六組奧義的按法，三職業共用，效果各不相同
const SECRET := ["JKUI", "IUKJ", "JJKK", "KKJJ", "UUII", "JUJU"]
const RAW := {
	"knight": {
		"J": ["l1", 0.4, 1.3, [[0.3, "arc", {"r": 3.5, "a": 75, "dmg": 0.9, "kb": 3.0, "tilt": 8}]], "橫斬"],
		"K": ["l3", 0.56, 1.8, [[0.36, "arc", {"r": 3.9, "a": 55, "dmg": 1.7, "kb": 7.0, "vert": true}]], "劈擊"],
		"U": ["up", 0.52, 1.2, [[0.3, "leap", 8.5], [0.34, "arc", {"r": 4.0, "a": 80, "dmg": 1.1, "kb": 1.5, "up": 12.0, "vert": true, "rise": true}]], "挑空斬"],
		"I": ["thrust", 0.48, 0.8, [[0.34, "wave", {"n": 1, "dmg": 1.3, "kb": 5.0, "up": 2.0}]], "霜氣刃"],
		"JJ": ["l2", 0.38, 1.3, [[0.28, "arc", {"r": 3.6, "a": 80, "dmg": 1.0, "kb": 3.0, "tilt": -10, "rev": true}]], "迴斬"],
		"JJJ": ["l4", 0.52, 1.6, [[0.25, "arc", {"r": 3.7, "a": 180, "dmg": 0.8, "kb": 2.0}], [0.5, "arc", {"r": 3.9, "a": 180, "dmg": 1.0, "kb": 5.0}]], "旋身斬"],
		"KJ": ["cross", 0.5, 1.4, [[0.22, "arc", {"r": 3.6, "a": 70, "dmg": 0.9, "kb": 2.0, "tilt": 38}], [0.48, "arc", {"r": 3.6, "a": 70, "dmg": 1.1, "kb": 4.0, "tilt": -38, "rev": true}]], "十字追斬"],
		"UJ": ["l1", 0.42, 2.2, [[0.24, "arc", {"r": 4.0, "a": 100, "dmg": 1.1, "kb": 3.0, "up": 5.0, "tilt": 24}], [0.5, "arc", {"r": 4.0, "a": 100, "dmg": 0.9, "kb": 3.0, "up": 5.0, "tilt": -24, "rev": true}]], "燕返"],
		"IJ": ["l2", 0.46, 1.0, [[0.28, "arc", {"r": 4.3, "a": 90, "dmg": 1.0, "kb": 3.0, "col": ICE}], [0.4, "wave", {"n": 2, "spread": 24, "dmg": 0.8, "kb": 3.0, "up": 1.0}]], "霜刃雙飛"],
		"JK": ["bash", 0.5, 3.0, [[0.38, "line", {"len": 4.2, "w": 1.5, "dmg": 1.8, "kb": 13.0, "up": 3.0}]], "盾擊"],
		"KK": ["l5", 0.72, 2.2, [[0.5, "quake", {"r": 4.8, "f": 1.8, "dmg": 2.2, "kb": 7.0, "up": 6.0, "col": GOLD}]], "破甲重劈"],
		"UK": ["l5", 0.66, 2.8, [[0.5, "quake", {"r": 4.4, "f": 2.2, "dmg": 2.4, "kb": 10.0, "up": 2.0, "col": BLUE}]], "落鎚斬"],
		"IK": ["bash", 0.56, 2.2, [[0.38, "frost", {"r": 4.2, "dmg": 1.7, "freeze": 1.4, "f": 2.0}]], "霜盾震擊"],
		"JU": ["up", 0.5, 1.6, [[0.34, "arc", {"r": 4.3, "a": 90, "dmg": 1.5, "kb": 2.0, "up": 13.0, "vert": true, "rise": true}]], "昇龍斬"],
		"KU": ["l4", 0.58, 1.0, [[0.24, "arc", {"r": 4.4, "a": 180, "dmg": 1.0, "kb": 2.0, "up": 7.0}], [0.5, "arc", {"r": 4.8, "a": 180, "dmg": 1.3, "kb": 3.0, "up": 11.0, "tilt": 8}]], "旋風挑"],
		"UU": ["roundkick", 0.5, 1.4, [[0.2, "leap", 7.5], [0.32, "arc", {"r": 3.8, "a": 180, "dmg": 1.3, "kb": 2.0, "up": 10.0}]], "騰空迴踢"],
		"IU": ["up", 0.6, 0.6, [[0.36, "pillars", {"n": 3, "line": 2.2, "r": 1.7, "dmg": 1.3, "up": 11.0, "col": ICE}]], "霜柱連突"],
		"JI": ["l1", 0.52, 0.8, [[0.32, "wave", {"n": 3, "spread": 20, "dmg": 1.1, "kb": 5.0, "up": 2.0}]], "三連劍氣"],
		"KI": ["l5", 0.7, 1.6, [[0.5, "frost", {"r": 5.2, "dmg": 2.0, "freeze": 1.2, "f": 1.4}]], "震地霜紋"],
		"UI": ["l4", 0.6, 0.0, [[0.4, "wave", {"n": 8, "spread": 45, "dmg": 1.1, "kb": 5.0, "up": 3.0}]], "八方霜刃"],
		"II": ["thrust", 0.5, 1.0, [[0.24, "wave", {"n": 1, "dmg": 1.2, "kb": 4.0, "up": 1.0}], [0.5, "wave", {"n": 2, "spread": 12, "dmg": 1.1, "kb": 5.0, "up": 2.0}]], "霜突連刺"],
		"4J": ["l4", 0.95, 1.5, [[0.12, "spin", {"n": 5, "every": 0.13, "r": 4.2, "dmg": 0.95}], [0.82, "arc", {"r": 5.0, "a": 180, "dmg": 1.8, "kb": 11.0, "up": 7.0}]], "連斬風暴"],
		"4K": ["l5", 0.85, 3.0, [[0.5, "quake", {"r": 7.0, "f": 1.5, "dmg": 3.6, "kb": 11.0, "up": 11.0, "col": GOLD}]], "崩山"],
		"4U": ["up", 0.8, 1.0, [[0.32, "pillars", {"n": 6, "ring": 3.4, "r": 2.2, "dmg": 1.6, "up": 14.0, "col": BLUE}], [0.34, "leap", 11.0]], "天衝"],
		"4I": ["cry", 0.8, 0.0, [[0.42, "frost", {"r": 7.4, "dmg": 3.0, "freeze": 2.4}]], "霜華綻放"],
		"JKUI": ["l4", 1.2, 0.0, [[0.1, "spin", {"n": 7, "every": 0.09, "r": 5.0, "dmg": 0.9}], [0.8, "frost", {"r": 8.5, "dmg": 3.6, "freeze": 2.6}]], "四式・霜誓輪"],
		"IUKJ": ["l1", 1.0, 1.0, [[0.2, "wave", {"n": 5, "spread": 16, "dmg": 1.4, "kb": 4.0, "up": 4.0}], [0.45, "wave", {"n": 5, "spread": 16, "dmg": 1.4, "kb": 4.0, "up": 4.0}], [0.7, "wave", {"n": 9, "spread": 12, "dmg": 1.6, "kb": 9.0, "up": 6.0}]], "逆式・裂空"],
		"JJKK": ["dashatk", 0.75, 12.0, [[0.02, "sfx", "dash"], [0.05, "ram", {}], [0.2, "ram", {}], [0.35, "ram", {}], [0.5, "ram", {}], [0.65, "ram", {}], [0.8, "quake", {"r": 5.5, "f": 1.5, "dmg": 3.4, "kb": 13.0, "up": 9.0, "col": BLUE}]], "破陣衝鋒"],
		"KKJJ": ["cry", 0.85, 0.0, [[0.42, "cry", {}]], "誓約戰吼"],
		"UUII": ["up", 0.95, 0.4, [[0.3, "pillars", {"n": 5, "line": 2.3, "r": 2.4, "dmg": 2.0, "up": 14.0, "col": ICE}], [0.6, "pillars", {"n": 8, "ring": 5.0, "r": 2.2, "dmg": 1.8, "up": 12.0, "col": ICE}]], "冰龍昇"],
		"JUJU": ["cross", 0.95, 4.0, [[0.15, "arc", {"r": 4.6, "a": 100, "dmg": 1.3, "kb": 1.0, "up": 8.0, "tilt": 40}], [0.35, "arc", {"r": 4.6, "a": 100, "dmg": 1.3, "kb": 1.0, "up": 8.0, "tilt": -40, "rev": true}], [0.55, "arc", {"r": 5.0, "a": 180, "dmg": 1.5, "kb": 2.0, "up": 9.0}], [0.78, "quake", {"r": 5.5, "f": 1.0, "dmg": 2.0, "kb": 10.0, "up": 12.0, "col": BLUE}]], "燕返三疊"],
		"RJ": ["l1", 0.5, 5.0, [[0.24, "arc", {"r": 4.2, "a": 110, "dmg": 1.6, "kb": 8.0, "up": 3.0}]], "疾風斬"],
		"RK": ["dashatk", 0.55, 8.0, [[0.05, "ram", {}], [0.3, "ram", {}], [0.6, "line", {"len": 4.8, "w": 1.8, "dmg": 2.2, "kb": 15.0, "up": 5.0}]], "奔馳盾撞"],
		"RU": ["slide", 0.55, 7.0, [[0.12, "line", {"len": 3.0, "w": 1.5, "dmg": 0.9, "kb": 2.0, "up": 8.0}], [0.45, "arc", {"r": 4.2, "a": 100, "dmg": 1.3, "kb": 3.0, "up": 12.0, "vert": true, "rise": true}]], "滑鏟挑擊"],
		"RI": ["thrust", 0.6, 7.0, [[0.15, "frost", {"r": 3.0, "dmg": 0.9, "freeze": 1.0}], [0.4, "frost", {"r": 3.0, "dmg": 0.9, "freeze": 1.0}], [0.7, "frost", {"r": 4.0, "dmg": 1.5, "freeze": 1.5, "f": 1.0}]], "踏霜疾刺"],
		"AJ": ["l1", 0.32, 1.6, [[0.05, "hop", 3.6], [0.3, "arc", {"r": 3.9, "a": 100, "dmg": 1.0, "kb": 1.0, "up": 4.5, "tilt": 20}]], "空中連斬"],
		"AK": ["dive", 0.9, 1.5, [[0.0, "dive", {"r": 5.4, "dmg": 2.8, "kb": 10.0, "up": 9.0, "col": GOLD}]], "隕落斬"],
		"AU": ["l4", 0.5, 0.6, [[0.05, "hop", 7.5], [0.2, "arc", {"r": 4.2, "a": 180, "dmg": 0.8, "kb": 0.5, "up": 7.5}], [0.55, "arc", {"r": 4.2, "a": 180, "dmg": 0.9, "kb": 0.5, "up": 8.5}]], "迴旋昇"],
		"AI": ["l2", 0.5, 0.0, [[0.05, "hop", 4.0], [0.3, "wave", {"n": 5, "spread": 18, "dmg": 1.2, "kb": 5.0, "up": 2.0}]], "空降霜刃"],
		"ult": ["ult", 3.0, 0.0, [[0.18, "spin", {"n": 11, "every": 0.135, "r": 0.0, "dmg": 1.4}], [0.83, "quake", {"r": 13.0, "f": 0.0, "dmg": 11.0, "kb": 16.0, "up": 15.0, "col": BLUE, "big": true}]], "霜誓・千軍斬"],
	},
	"mage": {
		"J": ["l1", 0.38, 0.3, [[0.3, "proj", {"kind": "fire", "n": 1, "dmg": 1.0, "spd": 19.0, "boom": 2.2}]], "火彈"],
		"K": ["slam", 0.58, 0.0, [[0.42, "pillars", {"n": 1, "dist": 3.2, "r": 2.7, "dmg": 1.7, "up": 4.0, "col": FIRE}]], "爆破"],
		"U": ["l3", 0.52, 0.0, [[0.28, "leap", 8.0], [0.36, "pillars", {"n": 1, "dist": 2.2, "r": 2.8, "dmg": 1.1, "up": 12.0, "col": VOLT}]], "雷昇"],
		"I": ["l2", 0.46, 0.2, [[0.3, "proj", {"kind": "ice", "n": 3, "spread": 10, "dmg": 0.75, "spd": 24.0, "pierce": 3, "freeze": 0.6}]], "冰錐"],
		"JJ": ["l2", 0.38, 0.3, [[0.3, "proj", {"kind": "fire", "n": 2, "spread": 14, "dmg": 0.75, "spd": 19.0, "boom": 2.1}]], "雙火彈"],
		"JJJ": ["l3", 0.46, 0.4, [[0.36, "proj", {"kind": "fire", "n": 4, "spread": 13, "dmg": 0.7, "spd": 19.0, "boom": 2.1}]], "火彈散射"],
		"KJ": ["l1", 0.52, 0.3, [[0.24, "cone", {"r": 6.0, "a": 38, "dmg": 0.8}], [0.5, "cone", {"r": 6.6, "a": 38, "dmg": 0.9, "up": 2.0}]], "龍焰"],
		"UJ": ["l3", 0.48, 0.2, [[0.3, "proj", {"kind": "orb", "n": 1, "dmg": 1.8, "spd": 16.0, "boom": 3.4, "up": 5.0}]], "雷火球"],
		"IJ": ["l4", 0.52, 0.0, [[0.32, "nova", {"r": 4.8, "dmg": 1.5, "kb": 7.0, "up": 3.0, "col": FIRE}]], "蒸氣爆"],
		"JK": ["slam", 0.62, 0.0, [[0.42, "pillars", {"n": 3, "line": 2.5, "r": 2.1, "dmg": 1.4, "up": 5.0, "col": FIRE, "burn": true}]], "火龍柱"],
		"KK": ["cast", 0.72, 0.0, [[0.34, "meteor", {"n": 1, "r": 4.8, "dmg": 2.8, "dist": 5.0}]], "隕石"],
		"UK": ["cast", 0.62, 0.0, [[0.32, "chain", {"n": 8, "dmg": 1.7}]], "落雷鏈"],
		"IK": ["slam", 0.62, 0.0, [[0.42, "frost", {"r": 5.4, "dmg": 1.7, "freeze": 1.4, "f": 1.5}]], "碎冰震"],
		"JU": ["l4", 0.56, 0.0, [[0.24, "leap", 7.0], [0.35, "nova", {"r": 4.6, "dmg": 1.4, "kb": 2.0, "up": 12.0, "col": VOLT}]], "雷環昇"],
		"KU": ["cast", 0.6, 0.0, [[0.36, "pillars", {"n": 5, "ring": 3.8, "r": 1.9, "dmg": 1.3, "up": 11.0, "col": VOLT}]], "五雷陣"],
		"UU": ["l2", 0.52, 0.0, [[0.3, "storm", {"r": 3.2, "life": 1.6, "dmg": 0.5, "f": 4.0, "col": VOLT}]], "雷旋"],
		"IU": ["slam", 0.6, 0.0, [[0.4, "pillars", {"n": 4, "line": 2.2, "r": 1.8, "dmg": 1.2, "up": 10.0, "col": ICE}]], "冰牙突"],
		"JI": ["l2", 0.5, 0.2, [[0.3, "proj", {"kind": "ice", "n": 7, "spread": 9, "dmg": 0.7, "spd": 24.0, "pierce": 3, "freeze": 0.7}]], "冰扇"],
		"KI": ["slam", 0.64, 0.0, [[0.42, "frost", {"r": 6.0, "dmg": 1.8, "freeze": 1.6}]], "霜爆"],
		"UI": ["cast", 0.62, 0.0, [[0.34, "rain", {"r": 4.0, "life": 1.4, "dmg": 0.55, "f": 5.0, "col": ICE}]], "雹雨"],
		"II": ["l4", 0.52, 0.0, [[0.3, "proj", {"kind": "ice", "n": 14, "spread": 25.7, "dmg": 0.8, "spd": 22.0, "pierce": 3, "freeze": 0.7}]], "冰晶環"],
		"4J": ["l3", 0.85, 0.0, [[0.2, "proj", {"kind": "fire", "n": 5, "spread": 14, "dmg": 0.9, "spd": 20.0, "boom": 2.2}], [0.45, "proj", {"kind": "fire", "n": 5, "spread": 14, "dmg": 0.9, "spd": 20.0, "boom": 2.2}], [0.7, "proj", {"kind": "orb", "n": 1, "dmg": 2.6, "spd": 15.0, "boom": 4.6, "up": 9.0}]], "炎彈亂舞"],
		"4K": ["cast", 0.85, 0.0, [[0.3, "meteor", {"n": 1, "r": 6.4, "dmg": 4.6, "dist": 5.5}]], "大隕石"],
		"4U": ["cast", 0.85, 0.0, [[0.28, "chain", {"n": 12, "dmg": 1.3}], [0.55, "chain", {"n": 12, "dmg": 1.3}]], "連鎖雷"],
		"4I": ["slam", 0.75, 0.0, [[0.42, "frost", {"r": 8.0, "dmg": 3.0, "freeze": 2.8}]], "凍星環"],
		"JKUI": ["cast", 1.3, 0.0, [[0.2, "pillars", {"n": 7, "ring": 5.0, "r": 2.1, "dmg": 1.8, "up": 8.0, "col": FIRE, "burn": true}], [0.45, "chain", {"n": 14, "dmg": 2.2}], [0.75, "frost", {"r": 9.0, "dmg": 3.2, "freeze": 2.8}]], "四元素輪轉"],
		"IUKJ": ["cast", 1.2, 0.0, [[0.25, "meteor", {"n": 1, "r": 5.0, "dmg": 3.0, "dist": 5.0}], [0.45, "meteor", {"n": 1, "r": 5.0, "dmg": 3.0, "dist": 7.5}], [0.65, "meteor", {"n": 1, "r": 6.0, "dmg": 3.4, "dist": 4.0}]], "三星連墜"],
		"JJKK": ["l1", 1.2, 0.0, [[0.12, "cone", {"r": 7.5, "a": 46, "dmg": 0.9}], [0.28, "cone", {"r": 8.0, "a": 46, "dmg": 0.9}], [0.44, "cone", {"r": 8.5, "a": 46, "dmg": 0.9}], [0.6, "cone", {"r": 9.0, "a": 46, "dmg": 1.0}], [0.78, "quake", {"r": 6.5, "f": 4.0, "dmg": 2.6, "kb": 11.0, "up": 10.0, "col": FIRE}]], "煉獄吐息"],
		"KKJJ": ["cry", 0.9, 0.0, [[0.42, "cry", {}]], "星燼共鳴"],
		"UUII": ["cast", 1.0, 0.0, [[0.3, "rain", {"r": 7.0, "life": 2.4, "dmg": 0.95, "f": 3.0, "col": ICE}], [0.6, "frost", {"r": 7.0, "dmg": 1.6, "freeze": 2.0, "f": 3.0}]], "永凍雹暴"],
		"JUJU": ["l4", 1.0, 0.0, [[0.2, "storm", {"r": 4.0, "life": 2.6, "dmg": 0.75, "f": 4.5, "col": FIRE}], [0.45, "storm", {"r": 4.0, "life": 2.6, "dmg": 0.75, "f": -4.0, "col": VOLT}]], "炎雷雙旋"],
		"RJ": ["l1", 0.48, 4.0, [[0.24, "proj", {"kind": "fire", "n": 3, "spread": 22, "dmg": 0.6, "spd": 24.0, "boom": 2.4}]], "疾走火彈"],
		"RK": ["slam", 0.6, 5.0, [[0.42, "quake", {"r": 5.0, "f": 1.5, "dmg": 2.2, "kb": 10.0, "up": 7.0, "col": FIRE}]], "爆炎踏"],
		"RU": ["slide", 0.55, 9.0, [[0.05, "sfx", "thunder"], [0.1, "ram", {"col": VOLT}], [0.3, "ram", {"col": VOLT}], [0.5, "ram", {"col": VOLT}], [0.7, "ram", {"col": VOLT}]], "雷光步"],
		"RI": ["slide", 0.6, 7.0, [[0.15, "frost", {"r": 3.2, "dmg": 0.9, "freeze": 1.2}], [0.4, "frost", {"r": 3.2, "dmg": 0.9, "freeze": 1.2}], [0.7, "frost", {"r": 4.2, "dmg": 1.3, "freeze": 1.5}]], "冰徑滑行"],
		"AJ": ["l1", 0.34, 0.0, [[0.05, "hop", 3.8], [0.3, "proj", {"kind": "fire", "n": 2, "spread": 14, "dmg": 0.95, "spd": 20.0, "boom": 2.4, "up": 4.5, "down": true}]], "空中火雨"],
		"AK": ["dive", 0.9, 1.0, [[0.0, "dive", {"r": 6.0, "dmg": 2.7, "kb": 9.0, "up": 9.0, "col": FIRE}]], "墜星擊"],
		"AU": ["cast", 0.55, 0.0, [[0.05, "hop", 7.0], [0.35, "chain", {"n": 7, "dmg": 1.3}]], "天雷"],
		"AI": ["l3", 0.55, 0.0, [[0.05, "hop", 5.0], [0.35, "rain", {"r": 3.8, "life": 1.0, "dmg": 0.6, "f": 2.5, "col": ICE}]], "空降冰雹"],
		"ult": ["ult", 3.4, 0.0, [[0.16, "meteors", {"n": 16, "every": 0.122, "dmg": 3.2, "r": 4.0}], [0.86, "quake", {"r": 14.0, "f": 0.0, "dmg": 10.0, "kb": 14.0, "up": 15.0, "col": VOLT, "big": true}]], "群星墜落"],
	},
	"elf": {
		"J": ["l1", 0.32, 0.4, [[0.3, "proj", {"kind": "arrow", "n": 3, "spread": 8, "dmg": 0.55, "spd": 30.0, "pierce": 3}]], "三連箭"],
		"K": ["l2", 0.5, -0.5, [[0.32, "proj", {"kind": "bolt", "n": 1, "dmg": 2.0, "spd": 38.0, "pierce": 99, "up": 1.5}]], "貫穿箭"],
		"U": ["kick", 0.5, 1.6, [[0.3, "leap", 9.0], [0.38, "arc", {"r": 3.9, "a": 110, "dmg": 1.1, "kb": 1.5, "up": 12.0, "vert": true, "rise": true}]], "風踢"],
		"I": ["sky", 0.5, 0.0, [[0.42, "vines", {"r": 3.2, "dmg": 1.1, "freeze": 1.0, "f": 4.0}]], "纏藤"],
		"JJ": ["l2", 0.32, 0.4, [[0.3, "proj", {"kind": "arrow", "n": 4, "spread": 8, "dmg": 0.55, "spd": 30.0, "pierce": 3}]], "疾射"],
		"JJJ": ["l1", 0.34, 0.5, [[0.22, "proj", {"kind": "arrow", "n": 3, "spread": 8, "dmg": 0.55, "spd": 30.0, "pierce": 3}], [0.5, "proj", {"kind": "arrow", "n": 5, "spread": 9, "dmg": 0.55, "spd": 30.0, "pierce": 3}]], "雙重疾射"],
		"KJ": ["l1", 0.44, 0.3, [[0.28, "proj", {"kind": "arrow", "n": 9, "spread": 8, "dmg": 0.6, "spd": 28.0, "pierce": 3, "up": 2.0}]], "扇葉箭"],
		"UJ": ["roundkick", 0.46, 2.0, [[0.32, "arc", {"r": 4.0, "a": 180, "dmg": 1.5, "kb": 7.0, "up": 4.0}]], "旋風踢"],
		"IJ": ["l2", 0.46, 0.0, [[0.28, "proj", {"kind": "arrow", "n": 5, "spread": 5, "dmg": 0.6, "spd": 28.0, "pierce": 3, "boom": 2.0}]], "爆種箭"],
		"JK": ["l2", 0.52, -0.6, [[0.3, "proj", {"kind": "bolt", "n": 3, "spread": 9, "dmg": 1.3, "spd": 36.0, "pierce": 99, "up": 2.0}]], "三叉貫穿"],
		"KK": ["l1", 0.62, -1.2, [[0.28, "proj", {"kind": "bolt", "n": 1, "dmg": 1.8, "spd": 40.0, "pierce": 99, "up": 1.0}], [0.55, "proj", {"kind": "bolt", "n": 1, "dmg": 2.2, "spd": 40.0, "pierce": 99, "up": 4.0}]], "雙貫"],
		"UK": ["dive2", 0.55, 2.0, [[0.46, "quake", {"r": 4.2, "f": 1.5, "dmg": 2.0, "kb": 9.0, "up": 5.0, "col": WIND}]], "鷹落踏"],
		"IK": ["l2", 0.56, 0.0, [[0.32, "pillars", {"n": 4, "line": 2.3, "r": 1.7, "dmg": 1.2, "up": 6.0, "col": Color(0.3, 0.9, 0.35)}]], "荊棘突"],
		"JU": ["kick", 0.5, 1.8, [[0.34, "arc", {"r": 4.3, "a": 120, "dmg": 1.4, "kb": 2.0, "up": 13.0, "vert": true, "rise": true}], [0.4, "storm", {"r": 2.4, "life": 1.0, "dmg": 0.4, "f": 2.6}]], "昇風踢"],
		"KU": ["spin", 0.54, 0.0, [[0.32, "nova", {"r": 4.8, "dmg": 1.4, "kb": 2.0, "up": 11.0, "col": WIND}]], "風壓環"],
		"UU": ["roundkick", 0.48, 1.6, [[0.2, "leap", 7.5], [0.3, "arc", {"r": 3.9, "a": 180, "dmg": 1.3, "kb": 1.0, "up": 10.5}]], "凌空旋腿"],
		"IU": ["sky", 0.56, 0.0, [[0.4, "storm", {"r": 3.6, "life": 1.8, "dmg": 0.5, "f": 4.0}]], "落葉旋風"],
		"JI": ["sky", 0.54, 0.0, [[0.42, "rain", {"r": 3.6, "life": 1.2, "dmg": 0.55, "f": 6.0}]], "箭雨"],
		"KI": ["sky", 0.58, 0.0, [[0.42, "vines", {"r": 5.0, "dmg": 1.6, "freeze": 1.5, "f": 4.0}]], "藤縛陣"],
		"UI": ["spin", 0.56, 0.0, [[0.3, "proj", {"kind": "arrow", "n": 16, "spread": 22.5, "dmg": 0.75, "spd": 26.0, "pierce": 4, "up": 2.0}]], "環葉箭"],
		"II": ["cast2", 0.56, 0.0, [[0.36, "pillars", {"n": 6, "ring": 3.2, "r": 1.8, "dmg": 1.2, "up": 7.0, "col": Color(0.3, 0.9, 0.35)}]], "荊棘環"],
		"4J": ["l1", 0.8, 0.0, [[0.12, "volley", {"n": 5, "every": 0.1, "fan": 7, "gap": 8.0, "dmg": 0.55}]], "千葉連射"],
		"4K": ["l2", 0.75, -1.4, [[0.34, "proj", {"kind": "bolt", "n": 7, "spread": 8, "dmg": 1.8, "spd": 36.0, "pierce": 99, "up": 6.0}]], "七曜貫穿"],
		"4U": ["kick", 0.75, 1.0, [[0.28, "leap", 11.0], [0.34, "nova", {"r": 5.6, "dmg": 2.0, "kb": 2.0, "up": 14.0, "col": WIND}], [0.4, "storm", {"r": 4.4, "life": 2.0, "dmg": 0.7, "f": 0.0}]], "龍捲昇"],
		"4I": ["sky", 0.75, 0.0, [[0.42, "vines", {"r": 7.4, "dmg": 2.8, "freeze": 2.6, "f": 3.0}]], "古樹之縛"],
		"JKUI": ["spin", 1.2, 0.0, [[0.15, "volley", {"n": 6, "every": 0.09, "fan": 8, "gap": 45.0, "dmg": 0.85}], [0.7, "vines", {"r": 8.5, "dmg": 3.0, "freeze": 2.6, "f": 0.0}]], "四季輪舞"],
		"IUKJ": ["sky", 1.0, 0.0, [[0.4, "rain", {"r": 6.5, "life": 2.4, "dmg": 1.0, "f": 5.0}], [0.7, "rain", {"r": 6.5, "life": 1.6, "dmg": 0.9, "f": 0.0}]], "翠雨連降"],
		"JJKK": ["back", 0.9, -7.0, [[0.02, "sfx", "dash"], [0.05, "storm", {"r": 3.6, "life": 2.4, "dmg": 0.5, "f": 0.0}], [0.5, "proj", {"kind": "bolt", "n": 5, "spread": 9, "dmg": 2.0, "spd": 36.0, "pierce": 99, "up": 5.0}]], "迴風步"],
		"KKJJ": ["cry", 0.85, 0.0, [[0.42, "cry", {}]], "森語祝福"],
		"UUII": ["cast2", 1.0, 0.0, [[0.25, "pillars", {"n": 6, "ring": 3.0, "r": 2.0, "dmg": 1.5, "up": 9.0, "col": Color(0.3, 0.9, 0.35)}], [0.5, "pillars", {"n": 10, "ring": 6.0, "r": 2.2, "dmg": 1.7, "up": 12.0, "col": Color(0.3, 0.9, 0.35)}]], "荊棘花園"],
		"JUJU": ["roundkick", 1.0, 4.0, [[0.15, "arc", {"r": 4.2, "a": 180, "dmg": 1.3, "kb": 1.0, "up": 7.0}], [0.4, "arc", {"r": 4.4, "a": 180, "dmg": 1.4, "kb": 1.0, "up": 8.0}], [0.7, "nova", {"r": 6.0, "dmg": 2.6, "kb": 11.0, "up": 9.0, "col": WIND}]], "風葉三踢"],
		"RJ": ["l1", 0.4, 4.0, [[0.2, "proj", {"kind": "arrow", "n": 7, "spread": 6, "dmg": 0.6, "spd": 32.0, "pierce": 4}]], "奔射"],
		"RK": ["l2", 0.5, 5.0, [[0.3, "proj", {"kind": "bolt", "n": 2, "spread": 6, "dmg": 1.7, "spd": 40.0, "pierce": 99, "up": 4.0}]], "疾馳貫穿"],
		"RU": ["slide", 0.55, 9.0, [[0.05, "sfx", "wind"], [0.1, "ram", {"col": WIND}], [0.35, "ram", {"col": WIND}], [0.6, "arc", {"r": 4.2, "a": 120, "dmg": 1.3, "kb": 3.0, "up": 12.0, "vert": true, "rise": true}]], "滑風挑腿"],
		"RI": ["back", 0.6, 4.0, [[0.2, "storm", {"r": 3.4, "life": 1.8, "dmg": 0.6, "f": 1.0}]], "殘風"],
		"AJ": ["l1", 0.3, 0.0, [[0.05, "hop", 3.8], [0.3, "proj", {"kind": "arrow", "n": 5, "spread": 9, "dmg": 0.6, "spd": 30.0, "pierce": 3, "up": 4.0, "down": true}]], "凌空疾射"],
		"AK": ["dive", 0.9, 2.0, [[0.0, "dive", {"r": 5.0, "dmg": 2.5, "kb": 10.0, "up": 9.0, "col": WIND}]], "隼擊"],
		"AU": ["roundkick", 0.45, 1.0, [[0.05, "hop", 7.5], [0.28, "arc", {"r": 4.2, "a": 180, "dmg": 1.3, "kb": 0.5, "up": 8.5}]], "空中旋腿"],
		"AI": ["sky", 0.52, 0.0, [[0.05, "hop", 5.0], [0.35, "rain", {"r": 4.2, "life": 1.1, "dmg": 0.6, "f": 2.0}]], "天降箭雨"],
		"ult": ["ult", 3.2, 0.0, [[0.14, "volley", {"n": 12, "every": 0.144, "fan": 8, "gap": 45.0, "dmg": 1.1}], [0.72, "rain", {"r": 13.0, "life": 2.4, "dmg": 2.0, "f": 0.0, "big": true}], [0.86, "quake", {"r": 12.0, "f": 0.0, "dmg": 6.0, "kb": 13.0, "up": 14.0, "col": WIND, "big": true}]], "翠嵐箭雨"],
	},
}

## K 蓄力三段：秒數達標就升一段
const CHARGE_T := [0.45, 1.0, 1.7]
const CHARGE := {
	"knight": {
		"C1": ["l3", 0.5, 2.4, [[0.34, "line", {"len": 4.4, "w": 1.0, "dmg": 3.0, "kb": 12.0, "max": 1}]], "蓄勢斷甲"],
		"C2": ["thrust", 0.62, 9.0, [[0.05, "sfx", "dash"], [0.3, "line", {"len": 10.0, "w": 1.5, "dmg": 4.5, "kb": 13.0, "up": 4.0}]], "貫陣突"],
		"C3": ["l5", 0.9, 2.0, [[0.45, "quake", {"r": 7.6, "f": 0.8, "dmg": 7.0, "core": 10, "kb": 15.0, "up": 10.0, "col": GOLD}]], "崩岳"]},
	"mage": {
		"C1": ["l3", 0.5, 0.0, [[0.34, "proj", {"kind": "orb", "n": 1, "dmg": 3.0, "spd": 24.0, "boom": 1.3, "max": 1}]], "凝炎彈"],
		"C2": ["cast", 0.66, 0.0, [[0.36, "beam", {"len": 14.0, "w": 1.4, "dmg": 4.5, "kb": 9.0, "up": 3.0, "col": FIRE}]], "熔線"],
		"C3": ["slam", 0.95, 0.0, [[0.4, "quake", {"r": 8.0, "f": 0.0, "dmg": 7.0, "core": 10, "kb": 14.0, "up": 10.0, "col": FIRE}]], "燼星爆"]},
	"elf": {
		"C1": ["l2", 0.46, -0.8, [[0.3, "proj", {"kind": "bolt", "n": 1, "dmg": 3.0, "spd": 42.0, "pierce": 1}]], "凝息箭"],
		"C2": ["l2", 0.6, -1.6, [[0.3, "beam", {"len": 15.0, "w": 1.2, "dmg": 4.5, "kb": 10.0, "up": 3.0, "col": WIND}]], "穿林一線"],
		"C3": ["spin", 0.9, 0.0, [[0.4, "quake", {"r": 7.6, "f": 0.0, "dmg": 7.0, "core": 10, "kb": 15.0, "up": 10.0, "col": WIND}]], "嵐爆"]},
}

const ROLE_NAME := {"J": "快攻", "K": "重擊", "U": "控制", "I": "範圍"}
const ROLE_DMG := {"J": 1.0, "K": 2.2, "U": 0.7, "I": 0.6}
const ROLE_MAX := {"J": 3, "K": 3}

static var _built := {}


## 一招對同一個目標大約會打出多少倍率
static func _weight(ev: Array) -> float:
	var sum := 0.0
	for e in ev:
		var p = e[2]
		match e[1]:
			"arc", "line", "beam", "quake", "nova", "cone", "frost", "vines", "pillars", "meteor", "dive": sum += p.dmg
			"wave", "proj": sum += p.dmg * (1.0 if p.n == 1 or p.get("spread", 0.0) > 20.0 else minf(p.n, 1.0 + 9.0 / maxf(3.0, p.spread)))
			"storm", "rain": sum += p.dmg * p.life / 0.22 * 0.7
			"spin": sum += p.dmg * p.n
			"volley": sum += p.dmg * p.n * 1.4
			"chain": sum += p.dmg * 1.3
			"ram": sum += 0.45
	return maxf(sum, 0.1)


## 把一招調成所屬按鍵的分工
static func _shape(code: String, ev: Array) -> Array:
	var o := ev.duplicate(true)
	if code == "ult" or code == "KKJJ" or code.begins_with("C"):
		return o
	var role := code[-1]
	var secret := code.length() == 4
	var fin := secret or code.begins_with("4")
	var want: float = ROLE_DMG[role]
	if secret:
		want = 5.0
	elif fin:
		want *= {"J": 1.9, "K": 1.6, "U": 2.0, "I": 2.2}[role]
	elif code == "JJJ":
		want *= 1.2
	elif code.length() == 2:
		want *= {"R": 1.25, "A": 1.1}.get(code[0], 1.1)
	var mul := want / _weight(ev)
	for e in o:
		if not e[2] is Dictionary:
			continue
		var p: Dictionary = e[2]
		p["dmg"] = p.get("dmg", 0.45) * mul
		if secret:
			continue
		match role:
			"J", "K":
				p["max"] = ROLE_MAX[role] * (3 if fin else 1)
				if p.has("pierce"):
					p.pierce = mini(p.pierce, 2 if role == "J" else 4)
			"U":
				if e[1] in ["arc", "pillars", "nova", "quake", "proj"]:
					p["up"] = maxf(p.get("up", 0.0), 11.0)
			"I":
				if p.has("r"):
					p.r *= 1.2
				if p.has("pierce"):
					p.pierce = 99
	return o


## 取得招式；seq 是目前已按的攻擊鍵（含這一次）
static func find(id: String, code: String) -> Dictionary:
	var k := id + code
	if not _built.has(k):
		var r: Array = RAW[id][code] if RAW[id].has(code) else CHARGE[id][code]
		var secret: bool = code.length() == 4
		var fin: bool = secret or code.begins_with("4")
		_built[k] = {"code": code, "anim": r[0], "dur": r[1] * (0.94 if code[-1] == "J" else 1.0), "go": r[2], "ev": _shape(code, r[3]), "name": r[4], "secret": secret, "fin": fin or code == "ult",
			"can": 1.0 if code == "ult" else (0.86 if fin else (0.98 if code == "AK" else {"J": 0.62, "I": 0.78}.get(code[-1], 0.68))),
			"key": "X" if secret and code != "KKJJ" or code == "ult" else ("K" if code.begins_with("C") else code[-1]),
			"inv": secret or code == "ult" or code in ["AK", "RU", "C3"]}
	return _built[k]


## 依連段決定要出哪一招
static func resolve(seq: String) -> String:
	match seq.length():
		1: return seq
		2: return seq
		3: return "JJJ" if seq == "JJJ" else seq.substr(1)
		_: return seq if seq in SECRET else "4" + seq[3]
