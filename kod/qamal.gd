extends Node3D
# Qamal: devor, darvoza, manjaniq, narvon va qulagan bo'laklar fizikasi. Jang qoidalari kod/jang.gd da.
const Siqiq = preload("res://kod/siqiq.gd")
const O = preload("res://kod/ovoz.gd")
const Yer = preload("res://kod/yer.gd")
const Dunyo = preload("res://kod/dunyo.gd")
const H = preload("res://kod/holat.gd")
const ZD := -42.0 # devor o'qi
const HD := 7.5 # devor usti
const T := 2.6 # devorning yarim qalinligi (odam bilan)
const EN := 14.0 # bo'lak eni
const DAR := 8 # darvoza bo'lagi
const TESHIK := 2.8 # yoriq va darvozaning yarim eni
const NARX := {"manjaniq": 90, "narvon": 25, "taran": 140}
const KOP := {"manjaniq": 3, "narvon": 6, "taran": 1}
const OGIR := 9.8
const YOGOCH := ["manjaniq", "yelka", "narvon", "taran", "bolta"] # hamma o'lkada bir xil
const JISM := 130
const OLCHAM := [0.24, 0.4, 0.62, 0.9]
var j: Node3D # jang.gd
var yer: Node3D
var jon := PackedFloat32Array()
var hol := PackedInt32Array() # 0 butun, 1 shikastlangan, 2 yo'l ochilgan
var mi: Array[MeshInstance3D] = []
var eshik: Array[Node3D] = []
var och_t := 0.0 # ichkaridan darvozani ochish
var nishon := DAR + 1
var mashina: Array = [] # [tugun, yelka, vaqt, otildimi]
var taran: Node3D # qo'chqor: darvozagacha yuradi va uni uradi
var tar := {"jon": 100.0, "z": 16.0, "f": 0.0, "v": 0.0} # f: zarba fazasi, v: tezligi
var narvon := 0 # hali qo'yilmagan narvonlar
var narvonlar: Array = [] # [x, navbat]
var tosh: Array = [] # uchayotgan: [bosh, tezlik, t, davom, bo'lak yoki -1]
var tosh_mm: MultiMesh
var xalq: Array = [] # maydondagi shaharliklar: {p, uy, qoch, yon, f, v, t, r, kal}
var parcha: Array = [] # qulayotgan devorlar: [jism, vaqt]
var yong: Array[Vector3] = [] # yonayotgan uylar
var olka := "" # o'lka me'morchiligi: kod/dunyo.gd USLUB
var uslub := "" # "x": Xitoy shahri, "r": shimol shahri
var zina: Array[Node3D] = []

static func x_ol(i: int) -> float: return (i - DAR) * EN
static func bolak(x: float) -> int: return clampi(roundi(x / EN) + DAR, 0, DAR * 2)
static func tomon(p: Vector2) -> int: return 1 if p.y > ZD else -1

func _model(n: String, o: Node3D, p := Vector3.ZERO, uz := "") -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Yer.mesh_ol(load("res://model/qamal%s_%s.glb" % ["" if n in YOGOCH else uslub, n]))
	m.material_override = Dunyo._shahar_mat() if n in YOGOCH else mat()
	m.position = p
	if uz: # uzoq modeli bilan
		var q := _model(uz, o, p)
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.visibility_range_begin = 130.0
		m.visibility_range_end = 130.0
	o.add_child(m)
	return m

func mat() -> ShaderMaterial: return Dunyo._shahar_mat(1 if uslub == "r" else Dunyo.qator(olka) if olka else 0)

