extends Node3D
# Ochiq dunyo: Temur otda qayerga xohlasa boradi. Yer haqiqiy relyefdan, shaharlar tarixiy joyida.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Olam = preload("res://kod/olam.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Hud = preload("res://kod/dunyo_hud.gd")
const DARAJA := 7 # bo'lak kattaligi 32 m dan 2048 m gacha
const DEVOR := {"shahar": 56.0, "qala": 39.0, "orda": 0.0, "xaroba": 0.0}
const SHAHAR := {
	"shahar": [preload("res://model/shahar.glb"), preload("res://model/shahar_uzoq.glb")], "qala": [preload("res://model/qala.glb"), preload("res://model/qala_uzoq.glb")],
	"orda": [preload("res://model/orda.glb"), preload("res://model/orda_uzoq.glb")], "xaroba": [preload("res://model/xaroba.glb"), preload("res://model/xaroba_uzoq.glb")]}
const DARAXT := [[preload("res://model/daraxt0.glb"), preload("res://model/daraxt0_uzoq.glb")], [preload("res://model/daraxt1.glb"), preload("res://model/daraxt1_uzoq.glb")], [preload("res://model/daraxt2.glb"), preload("res://model/daraxt2_uzoq.glb")]]
const CHEKKA := Vector2(12800, 8540) # dunyo o'lchami, metr
const KUN_YOL := 420.0 # shuncha metr yurilsa bir kun o'tadi
var param := {}
var yer: Node3D
var jch: Node3D
var kam: Camera3D
var ui: Control
var hud: Control
var yer_mat: ShaderMaterial
var yer_mm: MultiMesh
var yer_kp := Vector3(1e9, 0, 0) # bo'laklar oxirgi marta qaysi joydan tanlangan
var yer_ky := 0.0
var bufer := PackedFloat32Array()
var soni := 0
var kadr := 0
# Temur
var tp := Vector2.ZERO
var tv := Vector2.ZERO
var tyon := 0.0
var tfaza := 0.0
var chop := false
var avto := false # ot yo'ldan o'zi yuradi
var kyon := 0.0
var kqiya := 0.05
var kqol := 0.0
var ksurish := Vector2.ZERO
var tuyoq := 0.0
var toxta := 10.0 # sahna boshida (jangdan keyin ham) darrov to'qnashmaslik uchun
var hamroh: Array = [] # [joy, tezlik, yon, faza, rang, tur]
var todalar: Array = [] # {id, davlat, n, yol, u (yo'l bo'yicha metr), t, p, v, yon, hol, faza}
var yaqin := "" # yonidagi joy
var yaqin_toda := {}
var shaharlar := {} # joy -> Node3D
var devorlar: Array = [] # [markaz, radius]
var daraxt_mm: Array[MultiMesh] = []
var katak := {} # Vector2i -> [[tur, Transform3D]]
var katak_m := Vector2i(99999, 0)
var katak_nav: Array[Vector2i] = []
var ot_m := Vector2(1e9, 0)
var ot_i: Image
var ot_t: ImageTexture
var ot_nav := -1
var ot_yangi := Vector2.ZERO
var yol_ch := PackedVector2Array() # tanlangan manzilgacha yo'l
var nishon := Vector2.INF

func _ready() -> void:
	Olam.yer_yukla()
	tp = Vector2(H.s.joyim[0], H.s.joyim[1]) if H.s.joyim.size() == 2 else eshik("kesh")
	_nishon_yol()
	var qara: Vector2 = (yol_ch[mini(2, yol_ch.size() - 1)] if yol_ch.size() else Olam.joy("samarqand")) - tp
	tyon = atan2(-qara.x, -qara.y)
	kyon = tyon
	_yer()
	jch = Jangchilar.new()
	add_child(jch)
	jch.qosh("temur", 0, 1, 0.0)
	jch.qosh("otliq", 0, 30, 0.0)
	jch.qosh("kamonchi", 0, 30, 0.0)
	for r in [1, 2]: jch.qosh("otliq", r, 90, 0.0)
	for i in mini(24, H.jami()):
		var q := tp + _saf(i)
		hamroh.append([q, Vector2.ZERO, tyon, randf(), randf_range(0.72, 1.15), "otliq0" if i * H.jami() < H.s.otliq * mini(24, H.jami()) else "kamonchi0"])
	_todalar()
	_daraxt_tayyorla()
	kam = Camera3D.new()
	kam.near = 0.25
	kam.far = 4200.0
	add_child(kam)
	ui = Ui.ildiz(self)
	hud = Hud.new()
	hud.j = self
	ui.add_child(hud)
	_kamera(10.0)
	_yer_tanla()
	_shaharlar()
	_ot_boshla(tp)
	while ot_nav >= 0: _ot_davom(48)
	_daraxt(400)
	O.fonlar({"kuy": 0.6})

