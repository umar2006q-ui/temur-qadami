extends Node3D
# Saroy ichida erkin yurish: xonalar (kod/saroy_bino.gd), odamlar bilan suhbat (gaplari kod/maslahat.gd da vaziyatdan hisoblanadi) va har xonaning o'z ishi.
# Kim turgani ham haqiqiy holat: yurishdagi sarkarda saroyda bo'lmaydi, elchi kelgan bo'lsagina ko'rinadi, jasur askarlar hovlida mashq qiladi
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Bino = preload("res://kod/saroy_bino.gd")
const Hud = preload("res://kod/saroy_hud.gd")
const Maslahat = preload("res://kod/maslahat.gd")
const Yollash = preload("res://kod/yollash.gd")
const Yuz = preload("res://kod/yuz.gd")
const KUZ := 1.5
# xona, joyi, tugma yozuvi, vazifa, qaysi masofadan
const ISH := [["zal", Vector2(0, -42.4), "Taxtga o'tirish", "taxt", 2.6], ["zal", Vector2(0, -29.5), "Dunyo xaritasi", "xarita", 3.2], ["xazina", Vector2(-23.2, 7.6), "Hisob-kitob", "xazina", 2.2],
	["qurol", Vector2(-23.4, 14.4), "Askar yollash", "yolla", 2.4], ["lashkar", Vector2(26.6, -12.5), "Sarkardalar ro'yxati", "sarkarda", 3.2], ["elchi", Vector2(24.0, 9.8), "Davlatlar bilan aloqa", "aloqa", 2.4],
	["kitob", Vector2(26.0, 19.5), "Solnomani o'qish", "xabar", 2.6], ["xobgoh", Vector2(-24.1, -31), "Uxlash (ertangi kun)", "uxla", 3.0], ["xobgoh", Vector2(-18.5, -35.8), "Muhim ishlar", "muhim", 2.2],
	["ziyofat", Vector2(17.0, -29.4), "Ziyofat berish", "ziyofat", 3.0], ["bog", Vector2(38, -45.4), "Shiyponda dam olish", "dam", 3.2], ["maydon", Vector2(0, 61), "Saroydan chiqish", "chiq", 5.0]]
var param := {}
var tayyor := false
static var organdi := false
var yer: Node3D
var bino: Node3D
var tos: RefCounted
var jch: Node3D
var kam: Camera3D
var ui: Control
var hud: Control
var parda: ColorRect
var sek := 0.0
# Temur
var tp := Vector2(0, -34.5)
var tv := Vector2.ZERO
var tyon := 0.0
var burt := 0.0
var tfaza := 0.0
var chop := false
var kyon := 0.0
var kqiya := 0.04
var kqis := 1.0
var kuz := 1.0
var ksurish := Vector2.ZERO
var kqol := 0.0
var taxtda := 0.0 # 1: taxtda o'tiribdi
var ozi := PackedVector2Array() # shu nuqtalardan o'zi yuradi: eshikdan kirib kelish va chiqib ketish
var xona := "zal"
var odam: Array = [] # {tur, nom, kim, p, uy, yon, qara, amal, h, yol, kut, faza, v, r}
var yaqin := {} # yonidagi odam
var yaqin_ish: Array = [] # yonidagi ish joyi
var suhbat := {} # hozir gaplashilayotgan odam
var yuz: RefCounted # suhbatdosh va Temurning yuzi (kod/yuz.gd)
var gap_t := 0.0 # suhbatdosh og'zi shuncha soniya qimirlaydi
var sp: Control # suhbat paneli
var tugun := AStar2D.new() # odamlar yuradigan yo'llar

func qadam(f: float, m: String) -> void: await H.asosiy.qadam(f, m)

func _ready() -> void:
	H.Olam.yukla()
	await qadam(0.1, "Osmon")
	yer = Yer.new()
	add_child(yer)
	yer.tuman = 0.0008
	yer.atrof = 1.25
	yer._osmon("kunduz")
	yer.quyosh.light_cull_mask = ~2 # xonalarni chiroq va deraza yoritadi
	yer.quyosh.directional_shadow_max_distance = Yer.soya(48.0)
	yer.muhit.tonemap_exposure = lerpf(2.1, 2.9, yer.tun)
	await qadam(0.2, "Devorlar")
	bino = Bino.new()
	add_child(bino)
	await bino.qur(self)
	yer.fasl_mat.append(bino.mat.daraxt)
	yer.fasl_qoy()
	tos = bino.tos
	await qadam(0.7, "Yo'llar")
	_tugunlar()
	jch = Jangchilar.new()
	jch.shamol = Vector3(0.12, 0.0, 0.08) # saroy ichida shamol yo'q
	add_child(jch)
	for x: String in ["temurp", "amir", "vazir", "olim", "bobo", "piyoda", "piyodak", "usmonli", "xitoy", "mogul", "yolovchi", "temirchi", "ketmonchi", "nogora", "ayol", "kanizak", "qiz", "mahram"]: jch.qosh(x, 0, 12, 0.0)
	kam = Camera3D.new()
	kam.fov = 60.0
	kam.far = 400.0
	add_child(kam)
	ui = Ui.ildiz(self)
	hud = Hud.new()
	hud.j = self
	ui.add_child(hud)
	parda = ColorRect.new()
	parda.color = Color(0, 0, 0, 0)
	parda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(parda)
	tp = Vector2(0, -19.5) # taxt zaliga eshikdan o'zi kirib boradi
	xona = bino.qayerda(tp)
	ozi = [Vector2(0, -26), Vector2(0, -31)]
	_odamlar()
	_kamera(1.0)
	bino.yangila(tp, tp, 1.0 - yer.tun, 9.0)
	bino.yangila(tp, tp, 1.0 - yer.tun, 9.0)
	_fon()
	if not organdi: hud.xabar("Chap barmoq: yurish. O'ng barmoq: qarash. Odamga yaqinlashsangiz, suhbat tugmasi chiqadi", true)
	organdi = true
	tayyor = true

# ---------- Yo'llar: ko'rinib turgan tugunlar ulanadi ----------
func _ochiqmi(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 0.4)
	for i in n + 1:
		var q := a.lerp(b, float(i) / maxi(1, n))
		if tos.itar(q, 0.3).distance_squared_to(q) > 0.0004: return false
	return true

func _tugunlar() -> void:
	var l: Array[Vector2] = [Vector2(0, -13), Vector2(0, -18.5), Vector2(0, 26), Vector2(0, 21), Vector2(0, 31), Vector2(0, 37), Vector2(0, 44), Vector2(0, 53), Vector2(0, 60), Vector2(6.3, 32.5), Vector2(-6.3, 32.5), Vector2(6.3, 41.5), Vector2(-6.3, 41.5),
		Vector2(29, -41), Vector2(29, -55), Vector2(29, -68), Vector2(20, -55), Vector2(40, -55), Vector2(26, -45), Vector2(38, -44.5), Vector2(15, -60), Vector2(20, -44.5)]
	for x: float in [-1.0, 1.0]:
		for i in 9:
			var z := 24.0 - (i + 0.5) * 40.0 / 9.0
			l.append_array([Vector2(18 * x, z), Vector2(14.6 * x, z)])
		l.append_array([Vector2(18 * x, 26), Vector2(18 * x, -18), Vector2(8.5 * x, -9), Vector2(8.2 * x, 15), Vector2(7.4 * x, 4), Vector2(9 * x, 26), Vector2(11 * x, -18)])
		for z: float in [-26.0, -31.0, -36.0, -41.0]: l.append_array([Vector2(8.6 * x, z), Vector2(3.4 * x, z)])
	for n: String in Bino.XONA:
		for q: Array in bino._eshiklar(n): l.append_array([q[0] + q[1] * 1.3, q[0] - q[1] * 1.3])
		if n == "zal": continue
		var r: Rect2 = Bino.XONA[n][1].grow(-2.6)
		for i in 9: l.append(r.position + r.size * Vector2(i % 3, int(i / 3.0)) / 2.0)
	for p in l: if tos.itar(p, 0.3).distance_to(p) < 0.02: tugun.add_point(tugun.get_available_point_id(), p)
	var id := tugun.get_point_ids()
	for i in id.size(): for k in range(i + 1, id.size()):
		var a := tugun.get_point_position(id[i])
		var b := tugun.get_point_position(id[k])
		if a.distance_squared_to(b) < 100.0 and _ochiqmi(a, b): tugun.connect_points(id[i], id[k])

func yol(a: Vector2, b: Vector2) -> PackedVector2Array:
	if a.distance_to(b) < 10.0 and _ochiqmi(a, b): return PackedVector2Array([b])
	var top := func(p: Vector2) -> int: # ko'rinib turgan eng yaqin tugun
		var l := Array(tugun.get_point_ids())
		l.sort_custom(func(x, y): return tugun.get_point_position(x).distance_squared_to(p) < tugun.get_point_position(y).distance_squared_to(p))
		for i: int in l.slice(0, 8): if _ochiqmi(p, tugun.get_point_position(i)): return i
		return l[0]
	var r := tugun.get_point_path(top.call(a), top.call(b))
	r.append(b)
	return r