func qur() -> void:
	if j.param.joy != "husayn": uslub = {"xitoy": "x", "rus": "r"}.get(Dunyo.qolip(j.param.joy), "")
	if uslub == "" and j.param.joy != "husayn": olka = Dunyo.uslub(j.param.joy)
	for i in DAR * 2 + 1:
		jon.append(260.0 if i == DAR else 100.0)
		hol.append(0)
		mi.append(_model("darvoza" if i == DAR else "devor0", self, Vector3(x_ol(i), 0, ZD)))
		if i % 2 and i != DAR:
			var bx := x_ol(i) + (EN / 2 if i > DAR else -EN / 2)
			_model("burj", self, Vector3(bx, 0, ZD))
			yer.tos.qosh(Vector2(bx, ZD + 1.6), 3.4, 0.0, 0.0, HD + 1.0)
	for q: float in [-1.0, 1.0]:
		var e := Node3D.new()
		e.position = Vector3(q * 3.24, 0, ZD - 0.6)
		_model("eshik", e).rotation.y = 0.0 if q < 0 else PI
		add_child(e)
		eshik.append(e)
		var z := _model("zina", self, Vector3(q * 9.5, 0, ZD - 3.1))
		z.rotation.y = 0.0 if q > 0 else PI
		zina.append(z)
		yer.tos.qosh(Vector2(q * 14.5, ZD - 3.1), 5.0, 0.95, 0.0, HD * 0.5)
	var sh := _model("shahar", self, Vector3.ZERO, "shahar_uzoq")
	if uslub == "r" and Dunyo.Olam.J.joy[j.param.joy].davlat in Dunyo.SHIMOL: # cherkov o'rnida masjid
		var mt: ShaderMaterial = Dunyo._shahar_mat(1).duplicate()
		mt.set_shader_parameter("yashir", PackedVector3Array([Vector3(-30, -121, 14), Vector3.ZERO, Vector3.ZERO]))
		for u: MeshInstance3D in [sh] + sh.get_parent().find_children("*", "MeshInstance3D", false, false).filter(func(m): return m.mesh == Yer.mesh_ol(load("res://model/qamalr_shahar_uzoq.glb"))): u.material_override = mt
		Dunyo._masjid(self, Vector3(-30, 0, -121), 1.25)
	elif olka: # jome masjid o'rnida o'sha o'lkaning bosh binosi
		var mt: ShaderMaterial = mat().duplicate()
		mt.set_shader_parameter("yashir", PackedVector3Array([Vector3(-30, -122, 15.5), Vector3(-13, -115, 2.75), Vector3.ZERO]))
		yer.fasl_mat.append(mt)
		for u: MeshInstance3D in find_children("*", "MeshInstance3D", false, false): if u.mesh in [sh.mesh, Yer.mesh_ol(load("res://model/qamal_shahar_uzoq.glb"))]: u.material_override = mt
		Dunyo.obida(self, olka, Vector3(-30, 0, -122), 1.2)
	_bozor()
	_xalq()
	tosh_mm = _toshlar(6)

func _bozor() -> void: # shahar maydonining chetidagi rastalar: tosiq() dagi yuriladigan joydan tashqarida, jangga xalaqit bermaydi
	var l := {}
	for q: float in [-1.0, 1.0]:
		for i in 4:
			l.get_or_add("rasta", []).append(Transform3D(Basis(Vector3.UP, -q * PI / 2.0), Vector3(q * 49.4, 0, -66.0 - i * 9.5)))
			l.get_or_add(["buyum0", "buyum1", "buyum5", "buyum2"][(i + int(q > 0.0) * 2) % 4], []).append(Transform3D(Basis(Vector3.UP, -q * PI / 2.0), Vector3(q * 49.6, 0, -70.8 - i * 9.5)))
		for i in (3 if q > 0.0 else 1): l.rasta.append(Transform3D(Basis(), Vector3(q * (10.0 + i * 9.5), 0, -101.4)))
	for n: String in l:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = Yer.mesh_ol(load("res://model/%s.glb" % n))
		m.instance_count = l[n].size()
		for i in l[n].size(): m.set_instance_transform(i, l[n][i])
		var o := MultiMeshInstance3D.new()
		o.multimesh = m
		o.material_override = Dunyo._shahar_mat()
		o.visibility_range_end = 190.0
		add_child(o)