# ---------- Yer ----------
func _yer() -> void:
	var bt := ImageTexture.create_from_image(Olam.bal_i)
	yer = Yer.new()
	add_child(yer)
	var ob: String = ["kunduz", "kunduz", "shom"][int(H.s.kun) % 3]
	yer.tus = Vector3(0.62, 0.64, 0.5)
	yer.quruqlik = 0.6
	ot_i = Image.create_empty(48, 48, false, Image.FORMAT_RGH)
	ot_t = ImageTexture.create_from_image(ot_i)
	yer.olam = {"rang_d": preload("res://rasm/dunyo_r.jpg"), "tur_d": preload("res://rasm/dunyo_m.png"), "bal": ot_t, "yarim": 72.0}
	yer._ot(7)
	yer.burilish = 175.0
	yer._osmon(ob)
	yer.muhit.fog_density = 0.00055 if ob == "kunduz" else 0.0007
	yer.muhit.ambient_light_energy = 1.3
	yer.muhit.fog_aerial_perspective = 0.55
	yer.quyosh.directional_shadow_max_distance = 55.0
	yer_mat = ShaderMaterial.new()
	yer_mat.shader = preload("res://shader/dunyo_yer.gdshader")
	for k: Array in [["bal_x", bt], ["h0", float(Olam.J.h0)], ["qiya_d", preload("res://rasm/dunyo_n.png")], ["tur_d", preload("res://rasm/dunyo_m.png")], ["rang_d", preload("res://rasm/dunyo_r.jpg")],
			["qoya", preload("res://rasm/yer_qoya.jpg")], ["maysa_n", Yer.YER_R.maysa_n], ["sh", Yer.SHOVQIN], ["maysa", Yer.YER_R.maysa], ["quruq", Yer.YER_R.quruq], ["tus", yer.tus], ["quruqlik", 0.6]]: yer_mat.set_shader_parameter(k[0], k[1])
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in 17:
		for i in 17:
			v.append(Vector3(i, 0, j))
			var o := j * 17 + i
			if i < 16 and j < 16: ix.append_array([o, o + 1, o + 17, o + 1, o + 18, o + 17] if (i + j) % 2 else [o, o + 1, o + 18, o, o + 18, o + 17])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	yer_mm = MultiMesh.new()
	yer_mm.transform_format = MultiMesh.TRANSFORM_3D
	yer_mm.use_custom_data = true
	yer_mm.mesh = m
	yer_mm.instance_count = 420
	bufer.resize(420 * 16)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = yer_mm
	mi.material_override = yer_mat
	mi.custom_aabb = AABB(Vector3(-9000, -100, -9000), Vector3(18000, 500, 18000))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

static func _chegara(d: int) -> float: return 84.0 * (1 << d) # shu masofagacha d-darajali bo'lak

func _yer_tanla() -> void: # yaqin joy mayda, uzoq joy yirik bo'laklar; kamera ko'rmaydigani olinmaydi
	var k := Vector2(kam.position.x, kam.position.z)
	yer_kp = kam.position
	yer_ky = kam.rotation.y
	yer_mat.set_shader_parameter("kam", kam.position)
	soni = 0
	var f := Vector2(-sin(kam.rotation.y), -cos(kam.rotation.y))
	for z in range(-3, 3):
		for x in range(-4, 4): _bolak(Vector2(x, z) * 2048.0, DARAJA - 1, k, f)
	yer_mm.buffer = bufer
	yer_mm.visible_instance_count = soni

func _bolak(o: Vector2, d: int, k: Vector2, f: Vector2) -> void:
	var e := 32.0 * (1 << d)
	var m := o + Vector2(e, e) * 0.5 - k
	var uz := Vector2(maxf(absf(m.x) - e * 0.5, 0.0), maxf(absf(m.y) - e * 0.5, 0.0)).length()
	if uz > 4000.0: return
	if uz > 60.0 and f.dot(m) < m.length() * 0.42 - e * 0.75: return # ko'rish burchagidan tashqarida
	if d > 0 and uz < _chegara(d - 1):
		var y := e * 0.5
		_bolak(o, d - 1, k, f)
		_bolak(o + Vector2(y, 0), d - 1, k, f)
		_bolak(o + Vector2(0, y), d - 1, k, f)
		_bolak(o + Vector2(y, y), d - 1, k, f)
		return
	if soni >= 420: return
	var b := soni * 16
	soni += 1
	bufer[b] = e / 16.0
	bufer[b + 3] = o.x
	bufer[b + 5] = 1.0
	bufer[b + 10] = e / 16.0
	bufer[b + 11] = o.y
	bufer[b + 12] = _chegara(d)

# ---------- O't: balandlik oynasi Temur bilan yuradi, har kadrda bir necha qatori hisoblanadi ----------
func _ot_boshla(m: Vector2) -> void:
	ot_yangi = (m / 3.0).round() * 3.0
	ot_nav = 0