# ---------- Odamlar ----------
const KANIZAK := [Vector2(17.4, -40.6), Vector2(-15.2, -34.0), Vector2(14.4, -27.0), Vector2(35.4, -44.8), Vector2(28.4, 6.0)] # oshxona, xobgoh, ziyofatxona, shiypon, elchilar xonasi: shular orasida qatnaydi
var patnis: Array[MeshInstance3D] = []
static func _patnis() -> Mesh: # mis patnis, ustida uch kosa va ko'zacha: [x, y, z, pastki va tepa radius, balandlik]
	var m := ArrayMesh.new()
	for q: Array in [[Color(0.62, 0.36, 0.16), 0.85, [[0.0, 0.0, 0.0, 0.17, 0.19, 0.022]]], [Color(0.12, 0.32, 0.46), 0.0, [[-0.08, 0.022, 0.05, 0.022, 0.045, 0.045], [0.08, 0.022, 0.05, 0.022, 0.045, 0.045], [0.0, 0.022, -0.09, 0.022, 0.045, 0.045], [0.0, 0.022, 0.03, 0.036, 0.02, 0.12], [0.0, 0.142, 0.03, 0.014, 0.028, 0.05]]]]:
		var st := SurfaceTool.new()
		for x: Array in q[2]:
			var c := CylinderMesh.new()
			c.bottom_radius = x[3]
			c.top_radius = x[4]
			c.height = x[5]
			c.radial_segments = 14
			c.rings = 1
			st.append_from(c, 0, Transform3D(Basis(), Vector3(x[0], x[1] + x[5] / 2.0, x[2])))
		var mt := StandardMaterial3D.new()
		mt.albedo_color = q[0]
		mt.metallic = q[1]
		mt.roughness = 0.35
		st.set_material(mt)
		st.commit(m)
	return m

func _elchi_modeli(d: String) -> String:
	if d in ["yuan", "min", "sya", "chjan", "shensi", "gansu", "kuku", "tibet", "sakya", "guge", "xan", "sun", "gyantse", "ladak"]: return "xitoy0"
	if d in ["usmonli", "misr", "qaramon", "germiyon", "oydin", "jandar", "eretna", "vizantiya", "arab", "muzaffar", "jaloiriy", "kart", "dehli", "hurmuz", "sarbador", "mozandaron", "shirvon", "buxoro", "termiz", "menteshe", "saruhan", "hamid", "teke", "alaiye", "ramazon", "tojiddin", "kipr", "bolgar", "feodoro", "safaviya", "gilon", "rustamdor", "lurkichik", "lurkatta", "shakki", "svot"]: return "usmonli0"
	return "mogul0"

func _qosh(kalit: String, tur: String, nom: String, kim: String, p: Vector2, qara: Vector2, amal := "tik", x := {}) -> void: # kalit: kun o'tsa ham shu odam o'z joyida qoladi
	for o: Dictionary in odam:
		if o.kalit != kalit: continue
		o.merge(x, true)
		o.bor = true
		return
	odam.append({"kalit": kalit, "tur": tur, "nom": nom, "kim": kim, "p": p, "uy": p, "yon": atan2(-qara.x, -qara.y), "qara": qara, "amal": amal, "h": 0.0, "yol": PackedVector2Array(), "kut": randf_range(8.0, 40.0), "faza": randf(), "v": 0.0, "r": randf(), "bor": true, "kezar": 0.0, "ot": 1.0}.merged(x, true))

func _odamlar() -> void: # saroydagilar hozirgi holatdan kelib chiqadi
	for o: Dictionary in odam: o.bor = false
	_qosh("moliya", "vazir0", Maslahat.VAZIR.moliya, "moliya", Vector2(-31.1, -17), Vector2(1, 0), "otir", {"kezar": 0.35, "h": 0.19})
	_qosh("lashkar", "amir0", Maslahat.VAZIR.lashkar, "lashkar", Vector2(-31.1, -12.5), Vector2(1, 0), "otir", {"kezar": 0.45, "h": 0.19, "r": 0.31})
	_qosh("tashqi", "bobo0", Maslahat.VAZIR.tashqi, "tashqi", Vector2(-31.1, -8), Vector2(1, 0), "otir", {"kezar": 0.35, "h": 0.19})
	_qosh("olim", "olim0", "Saroy olimi", "olim", Vector2(27.6, 18.4), Vector2(-1, 0.2), "tik", {"kezar": 0.3})
	_qosh("usta", "temirchi0", "Qurolsoz usta", "usta", Vector2(-24.6, 23.3), Vector2(0, 1), "ish")
	_qosh("bogbon", "ketmonchi0", "Bog'bon", "xizmatkor", Vector2(24.5, -58.5), Vector2(-1, -0.4), "ish", {"kezar": 0.3})
	for i in 3: _qosh("x%d" % i, "yolovchi0" if i != 1 else "ayol0", "Xizmatkor", "xizmatkor", [Vector2(14.6, 8), Vector2(19, -30.5), Vector2(-9, 15)][i], Vector2(0, 1), "tik", {"kezar": 1.0, "r": 0.13 + i * 0.29})
	_qosh("mahram", "mahram0", "Xos mahram", "mahram", Vector2(-13.6, -28.4), Vector2(1, -0.4), "tik", {"kezar": 0.15, "r": 0.5})
	_qosh("oshpaz", "temirchi0", "Bosh oshpaz", "oshpaz", Vector2(14.5, -41.1), Vector2(0, 1), "kovla", {"r": 0.6})
	_qosh("tabib", "bobo0", "Tabib", "tabib", Vector2(29.0, 15.2), Vector2(-0.4, 1), "tik", {"kezar": 0.2, "r": 0.77})
	_qosh("munajjim", "olim0", "Munajjim", "munajjim", Vector2(25.1, 24.1), Vector2(-1, 0.6), "tik", {"kezar": 0.2, "r": 0.33})
	_qosh("kotib", "vazir0", "Bosh kotib", "kotib", Vector2(-25.6, -18.3), Vector2(0.1, -1), "tik", {"kezar": 0.2, "r": 0.52})
	for i in KANIZAK.size(): _qosh("k%d" % i, "kanizak0" if i % 2 else "qiz0", "Kanizak", "kanizak", KANIZAK[i], Vector2(0, 1), "tik", {"kezar": 1.0, "marsh": KANIZAK, "patnis": i % 2 == 0, "r": 0.09 + i * 0.23})
	var sq := [[Vector2(-2.7, -41.4), Vector2(0, 1)], [Vector2(2.7, -41.4), Vector2(0, 1)], [Vector2(-3.1, -21.8), Vector2(0, -1)], [Vector2(3.1, -21.8), Vector2(0, -1)], [Vector2(-3.3, 48.2), Vector2(0, 1)], [Vector2(3.3, 48.2), Vector2(0, 1)], [Vector2(-18.6, 1.4), Vector2(1, 0)], [Vector2(12.5, 21.5), Vector2(-1, 0)]]
	for i in sq.size(): _qosh("s%d" % i, "piyoda0", "Soqchi", "soqchi", sq[i][0], sq[i][1], "tik", {"kezar": 0.5 if i == 7 else 0.0})
	var jl := [[Vector2(24.7, -14.2), Vector2(1, 0.3)], [Vector2(24.7, -11.0), Vector2(1, -0.3)], [Vector2(28.5, -13.6), Vector2(-1, 0.2)], [Vector2(28.5, -10.8), Vector2(-1, -0.3)], [Vector2(26.6, -9.4), Vector2(0, -1)], [Vector2(26.4, -15.6), Vector2(0, 1)]]
	var bosh: Array = H.sarkarda_lar().filter(func(x): return not H.bandmi(x)).slice(0, jl.size()) # shortcut: xonada olti kishilik joy bor, qolgani faqat ro'yxatda
	for i in bosh.size(): _qosh("sk" + H.sarkarda_nomi(bosh[i]), "amir0", H.sarkarda_nomi(bosh[i]), "sarkarda", jl[i][0], jl[i][1], "tik", {"i": bosh[i], "kezar": 0.25, "r": fposmod(bosh[i] * 0.37 + 0.11, 1.0)})
	var no: Array = H.nomzodlar().slice(0, 3)
	for i in no.size(): _qosh("jn" + str(no[i].ism), "piyoda0" if no[i].tur == "otliq" else "piyodak0", no[i].ism, "jasur", Vector2(22.6, -17.6 + i * 1.3), Vector2(1, 0.2), "tik", {"x": no[i], "r": fposmod(str(no[i].ism).hash() * 0.001, 1.0)})
	var ja: Array = H.s.jasur.filter(func(x): return not H.nomzodmi(x)).slice(0, 4)
	for i in ja.size(): _qosh("jm" + str(ja[i].ism), "piyoda0" if ja[i].tur == "otliq" else "piyodak0", ja[i].ism, "jasur", [Vector2(11.0, -3.0), Vector2(11.0, -5.1), Vector2(-11.0, 9.0), Vector2(-11.0, 11.1)][i], Vector2(0, -1 if i % 2 == 0 else 1), "mashq", {"x": ja[i], "r": fposmod(str(ja[i].ism).hash() * 0.001, 1.0)})
	for i in H.s.elchi.size(): _qosh("e" + H.s.elchi[i].davlat, _elchi_modeli(H.s.elchi[i].davlat), "%s elchisi" % H.Olam.J.davlat[H.s.elchi[i].davlat].nom, "elchi", [Vector2(31.1, 3.5), Vector2(31.1, -1.6), Vector2(31.1, 8.6), Vector2(27.6, 0.4)][i], Vector2(-1, 0), "otir" if i < 3 else "tik", {"e": H.s.elchi[i], "h": 0.19 if i < 3 else 0.0})
	var bz: bool = H.ziyofatda()
	for i in 2 if bz else 1: _qosh("n%d" % i, "nogora0", "Sozanda", "sozanda", Vector2(28.9 + i * 1.5, -34.6), Vector2(-0.6, 1), "otir", {"h": 0.4})
	for i in 5 if bz else 0: _qosh("m%d" % i, "yolovchi0", "Mehmon", "xizmatkor", Vector2(17.6 + i * 2.1, -31.3 if i % 2 else -27.4), Vector2(0, 1 if i % 2 else -1), "otir", {"h": 0.19, "r": i * 0.19})
	odam = odam.filter(func(o): return o.bor)

