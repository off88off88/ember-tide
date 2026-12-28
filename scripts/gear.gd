class_name Gear
extends RefCounted
## 裝備：每件以「區域-部位-稀有度」識別，相同裝備自動疊在一起，多餘的就是強化材料。

const SLOTS := ["weapon", "helm", "armor", "boots", "ring", "amulet"]
const SLOT_NAME := {"weapon": "武器", "helm": "頭部", "armor": "身體", "boots": "腳部", "ring": "手部", "amulet": "披風"}
const NOUN := {
	"knight": {"weapon": "長劍", "helm": "戰盔", "armor": "重鎧", "boots": "鐵靴", "ring": "護手", "amulet": "披風"},
	"mage": {"weapon": "法杖", "helm": "法帽", "armor": "長袍", "boots": "布靴", "ring": "手套", "amulet": "斗篷"},
	"elf": {"weapon": "長弓", "helm": "獵帽", "armor": "輕甲", "boots": "皮靴", "ring": "護腕", "amulet": "披肩"},
}
const PREFIX := ["灰穗", "苔骨", "沉鐘", "霜頁", "熔爐", "千棘", "赤月", "雷翼", "星骸", "燼冠"]
const RARITY := ["普通", "精良", "稀有", "史詩", "傳說"]
const RCOL := [Color("b9bcc6"), Color("6fd07a"), Color("58a6ff"), Color("c17bff"), Color("ffb03a")]
const RMUL := [1.0, 1.25, 1.55, 1.95, 2.5]
const MAX_PLUS := 10
const FUSE_N := 5

## 稀有以上附帶的特性，依區域決定：[mods 鍵, 每件數值, 說明]
const AFFIX := [
	["hp", 0.05, "生命上限"], ["regen", 0.0025, "每秒回復生命"], ["ult", 0.08, "大招蓄積"],
	["fin", 0.08, "收尾招與奧義傷害"], ["burn", 0.05, "攻擊點燃機率"], ["steal", 0.004, "擊殺回復生命"],
	["crit", 0.03, "爆擊率"], ["speed", 0.025, "移動速度"], ["area", 0.03, "攻擊範圍"], ["atk", 0.05, "攻擊力"],
]


static func key(z: int, slot: String, r: int) -> String:
	return "%d-%s-%d" % [z, slot, r]


static func parse(k: String) -> Dictionary:
	var a := k.split("-")
	return {"z": int(a[0]), "slot": a[1], "r": int(a[2])}


static func label(k: String, plus := 0) -> String:
	var d := parse(k)
	return "%s%s%s" % [PREFIX[d.z], NOUN[G.hero_id][d.slot], " +%d" % plus if plus > 0 else ""]


static func color(k: String) -> Color:
	return RCOL[parse(k).r]


## 主要數值
static func stats(k: String, plus: int) -> Dictionary:
	var d := parse(k)
	var m: float = RMUL[d.r] * (1.0 + 0.11 * plus)
	var z: int = d.z
	var o := {}
	match d.slot:
		"weapon": o["atk"] = 12.0 * pow(1.6, z) * m
		"helm": o["hp"] = 32.0 * pow(1.42, z) * m
		"armor": o["hp"] = 55.0 * pow(1.42, z) * m
		"boots":
			o["hp"] = 22.0 * pow(1.42, z) * m
			o["speed_p"] = 0.02 + 0.01 * d.r + 0.002 * plus
		"ring":
			o["atk"] = 3.6 * pow(1.6, z) * m
			o["crit_p"] = 0.02 + 0.01 * d.r + 0.003 * plus
		"amulet":
			o["atk"] = 2.6 * pow(1.6, z) * m
			o["hp"] = 14.0 * pow(1.42, z) * m
			o["ult_p"] = 0.06 + 0.03 * d.r + 0.01 * plus
	return o


static func affix(k: String) -> Array:
	var d := parse(k)
	if d.r < 2:
		return []
	var a: Array = AFFIX[d.z]
	return [a[0], a[1] * [0, 0, 1.0, 1.5, 2.2][d.r], a[2]]


static func describe(k: String, plus: int) -> String:
	var s := stats(k, plus)
	var o := PackedStringArray()
	if s.has("atk"): o.append("攻擊 +%d" % roundi(s.atk))
	if s.has("hp"): o.append("生命 +%d" % roundi(s.hp))
	if s.has("speed_p"): o.append("移動 +%.1f%%" % (s.speed_p * 100))
	if s.has("crit_p"): o.append("爆擊 +%.1f%%" % (s.crit_p * 100))
	if s.has("ult_p"): o.append("大招蓄積 +%d%%" % roundi(s.ult_p * 100))
	var a := affix(k)
	if a:
		o.append("%s +%.1f%%" % [a[2], a[1] * 100])
	return "　".join(o)