func _ot_davom(qator: int) -> void:
	for q in qator:
		if ot_nav < 0: return
		var z := ot_yangi.y + (ot_nav + 0.5) * 3.0 - 72.0
		for i in 48:
			var x := ot_yangi.x + (i + 0.5) * 3.0 - 72.0
			var t := Olam.tur(x, z)
			var y := Olam.bal(x, z)
			var tik := absf(Olam.bal(x + 2.0, z) - y) + absf(Olam.bal(x, z + 2.0) - y)
			ot_i.set_pixel(i, ot_nav, Color(y, clampf(maxf(t.x * 2.0, t.y * 1.4) + (0.6 - t.z) * 0.25 + smoothstep(0.9, 1.7, tik) + smoothstep(85.0, 100.0, y), 0.0, 1.0), 0))
		ot_nav += 1
		if ot_nav >= 48:
			ot_nav = -1
			ot_m = ot_yangi
			ot_t.update(ot_i)
			for m in yer.ot_mat: m.set_shader_parameter("markaz", ot_m)

# ---------- Daraxtlar ----------
func _daraxt_tayyorla() -> void:
	var m := Yer.daraxt_mat()
	for t in 3:
		for u in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = Yer.mesh_ol(DARAXT[t][u])
			mm.instance_count = [[26, 900], [26, 900], [70, 900]][t][u]
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = m
			mi.custom_aabb = AABB(Vector3(-9000, -100, -9000), Vector3(18000, 500, 18000)) if u else AABB()
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if u else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
			daraxt_mm.append(mm)

func _katak_yarat(k: Vector2i) -> void: # 64 m katak: joyi doim bir xil chiqadi
	var g := RandomNumberGenerator.new()
	g.seed = hash(k)
	var r := []
	for i in 16:
		var p := (Vector2(k) + Vector2(g.randf(), g.randf())) * 64.0
		var t := Olam.tur(p.x, p.y)
		var s := g.randf()
		var tur := 2 if g.randf() < 0.62 - t.z * 0.3 else g.randi() % 2
		if t.x > 0.12 or t.y > 0.15 or s > (0.10 + t.z * 0.75 if tur < 2 else 0.35 + t.z * 0.3): continue
		var y := Olam.bal(p.x, p.y)
		if y > 88.0 or absf(Olam.bal(p.x + 3.0, p.y) - y) > 2.6: continue
		var ichida := false
		for q: String in Olam.J.joy: if Olam.joy(q).distance_squared_to(p) < 9500.0: ichida = true
		if ichida: continue
		var b := g.randf_range(6.0, 10.5) if tur < 2 else g.randf_range(0.7, 1.9)
		r.append([tur, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(b, b * g.randf_range(0.9, 1.15), b)), Vector3(p.x, y - 0.12, p.y)), p])
	katak[k] = r

func _daraxt(nechta: int) -> void:
	var m := Vector2i((tp / 64.0).floor())
	if m != katak_m:
		katak_m = m
		katak_nav.clear()
		var R: int = [5, 7, 9][H.s.grafika]
		for z in range(-R, R + 1):
			for x in range(-R, R + 1):
				var k := m + Vector2i(x, z)
				if x * x + z * z <= R * R and not katak.has(k): katak_nav.append(k)
		katak_nav.sort_custom(func(a, b): return (a - m).length_squared() > (b - m).length_squared())
		for k: Vector2i in katak.keys(): if (k - m).length_squared() > (R + 3) * (R + 3): katak.erase(k)
	var bor := not katak_nav.is_empty()
	for i in nechta:
		if katak_nav.is_empty(): break
		_katak_yarat(katak_nav.pop_back())
	if not (bor and katak_nav.is_empty()) and kadr % 24 != 3: return
	var n := [0, 0, 0, 0, 0, 0]
	for l: Array in katak.values():
		for d: Array in l:
			var u := 0 if d[2].distance_squared_to(tp) < (3000.0 if d[0] < 2 else 900.0) else 1
			var o: int = d[0] * 2 + u
			if n[o] < daraxt_mm[o].instance_count:
				daraxt_mm[o].set_instance_transform(n[o], d[1])
				n[o] += 1
	for i in 6: daraxt_mm[i].visible_instance_count = n[i]

# ---------- Shaharlar ----------
func _shaharlar() -> void: # faqat 3 km ichidagilar yuklanadi
	devorlar.clear()
	for k: String in Olam.J.joy:
		var p := Olam.joy(k)
		var uz := p.distance_to(tp)
		var tur: String = Olam.J.joy[k].tur
		if uz < 400.0 and DEVOR[tur] > 0.0: devorlar.append([p, DEVOR[tur]])
		if shaharlar.has(k):
			if uz > 3400.0:
				shaharlar[k].queue_free()
				shaharlar.erase(k)
		elif uz < 3000.0: shaharlar[k] = _shahar(k, p, tur)

func _shahar(k: String, p: Vector2, tur: String) -> Node3D:
	var n := shahar_yasa(tur)
	n.position = Vector3(p.x, Olam.bal(p.x, p.y), p.y)
	n.rotation.y = darvoza(k)
	add_child(n)
	return n

