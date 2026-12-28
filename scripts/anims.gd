class_name Anims
extends RefCounted
## 關鍵姿勢（角度）。aR 的 x 為負代表手臂往前抬；y 為正代表往角色左側擺。

const STANCE := {
	"knight": {
		"hip": Vector3(0, -0.05, 0), "tor": Vector3(4, -14, 0), "hd": Vector3(-2, 14, 0),
		"aR": Vector3(-18, 0, -16), "eR": Vector3(-38, 0, 0), "wp": Vector3(6, 0, 0),
		"aL": Vector3(-24, 0, 14), "eL": Vector3(-62, -20, 0),
		"lR": Vector3(8, 0, -6), "kR": Vector3(14, 0, 0), "lL": Vector3(-16, 0, 5), "kL": Vector3(18, 0, 0)},
	"mage": {
		"hip": Vector3(0, -0.02, 0), "tor": Vector3(2, -8, 0), "hd": Vector3(0, 8, 0),
		"aR": Vector3(-32, 0, -18), "eR": Vector3(-46, 0, 0), "wp": Vector3(-8, 0, 0),
		"aL": Vector3(-14, 0, 16), "eL": Vector3(-44, 0, 0),
		"lR": Vector3(4, 0, -4), "kR": Vector3(6, 0, 0), "lL": Vector3(-8, 0, 4), "kL": Vector3(8, 0, 0)},
	"elf": {
		"hip": Vector3(0, -0.04, 0), "tor": Vector3(3, 18, 0), "hd": Vector3(0, -18, 0),
		"aR": Vector3(-8, 0, -14), "eR": Vector3(-40, 0, 0), "wp": Vector3(50, 0, 0),
		"aL": Vector3(-28, 0, 14), "eL": Vector3(-34, 0, 0), "of": Vector3(-30, 0, 0),
		"lR": Vector3(-14, 0, -5), "kR": Vector3(16, 0, 0), "lL": Vector3(8, 0, 5), "kL": Vector3(10, 0, 0)},
}

const RUN_ARMS := {
	"knight": {"aR": Vector3(24, 0, -20), "eR": Vector3(-46, 0, 0), "wp": Vector3(50, 0, 0), "aL": Vector3(-24, 0, 12), "eL": Vector3(-74, -20, 0)},
	"mage": {"aR": Vector3(-20, 0, -18), "eR": Vector3(-50, 0, 0), "wp": Vector3(30, 0, 0), "aL": Vector3(22, 0, 14), "eL": Vector3(-36, 0, 0)},
	"elf": {"aR": Vector3(10, 0, -12), "eR": Vector3(-70, 0, 0), "wp": Vector3(60, 0, 0), "aL": Vector3(16, 0, 14), "eL": Vector3(-46, 0, 0), "of": Vector3(-30, 0, 0)},
}

const LUNGE := {"hip": Vector3(6, -0.16, 0.05), "lR": Vector3(34, 0, -4), "kR": Vector3(20, 0, 0), "lL": Vector3(-46, 0, 4), "kL": Vector3(46, 0, 0)}
const LUNGE2 := {"hip": Vector3(6, -0.16, 0.05), "lL": Vector3(34, 0, 4), "kL": Vector3(20, 0, 0), "lR": Vector3(-46, 0, -4), "kR": Vector3(46, 0, 0)}

static var _lib := {}


static func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var o := a.duplicate()
	o.merge(b, true)
	return o


static func get_anim(id: String, a: String) -> Array:
	if _lib.is_empty():
		_fill()
	var k := id + ":" + a
	if _lib.has(k):
		return _lib[k]
	return _lib.get("*:" + a, [[0.0, {}], [1.0, {}]])