func _xalq() -> void: # rasta oldida mol yig'ishtirayotgan shaharliklar; askar yaqinlashsa uylariga qochadi, ularga hech kim tegmaydi
	for i in 14:
		var q := -1.0 if i % 2 else 1.0
		var p := Vector2(q * randf_range(43.0, 46.0), -66.0 - int(i / 2.0) * 4.6 + randf_range(-1.2, 1.2))
		xalq.append({"p": p, "uy": Vector2(q * 53.0, p.y - 2.6), "qoch": false, "yon": -q * PI / 2.0 + randf_range(-0.7, 0.7), "f": randf() * 9.0, "v": 0.0, "t": randf() * 9.0, "r": randf_range(0.72, 1.15), "kal": "ayol0" if i % 5 == 2 else "yolovchi0"})

func xalq_yur(dt: float, kadr: int) -> void:
	for i in range(xalq.size() - 1, -1, -1):
		var o: Dictionary = xalq[i]
		o.t += dt
		if not o.qoch and kadr % 14 == i: o.qoch = j.tp.distance_to(o.p) < 24.0 or j.hamma.any(func(a): return a.g.tomon == 0 and a.olim < 0.0 and a.p.distance_squared_to(o.p) < 576.0)
		var ist := 3.9 if o.qoch else 0.0
		o.v = move_toward(o.v, ist, 5.0 * dt)
		if o.v > 0.05:
			var f: Vector2 = o.uy - o.p
			if f.length() < 0.5:
				xalq.remove_at(i)
				continue
			o.yon = lerp_angle(o.yon, atan2(-f.x, -f.y), minf(1.0, 8.0 * dt))
			o.p += f.normalized() * o.v * dt
			o.f = fmod(o.f + dt * Dunyo.Jangchilar.odam(o.v), 64.0)

func xalq_chiz(jch: Node3D, kp: Vector3) -> void:
	for o: Dictionary in xalq:
		if o.v < 0.1: jch.odam_amal = ["gap" if o.r > 0.9 else "ish", fmod(o.t * (0.2 if o.r > 0.9 else 0.4), 1.0), 1.0]
		jch.chiz(o.kal, Dunyo.Jangchilar.daraja(kp.distance_to(Vector3(o.p.x, 0, o.p.y))), o.p.x, yer.bal(o.p.x, o.p.y), o.p.y, o.yon, 1.0, 0.0, 0.0, o.r, o.f, o.v / 4.4, 0.0, 0.0)

func _toshlar(n: int) -> MultiMesh:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = Yer.mesh_ol(preload("res://model/tosh1.glb"))
	m.instance_count = n
	m.visible_instance_count = 0
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = preload("res://rasm/tosh1.jpg")
	mt.emission_enabled = true # soya tomoni qop-qora bo'lib qolmasin
	mt.emission_texture = mt.albedo_texture
	mt.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	mt.emission = Color(0.95, 0.84, 0.68)
	mt.albedo_color = Color(0.86, 0.72, 0.54)
	mt.roughness = 0.95
	var i := MultiMeshInstance3D.new()
	i.multimesh = m
	i.material_override = mt
	i.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 120, 400))
	add_child(i)
	return m

func jihoz(manjaniq: int, narvon_: int, taran_ := 0) -> void:
	narvon = narvon_
	if taran_:
		taran = Node3D.new()
		add_child(taran)
		_model("taran", taran)
		_model("bolta", taran, Vector3(0, 1.72, 0))
		taran.position = Vector3(0, yer.bal(0, tar.z), tar.z)
	for i in manjaniq:
		var n := Node3D.new()
		var mx: float = [0.0, -13.0, 13.0][i]
		n.position = Vector3(mx, yer.bal(mx, 47.0) + 0.1, 47.0)
		add_child(n)
		yer.tos.qosh(Vector2(mx, 47.0), 2.8, 0.0, 0.0, n.position.y + 5.0)
		_model("manjaniq", n)
		var y := _model("yelka", n, Vector3(0, 5.2, 0))
		y.rotation.x = 0.78
		mashina.append([n, y, 1.5 + i * 2.3, false])