static func shahar_yasa(tur: String) -> Node3D: # yaqin va uzoq modeli bilan; darvoza +z tomonda
	var n := Node3D.new()
	for u in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = Yer.mesh_ol(SHAHAR[tur][u])
		mi.material_override = _shahar_mat()
		if u == 0: mi.visibility_range_end = [260.0, 420.0, 620.0][H.s.grafika]
		else:
			mi.visibility_range_begin = [260.0, 420.0, 620.0][H.s.grafika]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n

static var _sm: StandardMaterial3D
static func _shahar_mat() -> StandardMaterial3D:
	if not _sm:
		_sm = StandardMaterial3D.new()
		_sm.albedo_texture = preload("res://rasm/qala.jpg")
		_sm.albedo_color = Color(0.82, 0.8, 0.77)
		_sm.vertex_color_use_as_albedo = true
		_sm.normal_enabled = true
		_sm.normal_texture = preload("res://rasm/qala_n.jpg")
		_sm.roughness = 0.92
		_sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return _sm

static func darvoza(k: String) -> float: # darvoza eng yaqin yo'lga qaraydi
	for y: Array in Olam.J.yol:
		var i := 2 if y[0] == k else (y.size() - 1 if y[1] == k else -1)
		if i < 0: continue
		var p := Olam.joy(k)
		for s in range(1, y.size() - 2):
			var q: Array = y[i + (s if i == 2 else -s)]
			var f := Vector2(q[0], q[1]) - p
			if f.length() > 70.0: return atan2(f.x, f.y)
	return 0.0

# ---------- Yo'ldagi to'dalar ----------
func _todalar() -> void: # har yo'lda bittadan: uzoqroq oxiridagi davlatniki
	for i in Olam.J.yol.size():
		var y: Array = Olam.J.yol[i]
		var k: String = y[i % 2]
		var d := H.egasi(k)
		var asos: int = int(Olam.J.joy[k].asos)
		if i % 4 == 3: d = "qaroqchi"
		elif d == "temur": continue
		var id := "t%d" % i
		if H.s.todalar.has(id): continue
		var g := RandomNumberGenerator.new()
		g.seed = hash([i, int(H.s.kun / 8.0)])
		var l := PackedVector2Array()
		for q in range(2, y.size()): l.append(Vector2(y[q][0], y[q][1]))
		var u := 0.0
		for q in range(1, l.size()): u += l[q].distance_to(l[q - 1])
		if u < 160.0: continue
		var t := {"id": id, "davlat": d, "n": g.randi_range(5, 12) + int(asos * g.randf_range(0.08, 0.3)) if d != "qaroqchi" else g.randi_range(5, 9) + int(H.s.obro / 6.0), "yol": l, "uz": u, "u": g.randf_range(75.0, u - 75.0), "t": 1.0 if g.randf() < 0.5 else -1.0,
			"p": Vector2.ZERO, "v": Vector2.ZERO, "yon": 0.0, "hol": "yol", "faza": g.randf(), "sovuq": 0.0}
		t.p = _yol_nuqta(t)
		todalar.append(t)

func _yol_nuqta(t: Dictionary) -> Vector2:
	var u: float = t.u
	var l: PackedVector2Array = t.yol
	for i in range(1, l.size()):
		var d := l[i].distance_to(l[i - 1])
		if u <= d: return l[i - 1].lerp(l[i], u / maxf(d, 0.01))
		u -= d
	return l[-1]

func _toda_yur(dt: float) -> void:
	yaqin_toda = {}
	var eng := 45.0
	for t: Dictionary in todalar:
		var uz: float = t.p.distance_to(tp)
		if uz > 700.0:
			if (kadr + t.id.hash()) % 30 == 0: _qadam(t, 5.0, dt * 30.0)
			continue
		t.sovuq -= dt
		var yov: bool = H.dushmanmi(t.davlat)
		if uz < 130.0 and toxta <= 0.0 and t.sovuq <= 0.0 and (yov or t.davlat == "qaroqchi"):
			t.hol = "quv" if t.n * 1.35 >= H.jami() else "qoch"
		elif t.hol != "yol" and uz > 210.0: t.hol = "yol"
		match t.hol:
			"quv": t.v = t.v.move_toward((tp - t.p).normalized() * 14.5, 9.0 * dt)
			"qoch": t.v = t.v.move_toward((t.p - tp).normalized() * 12.5, 9.0 * dt)
			_:
				var o := _yol_nuqta(t)
				if t.p.distance_to(o) > 6.0: t.v = t.v.move_toward((o - t.p).normalized() * 8.0, 9.0 * dt)
				else:
					var oldin: Vector2 = t.p
					_qadam(t, 5.0, dt)
					t.v = (t.p - oldin) / maxf(dt, 0.001)
					t.p = oldin
		if Olam.tur(t.p.x + t.v.x * 0.5, t.p.y + t.v.y * 0.5).x > 0.9: t.v = -t.v * 0.5
		t.p += t.v * dt
		if t.v.length() > 0.5: t.yon = lerp_angle(t.yon, atan2(-t.v.x, -t.v.y), minf(1.0, 5.0 * dt))
		t.faza = fmod(t.faza + dt * t.v.length() * 0.21, 64.0)
		if uz < eng:
			eng = uz
			yaqin_toda = t
		if t.hol == "quv" and uz < 8.0 and toxta <= 0.0: return _toda_oyna(t, true)