func _chorla() -> void: # vazirlar taxt oldiga keladi
	for i in 3:
		for o: Dictionary in odam: if o.kalit == ["moliya", "lashkar", "tashqi"][i]: _yubor(o, Vector2(-2.2 + i * 2.2, -38.6 + absf(i - 1.0) * 0.5), Vector2(0, -1), 90.0)

func _yubor(o: Dictionary, p: Vector2, qara: Vector2, kut: float) -> void:
	o.yol = yol(o.p, p)
	o.borar = [p, qara, kut]

func _odam_yur(o: Dictionary, dt: float) -> void:
	var gaplashyapti: bool = suhbat and suhbat == o
	var ist := Vector2.ZERO
	if gaplashyapti: pass
	elif o.yol.size():
		o.ot = maxf(0.0, o.ot - dt * 1.4) # avval o'rnidan turadi
		var m: Vector2 = o.yol[0] - o.p
		if m.length() < (0.25 if o.yol.size() == 1 else 0.7):
			o.yol.remove_at(0)
			if o.yol.is_empty():
				o.kut = o.borar[2]
				o.qara = o.borar[1]
		elif o.ot <= 0.0: ist = m.normalized() * (1.25 + 0.35 * o.r + (1.3 if o.borar[2] > 80.0 else 0.0)) # chorlanganda shoshiladi
	else:
		o.ot = minf(1.0, o.ot + dt * 0.8)
		o.kut -= dt
		if o.kut < 0.0 and o.kezar > 0.0:
			if o.p.distance_to(o.uy) > 1.0: _yubor(o, o.uy, o.get("uy_qara", o.qara), randf_range(20.0, 60.0) * (1.2 - o.kezar)) # ishiga qaytadi
			elif randf() < o.kezar: # o'zi istagan yerga boradi: hovuz, bog', boshqa xona yoki biror kishining yoni
				o.uy_qara = o.qara
				var id := tugun.get_point_ids()
				var q: Vector2 = o.marsh.pick_random() + Vector2(randf_range(-0.8, 0.8), 0) if o.has("marsh") else tugun.get_point_position(id[randi() % id.size()])
				if randf() < 0.4 and not o.has("marsh"):
					var d: Dictionary = odam.pick_random()
					if d != o and d.yol.is_empty() and d.h < 0.3: q = tos.itar(d.p + d.qara.normalized() * 1.3, 0.35)
				_yubor(o, q, Vector2.from_angle(randf() * TAU), randf_range(6.0, 25.0))
			else: o.kut = randf_range(8.0, 25.0)
	if ist != Vector2.ZERO: # yo'lda uchraganlarni va Temurni aylanib o'tadi
		for d: Vector2 in [tp] + (odam.map(func(z): return z.p) if Engine.get_process_frames() % 2 == 0 else []):
			var f: Vector2 = o.p - d
			if f.length_squared() > 0.001 and f.length() < 1.1: ist += (f.normalized() * 1.2 + f.normalized().orthogonal() * 0.8) * (1.1 - f.length())
	var tz: Vector2 = o.get("tz", Vector2.ZERO).lerp(ist, minf(1.0, 6.0 * dt))
	o.tz = tz
	o.v = tz.length()
	if o.v > 0.05:
		var oldin: Vector2 = o.p
		o.p = tos.itar(o.p + tz * dt, 0.3)
		o.tiq = o.get("tiq", 0.0) + dt if o.p.distance_to(oldin) < o.v * dt * 0.3 else maxf(0.0, o.get("tiq", 0.0) - dt * 0.5)
		if o.tiq > 1.0 and o.yol.size(): o.p = oldin.move_toward(o.yol[0], o.v * dt) # jihoz burchagiga tiqildi: yo'lining nuqtasiga to'g'ri o'tib ketadi
		o.yon = lerp_angle(o.yon, atan2(-tz.x, -tz.y), minf(1.0, 7.0 * dt))
		o.faza = fmod(o.faza + dt * Jangchilar.odam(o.v), 64.0)
	else:
		var q: Vector2 = tp - o.p if gaplashyapti or (o.p.distance_to(tp) < 2.2 and o.amal != "otir" and o.kim != "usta") else o.qara
		o.yon = lerp_angle(o.yon, atan2(-q.x, -q.y), minf(1.0, 3.5 * dt))

func _odam_chiz(o: Dictionary) -> void:
	var kp := Vector2(kam.position.x, kam.position.z)
	var uz: float = kp.distance_to(o.p)
	if not bino.ich.get(bino.qayerda(o.p), bino.ich.hovli).visible: return
	if suhbat and o != suhbat and (uz < 1.0 or Geometry2D.get_closest_point_to_segment(o.p, kp, suhbat.p).distance_to(o.p) < 0.55): return # suhbatdoshni to'sib turgan odam chizilmaydi
	if uz > 3.0 and (o.p - kp).normalized().dot(Vector2(-sin(kam.rotation.y), -cos(kam.rotation.y))) < 0.25: return
	var gapda: bool = suhbat and suhbat == o and gap_t > 0.0
	var otir: float = smoothstep(0.0, 1.0, o.ot) if o.p.distance_to(o.uy) < 0.6 else 0.0
	var zarba := 0.0
	if gapda and o.amal != "otir": jch.odam_amal = ["gap", fposmod(sek * 0.22 + o.r, 1.0), 1.0]
	elif o.v > 0.1: pass
	elif o.amal == "otir" and otir > 0.0: jch.odam_amal = ["otir", fposmod(sek * 0.12 + o.r, 1.0), otir]
	elif o.amal == "ish" and otir > 0.5: jch.odam_amal = ["ish", fposmod(sek * 0.5 + o.r, 1.0), 1.0]
	elif o.amal == "kovla" and otir > 0.5: jch.odam_amal = ["ish", 0.14 + 0.09 * sin(sek * 1.7), 1.0] # qozonni kovlaydi
	elif o.amal == "mashq" and otir > 0.5: # jasurlar juft bo'lib qilichbozlik qiladi
		var k := fposmod(sek * 0.42 + o.r, 3.0)
		if k < 1.0: jch.odam_amal = ["zarba1" if o.r < 0.5 else "zarba2", k, 1.0]
		elif k < 1.8: jch.odam_amal = ["qalqon", (k - 1.0) / 0.8, sin((k - 1.0) / 0.8 * PI)]
	else:
		for d: Dictionary in odam: # yonma-yon turganlar navbat bilan gaplashadi
			if d != o and d.v < 0.1 and o.amal == "tik" and o.kim != "soqchi" and d.p.distance_squared_to(o.p) < 5.0:
				var kuch := smoothstep(0.1, 0.6, sin(sek * 0.45 + o.r * 6.0))
				if kuch > 0.0: jch.odam_amal = ["gap", fposmod(sek * 0.16 + o.r, 1.0), kuch]
				break
	if o.get("patnis", false) and uz < 24.0: # patnis qo'lda
		if patnis.size() <= _pat_n:
			patnis.append(MeshInstance3D.new())
			patnis[-1].mesh = patnis[0].mesh if _pat_n else _patnis()
			patnis[-1].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(patnis[-1])
		patnis[_pat_n].show()
		patnis[_pat_n].position = Vector3(o.p.x, 0.95, o.p.y) + Vector3(-sin(o.yon), 0, -cos(o.yon)) * 0.36
		patnis[_pat_n].rotation.y = o.yon
		_pat_n += 1
	if o.amal != "otir": # o'tirish kuchi balandligi bilan birga o'zgaradi, u o'zi silliq
		var am: Array = jch.odam_amal
		jch.odam_amal = Jangchilar.silliq(o.get_or_add("am", ["", 0.0, 0.0]), am[0], am[1], am[2] if am[0] else 0.0, minf(get_process_delta_time(), 0.1), 4.5)
	jch.chiz(o.tur, Jangchilar.daraja(uz), o.p.x, o.h * otir, o.p.y, o.yon + sin(sek * 0.31 + o.r * 9.0) * 0.04, o.get("bo", 1.0), 0.0, 0.0, o.r, o.faza + (sek * 0.1 if o.v < 0.1 else 0.0), o.v / 4.4, zarba, 0.0)