# ---------- Yo'l va to'siq ----------
func ochiq(i: int) -> bool: return hol[i] == 2
func yol_bor() -> bool: return 2 in hol
func teshik(p: Vector2, en := TESHIK) -> bool:
	var i := bolak(p.x)
	return hol[i] == 2 and absf(p.x - x_ol(i)) <= en
func tepa(p: Vector2) -> float: # yoriqdagi uyum balandligi
	if absf(p.y - ZD) > 9.0: return 0.0
	var i := bolak(p.x)
	return 0.85 * exp(-pow((p.y - ZD) / 4.0, 2.0)) if hol[i] == 2 and i != DAR else 0.0
func ustida(x: float) -> bool: return absf(x) >= 9.2 and absf(x) < 112.0 and hol[bolak(x)] != 2

func tosiq(a: Vector2, b: Vector2) -> Vector2: # a dan b ga harakat devor va uylarga uriladi
	if absf(b.y - ZD) < T or tomon(a) != tomon(b):
		var i := bolak(a.x)
		if teshik(a, TESHIK + 0.1): b.x = clampf(b.x, x_ol(i) - TESHIK, x_ol(i) + TESHIK)
		elif not teshik(b) or absf(a.y - ZD) < T: b.y = ZD + tomon(a) * T
	if b.y < ZD: # shahar ichida ko'cha va maydon
		b.y = maxf(b.y, -99.0)
		if absf(b.x) > 47.0 and b.y < -60.0:
			if a.y >= -60.0: b.y = -60.0
			else: b.x = clampf(b.x, -47.0, 47.0)
	return b

func yol(a: Vector2, b: Vector2) -> Vector2: # b ga borish uchun hozir qayerga yurish kerak
	var s := tomon(a)
	var ich := absf(a.y - ZD) <= T
	if s == tomon(b) and not ich: return b
	var eng := 1e9
	var c := INF
	for i in hol.size():
		if hol[i] != 2: continue
		var d := absf(a.x - x_ol(i)) + absf(b.x - x_ol(i))
		if d < eng:
			eng = d
			c = x_ol(i)
	if c == INF: return Vector2(b.x, ZD + s * 5.5)
	if ich: return Vector2(x_ol(bolak(a.x)) if teshik(a) else c, ZD + tomon(b) * 7.0) if teshik(a) else Vector2(c, ZD + s * 5.5)
	if absf(a.x - c) < 1.8 + (absf(a.y - ZD) - T) * 0.8: return Vector2(c + clampf(a.x - c, -2.0, 2.0), ZD - s * 7.0)
	return Vector2(c, ZD + s * 5.5)

func yollar(a: Vector2, b: Vector2) -> PackedVector2Array: # guruh yo'li: devorning narigi tomoniga ochilgan joy orqali
	if tomon(a) == tomon(b) or not yol_bor(): return PackedVector2Array([b])
	var s := tomon(a)
	var x := yol(Vector2(a.x, ZD + s * 20.0), b).x
	return PackedVector2Array([Vector2(x, ZD + s * 12.0), Vector2(x, ZD - s * 11.0), b])