static func _fill() -> void:
	var L := LUNGE
	var R := LUNGE2
	var crouch := {"hip": Vector3(16, -0.3, 0), "lR": Vector3(-60, 0, -14), "kR": Vector3(88, 0, 0), "lL": Vector3(-48, 0, 14), "kL": Vector3(76, 0, 0)}
	var jump := {"hip": Vector3(-6, 0.75, 0), "lR": Vector3(-50, 0, -6), "kR": Vector3(80, 0, 0), "lL": Vector3(10, 0, 6), "kL": Vector3(60, 0, 0)}
	# ---- 騎士 ----
	_lib["knight:l1"] = [
		[0.0, _m(L, {"tor": Vector3(2, -50, 0), "hd": Vector3(0, 40, 0), "aR": Vector3(-82, -66, 0), "eR": Vector3(-34, 0, 0), "wp": Vector3(60, 0, 0)})],
		[0.22, _m(L, {"tor": Vector3(2, -58, 0), "hd": Vector3(0, 46, 0), "aR": Vector3(-86, -80, 0), "eR": Vector3(-24, 0, 0), "wp": Vector3(70, 0, 0)})],
		[0.5, _m(L, {"tor": Vector3(8, 46, 0), "hd": Vector3(0, -34, 0), "aR": Vector3(-78, 52, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(80, 0, 0)})],
		[1.0, _m(L, {"tor": Vector3(8, 54, 0), "hd": Vector3(0, -40, 0), "aR": Vector3(-66, 66, 0), "eR": Vector3(-16, 0, 0), "wp": Vector3(72, 0, 0)})]]
	_lib["knight:l2"] = [
		[0.0, _m(R, {"tor": Vector3(6, 54, 0), "hd": Vector3(0, -40, 0), "aR": Vector3(-72, 66, 0), "eR": Vector3(-24, 0, 0), "wp": Vector3(72, 0, 0)})],
		[0.2, _m(R, {"tor": Vector3(6, 58, 0), "hd": Vector3(0, -42, 0), "aR": Vector3(-92, 70, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(70, 0, 0)})],
		[0.5, _m(R, {"tor": Vector3(2, -48, 0), "hd": Vector3(0, 36, 0), "aR": Vector3(-92, -70, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(82, 0, 0)})],
		[1.0, _m(R, {"tor": Vector3(2, -54, 0), "hd": Vector3(0, 40, 0), "aR": Vector3(-86, -84, 0), "eR": Vector3(-14, 0, 0), "wp": Vector3(76, 0, 0)})]]
	_lib["knight:l3"] = [
		[0.0, _m(L, {"tor": Vector3(-12, -20, 0), "aR": Vector3(-168, 0, -10), "eR": Vector3(-40, 0, 0), "wp": Vector3(20, 0, 0)})],
		[0.25, _m(L, {"tor": Vector3(-16, -24, 0), "aR": Vector3(-184, 0, -10), "eR": Vector3(-46, 0, 0), "wp": Vector3(10, 0, 0)})],
		[0.5, _m(L, {"tor": Vector3(26, 14, 0), "aR": Vector3(-56, 10, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(76, 0, 0)})],
		[1.0, _m(L, {"tor": Vector3(28, 16, 0), "aR": Vector3(-44, 14, 0), "eR": Vector3(-8, 0, 0), "wp": Vector3(74, 0, 0)})]]
	_lib["knight:l4"] = [
		[0.0, _m(L, {"tor": Vector3(4, -40, 0), "aR": Vector3(-84, -70, 0), "eR": Vector3(-10, 0, 0), "wp": Vector3(80, 0, 0), "spin": 0.0})],
		[0.15, _m(L, {"tor": Vector3(6, -50, 0), "aR": Vector3(-86, -84, 0), "eR": Vector3(-10, 0, 0), "wp": Vector3(80, 0, 0), "spin": 0.0})],
		[0.65, _m(R, {"tor": Vector3(6, 30, 0), "aR": Vector3(-84, 20, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(84, 0, 0), "spin": 360.0})],
		[1.0, _m(R, {"tor": Vector3(6, 44, 0), "aR": Vector3(-76, 46, 0), "eR": Vector3(-10, 0, 0), "wp": Vector3(80, 0, 0), "spin": 360.0})]]
	_lib["knight:l5"] = [
		[0.0, _m(crouch, {"tor": Vector3(20, -20, 0), "aR": Vector3(-150, 0, -10), "eR": Vector3(-50, 0, 0)})],
		[0.3, _m(jump, {"tor": Vector3(-18, -10, 0), "aR": Vector3(-190, 0, 0), "eR": Vector3(-40, 0, 0), "wp": Vector3(10, 0, 0)})],
		[0.52, _m(crouch, {"tor": Vector3(34, 6, 0), "aR": Vector3(-52, 6, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(70, 0, 0)})],
		[1.0, _m(crouch, {"tor": Vector3(32, 6, 0), "aR": Vector3(-48, 6, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(70, 0, 0)})]]
	_lib["knight:bash"] = [
		[0.0, _m(L, {"tor": Vector3(6, 40, 0), "aL": Vector3(-30, 20, 20), "eL": Vector3(-90, 0, 0)})],
		[0.3, _m(L, {"tor": Vector3(6, 50, 0), "aL": Vector3(-20, 20, 20), "eL": Vector3(-100, 0, 0)})],
		[0.45, _m(R, {"tor": Vector3(16, -40, 0), "aL": Vector3(-86, -24, 0), "eL": Vector3(-20, -60, 0)})],
		[1.0, _m(R, {"tor": Vector3(14, -36, 0), "aL": Vector3(-82, -20, 0), "eL": Vector3(-26, -60, 0)})]]
	_lib["knight:up"] = [
		[0.0, _m(crouch, {"tor": Vector3(24, -40, 0), "aR": Vector3(20, -20, -20), "eR": Vector3(-10, 0, 0), "wp": Vector3(60, 0, 0)})],
		[0.25, _m(crouch, {"tor": Vector3(24, -46, 0), "aR": Vector3(30, -20, -20), "eR": Vector3(-6, 0, 0), "wp": Vector3(60, 0, 0)})],
		[0.5, _m(jump, {"tor": Vector3(-16, 30, 0), "aR": Vector3(-176, 10, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(70, 0, 0)})],
		[1.0, {"tor": Vector3(-8, 20, 0), "aR": Vector3(-150, 10, 0), "eR": Vector3(-20, 0, 0), "wp": Vector3(50, 0, 0)}]]
	_lib["knight:dashatk"] = [
		[0.0, _m(L, {"tor": Vector3(24, 30, 0), "aL": Vector3(-86, 0, 0), "eL": Vector3(-40, -60, 0), "aR": Vector3(30, 0, -20), "eR": Vector3(-20, 0, 0), "wp": Vector3(70, 0, 0)})],
		[0.75, _m(R, {"tor": Vector3(26, 30, 0), "aL": Vector3(-88, 0, 0), "eL": Vector3(-40, -60, 0), "aR": Vector3(40, 0, -20), "eR": Vector3(-20, 0, 0), "wp": Vector3(70, 0, 0)})],
		[1.0, _m(R, {"tor": Vector3(6, -30, 0), "aL": Vector3(-60, -20, 20), "eL": Vector3(-40, 0, 0)})]]
	_lib["knight:cry"] = [
		[0.0, {"tor": Vector3(14, 0, 0), "aR": Vector3(-60, 0, -20), "eR": Vector3(-90, 0, 0)}],
		[0.35, _m(crouch, {"tor": Vector3(26, 0, 0), "aR": Vector3(-50, 0, -30), "eR": Vector3(-110, 0, 0)})],
		[0.5, {"tor": Vector3(-20, 0, 0), "hd": Vector3(-20, 0, 0), "aR": Vector3(-176, 0, -16), "eR": Vector3(-4, 0, 0), "wp": Vector3(80, 0, 0), "aL": Vector3(-30, 0, 70), "eL": Vector3(-20, 0, 0)}],
		[1.0, {"tor": Vector3(-14, 0, 0), "hd": Vector3(-14, 0, 0), "aR": Vector3(-172, 0, -16), "eR": Vector3(-8, 0, 0), "wp": Vector3(80, 0, 0), "aL": Vector3(-30, 0, 60), "eL": Vector3(-30, 0, 0)}]]
	var sweep := {"tor": Vector3(8, 10, 0), "aR": Vector3(-86, 0, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(84, 0, 0), "aL": Vector3(-40, 0, 60)}
	_lib["knight:ult"] = [
		[0.0, {"tor": Vector3(-10, 0, 0), "aR": Vector3(-176, 0, -10), "eR": Vector3(-4, 0, 0), "wp": Vector3(80, 0, 0), "spin": 0.0}],
		[0.16, _m(crouch, {"tor": Vector3(10, -50, 0), "aR": Vector3(-84, -80, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(84, 0, 0), "spin": 0.0})],
		[0.68, _m(_m(L, sweep), {"spin": 2160.0})],
		[0.78, _m(jump, {"tor": Vector3(-20, 0, 0), "aR": Vector3(-190, 0, 0), "eR": Vector3(-40, 0, 0), "spin": 2160.0})],
		[0.84, _m(crouch, {"tor": Vector3(36, 0, 0), "aR": Vector3(-50, 0, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(70, 0, 0), "spin": 2160.0})],
		[1.0, _m(crouch, {"tor": Vector3(34, 0, 0), "aR": Vector3(-48, 0, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(70, 0, 0), "spin": 2160.0})]]
	# ---- 法師 ----
	_lib["mage:l1"] = [
		[0.0, _m(L, {"tor": Vector3(-4, -36, 0), "aR": Vector3(-70, -50, 0), "eR": Vector3(-60, 0, 0), "wp": Vector3(10, 0, 0)})],
		[0.4, _m(L, {"tor": Vector3(10, 26, 0), "aR": Vector3(-82, 14, 0), "eR": Vector3(-8, 0, 0), "wp": Vector3(56, 0, 0), "aL": Vector3(10, 0, 40)})],
		[1.0, _m(L, {"tor": Vector3(8, 22, 0), "aR": Vector3(-76, 14, 0), "eR": Vector3(-14, 0, 0), "wp": Vector3(50, 0, 0), "aL": Vector3(10, 0, 40)})]]
	_lib["mage:l2"] = [
		[0.0, _m(R, {"tor": Vector3(4, 40, 0), "aR": Vector3(-74, 50, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(40, 0, 0)})],
		[0.4, _m(R, {"tor": Vector3(6, -34, 0), "aR": Vector3(-84, -40, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(60, 0, 0), "aL": Vector3(-80, 10, 0), "eL": Vector3(-10, 0, 0)})],
		[1.0, _m(R, {"tor": Vector3(6, -30, 0), "aR": Vector3(-80, -46, 0), "eR": Vector3(-10, 0, 0), "wp": Vector3(56, 0, 0), "aL": Vector3(-76, 10, 0), "eL": Vector3(-16, 0, 0)})]]
	_lib["mage:l3"] = [
		[0.0, _m(L, {"tor": Vector3(-14, 0, 0), "aR": Vector3(-160, 0, -6), "eR": Vector3(-40, 0, 0), "aL": Vector3(-150, 0, 10), "eL": Vector3(-40, 0, 0)})],
		[0.42, _m(L, {"tor": Vector3(22, 0, 0), "aR": Vector3(-66, 10, 0), "eR": Vector3(-8, 0, 0), "wp": Vector3(60, 0, 0), "aL": Vector3(-66, -10, 0), "eL": Vector3(-10, 0, 0)})],
		[1.0, _m(L, {"tor": Vector3(20, 0, 0), "aR": Vector3(-62, 10, 0), "eR": Vector3(-12, 0, 0), "wp": Vector3(60, 0, 0), "aL": Vector3(-62, -10, 0), "eL": Vector3(-14, 0, 0)})]]
	_lib["mage:l4"] = [
		[0.0, _m(L, {"tor": Vector3(0, -40, 0), "aR": Vector3(-84, -70, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(70, 0, 0), "spin": 0.0})],
		[0.6, _m(L, {"tor": Vector3(0, 20, 0), "aR": Vector3(-84, 10, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(70, 0, 0), "aL": Vector3(-30, 0, 70), "spin": 360.0})],
		[1.0, _m(L, {"tor": Vector3(4, 24, 0), "aR": Vector3(-76, 20, 0), "eR": Vector3(-10, 0, 0), "wp": Vector3(64, 0, 0), "spin": 360.0})]]
	_lib["mage:cast"] = [
		[0.0, {"tor": Vector3(8, 0, 0), "aR": Vector3(-60, 0, -10), "eR": Vector3(-70, 0, 0), "aL": Vector3(-60, 0, 10), "eL": Vector3(-70, 0, 0)}],
		[0.35, {"tor": Vector3(-16, 0, 0), "hd": Vector3(-14, 0, 0), "hip": Vector3(0, 0.22, 0), "aR": Vector3(-168, 0, -16), "eR": Vector3(-6, 0, 0), "wp": Vector3(84, 0, 0), "aL": Vector3(-130, 0, 40), "eL": Vector3(-10, 0, 0), "lL": Vector3(-30, 0, 4), "kL": Vector3(50, 0, 0)}],
		[1.0, {"tor": Vector3(-12, 0, 0), "hd": Vector3(-12, 0, 0), "hip": Vector3(0, 0.16, 0), "aR": Vector3(-164, 0, -16), "eR": Vector3(-8, 0, 0), "wp": Vector3(84, 0, 0), "aL": Vector3(-124, 0, 44), "eL": Vector3(-14, 0, 0), "lL": Vector3(-26, 0, 4), "kL": Vector3(46, 0, 0)}]]
	_lib["mage:slam"] = [
		[0.0, _m(L, {"tor": Vector3(-14, 0, 0), "aR": Vector3(-170, 0, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(0, 0, 0)})],
		[0.32, _m(jump, {"tor": Vector3(-14, 0, 0), "aR": Vector3(-178, 0, 0), "eR": Vector3(-20, 0, 0), "wp": Vector3(0, 0, 0)})],
		[0.48, _m(crouch, {"tor": Vector3(20, 0, 0), "aR": Vector3(-70, 0, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(10, 0, 0), "aL": Vector3(-20, 0, 60)})],
		[1.0, _m(crouch, {"tor": Vector3(18, 0, 0), "aR": Vector3(-70, 0, 0), "eR": Vector3(-34, 0, 0), "wp": Vector3(10, 0, 0), "aL": Vector3(-20, 0, 54)})]]
	var fl := {"tor": Vector3(-12, 0, 0), "hd": Vector3(-16, 0, 0), "hip": Vector3(0, 1.0, 0), "aR": Vector3(-170, 0, -20), "eR": Vector3(-4, 0, 0), "wp": Vector3(84, 0, 0), "aL": Vector3(-150, 0, 30), "eL": Vector3(-6, 0, 0), "lR": Vector3(10, 0, -4), "kR": Vector3(30, 0, 0), "lL": Vector3(-20, 0, 4), "kL": Vector3(56, 0, 0)}
	_lib["mage:ult"] = [[0.0, crouch], [0.15, fl], [0.78, fl],
		[0.86, _m(crouch, {"tor": Vector3(24, 0, 0), "aR": Vector3(-60, 0, 0), "eR": Vector3(-20, 0, 0), "wp": Vector3(30, 0, 0)})],
		[1.0, _m(crouch, {"tor": Vector3(20, 0, 0), "aR": Vector3(-60, 0, 0), "eR": Vector3(-24, 0, 0), "wp": Vector3(30, 0, 0)})]]
	# ---- 妖精：側身拉弓。身體右轉，左手朝前持弓，右手拉弦 ----
	var aim := {"tor": Vector3(2, -62, 0), "hd": Vector3(0, 58, 0), "aL": Vector3(-88, 58, 0), "eL": Vector3(-4, 0, 0), "of": Vector3(0, 0, 0),
		"aR": Vector3(-80, 30, 0), "eR": Vector3(-34, 40, 0), "wp": Vector3(70, 0, 0)}
	var draw := _m(aim, {"aR": Vector3(-86, -40, 0), "eR": Vector3(-116, 0, 0), "wp": Vector3(200, 0, 0)})
	var loose := _m(aim, {"aR": Vector3(-86, -84, 0), "eR": Vector3(-40, 0, 0), "wp": Vector3(60, 0, 0)})
	_lib["elf:l1"] = [[0.0, _m(L, aim)], [0.25, _m(L, draw)], [0.36, _m(L, loose)], [1.0, _m(L, loose)]]
	_lib["elf:l2"] = [[0.0, _m(R, aim)], [0.25, _m(R, draw)], [0.36, _m(R, loose)], [1.0, _m(R, loose)]]
	_lib["elf:spin"] = [[0.0, _m(L, _m(aim, {"spin": 0.0}))], [0.15, _m(L, _m(draw, {"spin": 0.0}))],
		[0.7, _m(R, _m(loose, {"spin": 360.0}))], [1.0, _m(L, _m(loose, {"spin": 360.0}))]]
	_lib["elf:kick"] = [
		[0.0, _m(crouch, {"tor": Vector3(20, 30, 0)})],
		[0.25, _m(crouch, {"tor": Vector3(20, 40, 0), "spin": 0.0})],
		[0.5, {"hip": Vector3(-24, 0.6, 0), "tor": Vector3(-14, -20, 0), "lR": Vector3(-118, 0, 0), "kR": Vector3(4, 0, 0), "lL": Vector3(24, 0, 0), "kL": Vector3(70, 0, 0), "aL": Vector3(20, 0, 60), "aR": Vector3(20, 0, -60), "spin": -40.0}],
		[1.0, {"hip": Vector3(0, 0.1, 0), "tor": Vector3(6, -10, 0), "lR": Vector3(-40, 0, 0), "kR": Vector3(40, 0, 0), "spin": 0.0}]]
	var sky := _m(aim, {"tor": Vector3(-34, -50, 0), "hip": Vector3(-6, 0.0, 0), "aL": Vector3(-120, 50, 0)})
	_lib["elf:sky"] = [[0.0, _m(L, aim)], [0.35, _m(crouch, _m(sky, {"aR": Vector3(-100, -40, 0), "eR": Vector3(-116, 0, 0), "wp": Vector3(200, 0, 0)}))],
		[0.48, _m(L, _m(sky, {"aR": Vector3(-90, -84, 0), "eR": Vector3(-40, 0, 0)}))], [1.0, _m(L, _m(sky, {"aR": Vector3(-86, -84, 0), "eR": Vector3(-40, 0, 0)}))]]
	_lib["elf:back"] = [[0.0, crouch], [0.4, _m(jump, _m(draw, {}))], [0.55, _m(jump, _m(loose, {}))], [1.0, _m(crouch, loose)]]
	var air := _m(jump, {"hip": Vector3(-6, 1.3, 0)})
	_lib["elf:ult"] = [[0.0, crouch], [0.12, _m(air, _m(draw, {"spin": 0.0}))], [0.7, _m(air, _m(loose, {"spin": 1440.0}))],
		[0.8, _m(air, _m(sky, {"spin": 1440.0}))], [0.88, _m(crouch, _m(loose, {"spin": 1440.0}))], [1.0, _m(crouch, _m(loose, {"spin": 1440.0}))]]
	# ---- 第二版新增：共用身法 ----
	_lib["*:rise"] = [[0.0, {"hip": Vector3(-6, 0, 0), "tor": Vector3(-6, 0, 0), "aR": Vector3(-60, 0, -40), "aL": Vector3(-60, 0, 40), "lR": Vector3(-62, 0, -6), "kR": Vector3(86, 0, 0), "lL": Vector3(8, 0, 6), "kL": Vector3(34, 0, 0)}], [1.0, {}]]
	_lib["*:rise"][1][1] = _lib["*:rise"][0][1]
	_lib["*:fall"] = [[0.0, {"hip": Vector3(8, 0, 0), "tor": Vector3(10, 0, 0), "aR": Vector3(-40, 0, -78), "aL": Vector3(-40, 0, 78), "lR": Vector3(-34, 0, -10), "kR": Vector3(48, 0, 0), "lL": Vector3(14, 0, 10), "kL": Vector3(30, 0, 0)}], [1.0, {}]]
	_lib["*:fall"][1][1] = _lib["*:fall"][0][1]
	_lib["*:thrust"] = [
		[0.0, _m(R, {"tor": Vector3(4, -50, 0), "hd": Vector3(0, 40, 0), "aR": Vector3(10, -30, -20), "eR": Vector3(-96, 0, 0), "wp": Vector3(90, 0, 0)})],
		[0.22, _m(R, {"tor": Vector3(4, -60, 0), "hd": Vector3(0, 46, 0), "aR": Vector3(24, -30, -20), "eR": Vector3(-106, 0, 0), "wp": Vector3(90, 0, 0)})],
		[0.38, _m(L, {"tor": Vector3(14, 34, 0), "hd": Vector3(0, -26, 0), "aR": Vector3(-88, -30, 0), "eR": Vector3(0, 0, 0), "wp": Vector3(86, 0, 0), "aL": Vector3(30, 0, 40)})],
		[1.0, _m(L, {"tor": Vector3(12, 30, 0), "hd": Vector3(0, -22, 0), "aR": Vector3(-84, -28, 0), "eR": Vector3(-6, 0, 0), "wp": Vector3(84, 0, 0), "aL": Vector3(30, 0, 40)})]]
	_lib["*:cross"] = [
		[0.0, _m(L, {"tor": Vector3(-6, -44, 0), "aR": Vector3(-150, -40, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(60, 0, 0)})],
		[0.26, _m(L, {"tor": Vector3(16, 40, 0), "aR": Vector3(-50, 50, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(80, 0, 0)})],
		[0.38, _m(R, {"tor": Vector3(-6, 50, 0), "aR": Vector3(-150, 50, 0), "eR": Vector3(-30, 0, 0), "wp": Vector3(60, 0, 0)})],
		[0.6, _m(R, {"tor": Vector3(16, -40, 0), "aR": Vector3(-50, -60, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(80, 0, 0)})],
		[1.0, _m(R, {"tor": Vector3(14, -44, 0), "aR": Vector3(-46, -66, 0), "eR": Vector3(-8, 0, 0), "wp": Vector3(78, 0, 0)})]]
	_lib["*:roundkick"] = [
		[0.0, _m(crouch, {"tor": Vector3(10, -40, 0), "spin": 0.0})],
		[0.2, {"tor": Vector3(-10, -30, 0), "lR": Vector3(-80, 0, -20), "kR": Vector3(60, 0, 0), "aR": Vector3(-20, 0, -60), "aL": Vector3(-20, 0, 60), "spin": 0.0}],
		[0.6, {"hip": Vector3(-10, 0.1, 0), "tor": Vector3(-16, 20, 0), "lR": Vector3(-92, 0, -30), "kR": Vector3(4, 0, 0), "lL": Vector3(6, 0, 0), "kL": Vector3(20, 0, 0), "aR": Vector3(-20, 0, -70), "aL": Vector3(-20, 0, 70), "spin": 360.0}],
		[1.0, _m(L, {"spin": 360.0})]]
	_lib["*:slide"] = [
		[0.0, _m(L, {"tor": Vector3(20, 0, 0)})],
		[0.15, {"hip": Vector3(-34, -0.5, 0), "tor": Vector3(20, -20, 0), "lR": Vector3(-56, 0, 0), "kR": Vector3(4, 0, 0), "lL": Vector3(-70, 0, 8), "kL": Vector3(104, 0, 0), "aL": Vector3(30, 0, 40), "aR": Vector3(-60, -40, 0), "wp": Vector3(70, 0, 0)}],
		[0.7, {"hip": Vector3(-34, -0.5, 0), "tor": Vector3(20, -20, 0), "lR": Vector3(-56, 0, 0), "kR": Vector3(4, 0, 0), "lL": Vector3(-70, 0, 8), "kL": Vector3(104, 0, 0), "aL": Vector3(30, 0, 40), "aR": Vector3(-60, -40, 0), "wp": Vector3(70, 0, 0)}],
		[0.85, _m(L, {"tor": Vector3(-14, 20, 0), "aR": Vector3(-168, 0, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(70, 0, 0)})],
		[1.0, _m(L, {"aR": Vector3(-150, 0, 0), "wp": Vector3(60, 0, 0)})]]
	var plunge := {"hip": Vector3(24, 0.1, 0), "tor": Vector3(24, 0, 0), "aR": Vector3(-96, 0, 0), "eR": Vector3(-4, 0, 0), "wp": Vector3(100, 0, 0), "aL": Vector3(-92, 0, 0), "eL": Vector3(-20, 0, 0), "lR": Vector3(20, 0, -8), "kR": Vector3(80, 0, 0), "lL": Vector3(-20, 0, 8), "kL": Vector3(90, 0, 0)}
	_lib["*:dive"] = [[0.0, _m(plunge, {"tor": Vector3(-24, 0, 0), "aR": Vector3(-186, 0, 0), "aL": Vector3(-170, 0, 0), "wp": Vector3(30, 0, 0)})],
		[0.14, plunge], [0.68, plunge], [0.76, _m(crouch, {"tor": Vector3(34, 0, 0), "aR": Vector3(-50, 0, 0), "wp": Vector3(70, 0, 0)})], [1.0, _m(crouch, {"tor": Vector3(30, 0, 0), "aR": Vector3(-46, 0, 0), "wp": Vector3(70, 0, 0)})]]
	var hawk := {"hip": Vector3(-10, 0.7, 0), "tor": Vector3(10, 0, 0), "lR": Vector3(-70, 0, 0), "kR": Vector3(4, 0, 0), "lL": Vector3(-30, 0, 0), "kL": Vector3(100, 0, 0), "aR": Vector3(20, 0, -70), "aL": Vector3(20, 0, 70)}
	_lib["*:dive2"] = [[0.0, crouch], [0.25, hawk], [0.5, _m(crouch, {"aR": Vector3(20, 0, -60), "aL": Vector3(20, 0, 60)})], [1.0, crouch]]
	_lib["*:cast2"] = [[0.0, {"tor": Vector3(14, 0, 0), "aR": Vector3(-50, 0, -20), "aL": Vector3(-50, 0, 20)}],
		[0.36, _m(crouch, {"tor": Vector3(30, 0, 0), "aR": Vector3(-60, 0, -30), "eR": Vector3(0, 0, 0), "aL": Vector3(-60, 0, 30), "eL": Vector3(0, 0, 0)})],
		[0.6, {"tor": Vector3(-14, 0, 0), "aR": Vector3(-150, 0, -30), "eR": Vector3(-10, 0, 0), "aL": Vector3(-150, 0, 30), "eL": Vector3(-10, 0, 0)}], [1.0, {"tor": Vector3(-10, 0, 0), "aR": Vector3(-140, 0, -30), "aL": Vector3(-140, 0, 30)}]]
	_lib["*:cry"] = [[0.0, {"tor": Vector3(14, 0, 0), "aR": Vector3(-60, 0, -10), "eR": Vector3(-90, 0, 0), "aL": Vector3(-60, 0, 10), "eL": Vector3(-90, 0, 0)}],
		[0.35, _m(crouch, {"tor": Vector3(24, 0, 0), "aR": Vector3(-60, 0, 10), "eR": Vector3(-110, 0, 0), "aL": Vector3(-60, 0, -10), "eL": Vector3(-110, 0, 0)})],
		[0.5, {"tor": Vector3(-20, 0, 0), "hd": Vector3(-18, 0, 0), "aR": Vector3(-120, 0, -60), "eR": Vector3(-10, 0, 0), "aL": Vector3(-120, 0, 60), "eL": Vector3(-10, 0, 0)}],
		[1.0, {"tor": Vector3(-14, 0, 0), "hd": Vector3(-12, 0, 0), "aR": Vector3(-110, 0, -56), "eR": Vector3(-14, 0, 0), "aL": Vector3(-110, 0, 56), "eL": Vector3(-14, 0, 0)}]]
	# ---- 共用 ----
	# 蓄力：武器收在身後，重心壓低
	for q in [["knight", L, {"tor": Vector3(10, -46, 0), "hd": Vector3(-4, 40, 0), "aR": Vector3(-150, -40, -20), "eR": Vector3(-60, 0, 0), "wp": Vector3(20, 0, 0)}],
			["mage", crouch, {"tor": Vector3(-6, 0, 0), "aR": Vector3(-165, 0, -10), "eR": Vector3(-26, 0, 0), "aL": Vector3(-80, 0, 30), "eL": Vector3(-30, 0, 0)}],
			["elf", R, {}]]:
		var c := _m(q[1], q[2])
		_lib[q[0] + ":charge"] = [[0.0, c], [1.0, c]]
	_lib["elf:charge"] = [[0.0, _lib["elf:l2"][0][1]], [0.6, _lib["elf:l2"][1][1]], [1.0, _lib["elf:l2"][1][1]]]
	_lib["*:dodge"] = [
		[0.0, _m(L, {"tor": Vector3(34, 0, 0), "aR": Vector3(40, 0, -20), "aL": Vector3(40, 0, 20)})],
		[0.6, _m(crouch, {"tor": Vector3(40, 0, 0), "aR": Vector3(50, 0, -24), "aL": Vector3(50, 0, 24)})],
		[1.0, {"tor": Vector3(12, 0, 0)}]]
	_lib["*:hurt"] = [
		[0.0, {"tor": Vector3(-26, 20, 0), "hd": Vector3(-20, 0, 0), "aR": Vector3(-20, 0, -50), "aL": Vector3(-20, 0, 50), "hip": Vector3(-8, -0.08, 0)}],
		[1.0, {}]]
	_lib["*:dead"] = [
		[0.0, {"tor": Vector3(-26, 20, 0), "hd": Vector3(-20, 0, 0)}],
		[0.4, _m(crouch, {"tor": Vector3(30, 0, 0), "hd": Vector3(30, 0, 0), "hip": Vector3(10, -0.42, 0)})],
		[1.0, _m(crouch, {"tor": Vector3(44, 0, 0), "hd": Vector3(40, 0, 0), "hip": Vector3(16, -0.46, 0), "aR": Vector3(-20, 0, -10), "aL": Vector3(-20, 0, 10)})]]
	_lib["*:win"] = [
		[0.0, {}],
		[0.4, {"tor": Vector3(-8, 0, 0), "hd": Vector3(-8, 0, 0), "aR": Vector3(-172, 0, -14), "eR": Vector3(-4, 0, 0), "wp": Vector3(84, 0, 0)}],
		[1.0, {"tor": Vector3(-8, 0, 0), "hd": Vector3(-8, 0, 0), "aR": Vector3(-168, 0, -14), "eR": Vector3(-10, 0, 0), "wp": Vector3(84, 0, 0)}]]