func _qadam(t: Dictionary, tez: float, dt: float) -> void:
	t.u += t.t * tez * dt
	if t.u < 70.0 or t.u > t.uz - 70.0: t.t = 1.0 if t.u < 70.0 else -1.0
	t.p = _yol_nuqta(t)

# ---------- Temur va hamrohlar ----------
func _saf(i: int) -> Vector2: # Temurning ikki yonida va ortida: kamera ularni ko'rib turadi
	var f := Vector2(-sin(tyon), -cos(tyon))
	var q := int(i / 4.0)
	return f * (3.6 - 4.6 * q - 1.8 * (i % 2)) + f.orthogonal() * ([-4.2, 4.6, -7.4, 7.8][i % 4] + sin(i * 5.3) * 0.5)

func _tezlik(p: Vector2, v: Vector2) -> float: # tepaga sekin, daryoda juda sekin
	if v.length_squared() < 0.1: return 1.0
	var n := v.normalized()
	var q := (Olam.bal(p.x + n.x * 2.0, p.y + n.y * 2.0) - Olam.bal(p.x, p.y)) / 2.0
	return clampf(1.0 - maxf(0.0, q) * 1.05, 0.0, 1.0) * (1.0 - 0.6 * smoothstep(0.2, 0.5, Olam.tur(p.x, p.y).x))

func _temur(dt: float) -> void:
	var j: Vector2 = hud.joy
	var ist := Vector2.ZERO
	if j.length() > 0.12:
		ist = j.rotated(-kyon) * (23.0 if chop else 12.5)
		ist *= _tezlik(tp, ist)
	elif avto and yol_ch.size():
		ist = (yol_ch[0] - tp).normalized() * (23.0 if chop else 12.5)
		ist *= maxf(0.25, _tezlik(tp, ist))
	else: chop = false
	tv = tv.move_toward(ist, (13.0 if ist.length() > tv.length() else 22.0) * dt)
	var y := tp + tv * dt
	if Olam.tur(y.x + tv.x * 0.25, y.y + tv.y * 0.25).x > 0.92: # dengiz: qirg'oq bo'ylab sirg'aladi
		if Olam.tur(tp.x + signf(tv.x) * 3.0, tp.y).x < 0.92: y = Vector2(tp.x + tv.x * dt, tp.y)
		elif Olam.tur(tp.x, tp.y + signf(tv.y) * 3.0).x < 0.92: y = Vector2(tp.x, tp.y + tv.y * dt)
		else:
			y = tp
			tv = Vector2.ZERO
	y = _devor(y)
	for d: Array in katak.get(Vector2i((y / 64.0).floor()), []): # daraxt tanasiga urilmaydi, yonidan o'tadi
		if d[0] < 2 and d[2].distance_squared_to(y) < 1.7: y = d[2] + (y - d[2]).normalized() * 1.31
	y = y.clamp(Vector2(-6350, -4220), Vector2(6350, 4220))
	H.s.yol = float(H.s.yol) + tp.distance_to(y)
	if H.s.yol > KUN_YOL:
		H.s.yol = 0.0
		H.kunlar(1)
		if H.boj(): hud.xabar("%d-kun. Boj: +%d oltin" % [H.s.kun, H.boj()], true)
	tp = y
	if tv.length() > 0.5: tyon = lerp_angle(tyon, atan2(-tv.x, -tv.y), minf(1.0, 6.0 * dt))
	tfaza = fmod(tfaza + dt * tv.length() * (0.21 if tv.length() < 14.0 else 0.17), 64.0)
	tuyoq += dt * tv.length() * 0.36
	if tuyoq > 1.0:
		tuyoq -= 1.0
		O.chal("tuyoq", 0.4)

func _devor(p: Vector2) -> Vector2:
	for d: Array in devorlar:
		var f: Vector2 = p - d[0]
		if f.length() < d[1]: p = d[0] + f.normalized() * d[1]
	return p