# ---------- Temur va kamera ----------
func _temur(dt: float) -> void:
	var j: Vector2 = hud.joy if not suhbat and taxtda <= 0.0 else Vector2.ZERO
	if j == Vector2.ZERO: # klaviatura: kompyuterda sinash uchun
		var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		if not suhbat and taxtda <= 0.0: j = k.limit_length()
	var ist := Vector2.ZERO
	if j.length() > 0.12: ist = j.rotated(-kyon).normalized() * (4.6 if chop else lerpf(0.9, 2.6, clampf((j.length() - 0.12) / 0.8, 0.0, 1.0)))
	else: chop = false
	if ozi:
		if j.length() > 0.12: ozi.clear()
		else:
			while ozi and ozi[0].distance_to(tp) < 0.3: ozi.remove_at(0)
			if ozi: ist = (ozi[0] - tp).normalized() * 1.5
	tv = tv.lerp(ist, 1.0 - exp(-(7.0 if ist.length() > tv.length() else 11.0) * dt))
	if ist == Vector2.ZERO and tv.length() < 0.08: tv = Vector2.ZERO
	var tez := tv.length()
	if tez > 0.2:
		burt = lerpf(burt, clampf(wrapf(atan2(-tv.x, -tv.y) - tyon, -PI, PI) * 9.0, -7.5, 7.5), 1.0 - exp(-18.0 * dt))
		tyon = wrapf(tyon + burt * dt, -PI, PI)
	else: burt = 0.0
	var eski := tp
	tp = tos.itar(tos.itar(tp + tv * dt, 0.36), 0.36)
	for o: Dictionary in odam:
		var f: Vector2 = tp - o.p
		if f.length() < 0.62 and o.h < 0.1: tp = tos.itar(o.p + (f.normalized() if f.length() > 0.01 else Vector2.RIGHT) * 0.62, 0.36)
	tp = tp.clamp(Vector2(-31.5, -72.5), Vector2(45.5, 66.0))
	if dt > 0.0 and tez > 0.5 and tp.distance_to(eski) < tez * dt * 0.35: tv *= 0.8 # devorga taqalganda oyog'i joyida yugurmaydi
	var f0 := tfaza
	tfaza = fmod(tfaza + dt * Jangchilar.odam(tv.length(), 1.09), 64.0)
	if floorf(f0 * 2.0) != floorf(tfaza * 2.0) and tv.length() > 0.4: _qadam_ovoz()

func _qadam_ovoz() -> void:
	var g := false # gilam ustida bo'g'iq
	for r: Rect2 in [Rect2(-4, -36, 8, 13), Rect2(-9.5, -37.5, 3.6, 9), Rect2(5.9, -37.5, 3.6, 9), Rect2(-29.6, -17.5, 6.6, 10), Rect2(-29, -0.5, 5.4, 8), Rect2(23, -17.5, 6.6, 10), Rect2(23, -1.5, 6.6, 10), Rect2(23.2, 15, 5.6, 9), Rect2(-22.5, -35, 8, 8), Rect2(13.3, -35.1, 17, 11)]: if r.has_point(tp): g = true
	if xona == "bog" or xona == "maydon": O.chal("qy", 0.35 + tv.length() * 0.04)
	else: O.chal("qg" if g else "qt", (0.16 if g else 0.24) + tv.length() * 0.05)

func _balandlik(p: Vector2) -> float: # taxt supasi zinalari
	if absf(p.x) > 4.2 or p.y > -40.5 or p.y < -46.0: return 0.0
	var h := 0.0
	for i in 4: if absf(p.x) < 4.2 - i * 0.5 and p.y < -40.5 - i * 0.0 - i * 0.0 - (i * 0.35 - i * 0.35): h = maxf(h, 0.22 * (i + 1) if absf(p.y + 43.2 + i * 0.35) < 2.7 - i * 0.35 else 0.0)
	return h

var _tb := 0.0
var _pat_n := 0
func _kamera(dt: float) -> void:
	var sez: float = 0.004 * H.s.sezgir
	var bu := ksurish * (1.0 - exp(-28.0 * dt))
	kyon -= bu.x * sez
	kqiya = clampf(kqiya + bu.y * sez * 0.6, -0.35, 0.7)
	kqol = 1.6 if ksurish.length() > 0.5 or hud.kam_b >= 0 else kqol - dt
	ksurish -= bu
	if kqol < 0.0 and tv.length() > 0.8:
		var fr := wrapf(tyon - kyon, -PI, PI)
		if absf(fr) < 2.2: kyon += fr * minf(1.0, 0.8 * dt)
		kqiya = lerpf(kqiya, 0.04, minf(1.0, 0.8 * dt))
	_tb = lerpf(_tb, _balandlik(tp), minf(1.0, 10.0 * dt))
	var tepa: float = bino.shifti(xona) - 0.55
	if suhbat: # yelka ortidan suhbatdoshga
		var f: Vector2 = (suhbat.p - tp).normalized()
		var y: float = suhbat.h
		var otg: bool = suhbat.amal == "otir" and suhbat.p.distance_to(suhbat.uy) < 0.6
		var k: Vector2 = tos.itar(tp.move_toward(suhbat.p, maxf(0.0, tp.distance_to(suhbat.p) - 1.7)) - f * 0.55 + f.orthogonal() * -0.6, 0.25)
		var ist := Vector3(k.x, _tb + (1.5 if otg else 1.72), k.y)
		kam.position = kam.position.lerp(ist, minf(1.0, 5.0 * dt))
		var qar := Vector3(suhbat.p.x, y + (0.52 if otg else 1.29), suhbat.p.y) - Vector3(f.orthogonal().x, 0, f.orthogonal().y) * -0.15 - Vector3(0, 0.22, 0)
		var b0 := kam.quaternion
		kam.look_at(qar)
		kam.quaternion = b0.slerp(kam.quaternion, minf(1.0, 6.0 * dt))
		kam.fov = lerpf(kam.fov, 40.0, minf(1.0, 3.0 * dt))
		return
	var f := Vector2(-sin(kyon), -cos(kyon))
	var k := tp - f * 3.3 * kuz * cos(kqiya) - f.orthogonal() * -0.5
	var y := clampf(_tb + 1.95 + 3.2 * kuz * sin(kqiya), 0.4, tepa)
	var bosh := Vector3(tp.x, _tb + 1.5, tp.y)
	var och := maxf(0.2, tos.nur(bosh, Vector3(k.x, y, k.y), 0.22))
	kqis = och if och < kqis else move_toward(kqis, och, 0.9 * dt)
	k = tos.itar(tp.lerp(k, kqis), 0.22)
	kam.position = Vector3(k.x, lerpf(kam.position.y, y + (1.0 - kqis) * 0.2, minf(1.0, 9.0 * dt)), k.y)
	kam.fov = lerpf(kam.fov, 60.0, minf(1.0, 3.0 * dt))
	var q := tp + f * lerpf(1.2, 6.0, kqis) + f.orthogonal() * -0.3
	kam.look_at(Vector3(q.x, _tb + 1.5 - 3.0 * kqiya, q.y))

func _process(dt: float) -> void:
	if not tayyor: return
	dt = minf(dt, 0.1)
	sek += dt
	gap_t = maxf(0.0, gap_t - dt)
	if get_tree().paused: return
	_temur(dt)
	for o: Dictionary in odam: _odam_yur(o, dt)
	if hud.kam_b < 0 and suhbat: hud.toxtat()
	_kamera(dt)
	var eski := xona
	xona = bino.qayerda(tp)
	if xona != eski: _fon()
	if bino.yangila(tp, Vector2(kam.position.x, kam.position.z), 1.0 - yer.tun, dt, not suhbat.is_empty()): O.chal("eshik", 0.4)
	_koz(dt)
	_yaqinlar()
	if suhbat: yuz.yur(dt)
	jch.boshla()
	_pat_n = 0
	for m in patnis: m.hide()
	for o: Dictionary in odam: _odam_chiz(o)
	if taxtda > 0.0: jch.odam_amal = ["otir", fposmod(sek * 0.1, 1.0), taxtda]
	elif suhbat and gap_t <= 0.0 and _men_t > sek: jch.odam_amal = ["gap", fposmod(sek * 0.2, 1.0), 1.0]
	jch.yashir = true # saroyda qilich qinida
	if taxtda > 0.0: jch.chiz("temurp0", 0, 0.0, 1.46, -44.75, PI, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0)
	else: jch.chiz("temurp0", 0, tp.x, _tb, tp.y, tyon, 1.0, 0.0, 0.0, 1.0, tfaza if tv.length() > 0.05 else sek * 0.1, tv.length() / 4.4, 0.0, 0.0)
	jch.tugat()

func _koz(dt: float) -> void: # ko'z moslashadi: xona ichida yorug'roq, quyoshga chiqqanda bir zum ko'zni oladi
	var ist := lerpf(2.1 if Bino.XONA.has(xona) else 1.1, 2.9 if Bino.XONA.has(xona) else 2.0, yer.tun)
	yer.muhit.tonemap_exposure = lerpf(yer.muhit.tonemap_exposure, ist, 1.0 - exp(-2.2 * dt))

func _yaqinlar() -> void:
	yaqin = {}
	yaqin_ish = []
	if suhbat or taxtda > 0.0: return
	var f := Vector2(-sin(kyon), -cos(kyon))
	var eng := 2.7
	for o: Dictionary in odam:
		var d: Vector2 = o.p - tp
		var u := d.length() - 0.7 * d.normalized().dot(f)
		if u < eng and o.v < 1.0:
			eng = u
			yaqin = o
	for x: Array in ISH:
		if x[0] == xona and x[1].distance_to(tp) < x[4] and (yaqin.is_empty() or x[1].distance_to(tp) < eng + 0.9): yaqin_ish = x

func _fon() -> void: # har joyning o'z ovozi
	var d := {"kuy": 0.35, "dam": 40.0}
	var tashqari: bool = not Bino.XONA.has(xona)
	if xona in ["hovli", "bog"]: d.favvora = 0.42 if xona == "hovli" else 0.2
	if tashqari: d["tun" if yer.tun > 0.5 else "kunduz"] = 0.4
	else: d.zal = 0.28 if xona in ["zal", "lashkar", "devon"] else 0.12
	if xona == "ziyofat" and H.ziyofatda():
		d.kuy = 0.9
		d.dam = 0.0
		d.bozor = 0.25
	if xona == "qurol": d.gulxan = 0.35
	O.fonlar(d)

func orqaga() -> void:
	if suhbat: _suhbat_tugat()
	else: H.asosiy.och("dunyo")