# ---------- Buzilish ----------
func zarar(i: int, k: float) -> void:
	if hol[i] == 2: return
	jon[i] -= k
	if i == DAR:
		if jon[i] <= 0.0:
			darvoza_och(true)
		return
	if jon[i] <= 0.0:
		hol[i] = 2
		if absi(i - DAR) == 1: # zina shu devorga suyangan: birga qulaydi
			zina[int(i > DAR)].hide()
			yer.tos.ol(Vector2(signf(i - DAR) * 14.5, ZD - 3.1))
		mi[i].mesh = Yer.mesh_ol(load("res://model/qamal%s_devor2.glb" % uslub))
		j.jsm.ol("d%d" % i)
		for q: float in [-1.0, 1.0]: j.jsm.quti("", Vector3(x_ol(i) + q * 5.2, HD / 2, ZD), Vector3(3.6, HD, 3.6))
		j.jsm.quti("", Vector3(x_ol(i), 0.0, ZD), Vector3(6.8, 1.3, 5.0)) # uyum
		_parchala(i)
		for n in 9: _bol(Vector3(x_ol(i) + randf_range(-4, 4), yer.bal(x_ol(i), ZD) + randf_range(1, HD), ZD + randf_range(-1, 1.5)), Vector3(randf_range(-4, 4), randf_range(0, 6), randf_range(-5, 9)), randf_range(0.3, 1.0))
		j._tutun(Vector2(x_ol(i), ZD), 3.0)
		O.chal("tosh", 1.0, 0.75)
		O.chal("sur", 0.8)
		_yongin(x_ol(i))
		j.yorildi(i)
	elif hol[i] == 0 and jon[i] < 55.0:
		hol[i] = 1
		mi[i].mesh = Yer.mesh_ol(load("res://model/qamal%s_devor1.glb" % uslub))

func _taran_yur(dt: float, jangda: bool) -> void: # shortcut: g'ildiraklari aylanmaydi, yaqin kamerada sezilsa alohida model qilinadi
	if not taran or tar.jon <= 0.0: return
	var x := taran.position.x
	var bor: bool = jangda and hol[DAR] != 2
	var z: float = ZD + 7.4 if hol[DAR] != 2 else ZD + 19.0 # darvoza singach yo'lni bo'shatadi
	tar.v = move_toward(tar.v, 1.9 if jangda and absf(tar.z - z) > 0.05 else 0.0, dt)
	tar.z = move_toward(tar.z, z, tar.v * dt)
	if hol[DAR] == 2: x = move_toward(x, -9.0, tar.v * 0.8 * dt)
	taran.position = Vector3(x, yer.bal(x, tar.z), tar.z)
	var b: Node3D = taran.get_child(1)
	if bor and absf(tar.z - z) < 0.1:
		var f0: float = tar.f
		tar.f = fmod(f0 + dt / 2.6, 1.0)
		b.position.z = 1.3 * smoothstep(0.0, 0.7, tar.f) if tar.f < 0.7 else lerpf(1.3, -1.0, pow((tar.f - 0.7) / 0.12, 2.0)) if tar.f < 0.82 else lerpf(-1.0, 0.0, smoothstep(0.82, 1.0, tar.f))
		if f0 < 0.82 and tar.f >= 0.82:
			O.joyda("taran", Vector3(0, 2, ZD), 1.0)
			j.ktitra = minf(1.0, j.ktitra + clampf(0.6 - Vector2(0, ZD).distance_to(j.tp) / 70.0, 0.0, 0.5))
			j._tutun(Vector2(0, ZD + 2.0), 0.9)
			zarar(DAR, 22.0)
	else: b.position.z = move_toward(b.position.z, 0.0, dt)
	b.position.y = 1.72 + b.position.z * b.position.z * 0.12 # osma arqon yoyi
	if bor and tar.z < ZD + 32.0: # devordagilar qaynoq moy va olov tashlaydi: ularni otib tushiring
		var n := 0
		for g in j.guruh: if g.ust and g.tomon == 1: n += g.tirik
		tar.jon -= dt * minf(2.6, n * 0.06)
		if tar.jon <= 0.0:
			Yer.alanga(taran, Vector3(0, 2.0, 0), 4.5)
			yong.append(taran.position + Vector3(0, 2.5, 0))
			O.joyda("sur", taran.position, 1.0)
			j.hud.xabar("Qo'chqorimiz yondi! Devordagi kamonchilarni avval otib tushiring.", false)

