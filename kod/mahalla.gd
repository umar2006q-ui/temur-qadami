extends Node3D
# Qishloq va shaharlarning atrofi: hovlilar, ko'chalar, dalalar, bog' va teraklar. Joylashuvini asbob/mahalla.py tayyorlaydi.
# Hovlilar o'z joyining balandligida turadi, katta yo'l va suv ustiga tushgani qo'yilmaydi. Dalani yer va o't shaderi chizadi (shader/dala.gdshaderinc)
const Olam = preload("res://kod/olam.gd")
const Yer = preload("res://kod/yer.gd")
const Din = preload("res://kod/din.gd")
const NOM := ["hovli0", "hovli1", "hovli2", "hovli3", "hovli4", "hovli5", "hovli6", "hovli7", "bozor", "xirmon", "hovli8", "hovli9", "hovli10", "masjidcha", "butxona", "cherkovcha", "cherkovx"]
const Jangchilar = preload("res://kod/jangchilar.gd")
const N := 6 # shader bir vaqtda ko'radigan joylar
static var J: Dictionary
var joylar := {} # nom -> {c, a, q: joylashuv, uy: [[model, joyi, burchak, balandlik]], kat: 64 m katak -> daraxtlar}
var mm: Array = [] # har modelning yaqin va uzoq MultiMeshi
var matlar: Array = []
var yaqin: Array = [] # shaderdagi joylar, eng yaqini birinchi
var oxirgi := Vector2.INF
var kor: Array = [] # atrofdagi hovlilar: [model, yaqin yoki uzoq, joylashuvi, joyi]
const UZOQ := 1000.0 # bundan narida hovli bir necha piksel

func _init() -> void:
	if J.is_empty(): J = JSON.parse_string(FileAccess.get_file_as_string("res://malumot/mahalla.json"))

func boshla(mat: Material, rus: Material) -> void:
	for nom: String in NOM:
		var q := []
		for u in 2:
			var m := MultiMesh.new()
			m.transform_format = MultiMesh.TRANSFORM_3D
			m.mesh = Yer.mesh_ol(load("res://model/%s%s.glb" % [nom, ["", "_uzoq"][u]]))
			m.instance_count = [30, 260][u]
			m.visible_instance_count = 0
			var i := MultiMeshInstance3D.new()
			i.multimesh = m
			i.material_override = rus if nom in ["hovli8", "hovli9", "hovli10", "cherkovx"] else mat
			i.custom_aabb = Yer.CHEKSIZ
			if u: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(i)
			q.append(m)
		mm.append(q)

func qosh(nom: String, tur: String, c: Vector2, a: float) -> void:
	if not J.has(tur): return
	joylar[nom] = {"c": c, "a": a, "q": J[tur], "uy": [], "kat": {}, "tayyor": false, "tur": tur, "ib": []}
	var R: float = J[tur].R # atrofi sug'oriladi: o't va daraxt ko'proq o'sadi
	var k := Olam.K * 2.0
	for z in range(int(-R / k), int(R / k) + 1):
		for x in range(int(-R / k), int(R / k) + 1):
			var p := c + Vector2(x, z) * k
			Olam.yashart(p.x, p.y, 0.85 * smoothstep(R, R * 0.62, c.distance_to(p)))

static func dunyo(j: Dictionary, x: float, z: float) -> Vector2: return j.c + Vector2(x, z).rotated(-j.a)