func _chiz(dt: float) -> void:
	jch.asl = tp
	jch.boshla()
	var kp := Vector2(kam.position.x, kam.position.z)
	var kf := Vector2(-sin(kam.rotation.y), -cos(kam.rotation.y))
	var ty := Olam.bal(tp.x, tp.y) - 0.7 * smoothstep(0.3, 0.55, Olam.tur(tp.x, tp.y).x)
	jch.chiz("temur0", 0, tp.x, ty, tp.y, tyon, 1.03, Olam.bal(tp.x + 1.0, tp.y) - ty, Olam.bal(tp.x, tp.y + 1.0) - ty, 1.0, tfaza, minf(1.0, tv.length() / 8.0), 0.0, 0.0)
	for i in hamroh.size():
		var h: Array = hamroh[i]
		var m: Vector2 = tp + _saf(i) - h[0]
		var ist := m * 1.4 + tv * 0.55 if m.length() > 0.9 or tv.length() > 1.0 else Vector2.ZERO
		h[1] = h[1].move_toward(ist.limit_length(27.0), 18.0 * dt)
		h[0] = _devor(h[0] + h[1] * dt)
		if m.length() > 90.0: h[0] = tp + _saf(i)
		var tz: float = h[1].length()
		if tz > 0.8: h[2] = lerp_angle(h[2], atan2(-h[1].x, -h[1].y), minf(1.0, 5.0 * dt))
		h[3] = fmod(h[3] + dt * tz * (0.21 if tz < 14.0 else 0.17), 64.0)
		_ot_chiz(h[5], h[0], h[2], h[4], h[3], tz, kp, kf)
	for t: Dictionary in todalar:
		var uz: float = t.p.distance_to(kp)
		if uz > 420.0 or (uz > 40.0 and (t.p - kp).dot(kf) < 0.0): continue
		var f := Vector2(-sin(t.yon), -cos(t.yon))
		for i in mini(18, t.n):
			var q: Vector2 = t.p - f * (4.0 * int(i / 3.0)) + f.orthogonal() * (((i % 3) - 1) * 3.0 + sin(i * 7.1) * 0.6)
			_ot_chiz("otliq1" if t.davlat == "qaroqchi" or H.dushmanmi(t.davlat) else "otliq2", q, t.yon, 0.75 + fmod(i * 0.37, 0.4), t.faza + i * 0.31, t.v.length(), kp, kf)
	jch.tugat()

func _ot_chiz(kal: String, p: Vector2, yon: float, rang: float, faza: float, tz: float, kp: Vector2, kf: Vector2) -> void:
	var f := p - kp
	var uz := f.length()
	if uz < 3.4 or (uz > 9.0 and f.dot(kf) < 0.0): return
	var y := Olam.bal(p.x, p.y)
	var dr := Jangchilar.daraja(uz)
	var qx := 0.0
	var qz := 0.0
	if dr < 2:
		qx = Olam.bal(p.x + 1.0, p.y) - y
		qz = Olam.bal(p.x, p.y + 1.0) - y
	jch.chiz(kal, dr, p.x, y - 0.7 * smoothstep(0.3, 0.55, Olam.tur(p.x, p.y).x), p.y, yon, 1.0, qx, qz, rang, faza, minf(1.0, tz / 7.5), 0.0, 0.0)

func _kamera(dt: float) -> void:
	var sez: float = 0.004 * H.s.sezgir
	kyon -= ksurish.x * sez
	kqiya = clampf(kqiya + ksurish.y * sez * 0.6, -0.22, 0.75)
	kqol = 2.2 if ksurish.length() > 0.5 else kqol - dt
	if kqol < 0.0:
		kqiya = lerpf(kqiya, 0.05, minf(1.0, 0.8 * dt))
		var fr := wrapf(tyon - kyon, -PI, PI)
		if tv.length() > 2.0 and absf(fr) < 2.2: kyon += fr * minf(1.0, 1.3 * dt)
	ksurish = Vector2.ZERO
	var f := Vector2(-sin(kyon), -cos(kyon))
	var k := tp - f * (5.6 + tv.length() * 0.05) * cos(kqiya) + f.orthogonal() * -0.9
	var ty := Olam.bal(tp.x, tp.y)
	var y := maxf(ty + 3.0 + 6.0 * sin(kqiya), Olam.bal(k.x, k.y) + 1.1)
	# qiyalikda keskin sakramaslik uchun balandlik yumshoq ergashadi
	kam.position = Vector3(k.x, lerpf(kam.position.y, y, minf(1.0, 9.0 * dt)), k.y)
	kam.position.y = maxf(kam.position.y, Olam.bal(k.x, k.y) + 0.8)
	kam.fov = lerpf(kam.fov, 58.0 + tv.length() * 0.6, minf(1.0, 2.5 * dt))
	var q := tp + f * 9.0 + f.orthogonal() * -0.4
	kam.look_at(Vector3(q.x, lerpf(ty, Olam.bal(q.x, q.y), 0.4) + 2.0 - 3.5 * kqiya, q.y))
	kam.v_offset = sin(tfaza * TAU) * 0.025 * minf(1.0, tv.length() / 8.0)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	kadr += 1
	toxta -= dt
	_temur(dt)
	_kamera(dt)
	_toda_yur(dt)
	_chiz(dt)
	if kam.position.distance_squared_to(yer_kp) > 25.0 or absf(wrapf(kam.rotation.y - yer_ky, -PI, PI)) > 0.13: _yer_tanla()
	var ol := tp + tv * 1.2 - Vector2(sin(kyon), cos(kyon)) * 22.0
	if ot_nav < 0 and ol.distance_to(ot_m) > 14.0: _ot_boshla(ol)
	_ot_davom(2)
	_daraxt(2)
	if kadr % 40 == 0: _shaharlar()
	if kadr % 10 == 0:
		yaqin = ""
		var eng := 95.0
		for k: String in Olam.J.joy:
			if k == "husayn": continue
			var d := Olam.joy(k).distance_to(tp)
			if d < eng:
				eng = d
				yaqin = k
		while yol_ch.size() and yol_ch[0].distance_to(tp) < 16.0: yol_ch.remove_at(0)
		if yol_ch.is_empty(): avto = false
	if kadr % 900 == 0: _saqla()