# ---------- Xonalar ishi ----------
func bajar() -> void:
	if yaqin and (yaqin_ish.is_empty() or yaqin.p.distance_to(tp) < yaqin_ish[1].distance_to(tp)): return _suhbat(yaqin)
	if yaqin_ish.is_empty(): return
	match yaqin_ish[3]:
		"taxt": _taxt()
		"xarita": H.asosiy.och("xarita")
		"xazina": _xazina()
		"yolla": Yollash.och(ui, _odamlar)
		"sarkarda": _sarkardalar()
		"aloqa": _aloqa()
		"xabar": _xabarlar_oyna()
		"uxla": _uxla(1, 0.0, "Tong otdi. %d-kun boshlandi")
		"muhim": _muhim()
		"ziyofat": _ziyofat()
		"dam": _uxla(0, 3.0, "Uch soat dam oldingiz. %d-kun, otingiz ham to'ydi")
		"chiq": _chiq()

func _uxla(kun: int, soat: float, m: String) -> void:
	hud.hide()
	var t := create_tween()
	t.tween_property(parda, "color:a", 1.0, 0.7)
	await t.finished
	if kun:
		H.kunlar(kun)
		H.s.soat = 7.0
	else: H.soat_ot(soat)
	H.s.kuch_ot = 100.0
	H.saqla()
	yer.vaqt_qoy(H.s.soat)
	yer.fasl_qoy()
	_odamlar()
	_fon()
	t = create_tween()
	t.tween_property(parda, "color:a", 0.0, 0.9)
	hud.show()
	hud.xabar(m % H.s.kun, true)
	for x: Array in H.s.xabar.slice(0, 2): if int(x[0]) == H.s.kun: hud.xabar(str(x[1]).left(70), true)

func _ziyofat() -> void:
	var x: String = H.ziyofat_ber()
	if x: return _xat(x)
	O.chal("olqish", 0.7)
	_odamlar()
	_fon()
	hud.xabar("Ziyofat boshlandi: qo'shin ruhi ikki kun baland bo'ladi", true)

func _chiq() -> void:
	var o := Ui.oyna(ui, "Saroydan chiqish")
	for x: Array in [["Yo'lga chiqish", "dunyo"], ["Qarorgoh", "qarorgoh"]]: o[1].add_child(Ui.tugma(x[0], func(): H.asosiy.och(x[1]), 460))
	o[1].add_child(Ui.tugma("Qolaman", func(): o[0].queue_free(), 460))

func _taxt() -> void:
	taxtda = 1.0
	hud.hide()
	kyon = 0.0
	tp = Vector2(0, -42.6)
	tyon = PI
	var v := Ui.ustun(10)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	v.offset_left = 48
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	ui.add_child(v)
	v.add_child(Ui.yozuv("TAXT", 38, Ui.OLTIN, true))
	v.add_child(Ui.matn("%d-kun. Qo'shin %d, oltin %d, shaharlar %d" % [H.s.kun, H.jami(), H.s.oltin, H.shaharlar()], 330, 21))
	v.add_child(Ui.tugma("Vazirlarni chorlash", func():
		_chorla()
		v.queue_free()
		_tur()
		hud.xabar("Vazirlar taxt oldiga kelyapti", true), 330))
	v.add_child(Ui.tugma("Elchilarni qabul qilish (%d)" % H.s.elchi.size(), _elchilar, 330))
	v.add_child(Ui.tugma("Sarkardalar", _sarkardalar, 330))
	v.add_child(Ui.tugma("Dunyo xabarlari", _xabarlar_oyna, 330))
	v.add_child(Ui.tugma("O'rnimdan turaman", func():
		v.queue_free()
		_tur(), 330))
	kam.position = Vector3(2.4, 2.6, -39.6)
	set_process(false)
	_taxt_kadr(v)

func _taxt_kadr(v: Control) -> void: # taxtda o'tirganda kamera oldindan qaraydi
	while is_instance_valid(v) and not v.is_queued_for_deletion():
		var dt := minf(get_process_delta_time(), 0.1)
		sek += dt
		var a := sin(sek * 0.13) * 0.5
		kam.position = Vector3(1.4 + a, 2.35, -39.4)
		kam.look_at(Vector3(-0.75, 2.0, -44.8))
		kam.fov = 50.0
		bino.yangila(tp, tp, 1.0 - yer.tun, dt)
		_koz(dt)
		jch.boshla()
		for o: Dictionary in odam:
			_odam_yur(o, dt)
			_odam_chiz(o)
		jch.odam_amal = ["otir", fposmod(sek * 0.1, 1.0), 1.0]
		jch.yashir = true
		jch.chiz("temurp0", 0, 0.0, 1.46, -44.75, PI, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0)
		jch.tugat()
		await get_tree().process_frame

func _tur() -> void:
	taxtda = 0.0
	hud.show()
	hud.toxtat()
	kyon = PI
	set_process(true)

func _muhim() -> void:
	var o := _royxat("Muhim ishlar")
	for t: Dictionary in Maslahat.mavzular().filter(func(x): return x.w > 13.0).slice(0, 6): o[1].add_child(Ui.matn("•  %s  (%s bilan gaplashing)" % [t.m, Maslahat.VAZIR[t.kim]], 800, 21))

func _xazina() -> void:
	var o := _royxat("Xazina daftari")
	var v: VBoxContainer = o[1]
	var l := Ui.matn("", 800, 22)
	var yoz := func(): l.text = "Oltin: %d\nKunlik kirim: +%d\nJangdan keyingi maosh: -%d\nShaharlar bergan otliqni shaharning o'zi boqadi." % [H.s.oltin, H.boj(), H.maosh()]
	yoz.call()
	v.add_child(l)
	var c := CheckButton.new()
	c.text = "Katta soliq (har shahar kuniga kamida %d)" % H.SOLIQ
	c.button_pressed = H.s.soliq
	c.custom_minimum_size.y = 56
	c.toggled.connect(func(k):
		H.s.soliq = k
		H.saqla()
		yoz.call())
	v.add_child(c)
	for k: String in H.Olam.J.joy: if k == "kesh" or H.meniki(k): v.add_child(Ui.matn("%s: kuniga %d oltin, %d soqchi" % [H.Olam.J.joy[k].nom, H.shahar_boji(k), H.posbon(k)], 800, 20))

func _aloqa() -> void: # davlatlar bilan munosabat va sovg'a
	var o := _royxat("Davlatlar bilan aloqa")
	var v: VBoxContainer = o[1]
	var l: Array = H.Olam.J.davlat.keys().filter(func(d): return not d in ["temur", "qaroqchi", "husayn"] and H.davlat_shaharlari(d) > 0)
	l.sort_custom(func(a, b): return H.davlat_kuchi(a) > H.davlat_kuchi(b))
	for d: String in l:
		var q := Ui.qator()
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(q)
		var m: int = H.munosabat(d)
		var t := Ui.matn("%s  (%s)\n%d kishi, %d shahar, munosabat %d: %s" % [H.Olam.J.davlat[d].nom, H.Olam.J.davlat[d].hukmdor, H.davlat_kuchi(d), H.davlat_shaharlari(d), m, "do'st" if m > 30 else ("dushman" if m < -30 else "betaraf")], 540, 20)
		q.add_child(t)
		q.add_child(Ui.tugma("Sovg'a (%d)" % H.sovga_narxi(d), func() -> void:
			var x: String = H.sovga(d)
			if x: return _xat(x)
			O.chal("tanga", 0.6)
			o[0].queue_free()
			_aloqa(), 230))

func _xabarlar_oyna() -> void:
	var o := _royxat("Solnoma: dunyo xabarlari")
	for x: Array in H.s.xabar: o[1].add_child(Ui.matn("%d-kun. %s" % [x[0], x[1]], 800, 21))
	if H.s.xabar.is_empty(): o[1].add_child(Ui.matn("Hozircha hamma joy tinch.", 800, 22))

func _yangila() -> void: _odamlar()

# ---------- Suhbat ----------
var _men_t := 0.0
var _tw: Tween
func _suhbat(o: Dictionary) -> void:
	suhbat = o
	o.yol = PackedVector2Array()
	o.kut = 12.0
	hud.toxtat()
	hud.hide()
	tv = Vector2.ZERO
	tyon = atan2(-(o.p - tp).x, -(o.p - tp).y)
	sp = PanelContainer.new()
	sp.add_theme_stylebox_override("panel", Ui.quti(Color(0.025, 0.05, 0.12, 0.88), Ui.OLTIN, 2, 18))
	sp.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sp.offset_left = 60
	sp.offset_right = -60
	sp.offset_bottom = -18
	sp.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ui.add_child(sp)
	O.chal("bosish", 0.4)
	if not yuz: yuz = Yuz.new(jch)
	yuz.qoy([[o.tur, o.r], ["temurp0", 1.0]])
	_salom(o)

func _suhbat_tugat(m := "") -> void:
	if not suhbat: return
	kyon = tyon
	suhbat = {}
	yuz.qoy([])
	if is_instance_valid(sp): sp.queue_free()
	hud.show()
	hud.toxtat()
	if m: hud.xabar(m, true)
	H.saqla()
	_odamlar()