func _yasa(j: Dictionary) -> void:
	j.tayyor = true
	var yl := [] # yaqindan o'tgan katta yo'llar
	for y: Array in Olam.J.yol:
		for i in range(3, y.size()):
			var a := Vector2(y[i - 1][0], y[i - 1][1])
			var b := Vector2(y[i][0], y[i][1])
			if Geometry2D.get_closest_point_to_segment(j.c, a, b).distance_to(j.c) < j.q.R + 20.0: yl.append([a, b])
	var qosh_ := joylar.values().filter(func(o): return o != j and o.c.distance_to(j.c) < o.q.R + j.q.R) # yaqin qo'shnilar yerni teng bo'lishadi
	for u: Array in j.q.uy:
		var p := dunyo(j, u[1], u[2])
		if qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p) + 12.0): continue
		if Olam.tur(p.x, p.y).x > 0.08 or yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < (21.0 if u[0] != "bozor" else 8.5)): continue
		var past := 1e9
		var tepa := -1e9
		for e: Vector2 in [Vector2(-9, -8), Vector2(9, -8), Vector2(9, 8), Vector2(-9, 8)]:
			var h := Olam.bal(p.x + e.x, p.y + e.y)
			past = minf(past, h)
			tepa = maxf(tepa, h)
		if tepa - past > (1.3 if u[0] in ["hovli6", "hovli7"] else 2.5): continue
		j.uy.append([NOM.find(u[0]), p, j.a + u[3], (past + tepa) / 2.0 - (0.2 if tepa - past > 0.3 else 0.02), u[0]])
	_ibodatxona(j, yl, qosh_)
	for d: Array in j.q.dar:
		var p := dunyo(j, d[1], d[2])
		if j.ib.any(func(b): return b[0].distance_to(p) < 14.0): continue # ibodat maydonida daraxt bo'lmaydi
		if not qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p)) and not yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 6.0):
			j.kat.get_or_add(Vector2i((p / 64.0).floor()), []).append([int(d[0]), p, d[3]])

func _ibodatxona(j: Dictionary, yl: Array, qosh_: Array) -> void: # ko'chaga yaqin bo'sh joyga quriladi; yonida saf tortiladigan maydoni bor
	var sh: String = Olam.yaqin_joy(j.c)
	var n: String = Din.din(sh)
	j["din"] = n
	var b := Din.bino(n, j.tur)
	if b == "": return
	var katta: bool = j.q.R > 150.0
	var yon := Din.yon(n, j.c)
	if j.tur in ["qishloq1", "rqishloq1", "xqishloq1"]: # bu qishloq modelining o'zida bor
		j.ib.append([dunyo(j, 0.0, -8.0), yon])
		return
	var old := Vector2(sin(yon), cos(yon)) # eshik tomoni
	for i in 520:
		var r: float = lerpf(76.0 if katta else 30.0, j.q.R * 0.72, fposmod(i * 0.618, 1.0) * minf(1.0, 0.3 + i / 120.0))
		var a := i * 2.4
		var l := Vector2(sin(a), cos(a)) * r
		var p := dunyo(j, l.x, l.y)
		var m: Vector2 = p + old * (Din.JOYI[b] + 1.0)
		if not katta and absf(l.x) < 47.0 and absf(l.y) < 38.0: continue
		if j.ib.any(func(q): return q[0].distance_to(p) < 150.0): continue
		if Olam.tur(p.x, p.y).x > 0.05 or Olam.tur(m.x, m.y).x > 0.05: continue
		if qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p) + 12.0): continue
		if j.uy.any(func(u): return u[1].distance_to(p) < (18.5 if i < 340 else 16.0) or u[1].distance_to(m) < 13.5): continue
		if yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 17.0): continue
		var kd := 1e9
		var ml: Vector2 = (m - j.c).rotated(j.a)
		for k: Array in j.q.kocha: for e in range(1, k.size()):
			var x := Vector2(k[e - 1][0], k[e - 1][1])
			var y := Vector2(k[e][0], k[e][1])
			kd = minf(kd, minf(Geometry2D.get_closest_point_to_segment(l, x, y).distance_to(l), Geometry2D.get_closest_point_to_segment(ml, x, y).distance_to(ml) + 5.0))
		if kd < 10.5 or kd > (30.0 if i < 160 else 60.0): continue
		var h := PackedFloat32Array()
		for e: Vector2 in [Vector2(-7, -7), Vector2(7, -7), Vector2(7, 7), Vector2(-7, 7), Vector2(0, 11)]: h.append(Olam.bal((p + e.rotated(-yon)).x, (p + e.rotated(-yon)).y))
		var s := Array(h)
		if s.max() - s.min() > (1.3 if i < 200 else 2.0 if i < 340 else 2.8): continue
		j.uy.append([NOM.find(b), p, yon, (s.max() + s.min()) / 2.0 + 0.1, b])
		j.ib.append([p + old * Din.JOYI[b], yon])
		if not katta or j.ib.size() > 1: return