func _saqla() -> void:
	H.s.joyim = [tp.x, tp.y]
	H.saqla()

func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_PAUSED and hud: _saqla()

func _nishon_yol() -> void:
	yol_ch.clear()
	nishon = Vector2.INF
	if H.s.nishon == "" or not Olam.J.joy.has(H.s.nishon): return
	nishon = Olam.joy(H.s.nishon)
	yol_ch = Olam.yol_chiziq(Olam.yol_top(Olam.yaqin_joy(tp), H.s.nishon))
	var i := 0 # yo'lning eng yaqin nuqtasidan boshlaymiz
	for q in yol_ch.size(): if yol_ch[q].distance_squared_to(tp) < yol_ch[i].distance_squared_to(tp): i = q
	yol_ch = yol_ch.slice(i)
	for n: String in Olam.J.joy: _aylan(Olam.joy(n), DEVOR[Olam.J.joy[n].tur], darvoza(n), n == H.s.nishon)

func _aylan(c: Vector2, r: float, dv: float, oxiri: bool) -> void: # shahar ichidan o'tgan yo'l devorni aylanib o'tadi, manzilda darvozaga boradi
	r += 12.0
	var a := -1
	var b := -1
	for i in yol_ch.size():
		if yol_ch[i].distance_to(c) < r:
			if a < 0: a = i
			b = i
	if a < 0: return
	var k0 := ((yol_ch[a - 1] if a > 0 else tp) - c).angle()
	var k1 := PI / 2 - dv if oxiri else (yol_ch[mini(b + 1, yol_ch.size() - 1)] - c).angle()
	var y := yol_ch.slice(0, a)
	var f := wrapf(k1 - k0, -PI, PI)
	var n := maxi(1, int(absf(f) / 0.35))
	for i in n + 1: y.append(c + Vector2.from_angle(k0 + f * i / n) * r)
	if not oxiri: y.append_array(yol_ch.slice(b + 1))
	yol_ch = y

static func eshik(k: String) -> Vector2: # shahar darvozasi oldi
	var a := darvoza(k)
	return Olam.joy(k) + Vector2(sin(a), cos(a)) * (DEVOR[Olam.J.joy[k].tur] + 24.0 if DEVOR[Olam.J.joy[k].tur] > 0.0 else 62.0)

# ---------- Uchrashuvlar ----------
func orqaga() -> void: och("qarorgoh")

func och(nom: String, p := {}) -> void:
	_saqla()
	p.dunyo = true
	H.asosiy.och(nom, p)

func _buyruq(n: String) -> void:
	match n:
		"xarita": och("xarita")
		"uy": och("qarorgoh")
		"chop": chop = not chop
		"avto": avto = not avto and yol_ch.size() > 0
		"ish":
			if not yaqin_toda.is_empty(): _toda_oyna(yaqin_toda, false)
			elif yaqin != "": _joy_oyna(yaqin)

func _oyna(sarlavha: String) -> Array:
	hud.toxtat()
	get_tree().paused = true
	var o := Ui.oyna(ui, sarlavha)
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	return o

func _yop(o: Array) -> void:
	get_tree().paused = false
	toxta = maxf(toxta, 1.0)
	o[0].queue_free()

func _toda_oyna(t: Dictionary, bostirdi: bool) -> void:
	var d: Dictionary = Olam.J.davlat[t.davlat]
	var o := _oyna("%s: %d otliq" % [d.nom, t.n])
	var v: VBoxContainer = o[1]
	v.add_child(Ui.matn(("Yo'lingizni to'sishdi! " if bostirdi else "") + "Ular %d kishi, siz %d. Munosabat: %s." % [t.n, H.jami(), soz(t.davlat)], 620, 24))
	v.add_child(Ui.tugma("Jang qilish", func():
		_yop(o)
		H.toda = {"id": t.id, "nom": d.nom + " to'dasi", "davlat": t.davlat, "n": t.n}
		och("jang", {"joy": "toda"}), 620))
	if bostirdi:
		var n := 6 + int(t.n * 1.5)
		var b := Ui.tugma("To'lov berib o'tish (%d oltin)" % n, func():
			H.s.oltin -= n
			t.hol = "yol"
			t.sovuq = 40.0
			toxta = 3.0
			_yop(o), 620)
		b.disabled = H.s.oltin < n
		v.add_child(b)
		v.add_child(Ui.tugma("Otni qo'yib qochish (bir-ikki askar qolib ketadi)", func():
			var q := mini(maxi(1, int(H.jami() * 0.12)), maxi(0, H.jami() - 3))
			var k := mini(q, H.s.kamonchi)
			H.s.kamonchi -= k
			H.s.otliq -= q - k
			for i in mini(q, hamroh.size()): hamroh.pop_back()
			t.hol = "yol"
			t.sovuq = 25.0
			tp = _devor(tp + (tp - t.p).normalized() * 70.0) if Olam.tur((tp + (tp - t.p).normalized() * 70.0).x, (tp + (tp - t.p).normalized() * 70.0).y).x < 0.5 else tp
			toxta = 4.0
			hud.xabar("%d askar yo'qotdingiz" % q, false)
			_yop(o), 620))
	else: v.add_child(Ui.tugma("Tegmaslik", func(): _yop(o), 620))