func _gap(m: String, tugmalar: Array) -> void: # tugmalar: [[yozuv, ish]]; ish suhbatni davom ettiradi
	if not is_instance_valid(sp) or not suhbat: return
	for c in sp.get_children(): c.queue_free()
	var h := Ui.qator(20) # chapda gap, o'ngda javoblar: oyna past bo'lib, yuzlar ochiq qoladi
	sp.add_child(h)
	var v := Ui.ustun(6)
	h.add_child(v)
	v.add_child(Ui.yozuv(suhbat.nom, 24, Ui.OLTIN, true))
	var l := Ui.matn(m, 640, 22 if m.length() < 330 else 19)
	v.add_child(l)
	gap_t = clampf(m.length() * 0.055, 1.2, 9.0)
	yuz.gapir(0, m.left(120), {"sarkarda": "jiddiy", "soqchi": "jiddiy", "lashkar": "jiddiy", "jasur": "gurur", "kanizak": "quvonch", "olim": "tinch"}.get(suhbat.kim, "tinch"))
	l.visible_ratio = 0.0
	if _tw: _tw.kill()
	_tw = create_tween()
	_tw.tween_property(l, "visible_ratio", 1.0, minf(1.8, m.length() * 0.012))
	var g := GridContainer.new()
	g.columns = 2 if tugmalar.size() > 3 else 1
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	h.add_child(g)
	for x: Array in tugmalar:
		var b := Ui.tugma(x[0], func():
			_men_t = sek + 1.0
			x[1].call(), 360.0 if g.columns == 2 else 560.0)
		b.custom_minimum_size.y = 52
		b.add_theme_font_size_override("font_size", 19)
		b.clip_text = true
		g.add_child(b)

func _xayr() -> Array: return ["Xayr", func(): _suhbat_tugat()]

func _salom(o: Dictionary) -> void:
	var soat: float = H.s.soat
	var s := "Xayrli tong" if soat < 11.0 else ("Xayrli kun" if soat < 18.0 else "Xayrli kech")
	match o.kim:
		"moliya", "lashkar", "tashqi":
			O.gap("temur", [], 0.0)
			_ovoz(o, ["Amirim, xizmatingizdaman.", "Buyuring, amirim.", "Vaziyatni aytib beray."].pick_random())
			_vazir(o, "%s, amirim. " % s)
		"olim":
			_ovoz(o, "Xush kelibsiz, amirim.")
			_gap("%s, amirim. Solnomani yozyapman. Nima haqda gaplashamiz?" % s, _olim_tugma())
		"sarkarda": _sarkarda_gap(o, "")
		"jasur": _jasur_gap(o)
		"elchi": _elchi_gap(o, "")
		"mahram": _mahram_gap(o, "%s, amirim. " % s)
		"tabib": _tabib_gap(o, "%s, amirim. " % s)
		"munajjim": _gap("%s, amirim. %s" % [s, Maslahat.munajjim_gapi()], [["Yana nimani ko'ryapsiz?", func(): _salom(o)], _xayr()])
		"kotib": _gap("%s, amirim. Har jangdan keyin kim nima qilganini daftarga yozib boraman. Hozir daftarda %d kishi bor." % [s, H.s.daftar.size()], [["Jang daftarini ko'rsat", _daftarlar], _xayr()])
		"kanizak": _kanizak_gap("%s, amirim. " % s)
		_:
			_ovoz(o, "Assalomu alaykum, amir!")
			var x := func(f: Callable) -> void: _gap(Maslahat.xalq_gapi(o.kim), [["Yana nima gap?", func(): f.call(f)], _xayr()])
			x.call(x)

func _kanizak_gap(bosh: String) -> void:
	var tg := [_xayr()]
	if int(H.s.tetik) != int(H.s.kun): tg.push_front(["Sharbat ichaman", func() -> void:
		H.s.tetik = H.s.kun
		_suhbat_tugat("Sharbat ichdingiz: bugun jangda zarbalarga chidamliroqsiz")])
	_gap(bosh + Maslahat.xalq_gapi("kanizak"), tg)

func _mahram_gap(o: Dictionary, bosh: String) -> void: # xos mahram kun tartibini biladi va odamlarni chorlab beradi
	var l := []
	if H.s.elchi: l.append("%d elchi qabulingizni kutyapti" % H.s.elchi.size())
	if H.nomzodlar(): l.append("sarkardalikka %d nomzod bor" % H.nomzodlar().size())
	if H.s.buyruq: l.append("%d sarkardangiz yurishda" % H.s.buyruq.size())
	if not H.ziyofatda(): l.append("saroyda hali ziyofat bermagansiz" if int(H.s.ziyofat) < 0 else "oxirgi ziyofatdan beri %d kun o'tdi" % (H.s.kun - int(H.s.ziyofat)))
	var tg := []
	if H.s.elchi: tg.append(["Elchilar taxt oldiga kelsin", func() -> void:
		var i := 0
		for e: Dictionary in odam: if e.kim == "elchi":
			_yubor(e, Vector2(-2.7 + i * 1.8, -37.4), Vector2(0, -1), 120.0)
			i += 1
		_suhbat_tugat("Elchilar taxt zaliga ketyapti")])
	tg.append(["Vazirlarni chorla", func() -> void:
		_chorla()
		_suhbat_tugat("Vazirlar taxt oldiga yig'ilyapti")])
	tg.append(["Ertalabgacha hech kim bezovta qilmasin", func() -> void:
		_suhbat_tugat()
		_uxla(1, 0.0, "Tong otdi. %d-kun boshlandi")])
	tg.append(["Saroyda nima gap?", func(): _mahram_gap(o, Maslahat.xalq_gapi("mahram") + " ")])
	tg.append(_xayr())
	_gap(bosh + ("Bugun: " + ", ".join(l) + "." if l else "Bugun shoshilinch ish yo'q."), tg)

func _tabib_gap(o: Dictionary, bosh: String) -> void:
	_gap(bosh + "Malhamim yarani tez bitiradi: yaralansangiz, bir kun emas, yetti soatda oyoqqa turasiz. Hozir sizda %d ta bor." % H.s.malham, [["Malham tayyorla (%d oltin)" % H.MALHAM[0], func() -> void:
		var x: String = H.malham_ol()
		if not x: O.chal("tanga", 0.6)
		_tabib_gap(o, (x if x else "Mana, tayyor.") + " ")], _xayr()])

func _daftarlar() -> void: # kotib daftari: eng ko'p dushman yiqitganlar birinchi
	var o := _royxat("Jang daftari")
	var l: Array = H.s.daftar.keys()
	l.sort_custom(func(a, b): return int(H.s.daftar[a].yiq) > int(H.s.daftar[b].yiq))
	if l.is_empty(): o[1].add_child(Ui.matn("Daftar hali bo'sh. Birinchi jangdan keyin jasurlar va sarkardalar shu yerda paydo bo'ladi.", 800, 22))
	for ism: String in l:
		var q := Ui.qator()
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		o[1].add_child(q)
		q.add_child(Ui.matn("%s\n%s" % [ism, H.daftar(ism)], 640, 20))
		q.add_child(Ui.tugma("Daftari", func(): _daftar(ism), 180))

func _ovoz(o: Dictionary, m: String) -> void: # faqat ovozi bor gaplar eshitiladi (asbob/gap.py)
	var kim: String = {"moliya": "vazir", "tashqi": "chopon", "olim": "chopon", "lashkar": "sarkarda", "sarkarda": "sarkarda", "jasur": "soqchi", "soqchi": "soqchi", "elchi": "savdogar"}.get(o.kim, "savdogar")
	O.gap(kim, [m], 0.9, 0.96 + 0.08 * o.r)

func _olim_tugma() -> Array:
	return [["Dunyo qayoqqa ketyapti?", func(): _gap(Maslahat.olim_gapi(), _olim_tugma())], ["Eng muhim ishim nima?", func():
		var t: Dictionary = Maslahat.mavzular()[0]
		_gap("Mening nazarimda, hozir eng muhimi shu: %s %s" % [t.m, t.nega], [["Vazir bilan gaplashaman", func(): _suhbat_tugat("%s: Devonxonada" % Maslahat.VAZIR[t.kim])], ["Boshqa savolim bor", func(): _gap("Eshitaman, amirim.", _olim_tugma())]])], ["Solnomani ko'rsat", _xabarlar_oyna], _xayr()]

func _vazir(o: Dictionary, bosh := "", tashla := []) -> void: # vazir o'z sohasidagi eng muhim gapdan boshlaydi; juda muhim ish bo'lsa, boshqa sohanikini ham aytadi
	var l: Array = Maslahat.mavzular().filter(func(t): return not t.k in tashla)
	var men: Array = l.filter(func(t): return t.kim == o.kim)
	var t: Dictionary = l[0] if l and l[0].w > 90.0 and not (men and men[0].w > 60.0) else (men[0] if men else {})
	if t.is_empty(): return _gap(bosh + ["Mening sohamda boshqa gap yo'q, amirim.", "Qolgani joyida. Yangilik bo'lsa, o'zim aytaman.", "Hozircha shu. Boshqa vazirlardan ham so'rab ko'ring."].pick_random(), [["Umumiy ahvolni ayt", func(): _gap(Maslahat.boshqa_fikr(o.kim, {}), [["Rahmat", func(): _suhbat_tugat()], ["Boshidan gaplashaylik", func(): _vazir(o)]])], _xayr()])
	_mavzu(o, t, bosh + Maslahat.ayt(t), tashla + [t.k])

