extends Node3D
# Qishloq va shahar odamlari: ko'chada yurganlar, dalada ketmon chopayotganlar, o'ynayotgan bolalar, mol, tovuq va itlar.
# Eng yaqin ikki joyniki jonli hisoblanadi. Har kimning o'z uyi, oilasi (kod/oila.gd), ishi va dini (kod/din.gd) bor:
# tongda uyidan chiqadi, dalasiga yoki bozorga boradi, ibodat vaqtida ibodat qiladi, kechqurun uyiga qaytadi. Qaroqchi kelsa hamma uyiga qochadi
const Oila = preload("res://kod/oila.gd")
const Din = preload("res://kod/din.gd")
const Mahalla = preload("res://kod/mahalla.gd")
const Olam = preload("res://kod/olam.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const H = preload("res://kod/holat.gd")
const Motor = preload("res://kod/motor.gd")
const TOLA := {"tovuq": 0.9, "xoroz": 0.9, "it": 5.0, "sigir": 3.2, "qoy": 3.0, "echki": 3.0, "tuya": 3.0}
const CHAQQON := {"it": 6.0, "sigir": 1.3, "qoy": 3.6, "echki": 4.2, "tuya": 1.0} # burilish tezligi, rad/s: faqat bosh qaragan tomonga yuradi
var d: Node3D # dunyo sahnasi
var joylar := {} # nom -> {od: odamlar, top, varrak...}
var tayyorlar := {} # yaqinlashib kelayotgan joyning odamlari oldindan, bo'lib-bo'lib tuziladi: kirganda kadr qotmaydi
var tuzilyapti := {}
var xotira := {} # yaqinda chiqib ketilgan joy: [odamlari, soat]. Qaytilsa, hamma o'z ishi va holati bilan turadi
const ESLA := 3.0 # shuncha o'yin soati; undan keyin kun vaqtiga qarab qaytadan tuziladi
signal davom
var shoshil := false
var bolak := 0 # shu kadrdagi ish boshlangan vaqt, mks
var tov_t := 3.0 # navbatdagi jonivor ovozigacha, soniya
var top_m: MeshInstance3D
var var_m: MeshInstance3D
var ip_m: MeshInstance3D

func _ready() -> void:
	qish = H.fasl_nomi() == "qish"
	top_m = _shakl(SphereMesh.new(), Color(0.30, 0.17, 0.09))
	top_m.scale = Vector3.ONE * 0.34 # charm to'p
	var st := SurfaceTool.new() # varrak: ikki uchburchak va dumi
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for u: Array in [[Vector3(0, 0.7, 0), Vector3(0.5, 0, 0.08), Vector3(-0.5, 0, 0.08)], [Vector3(0.5, 0, 0.08), Vector3(0, -0.7, 0), Vector3(-0.5, 0, 0.08)], [Vector3(-0.05, -0.65, 0), Vector3(0.05, -0.65, 0), Vector3(0.12, -2.3, 0.5)]]:
		for v: Vector3 in u: st.add_vertex(v)
	st.generate_normals()
	var_m = _shakl(st.commit(), Color(0.55, 0.09, 0.06))
	ip_m = _shakl(CylinderMesh.new(), Color(0.75, 0.72, 0.64))

func _shakl(m: Mesh, r: Color) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	var t := StandardMaterial3D.new()
	t.albedo_color = r
	t.roughness = 0.85
	t.cull_mode = BaseMaterial3D.CULL_DISABLED
	i.mesh = m
	i.material_override = t
	i.visible = false
	add_child(i)
	return i

func _nuqta(kocha: Array, u: float, L := -1.0) -> Vector2: # ko'cha bo'ylab u metrdagi nuqta, oxirida ortiga qaytadi
	u = pingpong(u, L if L >= 0.0 else _uzun(kocha))
	for i in range(1, kocha.size()):
		var a := Vector2(kocha[i - 1][0], kocha[i - 1][1])
		var b := Vector2(kocha[i][0], kocha[i][1])
		var l := a.distance_to(b)
		if u <= l: return a.lerp(b, u / maxf(l, 0.01))
		u -= l
	return Vector2(kocha[-1][0], kocha[-1][1])

func _uzun(kocha: Array) -> float:
	var L := 0.0
	for i in range(1, kocha.size()): L += Vector2(kocha[i][0], kocha[i][1]).distance_to(Vector2(kocha[i - 1][0], kocha[i - 1][1]))
	return L

func _uylar(j: Dictionary) -> Array: # [uy raqami, eshigi, ko'cha raqami, ko'cha metri]
	var r := []
	for i in j.uy.size():
		var h: Array = j.uy[i]
		if not h[4].begins_with("hovli"): continue
		var e: Vector2 = h[1] + (Vector2(0.6, 9.6) if not h[4] in ["hovli6", "hovli7"] else Vector2(0.5, 5.0)).rotated(-h[2])
		var l: Vector2 = (e - j.c).rotated(j.a)
		var eng := [1e9, 0, 0.0]
		for ki in j.q.kocha.size():
			var kc: Array = j.q.kocha[ki]
			var L := 0.0
			for q in range(1, kc.size()):
				var a := Vector2(kc[q - 1][0], kc[q - 1][1])
				var b := Vector2(kc[q][0], kc[q][1])
				var t := Geometry2D.get_closest_point_to_segment(l, a, b)
				if t.distance_to(l) < eng[0]: eng = [t.distance_to(l), ki, L + a.distance_to(t)]
				L += a.distance_to(b)
		r.append([i, e, eng[1], eng[2]])
	return r

func _uyli(x: Dictionary, o: Dictionary, h: Array, k: String) -> void: # odam shu xonadonniki bo'ladi
	var j: Dictionary = x.j
	var oi: Dictionary = x.oila.get_or_add(h[0], Oila.tuz(k, h[0], j.uy[h[0]][4]))
	var rol: Array = ["ona"] if o.tur == "ayol0" else ["bola"] if o.bo < 0.85 else ["ota", "o'g'il", "bobo"]
	var a: Array = oi.azo.filter(func(z): return z.rol in rol and (o.bo >= 0.85 or (z.kal == "qiz0") == (o.tur == "qiz0")))
	if a.is_empty(): a = oi.azo.filter(func(z): return z.rol in rol)
	var azo: Dictionary = a[o.i % a.size()] if a else oi.azo[0]
	o.merge({"uy_i": h[0], "eshik": h[1], "azo": azo, "kech": fposmod(o.r * 37.0, 1.0) * 1.2, "ibodatli": fposmod(o.r * 91.0, 1.0) < 0.75 and o.ish != "don"}, true)

func _nafas() -> void: # bir kadrda ko'pi bilan 1 ms: qolgani keyingi kadrda davom etadi
	if not shoshil and Time.get_ticks_usec() - bolak > 1000: await davom

func _kir(k: String) -> Dictionary: # joyga kirildi: tayyor bo'lmasa shu yerning o'zida tugatiladi
	var soat: float = H.s.kun * 24.0 + H.s.soat
	var x: Dictionary = xotira[k][0] if xotira.has(k) and absf(soat - xotira[k][1]) < ESLA else {}
	xotira.erase(k)
	if x.is_empty():
		shoshil = true
		if not tayyorlar.has(k) and not tuzilyapti.has(k): _tuz(k)
		davom.emit()
		shoshil = false
		x = tayyorlar[k]
	tayyorlar.erase(k)
	x.yangi = d.kadr + 45
	return x

func _chiq(k: String) -> void:
	if joylar[k].toy.get("olov"): joylar[k].toy.olov.queue_free()
	joylar[k].toy.erase("olov")
	if joylar[k].get("isin"): joylar[k].isin.olov.queue_free()
	joylar[k].erase("isin")
	xotira[k] = [joylar[k], H.s.kun * 24.0 + H.s.soat]
	if xotira.size() > 4: xotira.erase(xotira.keys()[0])
	joylar.erase(k)

func _oldindan(k: String, j: Dictionary) -> void: # joy yaqinlashyapti: ko'chalar tarmog'i orqa ipda, odamlari bo'lib-bo'lib
	if joylar.has(k): return # hali yashayapti, hozir chiqadi
	var m: RefCounted = d.mah.motor
	if j.yo == null or j.uyl == null:
		if not m.bor("odam"): m.ber(2, "odam", func(): return [_yollar(j), _uylar(j)], func(n):
			j.yo = n[0]
			j.uyl = n[1])
	elif tuzilyapti.is_empty() and not tayyorlar.has(k) and not xotira.has(k):
		for q: String in tayyorlar.keys(): if not q in d.mah.yaqin: tayyorlar.erase(q) # boshqa tomonga ketildi
		_tuz(k)

func _tuz(k: String) -> void: # shu joyning odamlari: har safar bir xil. Natijasi: tayyorlar[k]
	tuzilyapti[k] = true
	bolak = Time.get_ticks_usec()
	var j: Dictionary = d.mah.joylar[k]
	var q: Dictionary = j.q
	var g := RandomNumberGenerator.new()
	g.seed = hash(k)
	var x := {"k": k, "j": j, "od": [], "top": Vector3.INF, "tv": Vector3.ZERO, "burul": Basis(), "yollar": _tayyor(j, "yo"), "yangi": 0, "oila": {}, "quvlar": {}, "toy": {}, "xavf": false, "ib": j.ib.map(func(b): return [b[0], b[1], 0]), "din": j.get("din", "islom"), "rasta": j.uy.filter(func(h): return h[4] == "bozor")}
	var uylar: Array = _tayyor(j, "uyl")
	var katta: bool = q.R > 150.0
	var dasht: bool = q.dala.is_empty()
	var ona := Mahalla.dunyo(j, 0.0, 34.0 if not katta else 96.0) # bolalar maydoni: qishloq oldida, shaharda darvoza ko'chasida
	x.top_joy = Mahalla.dunyo(j, 22.0, 24.0) if not katta else Mahalla.dunyo(j, 27.0, q.kocha[1][0][1] if q.kocha.size() > 1 else 104.0)
	var qosh := func(tur: String, ish: String, p: Vector2, bo: float, m := {}) -> Dictionary:
		var o := {"tur": tur + "0", "tn": tur, "ish": ish, "p": p, "v": Vector2.ZERO, "yon": g.randf() * TAU, "f": g.randf() * 9.0, "r": g.randf_range(0.72, 1.15), "bo": bo, "u": g.randf() * 200.0, "t": g.randf_range(0.0, 6.0), "uy": p, "zb": 0.0, "kut": 0, "vq": -1.0, "yoq": false, "kesh": [], "ka": Vector2.ZERO, "i": x.od.size(), "am": ["", 0.0, 0.0], "fr": 0.0, "ot": 0.0, "oti": false, "uyda": false}
		o["yk"] = o.yon
		o.merge(m, true)
		if Olam.tur(p.x, p.y).x < 0.2: x.od.append(o) # daryoda odam turmaydi
		return o
	for i in (26 if katta else 9): # ko'chada yurganlar
		await _nafas()
		var ki: int = g.randi() % q.kocha.size()
		var u := g.randf() * 220.0
		qosh.call("ayol" if i % 5 in [1, 3] else "yolovchi", "kocha", Mahalla.dunyo(j, _nuqta(q.kocha[ki], u).x, _nuqta(q.kocha[ki], u).y), g.randf_range(0.9, 0.96) if i % 5 in [1, 3] else g.randf_range(0.95, 1.06), {"k": ki, "u": u, "tz": g.randf_range(1.0, 1.5) * (1.0 if g.randf() < 0.5 else -1.0)})
	# har ko'chaning bozori va qudug'i bor; har kimning o'z uyi va ish joyi. u - ko'cha boshidan metr
	x.kocha = q.kocha.map(func(e): return {"L": _uzun(e), "bozor": _uzun(e) * g.randf_range(0.3, 0.45), "quduq": _uzun(e) * g.randf_range(0.6, 0.8)})
	H.tugilish(k)
	for b: Array in H.s.tugilgan[k]: # shu yerda tug'ilgan bolalar yil sayin ulg'ayadi
		var yosh: float = (H.s.kun - int(b[0])) / H.ULGAY
		if yosh < 0.12: continue # hali beshikda
		var ki: int = absi(hash(b[1])) % q.kocha.size()
		var u: float = g.randf() * x.kocha[ki].L
		var pt := _nuqta(q.kocha[ki], u)
		var bo := lerpf(0.5, 0.98, minf(1.0, yosh))
		qosh.call(("ayol" if b[2] else "yolovchi") if yosh >= 1.0 else ("qiz" if b[2] else "bola"), "kocha", Mahalla.dunyo(j, pt.x, pt.y), bo, {"k": ki, "u": u, "tz": g.randf_range(1.0, 1.5) * (0.7 + bo * 0.3)})
	var kocha_uy := {} # ko'cha -> uylari
	for h: Array in uylar: kocha_uy.get_or_add(h[2], []).append(h)
	for o: Dictionary in x.od:
		await _nafas()
		if o.ish != "kocha": continue
		var L: float = x.kocha[o.k].L
		o.u = pingpong(o.u, L)
		o.merge({"uyi": g.randf() * L, "ishi": g.randf() * L, "hol": "", "t": 0.0}, true)
		var yq: Array = kocha_uy.get(o.k, [])
		if yq:
			var h: Array = yq[g.randi() % yq.size()]
			o.uyi = h[3]
			_uyli(x, o, h, k)
		if g.randf() < 0.65: # yarmidan ko'pi allaqachon ishining ustida
			var n := _niyat(x, o)
			var l := _nuqta(q.kocha[o.k], n[1])
			o.merge({"u": n[1], "hol": n[0], "t": randf() * n[2], "p": Mahalla.dunyo(j, l.x + n[3], l.y + 1.0)}, true)
	var dl: Array = q.dala.filter(func(e): return int(e[2]) in [0, 2, 3, 4, 6])
	var dalali := uylar.duplicate()
	var bant := {}
	for i in mini(12 if katta else 8, mini(dl.size(), dalali.size())): # har dehqonning o'z dalasi bor: uyiga eng yaqin bo'shi
		await _nafas()
		var h: Array = dalali.pop_at(g.randi() % dalali.size())
		var hl: Vector2 = (h[1] - j.c).rotated(j.a)
		var e := []
		for dq: Array in dl: if not bant.has(dq) and (e.is_empty() or hl.distance_to(Vector2(dq[0], dq[1])) < hl.distance_to(Vector2(e[0], e[1]))): e = dq
		if e.is_empty(): break
		bant[e] = true
		var lx := g.randf_range(-e[3], e[3]) * 0.7
		var lz := g.randf_range(-e[4], e[4]) * 0.7
		var o: Dictionary = qosh.call("ketmonchi", "dala", Mahalla.dunyo(j, e[0] + lx, e[1] + lz), g.randf_range(0.95, 1.05), {"ekin": int(e[2])})
		_uyli(x, o, h, k)
		o.azo = x.oila[h[0]].azo[0]
	if x.rasta and uylar: # uysiz joyda (Issiqko'l) xaridor ham yo'q; bozor xaridorlari: rastama-rasta yuradi, savdolashadi
		var yaqinlar := uylar.duplicate() # bozorga yaqin xonadonlar
		yaqinlar.sort_custom(func(a, b): return a[1].distance_squared_to(x.rasta[0][1]) < b[1].distance_squared_to(x.rasta[0][1]))
		for i in [12, 18, 26, 32][H.s.grafika]:
			await _nafas()
			var ay: bool = i % 3 == 1
			var o: Dictionary = qosh.call("ayol" if ay else "yolovchi", "xaridor", _rasta_oldi(x.rasta[i % x.rasta.size()], g.randf()), g.randf_range(0.9, 0.96) if ay else g.randf_range(0.95, 1.06))
			o["ri"] = i % x.rasta.size()
			if yaqinlar: _uyli(x, o, yaqinlar[(i * 7) % mini(10, yaqinlar.size())], k)
	for b: Array in x.ib: if x.din == "islom": # imom: ibodatda safning oldida turadi
		var o: Dictionary = qosh.call("olim", "imom", b[0], 1.0, {"yon": b[1]})
		o.merge({"eshik": b[0] + Vector2(-sin(b[1]), -cos(b[1])) * 4.5, "ibodatli": true, "kech": 0.6, "saf": b}, true)
	for i in 7: qosh.call("qiz" if i % 3 == 2 else "bola", "quv", ona + Vector2.from_angle(i * 0.9) * g.randf_range(2.0, 7.0), g.randf_range(0.60, 0.76), {"g": 0, "myd": ona, "mr": 7.0}) # quvlashmachoq
	for td in (3 if katta else 1): # ko'chalarda yana bir necha to'da bola: biri quvlashadi, biri davra qurib oshiq o'ynaydi
		await _nafas()
		if uylar.is_empty(): break
		var h: Array = uylar[g.randi() % uylar.size()]
		var l := _nuqta(j.q.kocha[h[2]], h[3] + g.randf_range(-6.0, 6.0))
		var m := Mahalla.dunyo(j, l.x, l.y)
		for i in 5:
			if td == 1: qosh.call("bola", "oshiq", m + Vector2.from_angle(i * TAU / 5.0) * 1.25, g.randf_range(0.6, 0.76), {"myd": m, "yon": PI / 2.0 - i * TAU / 5.0 })
			else: qosh.call("qiz" if i % 2 else "bola", "quv", m + Vector2.from_angle(i * 1.25) * 3.0, g.randf_range(0.58, 0.76), {"g": td + 1, "myd": m, "mr": 4.6})
	for i in 5: qosh.call("bola", "top", x.top_joy + Vector2.from_angle(i * 1.25) * 5.0, g.randf_range(0.62, 0.78))
	qosh.call("bola", "varrak", ona + Vector2(11, 3).rotated(-j.a), 0.74)
	for i in (3 if not dasht else 5):
		var o: Array = dl[g.randi() % dl.size()] if not dl.is_empty() else [g.randf_range(-70, 70), g.randf_range(55, 85), 0, 6, 6]
		qosh.call("sigir", "otla", Mahalla.dunyo(j, o[0] + o[3] + 1.8, o[1] + g.randf_range(-6, 6)), g.randf_range(0.88, 1.02))
	var qr := Mahalla.dunyo(j, -46.0 if not katta else -30.0, 62.0 if not katta else 120.0)
	for i in (3 if dasht else 0): qosh.call("tuya", "otla", Mahalla.dunyo(j, g.randf_range(-75, 75), g.randf_range(60, 90)), g.randf_range(0.94, 1.04))
	await _nafas()
	for i in (22 if dasht else 12): qosh.call("echki" if i % 4 == 3 else "qoy", "suruv", qr + Vector2(g.randfn(0.0, 3.5), g.randfn(0.0, 3.5)), g.randf_range(0.85, 1.05), {"cho": qr})
	qosh.call("yolovchi", "gap", qr + Vector2(6, 2), 1.0)
	qosh.call("it", "it", qr + Vector2(4, 4), 1.08)
	for i in 9:
		var t := Mahalla.dunyo(j, (-9.0 if i < 5 else 14.0) + g.randf_range(-2, 2), (18.0 if not katta else 104.0) + g.randf_range(-2, 2))
		qosh.call("xoroz" if i % 5 == 0 else "tovuq", "don", t, g.randf_range(0.95, 1.15))
	for i in 2: qosh.call("it", "it", Mahalla.dunyo(j, 4.0 - i * 24.0, 27.0 if not katta else 108.0), g.randf_range(0.92, 1.08))
	for i in 2: qosh.call("nogora", "sozanda", ona, 1.0, {"eshik": ona, "kech": 0.0, "uyda": true}) # to'yda chiqadi
	await _ichkilar(x, k, g, qosh)
	await _nafas()
	for b: Array in j.by: if b[4] == "kir" and uylar: # qirg'oqda kir yuvayotgan ayol, yonida suvga kelgan sigir
		var o: Dictionary = qosh.call("ayol", "oshiq", b[1] + Vector2(0.1, -0.95).rotated(-b[2]), 0.94, {"myd": b[1] + Vector2(0.1, 3.0).rotated(-b[2]), "kir": true})
		var yq := uylar.duplicate()
		yq.sort_custom(func(a, c): return a[1].distance_squared_to(o.p) < c[1].distance_squared_to(o.p))
		_uyli(x, o, yq[0], k)
		qosh.call("sigir", "otla", b[1] + Vector2(8.0, -1.5).rotated(-b[2]), g.randf_range(0.88, 1.02))
	if uylar: # tungi qorovul: kunduzi uxlaydi, kechasi ko'cha aylanadi
		var h: Array = uylar[0]
		var o: Dictionary = qosh.call("yolovchi", "kocha", h[1], 1.02, {"k": h[2], "u": h[3], "uyi": h[3], "ishi": h[3], "tz": 1.15, "hol": "", "t": 0.0, "tungi": true})
		_uyli(x, o, h, k)
	for o: Dictionary in x.od:
		await _nafas()
		if not o.has("eshik") and uylar and o.ish in ["quv", "top", "varrak", "oshiq", "don"]: # bola va tovuqning uyi: eng yaqin hovlilardan biri
			var yq := []
			for i in uylar.size(): yq.append([uylar[i][1].distance_squared_to(o.p), i])
			yq.sort()
			_uyli(x, o, uylar[yq[o.i % mini(8, yq.size()) if o.ish != "don" else 0][1]], k)
		if o.has("eshik") and _uyqu(x, o):
			o.uyda = true
			o.p = o.eshik
	x["guruh"] = {} # ish bo'yicha ro'yxat: har safar hammani ko'rib chiqmaslik uchun
	for o: Dictionary in x.od: x.guruh.get_or_add(o.ish, []).append(o)
	x.top = Vector3(x.top_joy.x, Olam.bal(x.top_joy.x, x.top_joy.y) + 1.0, x.top_joy.y)
	tuzilyapti.erase(k)
	tayyorlar[k] = x

const SHAHARLIK := {"shahar": 16, "xitoy": 16, "rus": 14, "qala": 8}
func _ichkilar(x: Dictionary, k: String, g: RandomNumberGenerator, qosh: Callable) -> void: # qal'a ichida yashaydiganlar: rastadan rastaga, hovuzga, uyiga yuradi
	var j: Dictionary = x.j
	var q: Dictionary = Mahalla.ICH.get(j.tur, {})
	if q.is_empty(): return
	var a := AStar2D.new()
	for i in q.nuqta.size(): a.add_point(i, Mahalla.dunyo(j, q.nuqta[i][0], q.nuqta[i][1]))
	for e: Array in q.yol: a.connect_points(int(e[0]), int(e[1]))
	x["ichyol"] = a
	var sot: Array = q.sot.slice(0, 6)
	for i in SHAHARLIK[j.tur] + sot.size():
		await _nafas()
		var ei: int = g.randi() % q.eshik.size()
		var e: Array = q.eshik[ei]
		var ay: bool = i >= sot.size() and i % 3 == 1
		var p: Vector2 = a.get_point_position(g.randi() % q.nuqta.size())
		var o: Dictionary = qosh.call("ayol" if ay else "yolovchi", "ichki", p, g.randf_range(0.9, 0.96) if ay else g.randf_range(0.95, 1.06))
		var oi: Dictionary = x.oila.get_or_add(1000 + ei, Oila.tuz(k, 1000 + ei, Mahalla.ICH_UY.get(j.tur, "hovli0")))
		o.merge({"uy_i": 1000 + ei, "eshik": Mahalla.dunyo(j, e[0], e[1]), "azo": oi.azo[1 if ay else 0], "kech": g.randf() * 1.2, "ibodatli": false}, true)
		if i < sot.size():
			var s := Mahalla.dunyo(j, sot[i][0], sot[i][1])
			o.merge({"sot": j.a + sot[i][2], "p": s, "m": s, "uy": s, "keldi": true}, true)
	var lav := func(tur: String, ish: String, p: Vector2, nomi: String, m := {}) -> void: # o'z vazifasi bor shaharliklar
		var o: Dictionary = qosh.call(tur, ish, p, 1.02)
		var ei: int = o.i % q.eshik.size()
		o.merge({"uy_i": 1000 + ei, "eshik": Mahalla.dunyo(j, q.eshik[ei][0], q.eshik[ei][1]), "azo": x.oila.get_or_add(1000 + ei, Oila.tuz(k, 1000 + ei, Mahalla.ICH_UY.get(j.tur, "hovli0"))).azo[0], "kech": g.randf(), "ibodatli": false, "lavozim": nomi}, true)
		o.merge(m, true)
	for e: float in [-1.0, 1.0]: # darvozabonlar: ravoqning ikki yonida, tashqariga qarab turadi
		var p := Mahalla.dunyo(j, e * (d.ESHIK[j.tur][1] + 1.1), d.ESHIK[j.tur][0] + 3.2)
		lav.call("piyoda", "posbon", p, "Darvozabon", {"yon": j.a + PI, "eshik": Mahalla.dunyo(j, 0.0, d.ESHIK[j.tur][0] - 3.0)})
	for i in 2: lav.call("piyoda", "ichki", a.get_point_position(g.randi() % q.nuqta.size()), "Mirshab", {"tungi": true})
	if sot: lav.call("nogora", "ichki", Mahalla.dunyo(j, sot[0][0], sot[0][1]) + Vector2(0, 3.4).rotated(-j.a - sot[0][2]), "Jarchi")
	if x.din == "islom": lav.call("bobo", "ichki", a.get_point_position(g.randi() % q.nuqta.size()), "Qalandar")

static func _rasta_oldi(r: Array, t: float) -> Vector2: return r[1] + Vector2(lerpf(-7.4, 7.4, t), 2.5 + fposmod(t * 7.3, 1.0) * 1.3).rotated(-r[2])

func _tayyor(j: Dictionary, nom: String) -> Variant: # joy o'zgarmaydi: ko'chalar tarmog'i va uylar ro'yxati bir marta hisoblanadi
	if j[nom] == null: j[nom] = _yollar(j) if nom == "yo" else _uylar(j)
	return j[nom]

func _yollar(j: Dictionary) -> AStar2D: # ko'chalar tarmog'i: odamlar uylar orasidan emas, ko'chadan yuradi
	var a := AStar2D.new()
	var kim := PackedInt32Array() # nuqta qaysi ko'chaniki
	var p := PackedVector2Array()
	var kat := {} # 8 m katak -> nuqtalari
	for ki in j.q.kocha.size():
		var L := _uzun(j.q.kocha[ki])
		var n := maxi(1, int(L / 7.0))
		for i in n + 1:
			var l := _nuqta(j.q.kocha[ki], L * i / n, L)
			p.append(Mahalla.dunyo(j, l.x, l.y))
			a.add_point(kim.size(), p[-1])
			if i > 0: a.connect_points(kim.size() - 1, kim.size())
			kat.get_or_add(Vector2i((p[-1] / 8.0).floor()), []).append(kim.size())
			kim.append(ki)
	for i in kim.size(): # yaqin nuqtalar ulanadi (7.07 m), tartibi raqam bo'yicha
		var yq := []
		var k := Vector2i((p[i] / 8.0).floor())
		for x in 3: for z in 3: for q: int in kat.get(k + Vector2i(x - 1, z - 1), []): if q > i and kim[i] != kim[q] and p[i].distance_squared_to(p[q]) < 50.0: yq.append(q)
		yq.sort()
		for q: int in yq: a.connect_points(i, q)
	return a

func _yolda(x: Dictionary, o: Dictionary, m: Vector2) -> Vector2: # m ga borish uchun hozir qaysi nuqtaga yurish kerak
	if o.p.distance_to(m) < (3.2 if o.ish == "ichki" else 13.0): return m # qal'a ichi tor: yaqin joyga ham yo'lakdan
	if o.get("ym", Vector2.INF).distance_to(m) > 4.0:
		o["ym"] = m
		var yo: AStar2D = x.ichyol if o.ish == "ichki" else x.yollar
		o["yol"] = yo.get_point_path(yo.get_closest_point(o.p), yo.get_closest_point(m), true)
		if o.yol.size() < 2 or o.ish != "ichki" and o.p.distance_to(o.yol[0]) + o.yol[-1].distance_to(m) > o.p.distance_to(m) * 1.3: o.yol = PackedVector2Array()
		for i in o.yol.size(): o.yol[i] = d._sig(o.yol[i] + Vector2(o.r - 1.0, 0.93 - o.r) * 6.0, 0.0, false) # hamma bir chiziqdan yurmaydi, nuqta devor yoki daraxt ichida qolmaydi
		o["yi"] = 1 if o.yol.size() > 1 and o.p.distance_to(o.yol[1]) < o.yol[0].distance_to(o.yol[1]) else 0
	while o.yi < o.yol.size() and o.p.distance_to(o.yol[o.yi]) < 1.6: o.yi += 1
	return m if o.yi >= o.yol.size() else o.yol[o.yi]

func _uyqu(x: Dictionary, o: Dictionary) -> bool: # hozir uyida bo'ladigan vaqtimi
	var s: float = H.s.soat
	if o.ish == "sozanda": return x.toy.is_empty()
	if o.ish == "posbon": return x.xavf and o.p.distance_to(d.tp) > 60.0 or not d.ochiqmi(x.k) # dushman shahrida darvoza yopiq
	if o.has("tungi"): return s > 5.0 and s < 20.6
	if x.xavf: return true
	if o.has("toy"): return false
	if d.yer.hv.y > 0.5 and not o.has("tungi") and o.ish != "imom" and (o.ish in ["varrak", "don"] or absi(hash([o.i, H.s.kun, "yogin"])) % 5 < 3): return true # yomg'ir yoki qum bo'ronida ko'pchilik uyiga yashirinadi
	if qish and not o.has("tungi") and o.ish != "imom": # qishda ko'cha bo'shaydi: varrak va dala yo'q, bolalarning bir qismi qorda o'ynaydi
		if o.ish in ["varrak", "dala"] or o.has("kir"): return true
		if absi(hash([o.i, int(s / 3.0)])) % 5 < (3 if o.ish != "don" else 2): return true
		if s > 16.8 or s < 7.4: return true
	if o.ish == "don": return s > 18.6 or s < 5.2
	return s > (17.4 if o.bo < 0.85 else 18.8 if o.ish != "imom" else 20.0) + o.kech or s < (6.6 if o.bo < 0.85 else 4.8) + o.kech * 0.7

var qish := false # hozir qishmi
const TOY := [16.5, 22.4] # to'y soatlari
func _toy(x: Dictionary, k: String) -> void: # ba'zi oqshom bir xonadonda to'y bo'ladi: nog'ora, gulxan, mehmonlar
	var s: float = H.s.soat
	var bor: bool = s > TOY[0] and s < TOY[1] and absi(hash([k, H.s.kun, "toy"])) % 3 == 0 and not x.xavf and x.oila.size() > 3
	if not bor:
		if x.toy.is_empty(): return
		for o: Dictionary in x.od: o.erase("toy")
		if x.toy.get("olov"): x.toy.olov.queue_free()
		x.toy = {}
		return
	if x.toy.is_empty():
		if s > TOY[0] + 1.0: x.yangi = d.kadr + 45 # Temur to'y ustiga keldi: mehmonlar allaqachon yig'ilgan
		var uylar: Array = _tayyor(x.j, "uyl").duplicate()
		uylar.sort_custom(func(a, b): return a[1].distance_squared_to(d.tp) < b[1].distance_squared_to(d.tp))
		var joyi := func(u: Array) -> Vector2:
			var n := _nuqta(x.j.q.kocha[u[2]], u[3])
			return Mahalla.dunyo(x.j, n.x, n.y)
		var keng := func(u: Array) -> float: # davra uchun joy: imoratdan yiroq va tekis
			var p: Vector2 = joyi.call(u)
			var qiya: float = absf(Olam.bal(p.x + 7.0, p.y) - Olam.bal(p.x - 7.0, p.y)) + absf(Olam.bal(p.x, p.y + 7.0) - Olam.bal(p.x, p.y - 7.0))
			return x.j.uy.reduce(func(a, b): return minf(a, b[1].distance_to(p)), 18.0) - qiya * 4.0
		var yq := uylar.slice(0, 14) # Temurga yaqin xonadonlardan: uzoqdagisini baribir ko'rmaydi
		yq.sort_custom(func(a, b): return keng.call(a) > keng.call(b))
		var h: Array = yq[absi(hash([k, H.s.kun])) % mini(3, yq.size())]
		x.toy = {"p": joyi.call(h), "uy": x.oila.get_or_add(h[0], Oila.tuz(k, h[0], x.j.uy[h[0]][4])), "ayt": false, "ber": false}
		var ml: Array = x.od.filter(func(o): return o.has("eshik") and o.ish in ["kocha", "xaridor", "dala", "quv"] and not o.has("tungi") and (o.eshik if o.uyda else o.p).distance_to(x.toy.p) < 90.0)
		if ml.size() < 14: ml = x.od.filter(func(o): return o.has("eshik") and o.ish in ["kocha", "xaridor", "dala", "quv"] and not o.has("tungi")) # chekka uyda bo'lsa uzoqdan ham kelishadi
		ml.sort_custom(func(a, b): return (a.eshik if a.uyda else a.p).distance_squared_to(x.toy.p) < (b.eshik if b.uyda else b.p).distance_squared_to(x.toy.p))
		ml = ml.slice(0, 22)
		for i in ml.size(): ml[i]["toy"] = i
		var sz := 0
		for o: Dictionary in x.od: if o.ish == "sozanda":
			o["toy"] = -1 - sz
			o.eshik = h[1]
			o.p = h[1]
			sz += 1
	if d.yer.tun > 0.3 and not x.toy.get("olov"): x.toy["olov"] = d._gulxan(x.toy.p)
	if x.toy.p.distance_to(d.tp) < 90.0 and not x.toy.ayt:
		x.toy.ayt = true
		d.hud.xabar("%sning uyida to'y! Nog'ora chalinyapti, mehmonlar yig'ilgan" % x.toy.uy.ota, true)
	if x.toy.p.distance_to(d.tp) < 45.0 and d.kadr % 720 == 0: d.O.chal("olqish", 0.35 * (1.0 - x.toy.p.distance_to(d.tp) / 45.0))

func _isin(x: Dictionary) -> void: # qishda ko'chada bitta gulxan: Temurga yaqin gavjum ko'chaning bozorida
	var yoq: bool = qish and not x.xavf and H.s.soat > 7.0 and H.s.soat < 21.0
	if x.get("isin") and (not yoq or x.isin.p.distance_to(d.tp) > 160.0):
		x.isin.olov.queue_free()
		x.erase("isin")
	if not yoq or x.get("isin"): return
	var eng := 0.0
	for i in x.kocha.size(): # yaqin ko'chalardan odami ko'pi
		var u: float = x.kocha[i].bozor
		var l := _nuqta(x.j.q.kocha[i], u)
		var p := Mahalla.dunyo(x.j, l.x + 2.6, l.y + 1.0)
		if p.distance_to(d.tp) > 120.0 or p.distance_to(d.tp) < 6.0 or d._sig(p, 0.0, false).distance_to(p) > 0.05: continue
		var ball: float = 1.0 + x.od.filter(func(o): return o.get("k", -1) == i and not o.uyda and o.bo >= 0.85).size() - p.distance_to(d.tp) / 120.0
		if ball <= eng or x.od.any(func(o): return not o.uyda and o.p.distance_to(p) < 1.5): continue
		eng = ball
		x["isin"] = {"k": i, "u": u, "p": p}
	if x.get("isin"): x.isin["olov"] = d._gulxan(x.isin.p)

func _saf(x: Dictionary, o: Dictionary) -> Array: # ibodat joyi: yaqinda ibodatxona bo'lsa safda, bo'lmasa turgan yerida
	if o.has("saf"): return [o.saf[0] + Vector2(-sin(o.saf[1]), -cos(o.saf[1])) * 1.9, o.saf[1], 0]
	for b: Array in x.ib:
		if b[0].distance_to(o.p) > (75.0 if d.kadr > x.yangi else 160.0) or b[2] >= 24: continue
		var i: int = b[2]
		b[2] += 1
		var q := Vector2(((i % 8) - 3.5) * 1.15, int(i / 8.0) * 1.7).rotated(-b[1]) # saf: 8 kishidan
		return [b[0] + q, b[1], 1 + int(i / 8.0)]
	return [o.p, Din.yon(x.din, o.p), 0]

func _bor(x: Dictionary, o: Dictionary, m: Vector2, tz: float, dt: float) -> Vector2: # to'g'ri boradi, devorga taqalsa yonlab o'tadi
	if d.kadr < x.yangi or o.p.distance_to(d.tp) > 130.0 and m.distance_to(d.tp) > 130.0: # ko'rinmas masofada yo'l bosib o'tilmaydi
		o.p = m
		return Vector2.ZERO
	if o.p.distance_to(d.tp) > 130.0: o.p = o.p.move_toward(m, o.p.distance_to(d.tp) - 125.0) # ko'rinadigan joygacha tez keladi
	m = _yolda(x, o, m)
	var f: Vector2 = m - o.p
	o["yk_t"] = o.get("yk_t", 0.0) + dt
	if o.yk_t > 1.2: # shu vaqtda qancha yurdi?
		var e: float = o.p.distance_to(m)
		if o.get("km", Vector2.INF) != m or e < o.kd - 0.6: # nuqtaga yaqinlashyapti
			o.merge({"km": m, "kd": e, "tiq": 0}, true)
		else: o.tiq += 1
		if o.tiq > 0: o["yonla"] = [d.sek + 2.5, 1.35 if randf() < 0.5 else -1.35]
		if o.tiq > 3 and o.p.distance_to(d.tp) > 30.0: # boshi berk joy: uzoqdan bilinmaydi, keyingi nuqtaga o'tkaziladi
			o.p = o.p.move_toward(m, 9.0)
			o.tiq = 0
		o.yk_t = 0.0
	if o.has("yonla") and o.yonla[0] > d.sek and o.get("tiq", 0) > 0: f = f.rotated(o.yonla[1])
	return f.limit_length(1.0) * tz

func _tartib(x: Dictionary, o: Dictionary, dt: float, uz: float) -> Vector2: # uy, to'y, ibodat: bular o'z ishidan ustun. INF: o'z ishi bilan
	if _uyqu(x, o):
		o.oti = false
		o["nima"] = "uyga"
		var bola: bool = o.bo < 0.85 or x.xavf
		var tz := 3.0 if bola else 1.5
		o["uyt"] = o.get("uyt", 0.0) + dt
		if o.p.distance_to(o.eshik) < 1.4 or o.uyt > 50.0 and uz > 45.0:
			o.uyda = true
			o.uyt = 0.0
			o.v = Vector2.ZERO
			return Vector2.ZERO
		if o.ish == "kocha" and o.has("uyi") and absf(o.u - o.uyi) > 3.0 and o.p.distance_to(o.eshik) > 14.0: return _kochada(x, o, o.uyi, 0.0, dt, tz)
		return _bor(x, o, o.eshik, tz, dt)
	o["uyt"] = 0.0
	if o.has("toy") and not x.toy.is_empty(): # davra: ichkarida raqs, tashqarida o'tirganlar
		var i: int = o.toy
		var raqs: bool = i >= 0 and i < 6
		var a: float = d.sek * 0.22 + i * TAU / 6.0 if raqs else (PI * 0.5 + i * 0.28 if i < 0 else i * 2.4)
		var m: Vector2 = x.toy.p + Vector2.from_angle(a) * (2.9 if raqs else 4.6 if i < 0 else 5.4 + (i % 3) * 0.9)
		o["nima"] = "to'y"
		var uzq: float = o.p.distance_to(m)
		o.oti = uzq < 0.8 and not raqs and i % 3 != 0
		if uzq > 0.7: return _bor(x, o, m, (1.0 if raqs and uzq < 3.0 else 1.9), dt)
		var f: Vector2 = o.p - x.toy.p
		o.yon = lerp_angle(o.yon, atan2(f.x, f.y), minf(1.0, 4.0 * dt))
		return Vector2.ZERO
	var v: int = Din.vaqt(x.din, H.s.soat) if o.get("ibodatli", false) and o.bo >= 0.85 else -1
	if v >= 0 and o.get("nmz", -1) != int(H.s.kun) * 10 + v:
		o["nmz"] = int(H.s.kun) * 10 + v
		o["nj"] = _saf(x, o)
		o["nt"] = 0.0
	if o.has("nj"):
		if v < 0:
			o.erase("nj")
			o.oti = false
			return Vector2.ZERO
		o["nima"] = "ibodat"
		o.nt += dt
		if o.p.distance_to(o.nj[0]) > 0.45 and o.nt < 40.0: return _bor(x, o, o.nj[0], 1.9, dt)
		o.yon = lerp_angle(o.yon, o.nj[1], minf(1.0, 4.0 * dt))
		o.oti = {"islom": fposmod(d.sek + o.nj[2] * 0.35 + o.r * 0.5, 14.0) > 6.0, "budda": true}.get(x.din, false)
		return Vector2.ZERO
	return Vector2.INF

func _kochada(x: Dictionary, o: Dictionary, u: float, yon: float, dt: float, tz: float) -> Vector2: # ko'cha bo'ylab u metrga
	var du := u - float(o.u)
	o.u = move_toward(o.u, u, tz * dt if o.p.distance_to(o.get("nuq", o.p)) < 5.0 else 0.0)
	var l := _nuqta(x.j.q.kocha[o.k], o.u)
	o["nuq"] = Mahalla.dunyo(x.j, l.x + (1.3 * signf(du) if absf(du) > 2.0 else yon), l.y + 1.0)
	return ((o.nuq - o.p) * 1.2).limit_length(tz * 1.25)

const EKIN := ["bug'doy", "beda", "kuzgi ekin uchun yer", "sabzavot", "bug'doydan bo'shagan yer", "bog'", "sholi"]
func nima(x: Dictionary, o: Dictionary) -> String: # "Hozir nima qilyapsiz?": haqiqiy holatidan
	match o.get("nima", ""):
		"uyga": return "Kech bo'ldi, uyga ketyapman." if not x.xavf else "Qaroqchilar! Uyga yashirinaman!"
		"to'y": return "Bugun %sning uyida to'y! Siz ham qo'shiling, amirim." % x.toy.uy.ota if x.toy else "To'ydan qaytyapman."
		"ibodat": return {"islom": "Namozga turgan edim.", "nasroniy": "Cherkovda ibodat vaqti.", "budda": "Budda oldida isiriq tutatyapman.", "hind": "Ibodat vaqti, chiroq yoqyapman.", "tangri": "Kun chiqyapti, Ko'k Tangriga sig'inyapman."}[x.din]
	match o.get("lavozim", ""):
		"Darvozabon": return "Shahar darvozasini qo'riqlayman. %s" % ("Kiring, amirim, shahar sizniki." if H.meniki(x.k) else "Tinch niyatda kelgan bo'lsangiz, marhamat.")
		"Mirshab": return "Mirshabman. Kechasi ko'chalarni aylanaman, xalq tinch uxlasin."
		"Jarchi": return jar(x)
		"Qalandar": return ["Men dunyo kezgan qalandarman. Shohlar ham, gadolar ham bir yo'ldan o'tadi.", "Kecha masjidda, bugun yo'lda, ertaga Xudo biladi qayerda.", "Uzoq yurtlardan keldim, amirim. Hamma yerda odam tinchlik so'raydi."][int(H.s.kun) % 3]
	match o.ish:
		"dala": return "Bu mening dalam. %s" % ("Bu yil %s ekkanman." % EKIN[o.ekin] if o.ekin in [0, 1, 3, 6] else "Yerni ekishga tayyorlayapman.")
		"xaridor": return "Bozorda ro'zg'orga mol qarayapman."
		"quv": return "Quvlashmachoq o'ynayapmiz!"
		"oshiq" when o.has("kir"): return "Daryoda kir yuvyapman. Suv bugun tiniq."
		"ichki": return "Molim yangi keldi, bemalol ko'ring." if o.has("sot") else "Shahar ichida ishim bor edi." if o.v.length() > 0.3 else "Hovuz bo'yida birpas nafas rostlayapman."
		"oshiq": return "Oshiq o'ynayapmiz. Hozir men yutaman!"
		"top": return "To'p tepyapmiz!"
		"varrak": return "Qarang, varragim qanday baland!"
		"imom": return "Shu masjidning imomiman. Eshigimiz hammaga ochiq."
	if o.has("tungi"): return "Qorovulman. Kechasi ko'chani aylanaman, xalq tinch uxlasin."
	return {"ish": "Ishim bilan bandman.", "gap": "Qo'shnilar bilan gaplashib turibman.", "otir": "Uyim oldida dam olyapman.", "isin": "Qish qattiq keldi, amirim. Olovda isinib olyapman.", "shod": "Qo'shnimiznikida bola tug'ildi, xursandmiz!"}.get(o.get("hol", ""), "Ishimga ketyapman." if H.s.soat < 12.0 else "Yumush bilan ketyapman.")

func jar(x: Dictionary) -> String: # jarchi dunyodagi haqiqiy yangilikni aytadi, har safar keyingisini
	var l: Array = H.s.xabar.filter(func(b): return H.s.kun - int(b[0]) < 8).slice(0, 6)
	x["jar"] = int(x.get("jar", -1)) + 1
	return "Eshitmadim demanglar! %s" % (l[x.jar % l.size()][1] if l else "Yo'llar tinch, bozor ochiq, savdo qizg'in!")

func _amal(x: Dictionary, o: Dictionary) -> Array: # [harakat, fazasi, kuchi]
	if o.ot >= 1.0: return ["otir", fmod(d.sek * 0.12 + o.r * 5.0, 1.0), 1.0]
	if o.ot > 0.0: return ["chok", o.ot, minf(1.0, o.ot * 6.0)]
	var h: String = o.get("hol", "")
	if o.v.length() > 0.9 and h != "shod" and o.ish != "sozanda": return ["", 0.0, 0.0]
	if o.get("nima", "") == "to'y": return ["gap", fmod(d.sek * (0.5 if o.toy < 6 else 0.3) + o.r, 1.0), 1.0] if o.has("toy") else ["", 0.0, 0.0]
	if o.get("nima", "") in ["uyga", "ibodat"]: return ["", 0.0, 0.0]
	if o.ish == "dala" and o.p.distance_to(o.uy) < 7.0 or h == "ish": return ["ish", o.zb, 1.0]
	if d.sek < o.get("jt", 0.0): return ["gap", fmod(d.sek * 0.4, 1.0), 1.0]
	if h == "shod": return ["gap", fmod(d.sek * 0.45 + o.r, 1.0), 1.0]
	if h == "isin": return ["gap", fmod(d.sek * 0.21 + o.r * 5.0, 1.0), 0.8] # qo'lini olovga tutadi
	if h == "gap" and o.get("suhbat", false) or o.ish in ["gap", "xaridor", "imom"] or o.ish == "ichki" and (o.has("sot") or o.get("suhbat", false)): return ["gap", fmod(d.sek * 0.17 + o.r * 7.0, 1.0), smoothstep(-0.2, 0.3, sin(d.sek * 0.45 + o.r * 20.0))] # navbat bilan gapirishadi
	return ["", 0.0, 0.0]

func chiz(dt: float, kp: Vector2, kf: Vector2) -> void:
	d.yaqin_aholi = {}
	if d.kadr % 60 == 0: qish = H.fasl_nomi() == "qish"
	bolak = Time.get_ticks_usec()
	davom.emit()
	_tovush(dt)
	var eng := 3.6
	var tp: Vector2 = d.tp # bular siklda yuzlab marta o'qiladi
	var kadr: int = d.kadr
	var sekin: bool = d.tv.length() < 4.0
	var burish := 1.0 - exp(-11.0 * dt)
	var hm := Motor.hisob()
	var chek := 230.0 * Motor.korish()
	var kerak := []
	var jch: Node3D = d.jch
	var yq4: Array = d.mah.yaqin.slice(0, 4)
	for i in yq4.size(): # eng yaqin ikkitasi yashaydi, keyingilari tayyorlab turiladi
		var k: String = yq4[i]
		var j: Dictionary = d.mah.joylar[k]
		if not j.tayyor: continue
		var uzoq: float = j.c.distance_to(tp) - j.q.R
		if uzoq < 90.0 and i < 2: kerak.append(k)
		elif uzoq < 260.0: _oldindan(k, j)
	for k: String in joylar.keys(): if not k in kerak: _chiq(k)
	for m in [top_m, var_m, ip_m]: m.visible = false
	for i in kerak.size():
		var k: String = kerak[i]
		if not joylar.has(k): joylar[k] = _kir(k)
		var x: Dictionary = joylar[k]
		_top(x, dt, i == 0)
		if d.kadr % 120 == 0:
			if i == 0: _tugildi(x, k)
			x.xavf = d.todalar.any(func(t): return t.davlat == "qaroqchi" and t.p.distance_to(x.j.c) < 90.0)
			if Din.vaqt(x.din, H.s.soat) < 0: for b: Array in x.ib: b[2] = 0
			if i == 0:
				_toy(x, k)
				_isin(x)
		x["ichda"] = x.j.c.distance_to(d.tp) < Olam.DEVOR.get(x.j.tur, 0.0) + 18.0
		if kadr % 8 == 0 or not x.has("yq"): # itarish va suhbat faqat yaqindagilar orasida qidiriladi: 30 m, sakkiz kadrlik zaxirasi bilan
			var yq := []
			for o: Dictionary in x.od: if o.p.distance_squared_to(tp) < 1100.0 and not o.uyda: yq.append(o)
			x["yq"] = yq
		var n := 0
		var ichda: bool = x.ichda
		var tinch: bool = jch.tinch
		for o: Dictionary in x.od: # kim qachon hisoblanadi: o.kut kadrigacha o'tgan safargi holida turadi, vaqti yo'qolmaydi
			n += 1
			if o.kut > kadr and (o.yoq or tinch):
				if o.kesh: o.ka = jch.qayta(o.kesh, o.ka)
				if i == 0 and o.ish == "varrak" and not o.yoq: _varrak(o)
				continue
			var ish: String = o.ish
			o.kesh = []
			o.yoq = true
			if not ichda and ish == "ichki": # devor ortida ko'rinmaydi
				o.vq = d.sek
				continue
			if o.uyda:
				o.kut = kadr + 20 - (kadr + n) % 20
				o.vq = d.sek
				if (kadr + n) % 20 == 0 and not _uyqu(x, o):
					o.merge({"uyda": false, "p": o.eshik, "v": Vector2.ZERO, "hol": "", "t": randf_range(0.0, 2.0), "ot": 0.0, "oti": false, "nima": "", "kut": 0}, true)
					o.erase("niyat")
					o.erase("nuq")
					if o.has("uyi"): o.u = o.uyi
				continue
			var uz: float = o.p.distance_to(tp)
			if uz < eng and o.has("azo") and ish != "don" and d.tez < 3.0:
				eng = uz
				d.yaqin_aholi = {"o": o, "x": x, "k": k}
			var bol := 40 if uz >= chek else Motor.oraliq(uz, o.v.length(), dt, hm) if tinch else 1 # o'rta va uzoq masofada joylashuvi 2-4 kadrda bir yangilanadi
			var dt1: float = d.sek - o.vq if o.vq >= 0.0 else dt
			o.vq = d.sek
			o.kut = kadr + bol - (kadr + n) % bol
			o.yoq = uz >= chek
			o.ka = jch.asl
			o.f = fmod(o.f + o.fr * dt1, 64.0) # qadam har kadrda siljiydi, uzoqdagisi ham silkinmaydi
			o.yk = lerp_angle(o.yk, o.yon, burish if dt1 <= dt else 1.0 - exp(-11.0 * dt1))
			var har := 1 if uz < 11.0 * hm or uz < 18.0 * hm and ish in ["quv", "top", "it"] else 2 if uz < 32.0 * hm else 4 if uz < 170.0 * hm else 40 # necha kadrda bir o'ylaydi
			if har < 8 and uz > 6.0 and Jangchilar.lod < 0.8: har *= 2 # telefon ulgurmayapti
			var ot: float = o.ot
			if ot > 0.0 and ot < 1.0 and uz < 60.0: har = 1 # o'tirib-turishi silliq ko'rinsin
			elif har < 4 and sekin and o.v == Vector2.ZERO: har = 4 # turgan odam kam o'ylaydi
			if (kadr + n) % har == 0: _yur(x, o, dt * har, uz, i == 0, dt1)
			elif uz < chek: # uzoqdagisi kam o'ylaydi, orada to'g'ri yuradi. Ko'rinmaydigani har 40 kadrda o'tgan vaqtiga yarasha yo'l bosadi
				if ish != "varrak": o.p += o.v * dt1
				elif i == 0: _varrak(o)
			if uz >= chek: continue
			var p: Vector2 = o.p
			if uz >= 16.0 and (p - kp).dot(kf) <= (p - kp).length() * 0.4: continue # kadrda bo'lsagina
			var a: String = o.tn
			var tola: float = TOLA.get(a, 0.0)
			if tola == 0.0: # odam
				var am := _amal(x, o)
				d.jch.odam_amal = Jangchilar.silliq(o.am, am[0], am[1], am[2], dt1, 3.5)
			if bol > 1: jch.yozuv = o.kesh
			d._ot_chiz(o.tur, p, o.yk, o.r, o.f, o.get("qad", o.v.length()), kp, kf, tola if tola else 3.6 if o.bo < 0.85 else 4.4, uz > 60.0, o.zb if tola else 0.0, 0.0, o.bo)
			jch.yozuv = null

var jar_t := 6.0
func _tovush(dt: float) -> void: # atrofdagi jonivorlar: xo'roz tongda ko'p qichqiradi, qo'y va echkilar ma'raydi
	jar_t -= dt
	if jar_t < 0.0: # jarchi yonidan o'tsangiz ovoz chiqarib yangilik aytadi
		jar_t = 2.0
		for k: String in joylar: for o: Dictionary in joylar[k].od: if o.get("lavozim", "") == "Jarchi" and not o.uyda and o.p.distance_to(d.tp) < 13.0:
			jar_t = randf_range(35.0, 60.0)
			o["jt"] = d.sek + 5.0
			d.O.joyda("taran", Vector3(o.p.x, d.tb + 1.0, o.p.y), 0.35, 1.5)
			d.hud.xabar("Jarchi: «%s»" % jar(joylar[k]).left(110), true)
	tov_t -= dt
	if tov_t > 0.0: return
	tov_t = randf_range(2.0, 6.0)
	var bor := []
	for k: String in joylar: for o: Dictionary in joylar[k].od:
		if o.tur in ["qoy", "echki", "xoroz"] and o.p.distance_squared_to(d.tp) < 4900.0 and (o.tur != "xoroz" or (H.s.soat > 4.0 and H.s.soat < 8.0) or randf() < 0.15): bor.append(o)
	if bor.is_empty(): return
	var q: Dictionary = bor.pick_random()
	d.O.joyda("xoroz" if q.tur == "xoroz" else "qoy", Vector3(q.p.x, d.tb + 0.8, q.p.y), 0.6, 1.12 if q.tur == "echki" else 1.0)

func _top(x: Dictionary, dt: float, korin: bool) -> void: # to'p fizikasi: og'irlik, sakrash, dumalash, devorga va otga urilish
	var p: Vector3 = x.top
	if Vector2(p.x, p.z).distance_to(d.tp) > 170.0: return
	var v: Vector3 = x.tv
	v.y -= 9.8 * dt
	p += v * dt
	var y := Olam.bal(p.x, p.z) + 0.17
	if p.y < y:
		p.y = y
		var n := Vector3(Olam.bal(p.x - 0.5, p.z) - Olam.bal(p.x + 0.5, p.z), 1.0, Olam.bal(p.x, p.z - 0.5) - Olam.bal(p.x, p.z + 0.5)).normalized()
		var vn := v.dot(n)
		if vn < 0.0: v -= n * vn * (1.58 if vn < -0.8 else 1.0)
		v *= exp(-0.75 * dt) # dumalaganda sekinlashadi
	var q := Vector2(p.x, p.z)
	var s: Vector2 = d._sig(q, 0.0, false)
	if s != q and p.y < y + 2.5: # devordan qaytadi
		var n := (s - q).normalized()
		var vn := v.x * n.x + v.z * n.y
		if vn < 0.0:
			v.x -= 1.6 * vn * n.x
			v.z -= 1.6 * vn * n.y
		p.x = s.x
		p.z = s.y
	var f: Vector2 = s - d.tp
	if f.length() < 1.25 and p.y < y + 1.6: # Temurning oti tegsa uchib ketadi
		var b: Vector2 = d.tv * 1.15 + f.normalized() * (1.0 + d.tv.length() * 0.25)
		v = Vector3(b.x, 1.2 + d.tv.length() * 0.35, b.y)
	x.top = p
	x.tv = v
	var o := Vector3(v.z, 0, -v.x)
	if o.length() > 0.05: x.burul = Basis(o.normalized(), o.length() * dt / 0.17) * x.burul
	if korin:
		top_m.visible = true
		top_m.transform = Transform3D(x.burul.orthonormalized().scaled(Vector3.ONE * 0.34), p)

func _niyat(x: Dictionary, o: Dictionary) -> Array: # kunning vaqtiga va o'z ehtiyojiga qarab navbatdagi maqsad
	var kx: Dictionary = x.kocha[o.k]
	var yon := randf_range(-1.6, 1.6)
	if x.get("isin") and x.isin.k == o.k and randf() < 0.85: # qishda ko'cha gulxani atrofida isinishadi
		var a := randf() * TAU
		return ["isin", clampf(x.isin.u + cos(a) * 2.3, 0.0, kx.L), randf_range(25.0, 70.0), sin(a) * 2.3]
	if o.bo < 0.85: # bola: bozorga, uyga yoki katta odamning yoniga chopadi
		return ["gap" if randf() < 0.6 else "tur", randf() * kx.L, randf_range(3.0, 12.0), yon]
	if o.has("tungi"): return ["tur", randf() * kx.L, randf_range(3.0, 7.0), yon]
	var s: float = H.s.soat
	var ish := 1.0 if s > 6.0 and s < 11.5 or s > 14.0 and s < 17.5 else 0.3
	var bozor := 1.0 if s > 9.0 and s < 16.0 else 0.35
	var uy := 1.2 if s > 17.0 or s < 6.5 or s > 11.5 and s < 14.0 else 0.35
	var tan := randf() * (ish + bozor + uy + 0.9)
	if tan < ish: return ["ish", o.ishi, randf_range(18.0, 45.0), 1.7]
	if tan < ish + bozor: return ["gap", clampf(kx.bozor + randf_range(-3.0, 3.0), 0.0, kx.L), randf_range(14.0, 40.0), yon]
	if tan < ish + bozor + uy: return ["otir", o.uyi, randf_range(15.0, 40.0), -1.8]
	if randf() < 0.5: return ["tur", clampf(kx.quduq + randf_range(-1.5, 1.5), 0.0, kx.L), randf_range(6.0, 12.0), yon]
	var mezbon: Array = x.od.filter(func(b): return b.i != o.i and not b.uyda and b.ish == "kocha" and b.k == o.k and b.get("hol", "") in ["gap", "otir", "ish"])
	return ["gap", clampf(mezbon.pick_random().u + 1.0, 0.0, kx.L) if mezbon.size() else kx.bozor, randf_range(10.0, 25.0), yon] # tanishini ko'rgani boradi

func _tugildi(x: Dictionary, k: String) -> void: # shu qishloqda bola tug'ildi: qo'shnilar o'sha uyga yig'iladi
	var b: Array = H.tugilish(k)
	if b.is_empty(): return
	var y: Array = b[-1]
	d.hud.xabar("%s: bir xonadonda %s tug'ildi, ismini %s qo'yishdi" % [Olam.J.joy[k].nom if Olam.J.joy.has(k) else "Qishloqda", "qiz" if y[2] else "o'g'il", y[1]], true)
	var ota: Array = x.od.filter(func(o): return o.ish == "kocha" and o.bo >= 0.85 and not o.uyda and not o.has("tungi"))
	if ota.is_empty(): return
	var yaqin := func(q: Vector2) -> bool: return q.distance_to(d.tp) < 150.0 # chiz() 170 m dan naridagilarni yurgizmaydi
	var uyda: Array = ota.filter(func(o):
		var l := _nuqta(x.j.q.kocha[o.k], o.uyi)
		return absf(o.u - o.uyi) < 90.0 and yaqin.call(o.p) and yaqin.call(Mahalla.dunyo(x.j, l.x, l.y)))
	var uy: Dictionary = (uyda if uyda else ota).pick_random()
	for o: Dictionary in ota:
		if o.i != uy.i and (o.k != uy.k or absf(o.u - uy.uyi) > 90.0): continue # ota-onaning o'zi albatta boradi
		o.hol = ""
		o.t = 0.0
		o["niyat"] = ["shod", clampf(uy.uyi + randf_range(-3.5, 3.5), 0.0, x.kocha[o.k].L), randf_range(25.0, 45.0), randf_range(-2.0, 2.0)]

func _yur(x: Dictionary, o: Dictionary, dt: float, uz: float, korin: bool, yd: float) -> void: # yd: shu kadrning o'zi
	var ist := Vector2.ZERO # xohlagan tezligi
	var tez := 3.0 # shu tezlikda yo'nalishini o'zgartiradi
	o.t -= dt
	var qoch: Vector2 = o.p - d.tp
	o["nima"] = ""
	var ust := _tartib(x, o, dt, uz) if o.has("eshik") else Vector2.INF
	if ust != Vector2.INF: ist = ust
	else: match o.ish:
		"kocha": # maqsadli hayot: niyat qiladi, boradi, ishini qiladi, keyin yangi niyat
			if o.hol != "" and o.t < 0.0: o.hol = "" # ishi tugadi
			if o.hol == "" and not o.has("niyat"): o["niyat"] = _niyat(x, o)
			if o.hol == "":
				var n: Array = o.niyat # [ish, ko'cha metri, davomi, yondan siljish]
				var du: float = n[1] - o.u
				if o.t < -240.0: du = 0.0 # yo'li to'silgan: boshqa niyat qiladi
				ist = _kochada(x, o, n[1], n[3], dt, absf(o.tz))
				if absf(du) < 0.1 and (o.p.distance_to(o.nuq) < 0.6 or o.t < -240.0):
					o.hol = n[0]
					o.t = n[2]
					o.erase("niyat")
			else:
				var qar: Dictionary = x.od[o.qi] if o.get("qi", -1) >= 0 else {} # suhbatdoshining raqami; ora-sira qayta qidiriladi
				o["qt"] = o.get("qt", 0.0) - dt
				if o.hol != "gap": qar = {}
				elif o.qt < 0.0: # yonidagi odamga yuzlanib gaplashadi; hech kim bo'lmasa kutadi
					o.qt = 0.4
					qar = {}
					for b: Dictionary in x.guruh.kocha: if b.i != o.i and not b.uyda and b.v.length() < 0.3 and b.p.distance_to(o.p) < 4.5 and (qar.is_empty() or b.p.distance_to(o.p) < qar.p.distance_to(o.p)): qar = b
				o["suhbat"] = not qar.is_empty()
				o["qi"] = qar.i if qar else -1
				if o.hol == "isin" and x.get("isin"):
					var f: Vector2 = x.isin.p - o.p
					o.yon = lerp_angle(o.yon, atan2(-f.x, -f.y), minf(1.0, 4.0 * dt))
					if f.length() < 1.7: ist = -f.normalized() * 0.7
				elif o.suhbat:
					var f: Vector2 = qar.p - o.p
					o.yon = lerp_angle(o.yon, atan2(-f.x, -f.y), minf(1.0, 4.0 * dt))
					if f.length() > 1.8: ist = f.normalized() * 0.7
				elif o.hol == "ish": o.zb = fmod(o.zb + dt * 0.5, 1.0)
		"dala" when o.p.distance_to(o.uy) > (4.0 if o.get("yolda", false) else 8.0): # uyidan dalasiga boradi
			o["yolda"] = true
			o["orom"] = false
			ist = _bor(x, o, o.uy, 1.45, dt)
		"dala" when o.get("orom", false): # charchab o'tirdi, keyin boshqa egatga o'tadi
			if o.t < 0.0:
				o.orom = false
				o.t = randf_range(25.0, 60.0)
				o.yon += randf_range(-1.5, 1.5)
		"dala" when o.t < 0.0:
			o["orom"] = true
			o.t = randf_range(9.0, 20.0)
		"dala": # ketmon uradi, sekin oldinga siljiydi
			o.zb = fmod(o.zb + dt * 0.55, 1.0)
			ist = Vector2(-sin(o.yon), -cos(o.yon)) * 0.12
			o["yolda"] = false
			if o.p.distance_to(o.uy) > 5.0: o.yon = atan2(o.p.x - o.uy.x, o.p.y - o.uy.y)
		"quv": # quvlashmachoq: bittasi quvadi, tegsa navbat almashadi
			var qv: Dictionary = x.quvlar.get_or_add(o.g, o)
			if qv.uyda or qv.has("toy"):
				x.quvlar[o.g] = o
				qv = o
			if qv.i == o.i:
				var eng: Dictionary = {}
				for b: Dictionary in x.guruh.quv: if b.i != o.i and b.g == o.g and not b.uyda and b.get("dam", 0.0) <= 0.0 and (eng.is_empty() or b.p.distance_to(o.p) < eng.p.distance_to(o.p)): eng = b
				if not eng.is_empty():
					ist = (eng.p - o.p).normalized() * 3.7
					if eng.p.distance_to(o.p) < 0.95:
						o["dam"] = 2.5
						x.quvlar[o.g] = eng
			else:
				var f: Vector2 = o.p - qv.p
				ist = f.normalized() * 3.5 if f.length() < 6.0 else Vector2.from_angle(d.sek * 0.5 + o.u) * 0.7
			o["dam"] = maxf(0.0, o.get("dam", 0.0) - dt)
			var m: Vector2 = o.p - o.myd
			if m.length() > 25.0: ist = _bor(x, o, o.myd, 3.0, dt) # uyidan o'yinga chopib boradi
			elif m.length() > o.mr + 1.0: ist = (ist - m.normalized() * (m.length() - o.mr) * 2.0).limit_length(3.6)
			tez = 9.0
		"oshiq": # davrada o'tirib oshiq otadi
			var m: Vector2 = o.uy - o.p
			o.oti = m.length() < 0.5
			if not o.oti: ist = _bor(x, o, o.uy, 2.6 if m.length() > 4.0 else 1.2, dt)
			else: o.yon = lerp_angle(o.yon, atan2(o.p.x - o.myd.x, o.p.y - o.myd.y), minf(1.0, 4.0 * dt))
		"xaridor": # rastadan rastaga: qaraydi, savdolashadi, keyingisiga o'tadi
			if not d._bozor_ochiq(): # bozor yopildi: uyi oldida
				o.oti = o.p.distance_to(o.eshik) < 3.0
				if not o.oti: ist = _bor(x, o, o.eshik, 1.3, dt)
			else:
				if o.t < 0.0 or not o.has("m"):
					if o.has("m") and randf() < 0.45: o.ri = (o.ri + (1 if randf() < 0.5 else x.rasta.size() - 1)) % x.rasta.size()
					o["m"] = _rasta_oldi(x.rasta[o.ri], randf())
					o.t = 60.0
					o["keldi"] = false
				if not o.get("keldi", false) and o.p.distance_to(o.m) > 0.7: ist = _bor(x, o, o.m, 1.25 + 0.2 * o.r, dt)
				else:
					if not o.get("keldi", false): o.t = randf_range(5.0, 15.0)
					o["keldi"] = true
					o.yon = lerp_angle(o.yon, x.rasta[o.ri][2] + (o.r - 0.93) * 1.5, minf(1.0, 4.0 * dt))
		"ichki": # shahar ichida manzildan manzilga; sotuvchi rastasida turadi
			if o.t < 0.0 and not o.has("sot") or not o.has("m"):
				o["m"] = x.ichyol.get_point_position(randi() % x.ichyol.get_point_count())
				o.t = 90.0
				o["keldi"] = false
				o["suhbat"] = false
			if o.p.distance_to(o.m) > 0.8 and (o.has("sot") or not o.get("keldi", false)): ist = _bor(x, o, o.m, 1.15 + 0.3 * o.r, dt)
			elif o.has("sot"): o.yon = lerp_angle(o.yon, o.sot, minf(1.0, 4.0 * dt))
			else:
				if not o.get("keldi", false): o.t = randf_range(6.0, 25.0)
				o["keldi"] = true
				for b: Dictionary in x.guruh.ichki: if b.i != o.i and not b.uyda and b.v.length() < 0.3 and b.p.distance_to(o.p) < 4.0:
					o["suhbat"] = true
					o.yon = lerp_angle(o.yon, atan2(o.p.x - b.p.x, o.p.y - b.p.y), minf(1.0, 4.0 * dt))
					break
		"posbon": # bittasi vaqti-vaqti bilan darvoza oldini aylanib keladi
			if o.t < 0.0:
				o["m"] = o.uy + (Vector2.from_angle(randf() * TAU) * 2.0 if o.get("m", o.uy) == o.uy and o.i % 2 == 0 else Vector2.ZERO)
				o.t = randf_range(12.0, 40.0)
			if o.p.distance_to(o.get("m", o.uy)) > 0.5: ist = _bor(x, o, o.get("m", o.uy), 1.1, dt)
			else: o.yon = lerp_angle(o.yon, x.j.a + PI, minf(1.0, 3.0 * dt))
		"imom":
			if o.p.distance_to(o.uy) > 1.0: ist = _bor(x, o, o.uy, 1.2, dt)
			else: o.yon = lerp_angle(o.yon, o.saf[1] + PI, minf(1.0, 3.0 * dt))
		"top": # to'pga eng yaqini chopib borib tepadi, qolgani joy oladi
			var b := Vector2(x.top.x, x.top.z)
			var eng := true
			for e: Dictionary in x.guruh.top: if e.i != o.i and not e.uyda and e.p.distance_to(b) < o.p.distance_to(b) - 0.2: eng = false
			var m: Vector2 = x.top_joy + Vector2.from_angle(o.u) * 6.0
			ist = (b - o.p).normalized() * 3.8 if eng or o.p.distance_to(b) < 2.5 else ((m - o.p) * 0.8).limit_length(2.2)
			if o.p.distance_to(b) < 0.65 and o.t < 0.0 and x.top.y < Olam.bal(b.x, b.y) + 0.8:
				var n: Vector2 = (x.top_joy + Vector2.from_angle(randf() * TAU) * 5.0 - b).normalized() * randf_range(4.0, 7.5)
				x.tv = Vector3(n.x, randf_range(1.5, 4.5), n.y)
				o.t = 0.7
			tez = 9.0
		"varrak":
			ist = Vector2.from_angle(d.sek * 0.35) * 1.6
			if o.p.distance_to(o.uy) > 7.0: ist = (o.uy - o.p).normalized() * 1.6
			if korin: _varrak(o)
		"otla", "don", "suruv":
			var kich: bool = o.ish == "don"
			if o.t < 0.0:
				o.t = randf_range(3.0, 11.0)
				o["m"] = o.uy + Vector2.from_angle(randf() * TAU) * randf_range(0.5, 2.5 if kich else 4.0) if randf() < 0.45 else o.p
				o["ye"] = randf() < 0.75
			ist = ((o.get("m", o.p) - o.p) * 1.5).limit_length(0.55 if kich else (0.28 if o.get("ye", true) else 0.6)) # o't yeb sekin siljiydi
			if o.p.distance_to(o.get("m", o.p)) < 0.4 and not kich: ist = Vector2.ZERO
			var xavotir: bool = qoch.length() < 7.0 + d.tv.length() * 1.2 # ot kelyapti: bosh ko'tarib quloq soladi
			if not kich: o.zb = move_toward(o.zb, -1.0 if xavotir or o.v.length() > 1.5 else (1.0 if o.get("ye", true) else 0.0), (2.6 if xavotir else 0.9) * dt)
			var r := 3.2 if kich else 0.0
			if o.ish == "suruv": # bittasi hurksa, butun suruv bir tomonga qochadi, keyin yana to'planib o'tlaydi
				if qoch.length() < 4.0 + d.tv.length() * 0.55: x["hurk"] = d.sek + 2.2
				if d.sek < x.get("hurk", 0.0) and qoch.length() < 40.0:
					var ort: Vector2 = Vector2.ZERO
					var son := 0
					for b: Dictionary in x.guruh.suruv:
						ort += b.p
						son += 1
					ort /= son
					ist = ((ort - d.tp).normalized() * 3.4 + (ort - o.p) * 0.22).rotated(sin(o.u * 3.0 + d.sek * 1.3) * 0.25).limit_length(3.9 + sin(o.u) * 0.5)
					o["m"] = o.p + ist * 0.6
					o.uy = o.uy.lerp(o.p, 0.05)
					tez = 7.0
			elif not kich and qoch.length() < 5.5: # sigir shoshmay chetlanadi
				ist = qoch.normalized() * (1.1 if d.tv.length() < 6.0 else 2.6) # chopib kelsa yo'rtib qochadi
				o["m"] = o.p + ist
			elif not kich and qoch.length() < 12.0 and o.v.length() < 0.1: o.yon = lerp_angle(o.yon, atan2(qoch.x, qoch.y), 1.2 * dt) # o'tgan otliqqa qarab turadi
			if qoch.length() < r + d.tv.length() * 0.45 and r > 0.0: # otdan qochadi
				ist = qoch.normalized().rotated(sin(o.u + d.sek * 3.0) * 0.6) * (3.4 if kich else 3.8)
				o["m"] = o.p + ist
				tez = 12.0
		"it": # chopib o'tgan otga ergashib huradi, aks holda daydiydi
			var tv: Vector2 = d.tv
			if tv.length() > 3.0 and qoch.length() < 26.0 and o.p.distance_to(o.uy) < 60.0:
				ist = (d.tp + tv.orthogonal().normalized() * 3.2 - o.p).normalized() * minf(7.5, tv.length() + 1.0)
				tez = 10.0
			else:
				if o.t < 0.0:
					o.t = randf_range(3.0, 9.0)
					o["m"] = o.uy + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 11.0)
				ist = ((o.get("m", o.p) - o.p) * 1.2).limit_length(1.5)
				if ist.length() < 0.4: ist = Vector2.ZERO
			o.zb = move_toward(o.zb, 0.8 if o.v.length() < 1.6 and sin(o.u + d.sek * 0.6) > 0.35 else 0.0, 1.8 * dt) # yer hidlaydi
	if not TOLA.has(o.tn):
		if ust == Vector2.INF and o.ish in ["kocha", "dala"]: o.oti = o.t > 1.4 and (o.get("hol", "") == "otir" or o.get("hol", "") == "isin" and o.i % 2 == 0 or o.get("orom", false))
		o.ot = move_toward(o.ot, 1.0 if o.oti and o.v.length() < 0.5 else 0.0, dt / 1.15)
		if o.ot > 0.0: ist = Vector2.ZERO # avval o'rnidan turadi, keyin yuradi
	if o.ot <= 0.0 and (o.bo < 0.85 or o.ish in ["kocha", "xaridor"]): # tez kelayotgan otdan chetlanadi
		var tz: float = d.tv.length()
		if tz > 4.0 and uz < 4.0 + tz * 0.5 and qoch.dot(d.tv) > 0.0: ist = d.tv.orthogonal().normalized() * signf(d.tv.orthogonal().dot(qoch) + 0.01) * 4.0
	if uz < 25.0 and (d.kadr / 2 + o.i) % 3 == 0 and o.ot <= 0.0 and o.v.length() > 0.05: for b: Dictionary in x.yq: if b.i != o.i and absf(b.p.x - o.p.x) < 0.7 and absf(b.p.y - o.p.y) < 0.7: ist += (o.p - b.p).normalized() * 3.0
	var tur: String = o.tn
	var buril := 0.0
	if CHAQQON.has(tur): # to'rt oyoqli: avval buriladi, yonlama sirg'almaydi
		var farq := wrapf(atan2(-ist.x, -ist.y) - o.yon, -PI, PI) if ist.length() > 0.15 else 0.0
		buril = clampf(farq * 4.0, -CHAQQON[tur], CHAQQON[tur])
		o.yon = wrapf(o.yon + buril * dt, -PI, PI)
		o.v = Vector2(-sin(o.yon), -cos(o.yon)) * move_toward(o.v.length(), ist.length() * clampf(1.2 - absf(farq) * 0.6, 0.0, 1.0), tez * dt)
	else: o.v = o.v.move_toward(ist, tez * dt)
	o["qad"] = maxf(o.v.length(), absf(buril) * 0.3 * o.bo) # joyida burilganda ham oyoq almashtiradi
	if o.ish == "gap" and o.v.length() < 0.2: o.v = Vector2.ZERO
	if o.v == Vector2.ZERO and not TOLA.has(tur): # turibdi: to'siq va suv tekshirilmaydi
		o.fr = 0.0
		return
	var yp: Vector2 = o.p + o.v * yd
	if Olam.tur(yp.x, yp.y).x > 0.25: # suvga kirmaydi, ortiga qaytadi
		if o.ish == "kocha": o.t = minf(o.t, -241.0) if o.hol == "" else o.t
		o.v = Vector2.ZERO
		return
	if x.get("isin") and yp.distance_squared_to(x.isin.p) < 1.69: yp = x.isin.p + (yp - x.isin.p + Vector2(0.01, 0)).normalized() * 1.3 # gulxan ichidan yurmaydi
	o.p = d._sig(yp, o.yon, o.ish == "otla")
	var s: float = o.v.length()
	if s > 0.25 and not CHAQQON.has(tur): o.yon = lerp_angle(o.yon, atan2(-o.v.x, -o.v.y), minf(1.0, 7.0 * dt))
	o.fr = Jangchilar.tort(tur, o.qad, TOLA[tur], o.bo) if TOLA.has(tur) else Jangchilar.odam(s, o.bo * 0.72, 3.6) if o.bo < 0.85 else Jangchilar.odam(s, o.bo)
	if uz < 25.0 and o.ish == "otla" and tur != "tuya": d.katta.append([o.p, o.yon, 2.5, 1.35])

func _varrak(o: Dictionary) -> void: # shamolda suzadi, ipi qo'liga tortilgan
	var q := Vector3(o.p.x, Olam.bal(o.p.x, o.p.y) + 1.0, o.p.y)
	var h := Vector3(0.8, 0.0, 0.6)
	var v := q + h * (11.0 + 1.5 * sin(d.sek * 0.5)) + Vector3(sin(d.sek * 0.9) * 1.6, 11.5 + sin(d.sek * 0.7) * 1.4, cos(d.sek * 1.1) * 1.2)
	var_m.visible = true
	ip_m.visible = true
	var_m.transform = Transform3D(Basis(Vector3.UP, atan2(-h.x, -h.z)) * Basis(Vector3.RIGHT, -0.7) * Basis(Vector3.BACK, sin(d.sek * 2.3) * 0.25), v)
	var y := v - q
	var b := y.normalized()
	var a := b.cross(Vector3.RIGHT).normalized()
	ip_m.transform = Transform3D(Basis(a * 0.012, y / 2.0, a.cross(b) * 0.012), q + y / 2.0)