func taran_chiz(jch: Node3D, kp: Vector3) -> void: # itaruvchi olti kishi
	if not taran or tar.jon <= 0.0: return
	for k in 6:
		var p := Vector2(taran.position.x + (0.72 if k % 2 else -0.72), tar.z - 1.7 + 1.9 * (k / 2))
		jch.chiz("piyoda0", j.Jangchilar.daraja(p.distance_to(Vector2(kp.x, kp.z))), p.x, yer.bal(p.x, p.y), p.y, 0.0, 1.0, 0.0, 0.0, 0.75 + k * 0.05, fmod(tar.z * 0.63 + k * 0.17, 1.0), minf(1.0, tar.v / 4.4), 0.0, 0.0)

func darvoza_och(sindi: bool) -> void:
	if hol[DAR] == 2: return
	hol[DAR] = 2
	j.jsm.ol("d%d" % DAR)
	for k in 2:
		if sindi: eshik[k].hide()
		else: create_tween().tween_property(eshik[k], "rotation:y", (-1.75 if k == 0 else 1.75), 2.2).set_trans(Tween.TRANS_SINE)
	if sindi: # taxtalari ichkariga otilib, uyilib qoladi
		for k in 20:
			var tx := Transform3D(Basis(), Vector3((k % 10 - 4.5) * 0.65, 1.6 + 3.0 * int(k / 10.0), ZD - 0.6))
			j.jsm.tashla("taxta", tx, Vector3(randf_range(-1.5, 1.5), randf_range(0, 2.5), randf_range(-7, -2)), Vector3(randf_range(-4, 1), randf_range(-1, 1), randf_range(-1.5, 1.5)))
	if sindi:
		j._tutun(Vector2(0, ZD), 2.0)
		O.chal("taran", 1.0, 0.8)
		O.chal("sur", 0.8)
	_yongin(0.0)
	j.yorildi(DAR)

static var _yol: ImageTexture
func _parchala(i: int) -> void: # Blenderda hisoblangan qulash: 84 bo'lak, bitta chizish
	if not _yol:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://malumot/parcha.json"))
		_yol = ImageTexture.create_from_image(Image.create_from_data(int(d.bolak), int(d.kadr) * 2, false, Image.FORMAT_RGBAH, Marshalls.base64_to_raw(d.m)))
	var mt := ShaderMaterial.new()
	mt.shader = preload("res://shader/parcha.gdshader")
	mt.set_shader_parameter("yol", _yol)
	for k in ["qat", "tus"]: if mat().get_shader_parameter(k) != null: mt.set_shader_parameter(k, mat().get_shader_parameter(k))
	var m := MeshInstance3D.new()
	m.mesh = Yer.mesh_ol(load("res://model/parcha.glb"))
	m.material_override = mt
	m.position = Vector3(x_ol(i), 0, ZD)
	m.custom_aabb = AABB(Vector3(-12, -3, -22), Vector3(24, 13, 40))
	add_child(m)
	parcha.append([m, 0.0])

func _yongin(x: float) -> void: # shaharda uylar yonadi: har yorilishda ikkitasi, jami oltitagacha
	for i in 2:
		if yong.size() >= 6: return
		var p := Vector2([-55.0, -24.0, 22.0, 56.0][(yong.size() * 3 + int(x)) & 3] + randf_range(-5, 5), randf_range(-108, -104))
		yong.append(Vector3(p.x, yer.bal(p.x, p.y) + 2.6, p.y))
		Yer.alanga(self, yong[-1], randf_range(3.6, 5.0))

func ichkari(n: int, dt: float) -> void: # narvondan tushganlar darvozani ichkaridan ochadi
	och_t = och_t + dt if n >= 2 else maxf(0.0, och_t - dt)
	if och_t > 3.0: darvoza_och(false)

func narvon_qoy(x: float) -> int:
	var m := _model("narvon", self, Vector3(x, yer.bal(x, ZD + 4.4), ZD + 4.4))
	m.rotation.x = -0.31
	narvonlar.append([x, 0.0])
	return narvonlar.size() - 1