func _mavzu(o: Dictionary, t: Dictionary, m: String, tashla: Array, aytdi := []) -> void: # bitta masala muhokamasi
	var tg := []
	for x: Array in t.ish: tg.append([x[0], func() -> void:
		var xato: String = x[1].call()
		if xato: return _mavzu(o, t, xato, tashla, aytdi)
		Maslahat.qabul(t)
		O.chal("tanga" if t.get("narx", 0) else "muhr", 0.6)
		_odamlar_saqlab()
		_gap(["Bajariladi, amirim.", "Hoziroq farmon yuboraman.", "To'g'ri qaror. Shunday qilamiz."].pick_random() + _natija(), [["Yana nima deysiz?", func(): _vazir(o, "", tashla)], _xayr()])])
	if not "nega" in aytdi: tg.append(["Nega shunday deb o'ylaysiz?", func(): _mavzu(o, t, t.nega, tashla, aytdi + ["nega"])])
	if not "xavf" in aytdi: tg.append(["Men bunga qo'shilmayman", func(): _mavzu(o, t, Maslahat.xavfi(t), tashla, aytdi + ["xavf"])])
	for k: String in Maslahat.VAZIR: if k != o.kim and not k in aytdi and tg.size() < 6:
		tg.append(["%s nima deydi?" % Maslahat.VAZIR[k], func(): _mavzu(o, t, "%s: «%s»" % [Maslahat.VAZIR[k], Maslahat.boshqa_fikr(k, t)], tashla, aytdi + [k])])
		break
	tg.append(["Boshqa masala", func(): _vazir(o, "", tashla)])
	tg.append(_xayr())
	_gap(m, tg)

func _natija() -> String: return " Xazinada %d oltin, saroyda %d otliq qoldi." % [H.s.oltin, H.s.otliq]
func _odamlar_saqlab() -> void: # suhbat paytida ham ro'yxat yangilanadi, suhbatdosh yo'qolmaydi
	var o := suhbat
	_odamlar()
	if o and not o in odam: odam.append(o)

func _sarkarda_gap(o: Dictionary, m: String) -> void:
	var i: int = o.i
	if not i in H.sarkarda_lar() or H.sarkarda_nomi(i) != o.nom: return _suhbat_tugat()
	if m == "":
		_ovoz(o, "Qo'shin tayyor, amirim!")
		var nis: Array = H.nishonlar()
		m = "Mahoratim %.1f. %s" % [H.mahorat(i), "Buyrug'ingizni kutyapman." if nis.is_empty() else "%s qal'asida %d himoyachi bor, %s" % [H.Olam.J.joy[nis[0]].nom, H.garnizon(nis[0]), "ijozat bersangiz, olib beraman." if H.garnizon(nis[0]) * 1.5 < H.s.otliq else "hali kuchimiz yetmaydi, askar yig'ish kerak."]]
	_gap(m, [["Yurishga chiq", func(): _nishon(i)], ["Jangda qanday yo'l tutasan?", func():
		var od: String = H.odat()
		_sarkarda_gap(o, ["Siz yiqilsangiz ham, guruhim atrofimda turadi. Yonimdagilar kamroq qo'rqadi.", "Avval qanotni aylanib o'taman, markazga oxirida uraman.", "Dushman bizni o'rgangan: %s. Safni boshqacha tuzaylik." % {"hujum": "darrov hujumga o'tishimizni", "kut": "kutib turishimizni", "kamon": "kamonchilarimizni"}.get(od, "usulimizni") if od else "Dushman hali bizning usulimizni bilmaydi, shundan foydalanaylik.", "Ruhi past qo'shin bilan jangga kirmayman. %s" % ("Ziyofatdan keyin yigitlar bardam." if H.ziyofatda() else "Ziyofat bersangiz, yigitlar jonlanadi.")].pick_random())],
		["Askarlardan kim yaxshi?", func(): _sarkarda_gap(o, "Hali ajralib chiqqani yo'q, jangdan keyin aytaman." if H.s.jasur.is_empty() else "%s (%s): %d jangda %d dushmanni yiqitgan." % [H.s.jasur[0].ism, H.unvon(H.s.jasur[0]).to_lower(), H.s.jasur[0].jang, H.s.jasur[0].yiqitgan])],
		["Xizmatdan bo'shataman", func(): _boshat(i, func(): _suhbat_tugat())], _xayr()])

func _jasur_gap(o: Dictionary) -> void:
	var x: Dictionary = o.x
	if not x in H.s.jasur: return _suhbat_tugat()
	_ovoz(o, "Siz uchun jonim fido!")
	var tg := []
	if H.nomzodmi(x): tg.append(["Sarkarda qilib tayinlayman", func() -> void:
		var xato: String = H.tayinla(x)
		if xato: return _gap(xato, [_xayr()])
		O.chal("karnay", 0.6)
		_suhbat_tugat("%s endi sarkarda" % x.ism)])
	tg.append_array([["Qilgan ishlaringni ayt", func(): _gap(_jasur_matn(x), [["Barakalla", func(): _suhbat_tugat()], ["Ortga", func(): _jasur_gap(o)]])], _xayr()])
	_gap("%sdanman, %s. %s" % [x.yurt, H.unvon(x).to_lower(), "Sarkardalar meni nomzod deb ko'rsatishdi. Ishonsangiz, oqlayman." if H.nomzodmi(x) else "Hali o'rganyapman, keyingi jangda ko'rasiz."], tg)

func _jasur_matn(x: Dictionary) -> String:
	var m := "%s, %s. %d jang, %d dushman yiqitgan, hissasi %d ball (nomzodlikka %d kerak)." % [x.ism, H.unvon(x).to_lower(), x.jang, x.yiqitgan, x.ball, H.NOMZOD]
	for q: Array in x.ish: m += "\n%d-kun, %s: %s" % [q[0], q[1], q[2]]
	return m

func _elchi_gap(o: Dictionary, m: String) -> void:
	var e: Dictionary = o.e
	if not e in H.s.elchi: return _suhbat_tugat()
	var g: Array = H.elchi_matn(e)
	if m == "":
		_ovoz(o, "Hukmdorimdan salom, amir.")
		m = g[0]
	var tg := []
	for r: bool in [true, false]: tg.append([g[1] if r else g[2], func() -> void:
		var x: String = H.elchi_javob(e, r)
		if e in H.s.elchi: return _elchi_gap(o, x)
		O.chal("muhr", 0.6)
		_gap(x, [["Oq yo'l", func(): _suhbat_tugat()]])])
	if not e.has("savdo") and e.tur != "ittifoq": tg.append(["Savdolashaman", func(): _elchi_gap(o, H.elchi_savdo(e))])
	tg.append(["Yurtingizda ahvol qanday?", func(): _elchi_gap(o, "%s qo'lida %d kishi, %d shahar bor. Sizga munosabatimiz %s." % [H.Olam.J.davlat[e.davlat].hukmdor, H.davlat_kuchi(e.davlat), H.davlat_shaharlari(e.davlat), "yaxshi" if H.munosabat(e.davlat) > 20 else ("yomon" if H.munosabat(e.davlat) < -30 else "betaraf")])])
	tg.append(["O'ylab ko'raman", func(): _suhbat_tugat("Elchi javobingizni %d kun kutadi" % maxi(0, int(e.kun) + H.ELCHI_KUN - H.s.kun))])
	_gap(m, tg)

# ---------- Oynalar ----------
func _boshat(i: int, keyin: Callable) -> void:
	var o := Ui.oyna(ui, "Xizmatdan bo'shatish")
	o[1].add_child(Ui.matn("%s (mahorati %.1f) xizmatdan ketsinmi?%s" % [H.sarkarda_nomi(i), H.mahorat(i), " Uni keyin qayta chaqirish mumkin." if i < 100 else " U butunlay ketadi, tajribasi ham."], 620))
	o[1].add_child(Ui.tugma("Ha, bo'shataman", func() -> void:
		var x: String = H.boshat(i)
		o[0].queue_free()
		_odamlar()
		if x: return _xat(x)
		keyin.call(), 620))
	o[1].add_child(Ui.tugma("Yo'q, qolsin", func(): o[0].queue_free(), 620))

func _jasurlar() -> void: # nomzodlar va ularning qilgan ishlari
	var o := _royxat("Jasurlar va nomzodlar")
	var v: VBoxContainer = o[1]
	if H.s.jasur.is_empty(): v.add_child(Ui.matn("Hali hech kim ajralib chiqmadi. Jangda ko'p hissa qo'shgan askar shu ro'yxatga o'zi tushadi va asta-sekin nomzodgacha ko'tariladi.", 800, 22))
	for x: Dictionary in H.s.jasur:
		var q := Ui.qator()
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(q)
		var m := "%s, %s (%s). Hissasi %d ball, nomzodlikka %d kerak\n" % [x.ism, H.unvon(x).to_lower(), x.yurt, x.ball, H.NOMZOD]
		m += H.daftar(x.ism) if x.ism in H.s.daftar else "%d jang, %d dushman yiqitgan" % [x.jang, x.yiqitgan] # 0.29 gacha daftar yo'q edi
		q.add_child(Ui.matn(m, 430 if H.nomzodmi(x) else 630, 20))
		if x.ism in H.s.daftar: q.add_child(Ui.tugma("Daftari", func(): _daftar(x.ism), 180))
		if H.nomzodmi(x): q.add_child(Ui.tugma("Tayinlash", func() -> void:
			var xato: String = H.tayinla(x)
			if xato: return _xat(xato)
			O.chal("karnay", 0.6)
			o[0].queue_free()
			_odamlar()
			_sarkardalar(), 190))

func _daftar(ism: String) -> void: # har jangi alohida qatorda: qayerda, nechta dushmanni yiqitgan, nima bilan ajralgan
	var o := _royxat("%s: jang daftari" % ism)
	o[1].add_child(Ui.matn(H.daftar(ism), 800, 22))
	if not ism in H.s.daftar: return
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 8)
	o[1].add_child(g)
	for m: String in ["Kun", "Jang", "Natija", "O'zi", "Guruhi", "Ajralgan ishi"]: g.add_child(Ui.yozuv(m, 20, Ui.OLTIN))
	for x: Array in H.s.daftar[ism].l:
		for m: String in ["%d" % x[0], x[1], "g'alaba" if int(x[2]) else "mag'lubiyat", "%d" % x[3], "%d" % x[4] if int(x[4]) else ""]: g.add_child(Ui.yozuv(m, 20))
		g.add_child(Ui.matn(x[5], 330, 20))