static func soz(d: String) -> String:
	var m := H.munosabat(d)
	return "do'st" if m >= 50 else ("yaxshi" if m >= 15 else ("betaraf" if m >= -30 else "dushman"))

func _joy_oyna(k: String) -> void:
	var maxsus := {"balx": "husayn"}
	var j: Dictionary = Olam.J.joy[k]
	var x: String = maxsus.get(k, k)
	var o := _oyna(j.nom)
	var v: VBoxContainer = o[1]
	var yop := func(): _yop(o)
	if H.meniki(k):
		v.add_child(Ui.matn("Bu shahar sizniki. Kuniga %d oltin boj beradi." % j.boj if k != "kesh" else "Uyingiz: barloslar yurti. Kuniga %d oltin." % j.boj, 640, 24))
		v.add_child(Ui.tugma("Qarorgoh: askar yollash", func():
			yop.call()
			och("qarorgoh"), 640))
	elif H.JOY.has(x):
		v.add_child(Ui.matn("%s\n\nDushman: taxminan %d kishi. Siz: %d." % [H.JOY[x].izoh, H.soni(x), H.jami()], 660, 24))
		if x == "husayn":
			var ish := func(xabar: String):
				_saqla()
				hud.xabar(xabar, true)
				yop.call()
			if not H.s.ittifoq:
				v.add_child(Ui.tugma("Ittifoq taklif qilish (o'ljaning yarmi uniki)", func():
					H.s.ittifoq = true
					ish.call("Husayn bilan ittifoqdasiz"), 660))
			else:
				v.add_child(Ui.matn("Ittifoqdasiz. Ishonchi: %d. 60 dan oshsa jangga darrov kiradi, past bo'lsa chetda turib, kim yutishini kutadi." % H.s.husayn, 660, 22))
				var sg := Ui.tugma("Sovg'a berish (40 oltin, +15 ishonch)", func():
					H.s.oltin -= 40
					H.s.husayn = mini(100, H.s.husayn + 15)
					ish.call("Husaynning ishonchi: %d" % H.s.husayn), 660)
				sg.disabled = H.s.oltin < 40 or H.s.husayn >= 100
				v.add_child(sg)
				v.add_child(Ui.tugma("Ittifoqni buzish", func():
					H.s.ittifoq = false
					H.s.husayn = maxi(0, H.s.husayn - 25)
					ish.call("Ittifoq buzildi"), 660))
		v.add_child(Ui.tugma("Unga hujum qilish" if x == "husayn" else "Jangga!", func():
			yop.call()
			och("jang", {"joy": x}), 660))
	else:
		var d := H.egasi(k)
		var dn: Dictionary = Olam.J.davlat[d]
		var g := H.garnizon(k)
		v.add_child(Ui.matn("%s\n\nEgasi: %s (%s), munosabat: %s.\nHimoyachilar: %d. Siz: %d.%s\nOlsangiz: kuniga %d oltin boj." % [j.izoh, dn.nom, dn.hukmdor, soz(d), g, H.jami(), " Maydonga bir yo'la 150 tasi chiqadi." if g > 150 else "", j.boj], 700, 23))
		if H.taslim(k):
			v.add_child(Ui.tugma("Taslim bo'lishni talab qilish (jangsiz)", func():
				H.munosabat_ozgar(d, -30)
				H.egalla(k)
				H.s.obro += 4
				_saqla()
				O.chal("karnay", 0.9, 1.2)
				hud.xabar("%s darvozasini ochdi! Shahar sizniki" % j.nom, true)
				yop.call(), 700))
		v.add_child(Ui.tugma("Hujum qilish", func():
			yop.call()
			och("jang", {"joy": k}), 700))
		var s := Ui.tugma("Hukmdorga sovg'a (50 oltin, munosabat +20)", func():
			H.s.oltin -= 50
			H.munosabat_ozgar(d, 20)
			_saqla()
			hud.xabar("%s bilan munosabat: %s" % [dn.nom, soz(d)], true)
			yop.call(), 700)
		s.disabled = H.s.oltin < 50 or H.munosabat(d) >= 100
		v.add_child(s)
	v.add_child(Ui.tugma("Yo'lda davom etish", yop, 640))
