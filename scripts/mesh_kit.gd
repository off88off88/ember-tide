class_name MeshKit
extends RefCounted
## 用程式堆出低多邊形模型的小工具。顏色寫在頂點上，alpha 小於 1 代表發光。

static var _toon: ShaderMaterial
static var _toon_line: ShaderMaterial
static var _prop: ShaderMaterial

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var _limb := Vector2.ZERO
var _pivot := Vector2.ZERO
var xf := Transform3D.IDENTITY


static func toon(outline := false) -> ShaderMaterial:
	if _toon == null:
		_toon = ShaderMaterial.new()
		_toon.shader = load("res://shaders/toon.gdshader")
		_toon_line = _toon.duplicate()
		var o := ShaderMaterial.new()
		o.shader = load("res://shaders/outline.gdshader")
		_toon_line.next_pass = o
	return _toon_line if outline else _toon


## 場景物件用：擋住主角時會透出
static func prop() -> ShaderMaterial:
	if _prop == null:
		_prop = ShaderMaterial.new()
		_prop.shader = load("res://shaders/prop.gdshader")
	return _prop


func limb(id: int, y := 0.0, z := 0.0) -> MeshKit:
	_limb = Vector2(id, 0)
	_pivot = Vector2(y, z)
	return self


func _tri(a: Vector3, b: Vector3, d: Vector3, na: Vector3, nb: Vector3, nd: Vector3, col: Color) -> void:
	var cr := (b - a).cross(d - a)
	if cr.length_squared() < 1e-12:
		return
	if cr.dot(na + nb + nd) > 0.0:
		var t := b; b = d; d = t
		t = nb; nb = nd; nd = t
	if xf.basis.determinant() < 0.0:
		# 鏡射的零件要把面翻回來
		var q := b; b = d; d = q
		q = nb; nb = nd; nd = q
	for p in [[a, na], [b, nb], [d, nd]]:
		v.append(xf * (p[0] as Vector3))
		n.append((xf.basis * (p[1] as Vector3)).normalized())
		c.append(col)
		uv.append(_limb)
		uv2.append(_pivot)


func _quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, na: Vector3, nb: Vector3, nd: Vector3, ne: Vector3, col: Color) -> void:
	_tri(a, b, d, na, nb, nd, col)
	_tri(a, d, e, na, nd, ne, col)


static func _basis(rot: Vector3) -> Basis:
	return Basis.from_euler(rot * PI / 180.0)


## 方塊；taper 是頂面相對底面的縮放
func box(p: Vector3, s: Vector3, col: Color, rot := Vector3.ZERO, taper := Vector2.ONE) -> MeshKit:
	var b := _basis(rot)
	var h := s * 0.5
	var q := []
	for y in [-1, 1]:
		var tx: float = taper.x if y > 0 else 1.0
		var tz: float = taper.y if y > 0 else 1.0
		q.append(p + b * Vector3(-h.x * tx, h.y * y, -h.z * tz))
		q.append(p + b * Vector3(h.x * tx, h.y * y, -h.z * tz))
		q.append(p + b * Vector3(h.x * tx, h.y * y, h.z * tz))
		q.append(p + b * Vector3(-h.x * tx, h.y * y, h.z * tz))
	for f in [[0, 1, 2, 3, Vector3.DOWN], [4, 5, 6, 7, Vector3.UP], [0, 1, 5, 4, Vector3.FORWARD],
			[2, 3, 7, 6, Vector3.BACK], [1, 2, 6, 5, Vector3.RIGHT], [3, 0, 4, 7, Vector3.LEFT]]:
		var nn: Vector3 = b * (f[4] as Vector3)
		_quad(q[f[0]], q[f[1]], q[f[2]], q[f[3]], nn, nn, nn, nn, col)
	return self


## 圓柱／圓錐，沿 Y 軸
func cyl(p: Vector3, r0: float, r1: float, h: float, col: Color, rot := Vector3.ZERO, sides := 8, sq := Vector2.ONE) -> MeshKit:
	var b := _basis(rot)
	var up := b * Vector3.UP
	var slope := (r0 - r1) / maxf(h, 0.001)
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var d0 := Vector3(sin(a0) * sq.x, 0, cos(a0) * sq.y)
		var d1 := Vector3(sin(a1) * sq.x, 0, cos(a1) * sq.y)
		var n0 := (b * (d0 + Vector3.UP * slope)).normalized()
		var n1 := (b * (d1 + Vector3.UP * slope)).normalized()
		var lo := Vector3.DOWN * h * 0.5
		var hi := Vector3.UP * h * 0.5
		var A := p + b * (d0 * r0 + lo)
		var B := p + b * (d1 * r0 + lo)
		var C := p + b * (d1 * r1 + hi)
		var D := p + b * (d0 * r1 + hi)
		_quad(A, B, C, D, n0, n1, n1, n0, col)
		if r0 > 0.001:
			_tri(p + b * lo, A, B, -up, -up, -up, col)
		if r1 > 0.001:
			_tri(p + b * hi, D, C, up, up, up, col)
	return self


func ball(p: Vector3, r: Vector3, col: Color, rot := Vector3.ZERO, rings := 5, sides := 8, cut := 1.0) -> MeshKit:
	var b := _basis(rot)
	for j in rings:
		var t0 := PI * cut * j / rings
		var t1 := PI * cut * (j + 1) / rings
		for i in sides:
			var a0 := TAU * i / sides
			var a1 := TAU * (i + 1) / sides
			var q := []
			for ta in [[t0, a0], [t0, a1], [t1, a1], [t1, a0]]:
				q.append(Vector3(sin(ta[0]) * sin(ta[1]), cos(ta[0]), sin(ta[0]) * cos(ta[1])))
			var P := []
			var N := []
			for u: Vector3 in q:
				P.append(p + b * (u * r))
				N.append((b * (u / r)).normalized())
			_quad(P[0], P[1], P[2], P[3], N[0], N[1], N[2], N[3], col)
	return self


## 圓環（XY 平面內繞 Z 軸，可用 rot 轉向）
func ring(p: Vector3, r: float, w: float, col: Color, rot := Vector3.ZERO, seg := 12, arc := 360.0) -> MeshKit:
	var b := _basis(rot)
	for i in seg:
		var a := deg_to_rad(arc) * (i + 0.5) / seg
		var l := deg_to_rad(arc) * r / seg * 1.1
		var bb := b * Basis(Vector3.BACK, a)
		var e := bb.get_euler() * 180.0 / PI
		box(p + bb * Vector3(r, 0, 0), Vector3(w, l, w), col, e)
	return self


func mesh() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func node(parent: Node3D, outline := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh()
	mi.material_override = toon(outline)
	parent.add_child(mi)
	return mi