func _royxat(sarlavha: String) -> Array: # uzun ro'yxat uchun suriladigan oyna
	var o := Ui.oyna(ui, sarlavha)
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(840, 400)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	o[1].add_child(s)
	var v := Ui.ustun(12)
	s.add_child(v)
	o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 840))
	return [o[0], v]

var _bolim := "bosh" # Sarkardalar oynasining ochiq bo'limi
func _sarkardalar() -> void:
	var o := _royxat("Sarkardalar")
	var v: VBoxContainer = o[1]
	var qayta := func():
		o[0].queue_free()
		_yangila()
		_sarkardalar()
	var bosh: Array = H.sarkarda_lar().filter(func(i): return not H.bandmi(i))
	var band: Array = H.sarkarda_lar().filter(H.bandmi)
	var tb := Ui.qator(8)
	for x: Array in [["bosh", "Bo'sh turgan (%d)" % bosh.size()], ["yurish", "Yurishda (%d)" % band.size()], ["boshqa", "Jasurlar va yangilar (%d)" % H.nomzodlar().size()]]:
		var b := Ui.tugma(x[1], func():
			_bolim = x[0]
			qayta.call(), 274)
		b.add_theme_font_size_override("font_size", 20)
		if _bolim == x[0]: b.add_theme_stylebox_override("normal", Ui.quti(Color(0.5, 0.36, 0.1, 0.98)))
		tb.add_child(b)
	v.get_parent().add_sibling(tb)
	v.get_parent().get_parent().move_child(tb, 1) # sarlavha ostida, ro'yxat surilsa ham joyida
	match _bolim:
		"bosh":
			if bosh.is_empty(): v.add_child(Ui.matn("Bo'sh sarkarda yo'q: hammasi yurishda." if band else "Mashhur amirlar 100 askaringiz yoki bitta shahringiz bo'lganda o'zi keladi.", 800, 20))
			for i: int in bosh: _bosh_satr(v, i, o, qayta)
		"yurish":
			if band.is_empty(): v.add_child(Ui.matn("Hozir hech kim yurishda emas. \"Bo'sh turgan\" bo'limidan birini yuboring.", 800, 20))
			for i: int in band: _band_satr(v, i, qayta)
		_:
			v.add_child(Ui.tugma("Jasurlar va nomzodlar (%d)" % H.nomzodlar().size(), func():
				o[0].queue_free()
				_jasurlar(), 800))
			_yaratish(v, qayta)
			for i: int in H.s.ketgan.map(func(x): return int(x)):
				var q := Ui.qator()
				q.alignment = BoxContainer.ALIGNMENT_BEGIN
				v.add_child(q)
				q.add_child(Ui.matn("%s (bo'shatilgan)" % H.sarkarda_nomi(i), 400, 21))
				q.add_child(Ui.tugma("Qayta chaqirish", func():
					H.chaqir(i)
					qayta.call(), 370))

func _bosh_satr(v: VBoxContainer, i: int, o: Array, qayta: Callable) -> void:
	var nom: String = H.sarkarda_nomi(i)
	v.add_child(Ui.nishon(nom, "Mahorati %.1f, o'z qo'shini %d / %d" % [H.mahorat(i), H.tuman(i), H.tuman_sigim(nom)], H.mahorat(i) / 10.0))
	v.add_child(Ui.matn(H.daftar(nom), 800, 18))
	var q := Ui.qator(8)
	q.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_child(q)
	q.add_child(Ui.tugma("Yurishga", func():
		o[0].queue_free()
		_nishon(i), 150))
	for n: int in [500, 2000, -H.tuman(i)]:
		if n: q.add_child(Ui.tugma("+%d" % n if n > 0 else "Qaytarib olish", func():
			var x: String = H.tuman_ber(i, n)
			if x: _xat(x)
			else: qayta.call(), 100 if n > 0 else 180))
	q.add_child(Ui.tugma("Daftari", func(): _daftar(nom), 110))
	q.add_child(Ui.tugma("Bo'shatish", func(): _boshat(i, qayta), 145))

func _band_satr(v: VBoxContainer, i: int, qayta: Callable) -> void:
	var y: Dictionary = H.s.buyruq.filter(func(x): return int(x.kim) == i)[0]
	v.add_child(Ui.nishon(H.sarkarda_nomi(i), "Mahorati %.1f" % H.mahorat(i), H.mahorat(i) / 10.0))
	v.add_child(Ui.matn(H.buyruq_matni(y), 800, 20))
	var q := Ui.qator(8)
	q.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_child(q)
	q.add_child(Ui.tugma("Xaritada ko'rsat", func(): H.asosiy.och("xarita", {"sark": i}), 230))
	if y.hol == "qamal": q.add_child(Ui.tugma("Hamla" if y.usul != "hamla" else "Qurshov", func():
		y.usul = "hamla" if y.usul != "hamla" else "qurshov"
		H.saqla()
		qayta.call(), 150))
	if y.hol != "qayt": q.add_child(Ui.tugma("Qaytsin", func():
		H.qaytar(y)
		qayta.call(), 150))
	q.add_child(Ui.tugma("Daftari", func(): _daftar(H.sarkarda_nomi(i)), 130))

func _yaratish(v: VBoxContainer, qayta: Callable) -> void: # o'yinchi o'z sarkardasini yaratadi
	if H.s.yangi_sarkarda.size() >= H.YANGI_SARKARDA: return
	v.add_child(Ui.matn("Yangi sarkarda: jangda guruh boshida turadi, siz yiqilsangiz qo'shinni ushlab qoladi. G'alabalar bilan mahorati o'sadi.", 800, 20))
	var q := Ui.qator()
	q.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_child(q)
	var bor: Array = H.sarkarda_lar().map(func(i): return H.sarkarda_nomi(i))
	var ism := LineEdit.new()
	ism.text = H.ISMLAR.filter(func(x): return not "Amir " + x in bor).map(func(x): return "Amir " + x).pick_random()
	ism.max_length = 24
	ism.custom_minimum_size = Vector2(400, 56)
	ism.add_theme_font_size_override("font_size", 24)
	q.add_child(ism)
	var b := Ui.tugma("Yaratish  (%d oltin)" % H.sarkarda_narxi(), func():
		var x: String = H.sarkarda_yarat(ism.text)
		if x != "":
			_xat(x)
			return
		O.chal("karnay", 0.6)
		qayta.call(), 370)
	b.disabled = H.s.oltin < H.sarkarda_narxi()
	q.add_child(b)

func _nishon(i: int) -> void:
	var o := _royxat(H.sarkarda_nomi(i) + " qayerga borsin?")
	var v: VBoxContainer = o[1]
	var meni: Array = H.Olam.J.joy.keys().filter(func(k): return H.meniki(k) and k != "kesh")
	for k: String in H.nishonlar().slice(0, 14) + meni:
		var q := Ui.qator(8)
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(q)
		var himoya: bool = H.meniki(k)
		q.add_child(Ui.matn("%s\n%s" % [H.Olam.J.joy[k].nom, "Sizniki: himoya qilsin" if himoya else "%s, %d himoyachi" % [H.Olam.J.davlat[H.egasi(k)].nom, H.garnizon(k)]], 270, 20))
		for u: float in [0.0, 0.25, 0.5, 0.75]:
			var n := int(H.s.otliq * u)
			var jm: int = n + H.tuman(i) # o'z qo'shini har doim u bilan ketadi
			if n == 0 and jm == 0: continue
			var b := Ui.tugma("%d otliq" % jm, func():
				var x: String = H.yubor(i, k, n)
				o[0].queue_free()
				_suhbat_tugat()
				_yangila()
				if x != "": _xat(x)
				else: O.chal("karnay", 0.6), 128)
			b.disabled = jm < 20 or H.s.oltin < jm * H.YUR_NARX
			q.add_child(b)
	v.add_child(Ui.matn("Yurish xarajati: har ikki otliqqa bir oltin. Manzilga ikki kunda yetadi, keyin qamal boshlanadi.", 800, 19))

func _xat(m: String) -> void:
	var o := Ui.oyna(ui, "Saroy")
	o[1].add_child(Ui.matn(m, 560))
	o[1].add_child(Ui.tugma("Tushunarli", func(): o[0].queue_free(), 560))

func _elchilar() -> void:
	if H.s.elchi.is_empty(): return _xat("Hozir elchi yo'q. Shahar olsangiz yoki qo'shnilar urush boshlasa, o'zlari kelishadi.")
	var e: Dictionary = H.s.elchi[0]
	var d: Dictionary = H.Olam.J.davlat[e.davlat]
	var o := Ui.oyna(ui, "%s elchisi" % d.nom)
	var g: Array = H.elchi_matn(e)
	o[1].add_child(Ui.matn("%s nomidan: %s\n\nQo'shini: %d     Munosabat: %d     Javobni yana %d kun kutadi" % [d.hukmdor, g[0], H.davlat_kuchi(e.davlat), H.munosabat(e.davlat), int(e.kun) + H.ELCHI_KUN - H.s.kun], 720))
	for r: bool in [true, false]: o[1].add_child(Ui.tugma(g[1] if r else g[2], func():
		var x: String = H.elchi_javob(e, r)
		o[0].queue_free()
		_yangila()
		_xat(x), 720))
	o[1].add_child(Ui.tugma("Keyinroq", func(): o[0].queue_free(), 720))