# ---------- Fizika: bo'laklar kod/jism.gd da haqiqiy jism ----------
func jismlar() -> void:
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = Siqiq.rasm("yer_qoya.jpg", true)
	mt.emission_enabled = true # soya tomoni qop-qora bo'lib qolmasin
	mt.emission_texture = mt.albedo_texture
	mt.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	mt.emission = Color(0.95, 0.84, 0.68)
	mt.albedo_color = Color(0.5, 0.4, 0.3) if uslub == "r" else Color(0.62, 0.6, 0.57) if uslub else Color(0.86, 0.72, 0.54)
	mt.roughness = 0.95
	mt.uv1_triplanar = true
	mt.uv1_scale = Vector3.ONE * 0.9
	j.jsm.yangi("tosh", _markaz(Yer.mesh_ol(preload("res://model/tosh1.glb"))), mt, 480.0, JISM, OLCHAM)
	var tx := BoxMesh.new()
	tx.size = Vector3(0.62, 2.9, 0.13)
	var ym := StandardMaterial3D.new()
	ym.albedo_texture = Siqiq.rasm("qala.jpg")
	ym.normal_enabled = true
	ym.normal_texture = Siqiq.rasm("qala_n.jpg")
	ym.uv1_scale = Vector3(0.24, 0.24, 1) # atlasdagi yog'och katagi
	ym.uv1_offset = Vector3(0.255, 0.255, 0)
	ym.albedo_color = Color(1.0, 0.42, 0.34) if uslub == "x" else Color(1.5, 1.4, 1.25)
	j.jsm.yangi("taxta", tx, ym, 70.0, 20)
	for i in DAR * 2 + 1:
		if i != DAR: j.jsm.quti("d%d" % i, Vector3(x_ol(i), HD / 2, ZD), Vector3(EN, HD + 1.6, 3.6))
	for q: float in [-1.0, 1.0]: j.jsm.quti("", Vector3(q * 5.2, HD / 2, ZD), Vector3(3.6, HD + 1.6, 4.4))
	j.jsm.quti("d%d" % DAR, Vector3(0, HD / 2, ZD - 0.6), Vector3(6.8, HD + 1.6, 0.4))

static func _markaz(m: Mesh) -> ArrayMesh: # og'irlik markazi o'rtada bo'lsin
	var s := SurfaceTool.new()
	s.append_from(m, 0, Transform3D(Basis(), -m.get_aabb().get_center()))
	return s.commit()

func _bol(p: Vector3, v: Vector3, r: float) -> void:
	var o := 0
	for k in OLCHAM.size(): if absf(OLCHAM[k] - r) < absf(OLCHAM[o] - r): o = k
	j.jsm.tashla("tosh", Transform3D(Basis(Vector3(randf() + 0.01, randf(), randf()).normalized(), randf() * TAU), p), v, Vector3(randf_range(-6, 6), randf_range(-3, 3), randf_range(-6, 6)), o)

func _otish(m: Array) -> void:
	var t: Vector2
	var i := nishon
	if randf() < 0.85: t = Vector2(x_ol(i) + randf_range(-3.5, 3.5), ZD + 1.8)
	else: # xato: devor oldiga yoki ustidan oshib shaharga
		t = Vector2(x_ol(i) + randf_range(-6, 6), ZD + (8.0 if randf() < 0.5 else -13.0))
		i = -1
	var a: Vector3 = m[0].position + Vector3(0, 11.5, -2.0)
	var b := Vector3(t.x, yer.bal(t.x, t.y) + (randf_range(2.0, 6.5) if i >= 0 else 0.4), t.y)
	var d := a.distance_to(b) / 27.0
	tosh.append([a, (b - a) / d + Vector3.UP * OGIR * d / 2.0, 0.0, d, i])
	O.joyda("manjaniq", a, 1.0)