func katakda(k: Vector2i) -> Array: # shu katakka tegadigan joylar
	var o := Vector2(k) * 64.0 + Vector2(32, 32)
	var r := []
	for j: Dictionary in joylar.values():
		if j.c.distance_to(o) > j.q.R + 48.0: continue
		if not j.tayyor: _yasa(j)
		r.append(j)
	return r

func tosiq(k: Vector2i, ts: RefCounted, tos: Dictionary) -> void: # hovli devorlari daraxtlar bilan bitta katakda turadi
	var o := Rect2(Vector2(k) * 64.0, Vector2(64, 64)).grow(3.0)
	for j: Dictionary in katakda(k):
		for u: Array in j.uy:
			if not o.grow(14.0).has_point(u[1]): continue
			for t: Array in tos[u[4]]:
				var p: Vector2 = u[1] + Vector2(t[0], t[1]).rotated(-u[2])
				if o.grow(maxf(t[2], t[3])).has_point(p): ts.qosh(p, t[2], t[3], u[2] + t[4], u[3] + t[5])

func chiz(kp: Vector2, kf: Vector2) -> void: # uzoq hovlilardan faqat kamera oldidagilari chiziladi
	var n := []
	for i in NOM.size(): n.append([0, 0])
	for u: Array in kor:
		if u[1] == 1:
			var f: Vector2 = u[3] - kp
			if f.dot(kf) < f.length() * 0.4 - 14.0: continue
		var s: Array = n[u[0]]
		var m: MultiMesh = mm[u[0]][u[1]]
		if s[u[1]] >= m.instance_count: continue
		m.set_instance_transform(s[u[1]], u[2])
		s[u[1]] += 1
	for i in NOM.size(): for u in 2: mm[i][u].visible_instance_count = n[i][u]

func yangila(tp: Vector2) -> void:
	if oxirgi.distance_to(tp) < 6.0: return
	oxirgi = tp
	kor.clear()
	var soni := []
	for i in NOM.size(): soni.append(0)
	var L: float = Jangchilar.lod
	var tr := []
	for k: String in joylar:
		var j: Dictionary = joylar[k]
		var uz: float = j.c.distance_to(tp)
		if uz > 2600.0: continue
		tr.append([uz - j.q.R, k])
		if uz > j.q.R + UZOQ: continue
		if not j.tayyor: _yasa(j)
		for u: Array in j.uy:
			var d2: float = u[1].distance_squared_to(tp)
			if d2 > UZOQ * UZOQ: continue
			var yq := 0 if d2 < 5600.0 * L * L and soni[u[0]] < mm[u[0]][0].instance_count else 1
			if yq == 0: soni[u[0]] += 1
			kor.append([u[0], yq, Transform3D(Basis(Vector3.UP, u[2]), Vector3(u[1].x, u[3], u[1].y)), u[1]])
	tr.sort()
	yaqin.clear()
	var jo := PackedVector4Array()
	var jr := PackedVector4Array()
	for i in N:
		if i >= tr.size():
			jo.append(Vector4(1e7, 1e7, 1, 0))
			jr.append(Vector4(0, 1, 0, 0))
			continue
		yaqin.append(tr[i][1])
		var j: Dictionary = joylar[tr[i][1]]
		jo.append(Vector4(j.c.x, j.c.y, cos(j.a), sin(j.a)))
		jr.append(Vector4(j.q.q, j.q.R, 0, 0))
	for m: ShaderMaterial in matlar:
		m.set_shader_parameter("jo", jo)
		m.set_shader_parameter("jr", jr)