static func score(k: String, plus: int) -> float:
	var s := stats(k, plus)
	return s.get("atk", 0.0) * 4.0 + s.get("hp", 0.0)


## 套用全身裝備後的總能力
static func total(p: Dictionary) -> Dictionary:
	var lv := int(p.lv)
	var o := {"atk": 20.0 + 2.0 * (lv - 1), "hp": 130.0 + 12.0 * (lv - 1), "crit": 0.05, "speed": 0.0,
		"ult": 0.0, "fin": 0.0, "burn": 0.0, "steal": 0.0, "regen": 0.0, "area": 0.0, "atk_p": 0.0, "hp_p": 0.0}
	# 粗布衣與木製武器也有一點基本能力
	if not p.eq.has("weapon"):
		o.atk += 10.0
	if not p.eq.has("armor"):
		o.hp += 45.0
	for slot in p.eq:
		var k: String = p.eq[slot]
		if not p.bag.has(k):
			continue
		var s := stats(k, int(p.bag[k].plus))
		o.atk += s.get("atk", 0.0)
		o.hp += s.get("hp", 0.0)
		o.speed += s.get("speed_p", 0.0)
		o.crit += s.get("crit_p", 0.0)
		o.ult += s.get("ult_p", 0.0)
		var a := affix(k)
		if a:
			var kk: String = {"atk": "atk_p", "hp": "hp_p"}.get(a[0], a[0])
			o[kk] += a[1]
	o.atk *= 1.0 + o.atk_p
	o.hp *= 1.0 + o.hp_p
	return o


## 紙娃娃外觀：部位 -> [區域, 稀有度, 強化]
static func look(p: Dictionary) -> Dictionary:
	var o := {}
	for s in p.eq:
		if p.bag.has(p.eq[s]):
			var d := parse(p.eq[s])
			o[s] = [d.z, d.r, 0]
	return o


static func roll_rarity(luck := 0.0) -> int:
	var x := randf()
	if x < 0.006 + luck * 0.05: return 4
	if x < 0.05 + luck * 0.25: return 3
	if x < 0.18 + luck * 0.5: return 2
	if x < 0.46 + luck * 0.6: return 1
	return 0


static func roll(z: int, luck := 0.0, min_r := 0) -> String:
	return key(z, SLOTS[randi() % SLOTS.size()], maxi(min_r, roll_rarity(luck)))


static func add(p: Dictionary, k: String) -> void:
	if p.bag.has(k):
		p.bag[k].n = int(p.bag[k].n) + 1
	else:
		p.bag[k] = {"n": 1, "plus": 0}
	var slot: String = parse(k).slot
	if not p.eq.has(slot) and not slot in p.get("bare", []):
		p.eq[slot] = k      # 空著的部位直接穿上；玩家自己脫掉的不動


static func spare(p: Dictionary, k: String) -> int:
	return int(p.bag[k].n) - 1


static func need_copies(plus: int) -> int:
	return 1 + plus / 3


static func need_gold(k: String, plus: int) -> int:
	var d := parse(k)
	return int((25 + 22 * plus) * pow(1.28, d.z) * (1.0 + 0.4 * d.r))


static func can_enhance(p: Dictionary, k: String) -> bool:
	var plus := int(p.bag[k].plus)
	return plus < MAX_PLUS and spare(p, k) >= need_copies(plus) and int(p.gold) >= need_gold(k, plus)


static func enhance(p: Dictionary, k: String) -> bool:
	if not can_enhance(p, k):
		return false
	var plus := int(p.bag[k].plus)
	p.gold = int(p.gold) - need_gold(k, plus)
	p.bag[k].n = int(p.bag[k].n) - need_copies(plus)
	p.bag[k].plus = plus + 1
	return true


static func can_fuse(p: Dictionary, k: String) -> bool:
	return parse(k).r < 4 and spare(p, k) >= FUSE_N


## 5 件多餘的相同裝備合成 1 件更高稀有度
static func fuse(p: Dictionary, k: String) -> String:
	if not can_fuse(p, k):
		return ""
	var d := parse(k)
	p.bag[k].n = int(p.bag[k].n) - FUSE_N
	var up := key(d.z, d.slot, d.r + 1)
	add(p, up)
	return up


static func sell_value(k: String) -> int:
	var d := parse(k)
	return int(6 * pow(1.28, d.z) * [1, 2, 4, 9, 22][d.r])


static func sell_spare(p: Dictionary, k: String) -> int:
	var n := spare(p, k)
	if n <= 0:
		return 0
	var g := n * sell_value(k)
	p.bag[k].n = 1
	p.gold = int(p.gold) + g
	return g