func _tushdi(q: Array) -> void:
	var p: Vector3 = q[0] + q[1] * q[3] + Vector3.DOWN * OGIR * q[3] * q[3] / 2.0
	var v: Vector3 = q[1] + Vector3.DOWN * OGIR * q[3]
	var yaqin := clampf(1.3 - p.distance_to(j.kam.position) / 110.0, 0.15, 1.0)
	O.chal("tosh", yaqin)
	j.ktitra = minf(1.0, j.ktitra + yaqin * 0.5)
	j._tutun(Vector2(p.x, p.z), 1.6, p.y)
	if q[4] >= 0:
		for n in 7: _bol(p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.6), Vector3(randf_range(-4, 4), randf_range(0, 5), randf_range(2, 9)), randf_range(0.2, 0.5))
		_bol(p + Vector3(0, 0, 0.9), Vector3(v.x * 0.2, 1.0, absf(v.z) * 0.22), 0.75)
		zarar(q[4], randf_range(17.0, 26.0))
	else: _bol(p, Vector3(v.x * 0.6, absf(v.y) * 0.35, v.z * 0.6), 0.75)
	j.portla(Vector2(p.x, p.z), 3.0 if q[4] < 0 else 2.4, p.y - yer.bal(p.x, p.z))

func _dumalagan() -> void: # tez dumalayotgan katta tosh odamlarni urib yiqitadi
	for b: RigidBody3D in j.jsm.tur.tosh[3]:
		if b.sleeping or b.mass < 100.0 or b.linear_velocity.length() < 5.0 or j.vaqt < b.get_meta("urdi", 0.0): continue
		var p := b.position
		if p.y - yer.bal(p.x, p.z) > 1.2: continue
		b.set_meta("urdi", j.vaqt + 0.5)
		j.portla(Vector2(p.x, p.z), 1.3, 0.0)

func yur(dt: float, jangda: bool) -> void:
	for k in range(parcha.size() - 1, -1, -1):
		parcha[k][1] += dt
		parcha[k][0].material_override.set_shader_parameter("vaqt", parcha[k][1])
		if parcha[k][1] > 4.7:
			parcha[k][0].queue_free()
			parcha.remove_at(k)
	if yong and j.kadr % 12 == 0: # yong'in tutuni
		var p: Vector3 = yong[(j.kadr / 12) % yong.size()]
		j.tut.qosh(p + Vector3(0, 3.5, 0), Vector3(0, 2.6, 0), 5.5, 2.5, 8.5, Color(0.2, 0.19, 0.18, 0.5))
	_taran_yur(dt, jangda)
	for n: Array in narvonlar: n[1] -= dt
	for m: Array in mashina:
		var y: Node3D = m[1]
		m[2] -= dt
		if jangda and hol[nishon] != 2 and m[2] < 0.55 and y.rotation.x > -1.75:
			y.rotation.x = maxf(-1.76, y.rotation.x - dt * (1.2 + (0.78 - y.rotation.x) * 5.0))
			if y.rotation.x < -1.35 and not m[3]:
				m[3] = true
				_otish(m)
				m[2] = 8.0
		elif m[3]: # yelka qayta tortiladi
			y.rotation.x = minf(0.78, y.rotation.x + dt * 0.45)
			if y.rotation.x > 0.775: m[3] = false
	var i := tosh.size() - 1
	while i >= 0:
		tosh[i][2] += dt
		if tosh[i][2] >= tosh[i][3]:
			var q: Array = tosh[i]
			tosh.remove_at(i)
			_tushdi(q)
		i -= 1
	for k in tosh.size():
		var q: Array = tosh[k]
		var t: float = q[2]
		tosh_mm.set_instance_transform(k, Transform3D(Basis(Vector3(1, 0.3, 0).normalized(), t * 5.0).scaled(Vector3.ONE * 0.85), q[0] + q[1] * t + Vector3.DOWN * OGIR * t * t / 2.0))
	tosh_mm.visible_instance_count = tosh.size()
	_dumalagan()
