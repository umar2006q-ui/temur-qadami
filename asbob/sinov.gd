extends SceneTree
# godot --headless --fixed-fps 20 --script asbob/sinov.gd -- <taktika> : jangni ekransiz o'ynatadi va qoidalarni tekshiradi
func _initialize() -> void: _yur.call_deferred()
func _yur() -> void:
	var tak := OS.get_cmdline_user_args()
	var H = load("res://kod/holat.gd")
	if tak[0] == "qissa": return _qissa(H)
	if tak[0] == "qoida": return _qoida(H)
	if tak[0] == "ot":
		_ot(H)
		return
	if tak[0] == "harakat":
		await _harakat(H)
		return
	if tak[0] == "sarkarda":
		await _sarkarda(H)
		return
	if tak[0] == "maslahat": return _maslahat(H)
	if tak[0] == "yuz": return _yuz()
	if tak[0] == "piyoda":
		await _piyoda(H)
		return
	if tak[0] == "shaxs": return _shaxs(H)
	if tak[0] == "rejim": return _rejim(H)
	if tak[0] == "qish":
		await _qish(H)
		return
	if tak[0] == "havo":
		await _havo(H)
		return
	if tak[0] == "binolar":
		await _binolar(H)
		return
	if tak[0] == "ruxsat":
		await _ruxsat(H)
		return
	if tak[0] == "hovli":
		await _hovli(H)
		return
	if tak[0] == "interfeys":
		await _interfeys(H)
		return
	if tak[0] == "topshiriq":
		await _topshiriq(H, tak[1])
		return
	if tak[0] == "taktika":
		await _taktika(H, tak[1])
		return
	if tak[0] == "olchov":
		await _olchov(H)
		return
	if tak[0] == "bob":
		await _bob(H, tak[1])
		return
	if tak[0] == "mashq":
		await _mashq(H, tak[1])
		return
	if tak[0] == "istehkom":
		await _istehkom(H)
		return
	if tak[0] == "itoat":
		await _itoat(H)
		return
	if tak[0] == "saroy":
		await _saroy(H)
		return
	if tak[0] == "uy":
		await _uy(H)
		return
	if tak[0] == "hamroh":
		await _hamroh(H)
		return
	if tak[0] == "yuklash":
		await _yuklash(H)
		return
	if tak[0] == "aholi":
		await _aholi(H)
		return
	if tak[0] == "karvon":
		await _karvon(H)
		return
	if tak[0] == "motor":
		await _motor(H)
		return
	if tak[0] == "mahalla":
		await _mahalla(H)
		return
	if tak[0] == "darvoza":
		await _darvoza(H, tak[1])
		return
	if tak[0] == "tosiq":
		await _tosiq(H, tak[1])
		return
	if tak[0] == "sozlama":
		await _sozlama(H)
		return
	if tak[0] == "tik":
		await _tik(H)
		return quit()
	if tak[0] == "musiqa": return _musiqa(H)
	if tak[0] == "tugma":
		await _tugma(H)
		return
	if tak[0] == "jism":
		await _jism(H)
		return
	if tak[0] == "uchrashuv":
		await _uchrashuv(H)
		return
	if tak[0] == "yol":
		await _yol(H, tak[1], tak[2])
		return
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	var joy: String = tak[1]
	var son := int(tak[2])
	H.s.merge({"otliq": int(son * 0.75), "kamonchi": son - int(son * 0.75)}, true)
	if tak[0].ends_with("husayn"): H.s.merge({"ittifoq": true, "husayn": 80}, true)
	if tak[0].begins_with("qamal"): H.s.oltin = 600
	A.och("jang", {"joy": joy})
	var j = A.joriy
	await process_frame
	for g in j.guruh: # reja
		if g.tomon == 1 or g.husayn: continue
		if tak[0].begins_with("qamal") and tak[0].contains("narvon"): g.yol = PackedVector2Array([g.langar, Vector2(g.langar.x if absf(g.langar.x) > 20 else 26.0, -30)])
		elif tak[0].begins_with("qamal_darvoza"): g.yol = PackedVector2Array([g.langar, Vector2(0, -34)])
		if tak[0].begins_with("togri"): g.yol = PackedVector2Array([g.langar, Vector2(g.langar.x * 0.3, 0), Vector2(0, -58)])
		elif tak[0].begins_with("tepalik"): # tepalikda saf tortib, botqoq ortida kutish
			for t: Vector4 in j.yer.tepalar.slice(0, 1): if g.tur == "kamonchi": g.langar = Vector2(t.x, t.y)
			for i in g.a.size(): g.a[i].p = g.langar + j._orin(g, i, g.a.size())
	if tak.size() > 4: j.jihoz = {"manjaniq": int(tak[3]), "narvon": int(tak[4]), "taran": int("taran" in tak[0])}
	j.boshla()
	if tak[0].contains("avto"): j.avto_qoy(true)
	var n := 0
	while j.bosqich == "jang" and n < 20 * 400:
		n += 1
		if tak[0].contains("temur") and j.tolim < 0.0:
			var eng = null
			var d := 1e9
			for a in j.hamma:
				if a.g.tomon == 1 and a.olim < 0.0 and a.p.distance_to(j.tp) < d:
					d = a.p.distance_to(j.tp)
					eng = a
			if eng and (d < 50.0 or n > 500):
				var m: Vector2 = eng.p - j.tp
				j.kyon = atan2(-m.x, -m.y)
				j.hud.joy = Vector2(0, -1) if d > 3.0 else Vector2(0, -0.3)
				if d < 4.0: j.zarba_ber()
				elif d < 40.0: j.kamon_ot()
		if tak[0].contains("hujum") and n % 700 == 0: j._buyruq("hujum")
		if tak[0].contains("tepa"): _tepa(j, n)
		for a in j.hamma: if a.olim < 0.0 and (absf(a.p.x) > 110.01 or absf(a.p.y) > 100.01) and not (j.qm and a.p.y < -59.0):
			print("XATO: askar maydondan chiqdi ", a.p, a.g.hol, " ", a.g.nom, " havo ", a.havo, " yiq ", a.yiq, " tom ", a.tom, " kadr ", n, " ", j.bosqich)
			return quit(1)
		await process_frame
	var biz := 0
	for x in j.lt.jism: if x and (not x.p[0].is_finite() or x.p[0].length() > 40.0): print("XATO: yiqilgan gavda uchib ketdi ", x.p[0])
	for g in j.guruh: if g.tomon == 0 and not g.husayn: biz += g.tirik
	print("%-22s %s %3d ga %3d: %s, omon %d, %d soniya, Temur jon %d" % [tak[0], joy, son, j.dushman_jami, "GALABA" if j.kuch(1) <= 0.0 else ("yutqazdi" if j.bosqich == "tamom" else "TUGAMADI!"), biz, n / 20, j.tjon])
	if j.qm:
		var t := {}
		for a in j.hamma: if a.olim < 0.0 and a.g.hol != "qoch": t["%d:%d %s" % [a.g.tomon, a.tom, a.g.hol]] = t.get("%d:%d %s" % [a.g.tomon, a.tom, a.g.hol], 0) + 1
		print("   qamal ga  ochilgan %s, darvoza %d, chiqqan %s, bo'lak %d, ichkarida %d, qolgan %s" % [j.qm.hol, j.qm.jon[8], j.guruh.filter(func(g): return g.has_meta("chiqdi")).size(), j.jsm.tur.tosh[3].size(), j.ichkarida, t])
		if j.qm.xalq.any(func(o): return not o.qoch and j.hamma.any(func(a): return a.g.tomon == 0 and a.olim < 0.0 and a.p.distance_to(o.p) < 15.0)): print("XATO: shaharlik askardan qochmadi")
	if j.bosqich == "jang":
		for g in j.guruh: if g.tirik: print("   qamal ga  ", g.nom, " ", g.hol, " ", g.tirik, " joy ", g.mar.round(), " langar ", g.langar.round(), " ruh ", int(g.ruh), " raqib ", g.nish.nom if g.nish else "-")
		quit(1)
	else: quit()
func _tepa(j, n: int) -> void: # tepadan ko'rinishda yo'l chizish, nishon berish va vaqtni to'xtatish
	if n == 40:
		j.tepadan(true)
		var g = j.guruh[0]
		j._tepa_bos(g.mar)
		g.yol.append(g.mar + Vector2(-20, -30))
		j._tepa_qoy()
		if g.hol != "yol" or not j.tepa: print("XATO: tepadan yo'l")
		j.sur = 0.0
	elif n == 45: j.set_meta("v", j.vaqt)
	elif n == 60:
		if j.vaqt != j.get_meta("v"): print("XATO: vaqt to'xtamadi")
		j.sur = 1.0
		var d = j.guruh.filter(func(g): return g.tomon == 1)[0]
		j._tepa_bos(d.mar)
		if j.guruh[0].nishon != d or j.guruh[0].hol != "hujum": print("XATO: tepadan nishon")
		j.tepadan(false)
		if j.tepa or j.kam.projection != Camera3D.PROJECTION_PERSPECTIVE: print("XATO: tepadan qaytish")
		j.avto_qoy(true)

func _odamlar(H, j) -> void: # yo'ldagi odamlarning qarorlari: xavfda qochish, panoh, salom, talon; har birining oynasi
	j.toxta = 1e9
	j.tv = Vector2.ZERO
	j.odamlar.clear()
	for i in 400: if j.odamlar.size() < 8: j._odam_qosh(30.0, 500.0)
	if j.odamlar.size() < 5: print("XATO: yo'lda odam yo'q ", j.odamlar.size())
	var t: Dictionary = j.todalar.filter(func(q): return q.davlat == "qaroqchi")[0]
	var o: Dictionary = j.odamlar[0]
	o.merge({"tur": "karvon", "son": 4, "shahar": "kesh", "manzil": "samarqand", "davlat": "mogul"}, true)
	j.odamlar = [o]
	var bosh: Vector2 = j.tp
	t.n = 30
	o.p = bosh + Vector2(200, 0)
	t.p = o.p + Vector2(30, 0)
	j._odam_oyla(o)
	if o.hol != "qoch" or not t.get("ov"): print("XATO: karvon qochmadi ", o.hol)
	for n in 600:
		if t.get("talon", false): break
		await process_frame
	if not t.get("talon", false): print("XATO: qaroqchi karvonga yetmadi")
	t.erase("ov")
	o.merge({"tur": "karvon", "son": 4, "p": j.tp + Vector2(40, 0)}, true)
	t.p = o.p + Vector2(40, 0)
	j._odam_oyla(o)
	if o.hol != "panoh": print("XATO: panoh so'ramadi ", o.hol)
	t.p = Vector2(1e5, 0)
	o.p = j.tp + Vector2(8, 0)
	j._odam_oyla(o)
	if o.hol != "salom": print("XATO: salom bermadi ", o.hol)
	for tur: String in ["karvon", "yolovchi", "chopon", "soqchi"]:
		o.tur = tur
		j._odam_oyna(o)
		await process_frame
		_bos(j.ui.get_child(j.ui.get_child_count() - 1), "Yaxshi boring")
		await process_frame
	o.merge({"tur": "yolovchi", "urug": 0.0}, true)
	H.s.merge({"oltin": 50, "otliq": 20, "kamonchi": 0}, true)
	j._odam_oyna(o)
	_bos(j.ui.get_child(j.ui.get_child_count() - 1), "Safimga")
	if H.s.otliq != 21 or H.s.oltin != 38: print("XATO: safga qo'shish ", H.s.otliq)
	await process_frame

func _qoida(H) -> void:
	var t := func(b: bool, m: String):
		if not b:
			print("XATO: ", m)
			quit(1)
	H.s = H.YANGI.duplicate(true)
	t.call(H.jami() == 8, "8 askar bilan boshlanadi")
	for i in 100: H.yolla("otliq")
	t.call(H.s.oltin >= 0 and H.jami() == 13, "yollash oltin bilan cheklangan")
	var r = H.yakunla("qaroqchi", {"galaba": true, "otliq": 5, "kamonchi": 1, "yaralandi": false})
	t.call(r.yoqotish == 7 and r.oltin == 70 and H.jami() == 6, "g'alaba hisobi")
	t.call(H.yoqolgan("qaroqchi") and not H.yoqolgan("soliqchi"), "yengilgan qarorgoh yana turibdi")
	H.s.oltin = 0
	H.yakunla("soliqchi", {"galaba": false, "otliq": 0, "kamonchi": 0, "yaralandi": true})
	t.call(H.jami() == 3 and H.sigim() == 60, "hammasidan ayrilsa ham 3 sodiq askar qoladi")
	H.s.ittifoq = true
	H.yakunla("husayn", {"galaba": true, "otliq": 3, "kamonchi": 0, "yaralandi": false})
	t.call(not H.s.ittifoq and not H.husayn_tirik(), "yengilgan Husayn ittifoqchi bo'lolmaydi")
	H.saqla()
	var k: Dictionary = H.s.duplicate(true)
	H.s = H.YANGI.duplicate(true)
	H.Olam.J = {} # ilova endi ochilgandek
	H.yukla()
	t.call(H.s.kun == k.kun and H.s.otliq == k.otliq and H.s.olcham == 3 and H.s.yengilgan.size() == 2, "saqlash va yuklash")
	H.s = H.YANGI.duplicate(true)
	var W = load("res://kod/olam.gd")
	W.yer_yukla()
	t.call(H.meniki("kesh") and not H.meniki("samarqand") and H.dushmanmi("mogul") and not H.dushmanmi("kart"), "boshlang'ich egalik va munosabat")
	t.call(H.soni("samarqand") > 2500 and H.soni("andxud") < 60 and H.soni("xonbaliq") > 30000, "katta shaharda katta qo'shin")
	H.s.merge({"otliq": 60}, true)
	r = H.yakunla("samarqand", {"galaba": false, "otliq": 40, "kamonchi": 0, "yaralandi": false, "dushman": 100})
	t.call(H.garnizon("samarqand") == 100 and not H.meniki("samarqand") and not r.olindi, "yutqazilgan qamalda ham garnizon kamayadi")
	r = H.yakunla("samarqand", {"galaba": true, "otliq": 30, "kamonchi": 0, "yaralandi": false, "dushman": 0})
	t.call(r.olindi and H.meniki("samarqand") and H.boj() == H.shahar_boji("samarqand") + H.shahar_boji("kesh") and H.boj() > 600, "shahar olindi va boj beradi")
	var olt: int = H.s.oltin
	H.kunlar(2)
	t.call(H.s.oltin == olt + 2 * H.boj(), "ikki kunlik boj")
	H.s.soat = 23.0
	var kn: int = H.s.kun
	t.call(H.soat_ot(2.0) == 1 and H.s.kun == kn + 1 and absf(H.s.soat - 1.0) < 0.001 and H.s.oltin == olt + 3 * H.boj(), "yarim tunda kun almashadi")
	# saroy: sarkarda yurishi, elchilar, tug'ilish
	seed(7)
	var eski_s: Dictionary = H.s
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"boshlangan": true, "otliq": 9000, "oltin": 9000, "egalik": {"samarqand": "temur"}}, true)
	t.call(H.sarkardalar() == 1 and not H.nishonlar().is_empty(), "sarkarda va nishonlar bor")
	var ga: String = H.nishonlar()[0]
	t.call(H.yubor(0, ga, 99999) != "" and H.yubor(0, ga, 6000) == "" and H.s.otliq == 3000 and H.yubor(0, ga, 100) != "", "sarkarda bir marta yuboriladi")
	H.s.sarkarda = [9.0]
	for i in 30: H.kunlar(1)
	t.call(H.meniki(ga) and H.s.buyruq.is_empty() and H.s.otliq > 5000, "sarkarda shaharni olib qaytadi: %s %s" % [ga, H.s.buyruq])
	H.s.elchi = []
	var eski: String = H.egasi("hirot")
	H.egalla("hirot")
	var el: Array = H.s.elchi.filter(func(e): return e.davlat == eski)
	t.call(eski == "temur" or el.size() == 1 or H.davlat_shaharlari(eski) == 0, "shahri olingan davlat elchi yuboradi")
	for d: String in ["sulh", "tahdid", "yordam", "tobe", "ittifoq"]:
		for ro in [true, false]:
			var e := {"davlat": "kart", "tur": d, "kun": H.s.kun, "joy": "hirot", "yov": "mogul"}
			H.s.elchi = [e]
			t.call(H.elchi_matn(e).size() == 3 and H.elchi_javob(e, ro) != "" and H.s.elchi.is_empty(), "elchi javobi " + d)
	H.tugilish("kesh")
	var tb: int = H.s.tugilgan.kesh.size()
	H.s.kun += 10
	t.call(H.tugilish("kesh").size() >= 1 and H.s.tugilgan.kesh.size() > tb and H.tugilish("kesh").is_empty(), "bolalar tug'iladi")
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"boshlangan": true, "otliq": 500, "egalik": {"samarqand": "temur"}}, true)
	var bosh := {}
	for q: String in H.Olam.J.joy: bosh[q] = H.egasi(q)
	for i in 60: H.kunlar(1)
	print("Qoida dunyo 60 kun: ", H.Olam.J.joy.keys().filter(func(q): return bosh[q] != H.egasi(q)).size(), " shahar qo'ldan qo'lga o'tdi, xabarlar: ", H.s.xabar.map(func(x): return x[1]))
	_garnizon(H, t)
	H.s = eski_s
	t.call(H.shahar_boji("andxud") == 300, "kichik shahar ham kamida 300 to'laydi")
	H.s.soliq = false
	t.call(H.shahar_boji("andxud") < 300, "katta soliqni o'chirish mumkin")
	H.s.soliq = true
	H.s.oltin = 0
	t.call(H.s.otliq == 230 and H.maosh() == 0 and H.sigim() > 1060 and H.posbon("samarqand") > 1500, "shahar safga 200 otliq berdi, 1500 kishi garnizonda qoldi")
	H.munosabat_ozgar("kart", -200)
	t.call(H.munosabat("kart") == -100 and H.dushmanmi("kart"), "munosabat chegarasi")
	H.s.merge({"otliq": 400}, true)
	t.call(H.taslim("sarahs") and not H.taslim("hirot"), "kuchsiz shahar taslim bo'ladi, kuchlisi yo'q")
	for b: String in W.J.joy: t.call(b == "kesh" or W.yol_top("kesh", b).size() > 1, "yo'l bor: " + b)
	W.yer_yukla()
	for y: Array in W.J.yol: # yo'l dengizga tegmaydi: ot to'xtab qolmaydi
		var dengiz := false
		for i in range(3, y.size()):
			for u in 12:
				var p := Vector2(y[i - 1][0], y[i - 1][1]).lerp(Vector2(y[i][0], y[i][1]), u / 12.0)
				if W.tur(p.x, p.y).x > 0.9: dengiz = true
		t.call(not dengiz, "yo'l dengizda: %s - %s" % [y[0], y[1]])
	H.toda = {"id": "t1", "nom": "x", "davlat": "qaroqchi", "n": 9}
	r = H.yakunla("toda", {"galaba": true, "otliq": 90, "kamonchi": 0, "yaralandi": false})
	t.call(r.oltin == 46 and H.s.todalar.has("t1"), "yo'ldagi to'da")
	H.kunlar(9)
	t.call(not H.s.todalar.has("t1"), "to'da qayta yig'iladi")
	# davlatlar o'zaro urushadi: shaharlar qo'ldan-qo'lga o'tadi, lekin hech kim bir oyda dunyoni yutib yubormaydi
	H.s = H.YANGI.duplicate(true)
	for i in 60: H.kunlar(1)
	var oz := 0
	for b: String in W.J.joy: if H.egasi(b) != W.J.joy[b].davlat: oz += 1
	t.call(oz > 5 and oz < W.J.joy.size() / 2 and H.s.xabar.size() > 0 and H.s.xabar.size() <= 14, "davlatlar o'zaro urushadi: %d" % oz)
	t.call(H.s.kuch.values().all(func(x): return x >= 0) and H.meniki("kesh"), "garnizon manfiy emas, Kesh sizniki")
	# katta jang: yarmi qolsa, yarmi qoladi
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20000, "egalik": {"samarqand": "temur"}}, true)
	r = H.yakunla("hirot", {"galaba": true, "otliq": 12000, "kamonchi": 0, "yaralandi": false, "dushman": 0})
	t.call(H.s.otliq == 12200 and r.olindi, "katta qo'shin hisobi")
	H.s.usul = {"hujum": 4, "kut": 1}
	t.call(H.odat() == "hujum", "dushman odatni biladi")
	H.s.usul = {"hujum": 1, "kut": 1, "kamon": 1}
	t.call(H.odat() == "", "aralash usulni bilib bo'lmaydi")
	var f := FileAccess.open(H.FAYL, FileAccess.WRITE)
	f.store_string("{buzuq")
	f.close()
	H.yukla()
	var Y = load("res://kod/yangilash.gd")
	t.call(not Y.yaroqli({"versiya": 9}) and not Y.yaroqli(null), "chala yangilanish rad etiladi")
	var Q = load("res://kod/qismlar.gd")
	var v0 := int(Y.joriy().versiya)
	var royxat := func(l: Array) -> Dictionary: return {"versiya": l[-1], "nomi": "", "apk": 2, "yangilik": "", "qismlar": l.map(func(v): return {"v": v, "hajm": 5, "sha256": "0".repeat(64)})}
	t.call(Y.yaroqli(royxat.call([v0 + 1, v0 + 2])) and not Y.yaroqli(royxat.call([v0 + 2])), "orada qism tushib qolgan yangilanish rad etiladi")
	Q.saqla([{"v": v0, "hajm": 5}, {"v": v0 + 1, "hajm": 5}])
	for v: int in [v0, v0 + 1]: FileAccess.open(Q.fayl(v), FileAccess.WRITE).store_string("abc")
	t.call(Q.ula() == v0 and Q.royxat().is_empty() and not FileAccess.file_exists(Q.fayl(v0)) and not FileAccess.file_exists(Q.fayl(v0 + 1)), "eski va chala qismlar olib tashlanadi")
	print("Qoidalar: tamom")
	quit()

func _yol(H, a: String, b: String) -> void: # ot yo'ldan o'zi yurib manzilga yetadimi; bir kadr necha mikrosoniya
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"nishon": b, "otliq": 30, "dunyo_organdi": true}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yukla()
	var p: Vector2 = W.eshik(a)
	H.s.joyim = [p.x, p.y]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var t0 := Time.get_ticks_msec()
	A.och("dunyo")
	var j = A.joriy
	var och := Time.get_ticks_msec() - t0
	j.toxta = 1e9 # hujumsiz
	j.avto = true
	j.chop = true
	var uz := 0.0
	var o: Vector2 = j.tp
	for q in j.yol_ch:
		uz += q.distance_to(o)
		o = q
	var n := 0
	var eng := 0
	var jam := 0
	var tosh := 0
	while j.avto and n < uz / 23.0 * 20.0 * 2.6 + 400:
		var u0: Vector2 = j.tp
		var t := Time.get_ticks_usec()
		await process_frame
		t = Time.get_ticks_usec() - t
		if n > 5:
			jam += t
			eng = maxi(eng, t)
		if u0.distance_to(j.tp) < 0.1 and n > 20: tosh += 1
		n += 1
	var yetdi: bool = j.tp.distance_to(j.nishon) < 95.0
	print("Yo'l %s ga %s: %s, %d m, %d soniya, to'xtab qolish %d kadr, kadr o'rtacha %.2f ms, eng uzuni %.1f ms, ochilish %d ms, kun %d" % [a, b, "YETDI" if yetdi else "YETMADI (%s, %s)" % [j.tp, j.yol_ch.slice(0, 2)], uz, n / 20, tosh, jam / 1000.0 / maxi(1, n - 6), eng / 1000.0, och, H.s.kun])
	quit(0 if yetdi else 1)

func _tik(H) -> void: # tik qoyaga ot chiqmaydi, askarlar unda osilib turmaydi
	var O = load("res://kod/olam.gd")
	O.yer_yukla()
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"dunyo_organdi": true, "otliq": 14, "joyim": [13667.0, 4150.0]}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	for i in 20: await process_frame
	var tikka := 0
	var osildi := 0
	for k in 8:
		var a := k * TAU / 8.0
		j.tp = Vector2(13667.5, 4232.5) + Vector2(sin(a), cos(a)) * 70.0
		j.tyon = a
		j.kyon = a
		j.tv = Vector2.ZERO
		j.toxta = 1e9
		j.hud.joy = Vector2(0, -1)
		for i in 160:
			var e: Vector2 = j.tp
			await process_frame
			if O.qiya(j.tp).length() > 0.95 and O.bal(j.tp.x, j.tp.y) > O.bal(e.x, e.y) + 0.05: tikka += 1
			if i > 100: for h in j.hamroh: if O.qiya(h[0]).length() > 1.1 and h[1].length() < 1.5: osildi += 1 # Temur bilan qiyalikdan o'tayotgani osilgan emas
	if tikka > 5 or osildi > 60: print("XATO: tik qoya ", tikka, " ", osildi)
	print("Qoida: tik qoya ", tikka, " ", osildi)

func _oyoq(J) -> void: # ot harakatlari: old tizza orqaga, orqa tizza (sakramoq) oldinga bukilmaydi, tayanganda tuyoq yerda
	var m: ArrayMesh = J.model("ot")
	var im: Image = m.get_meta("suyak").get_image()
	var kv := func(s: int, k: int, f: int) -> Quaternion:
		var c := im.get_pixel(k * 33 + f, s * 2)
		return Quaternion(c.r, c.g, c.b, c.a).normalized()
	for k: String in ["qadam", "yort", "chop", "sakra", "sapchi"]:
		var n: int = m.get_meta("klip").find(k)
		for b: Array in [[5, 6, -1.0], [8, 9, -1.0], [12, 13, 1.0], [16, 17, 1.0]]: # yuqori va pastki suyak, bukilish tomoni (OS ro'yxati: asbob/odam/harakat.py)
			var eng := 0.0
			var tes := 0.0
			for f in 33:
				var v: Vector3 = (kv.call(b[0], n, f).inverse() * kv.call(b[1], n, f)) * Vector3.DOWN
				var a: float = atan2(-v.z, -v.y) * b[2] # musbat: tabiiy tomonga
				eng = maxf(eng, a)
				tes = maxf(tes, -a)
			if tes > eng: print("XATO: ot tizzasi teskari ", k, " ", b, " ", snappedf(eng, 0.01), " ", snappedf(tes, 0.01))

func _musiqa(H) -> void: # qaysi joyda qaysi kuy: menyu, saroy, safar, reja, jang, g'alaba, tun
	var O = load("res://kod/ovoz.gd")
	var o = O.new()
	root.add_child(o)
	o.set_process(false)
	H.s.musiqa = 1.0
	var xato := 0
	var kut := func(sek: float) -> Array: # shuncha soniyadan keyin eshitilayotgan kuylar
		for i in int(sek * 10.0): o._process(0.1)
		return O.MUSIQA.filter(func(n): return o.hozir[n] > 0.02)
	H.s.soat = 12.0
	for q: Array in [["reja", {"yurish": 0.45}, ["yurish"]], ["jang", {"dasht": 0.4, "olomon": 0.45}, ["dasht"]], ["mag'lubiyat", {"yurish": 0.45}, ["yurish"]]]:
		O.fonlar(q[1])
		var r: Array = kut.call(4.0)
		if r != q[2]:
			xato += 1
			print("XATO: musiqa %s: %s" % [q[0], r])
	O.fonlar({"kuy": 0.6, "dam": 38.0})
	var hamma := {}
	var jim := 0
	for i in 60:
		var r: Array = kut.call(10.0)
		if r.is_empty(): jim += 1
		for n in r: hamma[n] = true
	if hamma.size() != 2 or jim < 5: # safarda ikki kuy navbat bilan, orasida jimlik
		xato += 1
		print("XATO: safar kuylari %s, jim %d" % [hamma.keys(), jim])
	H.s.soat = 23.0
	O.fonlar({"kuy": 0.0})
	O.fonlar({"kuy": 0.6, "dam": 38.0})
	var tungi: Array = kut.call(4.0)
	if tungi.size() != 1 or not tungi[0] in ["dasht", "yurish"]: # tunda ham faqat shu ikki kuydan biri
		xato += 1
		print("XATO: tungi kuy ", tungi)
	print("Qoidalar: musiqa tamom, xato %d, dasht %.0f s, yurish %.0f s" % [xato, O.F.dasht.get_length(), O.F.yurish.get_length()])
	quit()

func _sozlama(H) -> void: # grafika darajasi: telefonni tanish, avto pasayish, tekis 30, yarim tekstura, jangdan keyin xotira tozaligi
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var x := func(b: bool, m: String) -> void: if not b: print("XATO: sozlama ", m)
	for q: Array in [[11000, "Adreno (TM) 650", 2], [11000, "Mali-G77 MC11", 2], [7600, "Samsung Xclipse 920", 2], [7600, "Mali-G715-Immortalis MC11", 2], [5600, "Adreno (TM) 619", 0],
			[3700, "Mali-G57 MC2", 1], [5600, "Adreno (TM) 710", 1], [3700, "Mali-G76", 1], [2800, "Mali-G76", 0], [2800, "PowerVR Rogue GE8320", 0], [7600, "?", 1], [-1, "Adreno (TM) 740", 2],
			[11000, "Adreno (TM) 740", 3], [11000, "Adreno (TM) 830", 3], [11000, "Adreno (TM) 730", 2], [5600, "Adreno (TM) 750", 2], [11000, "Immortalis-G720 MC12", 3], [7600, "Samsung Xclipse 940", 3]]:
		x.call(A.daraja(q[0], q[1]) == q[2], "daraja %s" % [q])
	var yur := func(fps: float, n: int) -> void: for i in n: A._moslash(minf(fps, A.maqsad(60.0)), A.maqsad(60.0), 60.0)
	for avto: bool in [false, true]:
		H.s = H.YANGI.duplicate(true)
		H.s.avto = avto
		for k: Array in [[1, 60], [0, 60], [0, 30]]: # har sahnada ko'pi bilan bir pog'ona, 30 ga faqat Tejamkor ham sinab ko'rilgach
			A._tushdi = false
			yur.call(20.0, 90)
			x.call([H.s.grafika, A.maqsad(60.0)] == (k if avto else [2, 60]), "avto %s %s: %d, %d" % [avto, k, H.s.grafika, A.maqsad(60.0)])
		A._shift.clear()
	H.s = H.YANGI.duplicate(true)
	H.s.tejash = true
	x.call(A.maqsad(120.0) == 30, "batareya tejash")
	var S: GDScript = A.Siqiq
	var olch := []
	for g: int in [2, 0, 2]: # daraja almashsa tekstura ham almashadi, dunyo ma'lumoti esa to'liq qoladi
		H.s = H.YANGI.duplicate(true)
		H.s.merge({"grafika": g, "dunyo_organdi": true}, true)
		A.och("dunyo")
		await process_frame
		olch.append([S.rasm("dunyo_x.jpg").get_width(), S.qavat(["dunyo_n.png", "dunyo_m.png"]).get_width()])
	x.call(olch[0] == olch[2] and olch[1][0] * 2 == olch[0][0] and olch[1][1] == olch[0][1], "tekstura %s" % [olch])
	A.och("qarorgoh")
	for i in 4: await process_frame
	S.rasm("lashkar.png")
	S.tozala()
	x.call(not S.bor.has("lashkar.png") and S.bor.has("o_temur.jpg"), "tozalash: ishlatilayotgani qolsin, keraksizi chiqsin")
	var ob := []
	for k in 4:
		A.och("jang", {"joy": "ilyos"})
		await process_frame
		A.joriy.boshla()
		for i in 30: A.joriy._process(0.05)
		A.och("qarorgoh")
		for i in 6: await process_frame
		ob.append(int(Performance.get_monitor(Performance.OBJECT_COUNT)))
	x.call(ob[3] - ob[1] < 20, "jangdan keyin obyektlar qolib ketdi %s" % [ob])
	print("Qoidalar: sozlama tamom, obyektlar %s" % [ob])
	quit()

func _jism(H) -> void: # ot charchashi, tushish, chaqirish, minish, gulxan, bosilgan o't, ovoz fayllari
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 12, "dunyo_organdi": true}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	# kadr boshqaruvi: ulgurmasa avval uzoqdagilar yengillashadi, keyin kadr maqsadi tushadi, tasvir tiniq qoladi
	root.scaling_3d_scale = 1.0
	if A.maqsad(120.0) != 120 or A.maqsad(90.0) != 90 or A.maqsad(-1.0) != 60 or A.maqsad(144.0) != 120: print("XATO: kadr maqsadi")
	for i in 5: A._moslash(119.0, A.maqsad(120.0), 120.0)
	if A._shift or root.scaling_3d_scale < 0.99: print("XATO: ulgurayotgan telefonda grafika pasaydi")
	for q: Array in [[120.0, 80.0], [120.0, 47.0], [120.0, 20.0], [90.0, 50.0], [60.0, 48.0], [60.0, 12.0]]: # ekran, telefon kuchi
		A._shift.clear()
		A._sabr = 60
		A.eng_past = A.PAST
		A.Jangchilar.lod = 1.0
		root.scaling_3d_scale = 1.0
		for i in 60: A._moslash(minf(q[1], A.maqsad(q[0])), A.maqsad(q[0]), q[0])
		if A.maqsad(q[0]) != 60: print("XATO: kadr maqsadi 60 emas ", q, " ", A.maqsad(q[0]))
		if root.scaling_3d_scale < (0.59 if q[1] > 35.0 else 0.49): print("XATO: aniqlik 60% dan past ", q)
		if q[1] < 59.0 and A.Jangchilar.lod > 0.61: print("XATO: ulgurmayotgan telefonda uzoqdagilar yengillashmadi ", q)
		for i in 200: A._moslash(A.maqsad(q[0]), A.maqsad(q[0]), q[0]) # yuk yengillashdi: hammasi qaytadi
		if A.maqsad(q[0]) != roundi(q[0]) or root.scaling_3d_scale < 0.99 or A.Jangchilar.lod < 0.99: print("XATO: grafika qaytib ko'tarilmadi ", q, " ", A.maqsad(q[0]), " ", root.scaling_3d_scale)
	A._shift.clear()
	H.s.grafika = 3 # Ultra: tiniqlik tushishidan oldin silliqlash va soya xaritasi yengillashadi
	A.Jangchilar.lod = 1.0
	root.scaling_3d_scale = 1.0
	A._sifat()
	for i in 4: A._moslash(40.0, 60, 60.0)
	if not A.Jangchilar.Yer.yengil or root.msaa_3d != Viewport.MSAA_2X or root.scaling_3d_scale < 0.99: print("XATO: Ultra tiniqlikdan oldin yengillashmadi ", root.scaling_3d_scale)
	H.s.grafika = 2
	A._shift.clear()
	A.Jangchilar.lod = 1.0
	root.scaling_3d_scale = 1.0
	Engine.max_fps = 60
	_oyoq(A.Jangchilar)
	H.s.egalik["samarqand"] = "mogul" # ro'paradagi darvoza yopiq tursin: ot shahar ichiga kirib hovuzga taqalmasin
	A.och("dunyo")
	var j = A.joriy
	var boshi: Vector2 = j.tp
	j.toxta = 1e9
	H.s.karvon.clear() # yo'l bo'sh bo'lsin: karvonga taqalgan ot fizikani o'lchatmaydi
	j.odamlar.clear()
	var t := func(b: bool, m: String): if not b: print("XATO: ", m)
	var soat: float = H.s.soat
	j.hud.joy = Vector2(0, -1)
	j.chop = true
	var tepa := 0.0
	for i in 200:
		await process_frame
		tepa = maxf(tepa, j.tez)
	t.call(tepa > 15.0, "yeldirish tezligi %.1f" % tepa)
	t.call(H.s.kuch_ot < 90.0, "ot charchamadi %.1f" % H.s.kuch_ot)
	t.call(absf(H.s.soat - soat - 0.4) < 0.05, "10 soniyada 0.4 soat: %.3f" % (H.s.soat - soat))
	var bos := 0
	for x in 128: for y in 128: if j.yer.iz_i.get_pixel(x, y).a > 0.0: bos += 1
	t.call(bos > 40, "bosilgan o't izi %d" % bos)
	H.s.kuch_ot = 1.0
	j.tp = boshi # oldinda yopiq darvoza: chopishga joy bo'lsin
	j.tez = 20.0
	for i in 60: await process_frame
	t.call(j.charchadi and not j.chop and j.tez < 9.0, "charchagan ot sekinlashmadi %.1f" % j.tez)
	j.hud.joy = Vector2.ZERO
	j._buyruq("ot")
	for i in 60: await process_frame
	t.call(j.piyoda, "otdan tushmadi")
	j.kyon += PI # oldinda qal'a devori
	j.hud.joy = Vector2(0, -1)
	for i in 160: await process_frame
	t.call(j.tp.distance_to(j.otp) > 12.0 and j.tez < 4.0, "piyoda yurish %.1f m, %.1f m/s" % [j.tp.distance_to(j.otp), j.tez])
	j.hud.joy = Vector2.ZERO
	j._buyruq("ot")
	for i in 500:
		if j.tp.distance_to(j.otp) < 3.9: break
		await process_frame
	t.call(j.tp.distance_to(j.otp) < 4.0, "ot kelmadi %.1f" % j.tp.distance_to(j.otp))
	j._buyruq("olov")
	await process_frame
	var kun: int = H.s.kun
	H.s.kuch_ot = 20.0
	j._buyruq("olov")
	_bos(j.ui, "Tonggacha")
	for i in 60: await process_frame
	t.call(H.s.kun == kun + 1 and absf(H.s.soat - 6.6) < 0.4 and H.s.kuch_ot > 99.0, "tonggacha uxlash: kun %d soat %.2f" % [H.s.kun, H.s.soat])
	j._buyruq("ot")
	for i in 500: # ot qancha uzoqda qolgani har gal boshqacha
		if not j.piyoda and not j.min_y: break
		if i % 100 == 99 and j.piyoda and not j.min_y: j._buyruq("ot") # 4,5 m dan uzoq bo'lsa, birinchi bosish otni faqat chaqiradi
		await process_frame
	t.call(not j.piyoda, "otga minmadi")
	var O = load("res://kod/ovoz.gd")
	for n: String in O.F: # har ovoz bor, varianti ketma-ket qaytmaydi
		var old: AudioStream = null
		for i in 12:
			var yn: AudioStream = O._ol(n, 0.0)
			if not yn or yn.get_length() < 0.1 or (O.F[n] is Array and O.F[n].size() > 1 and yn == old): t.call(false, "ovoz %s" % n)
			old = yn
	t.call(O._ol("qilich", 5.0) == null, "gavjum jangda bir xil ovozlar siyraklashmadi")
	var yoq := []
	# shortcut: 0.50 dagi 99 yangi shahar nomi ovozsiz (ElevenLabs limiti tugagan), asbob/gap.py yurgizilgach .slice ni olib tashlang
	var kerak := [["temur", ["Olg'a! Hujum!", "To'xtang! Turib himoyalaning!", "Ortimdan yuring!", "Chekinamiz!", "Shu yerda dam olamiz.", "Qani, ketdik!"]], ["chopon", ["Qo'y boqib yuribman, amir."]]]
	for k: String in H.Olam.J.joy.keys().slice(0, H.Olam.J.eski[0]): if k not in ["qaroqchi", "soliqchi", "ilyos"]: kerak.append(["savdogar", ["%s tomon ketyapmiz." % H.Olam.J.joy[k].nom]])
	for k: String in ["savdogar", "chopon", "soqchi"]: kerak.append([k, ["Bu atrofda yo'llar tinch.", "qaroqchilar yuribdi.", "yov otliqlari yuribdi.", "Ehtiyot bo'ling: janub tomonda", "Xayr, amir! Yo'lingiz bexatar bo'lsin!"]])
	for q: Array in kerak: for m: String in q[1]: if not ResourceLoader.exists("res://ovoz/g/%s.mp3" % (q[0] + m).md5_text().left(12)): yoq.append(q[0] + ": " + m)
	t.call(yoq.is_empty(), "ovozi yo'q %s" % str(yoq.slice(0, 6)))
	# sakrash: xarsang ustidan o'tadi, sakramasa taqaladi; o't berilgan ot tez dam oladi
	for sakr: bool in [false, true]:
		H.s.kuch_ot = 100.0
		j.charchadi = false
		j.tos = j.Yer.Tosiq.new()
		j.kat_t.clear()
		j.tp = boshi
		j.tyon = j.kyon # darvozadan orqaga: yo'l ochiq
		var f := Vector2(-sin(j.tyon), -cos(j.tyon))
		var d: Vector2 = j.tp + f * 40.0
		var past := INF
		for k in range(-9, 10): past = minf(past, H.Olam.bal(d.x + f.y * k, d.y - f.x * k))
		j.tos.qosh(d, 9.0, 0.4, j.tyon, past + 0.9) # keng, bel bo'yi devor
		var td: Array = [j.tos, j.tos_sh.duplicate()]
		j.hud.joy = Vector2(0, -1)
		j.kyon = j.tyon
		j.chop = true
		var eng := 0.0
		var g0 := 0.0 # sakragan joyining balandligi
		for i in 140:
			j.tos = td[0]
			j.tos_sh = td[1]
			j.kat_t.clear() # fonda yuklanayotgan uylar va o'tkinchilar sinovga xalaqit bermasin
			j.katta.clear()
			j.kyon = atan2(-f.x, -f.y)
			var oldin: float = (d - j.tp).dot(f)
			if sakr and oldin > 0.0 and oldin < 7.5 and j.sakr == 0.0:
				j._buyruq("sakra")
				g0 = j.tb
			await process_frame
			if g0 != 0.0: eng = maxf(eng, j.tb - g0)
			if (j.tp - d).dot(f) > 4.0: break
		t.call(((j.tp - d).dot(f) > 1.0) == sakr, "devordan %s: %.1f m" % ["sakrab o'tolmadi" if sakr else "sakramay o'tib ketdi", (j.tp - d).dot(f)])
		t.call(not sakr or (eng > 1.0 and eng < 2.6), "sakrash balandligi %.2f" % eng)
	j.tos = j.Yer.Tosiq.new()
	j.tos_sh.clear()
	j.chop = false
	j.hud.joy = Vector2.ZERO
	j._buyruq("ot")
	for i in 100: await process_frame
	H.s.kuch_ot = 5.0
	t.call(j.piyoda and j.hud._joylar().has("yem"), "o't berish tugmasi yo'q")
	j._buyruq("yem")
	for i in 150: await process_frame
	t.call(H.s.kuch_ot >= 95.0 and not j.yeydi, "o't yegan ot dam olmadi %.0f" % H.s.kuch_ot)
	j._buyruq("ot")
	for i in 140: await process_frame
	t.call(not j.piyoda, "ikkinchi marta minmadi")
	# xarita dunyoni qayta yuklamaydi
	j.och("xarita")
	await process_frame
	t.call(A.joriy != j and is_instance_valid(j) and A.ostki == j and not j.can_process(), "xarita dunyo ustida ochilmadi")
	A.yop_xarita()
	await process_frame
	t.call(A.joriy == j and j.can_process() and A.ostki == null, "xaritadan qaytganda dunyo yo'qoldi")
	# Davlatim oynasi, sozlama va bosh menyu: dunyo qayta yuklanmaydi
	var js = j
	j.orqaga()
	t.call(paused and j.ui.get_child_count() > 2, "Davlatim ochilmadi")
	H.s.grafika = 2
	A.sozlandi()
	t.call(not A.Siqiq.soda and j.yer.muhit.glow_enabled and not "YENGIL" in j.yer_mat.shader.code.left(80), "sozlama darrov ko'rinmadi")
	H.s.grafika = 1
	A.sozlandi()
	t.call(A.Siqiq.soda and not j.yer.muhit.glow_enabled and "define YENGIL" in j.yer_mat.shader.code.left(80), "O'rtaga qaytmadi")
	A.och("qarorgoh")
	for i in 3: await process_frame
	t.call(not paused and A.dunyo_k == js and not js.is_inside_tree() or not A.keng(), "dunyo kutib turmadi")
	A.och("dunyo")
	for i in 3: await process_frame
	t.call(A.joriy == js or not A.keng(), "dunyo qayta yuklandi")
	j = A.joriy
	A.och("jang", {"joy": "ilyos"}) # tepadan: ikki barmoq bilan yaqinlashtirish, surish, yo'l chizish
	j = A.joriy
	await process_frame
	j.boshla()
	await process_frame
	j._sakra()
	var th := 0.0
	for i in 40:
		await process_frame
		th = maxf(th, j.th)
	t.call(th > 0.6 and j.th == 0.0, "jangda sakrash %.2f" % th)
	for e: Array in [[8, Vector2(900, 300), true], [9, Vector2(1000, 300), true]]:
		var ev := InputEventScreenTouch.new()
		ev.index = e[0]
		ev.position = e[1]
		ev.pressed = e[2]
		j.hud._input(ev)
	var sr := InputEventScreenDrag.new()
	sr.index = 9
	sr.position = Vector2(930, 300)
	j.hud._input(sr)
	t.call(j.kuz > 1.5, "ikki barmoq kamerani uzoqlashtirmadi %.2f" % j.kuz)
	for i in [8, 9]:
		var ev := InputEventScreenTouch.new()
		ev.index = i
		j.hud._input(ev)
	j.tepadan(true)
	var bos2 := func(i: int, p: Vector2, b: bool):
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = p
		e.pressed = b
		j._unhandled_input(e)
	var sur := func(i: int, p: Vector2):
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = p
		j._unhandled_input(e)
	var ot: Vector2 = root.get_visible_rect().size / 2.0
	bos2.call(0, ot + Vector2(-40, -120), true)
	bos2.call(1, ot + Vector2(40, -120), true)
	var orta: Vector2 = j._yer_nuqta(ot + Vector2(0, -120))
	for i in 12:
		sur.call(0, ot + Vector2(-40 - i * 8, -120))
		sur.call(1, ot + Vector2(40 + i * 8, -120))
	t.call(j.yaq > 0.4 and j.yaq < 0.9, "yaqinlashtirish %.2f" % j.yaq)
	t.call(orta.distance_to(j._yer_nuqta(ot + Vector2(0, -120))) < 6.0, "barmoqlar ostidagi joy siljidi %.1f" % orta.distance_to(j._yer_nuqta(ot + Vector2(0, -120))))
	bos2.call(0, ot, false)
	bos2.call(1, ot, false)
	j.tanlangan = null
	var mb: Vector2 = j.tep_m
	bos2.call(0, ot + Vector2(0, 60), true)
	for i in 5: sur.call(0, ot + Vector2(i * 14, 60))
	bos2.call(0, ot, false)
	t.call(j.chizyapti or absf(j.tep_m.x - mb.x) > 1.0, "surish %s %s" % [mb, j.tep_m])
	j.tepadan(false)
	await process_frame
	t.call(j.yer.muhit.fog_enabled and not j.tepa, "jangga qaytish")
	print("Qoidalar: jism tamom")
	quit()

func _bos(n: Node, matn: String) -> bool: # matni shunday boshlanadigan tugmani bosadi
	for b: Button in n.find_children("*", "Button", true, false):
		if b.text.begins_with(matn) and not b.disabled:
			b.pressed.emit()
			return true
	print("XATO: tugma yo'q: ", matn)
	quit(1)
	return false

func _uchrashuv(H) -> void: # yo'ldagi hujum -> to'lov, qochish, jang -> dunyoga qaytish; shahar oynasi
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"dunyo_organdi": true, "oltin": 200, "otliq": 20}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	for usul: String in ["To'lov", "Otni", "Jang"]:
		A.och("dunyo")
		var j = A.joriy
		j.toxta = 0.0
		var t: Dictionary = j.todalar.filter(func(q): return q.davlat == "qaroqchi")[0]
		t.n = 60
		j.tp = t.p + Vector2(60, 0)
		var n := 0
		while not paused and n < 400:
			n += 1
			await process_frame
		if not paused: print("XATO: qaroqchi quvib yetmadi")
		var oltin: int = H.s.oltin
		var askar: int = H.jami()
		if not _bos(j.ui, usul): return
		await process_frame
		if paused: print("XATO: oyna yopilmadi")
		if usul == "To'lov" and H.s.oltin >= oltin: print("XATO: to'lov olinmadi")
		if usul == "Otni" and H.jami() >= askar: print("XATO: qochishda yo'qotish yo'q")
	var g = A.joriy
	await process_frame
	if g.get("bosqich") == null or g.param.joy != "toda" or g.dushman_jami != 60: print("XATO: jang ochilmadi")
	g._natija(false, {"yaralandi": false}, {"yoqotish": 2, "oltin": 0, "asir": 0, "ketdi": 0, "olindi": false, "qoldi": 0})
	await process_frame
	_bos(g.ui, "Yo'lda davom")
	await process_frame
	if not A.joriy.get("todalar"): print("XATO: dunyoga qaytmadi")
	var j = A.joriy
	for k: String in H.Olam.J.joy: # har joyning oynasi ochiladi va yopiladi
		j._joy_oyna(k)
		await process_frame
		_bos(j.ui.get_child(j.ui.get_child_count() - 1), "Yo'lda davom")
		await process_frame
	H.s.merge({"otliq": 400, "oltin": 100}, true)
	j._joy_oyna("sarahs")
	_bos(j.ui, "Taslim")
	if not H.meniki("sarahs"): print("XATO: taslim")
	await process_frame
	j._joy_oyna("hirot")
	_bos(j.ui, "Hukmdorga")
	if H.munosabat("kart") != -10: print("XATO: sovg'a ", H.munosabat("kart"))
	await process_frame
	await _odamlar(H, j)
	A.och("xarita")
	for k: String in H.Olam.J.joy: A.joriy._tanla(k)
	await process_frame
	print("Qoidalar: uchrashuvlar tamom")
	quit()

func _ichida(l: Array, p: Vector2, y: float) -> bool: # p birorta to'siqning ichidami (5 sm aniqlikda)
	for t in l: if t and t.itar(p, -0.05).distance_to(p) > 0.02 and t.nur(Vector3(p.x, y, p.y), Vector3(p.x, y, p.y), -0.05) < 1.0: return true
	return false

func _harakat(H) -> void: # plash fizikasi buzilmaydi va otga kirmaydi; tuyoq, tovon sirpanmaydi; zarba ketma-ket takrorlanmaydi
	H.s = H.YANGI.duplicate(true)
	var J = load("res://kod/jangchilar.gd")
	var ma = J.Mato.new(J.model("temur"))
	var mat := ShaderMaterial.new()
	seed(3)
	var p := Vector3.ZERO
	var yon := 0.0
	var tez := 0.0
	var ist := 0.0
	var faza := 0.0
	var otda := true
	var shax := 0.0
	var choz := 0.0
	var kir := 0
	var kop := 0
	var mks := 0
	var qdm := 0
	for n in 6000:
		if n % 90 == 0:
			otda = randf() < 0.7 if n % 900 == 0 else otda
			ist = [0.0, 1.5, 5.0, 12.5, 22.0].pick_random() if otda else [0.0, 1.5, 5.0].pick_random()
			if randf() < 0.1: p += Vector3(500, 20, 0) # boshqa joyga ko'chdi
		var dt: float = [0.008, 0.016, 0.033, 0.1][(n / 200) % 4] # 120 dan 10 kadrgacha
		tez = move_toward(tez, ist, 12.0 * dt) # o'yindagi eng keskin tormoz
		yon += sin(n * 0.013) * 3.0 * dt
		p += Vector3(-sin(yon) * tez, 0, -cos(yon) * tez) * dt
		faza += dt * (J.qadam(tez) if otda else J.odam(tez))
		shax = move_toward(shax, 1.0 if otda and n % 700 > 640 and n % 900 < 850 else 0.0, 3.0 * dt)
		var t0 := Time.get_ticks_usec()
		ma.yur(dt, Transform3D(Basis(Vector3.UP, yon), p + Vector3(0, absf(sin(n * 0.05)), 0)), otda, tez / (7.5 if otda else 4.4), faza, 0.0, 0.0, ["otsakra" if shax > 0.0 else "", 0.5, shax], sin(n * 0.013), mat, Vector3(1.6, 0, 1.2))
		mks += Time.get_ticks_usec() - t0
		var q: PackedVector3Array = mat.get_shader_parameter("plash")
		for i in q.size():
			if not q[i].is_finite() or q[i].distance_to(q[3]) > 1.9: print("XATO: plash uchib ketdi ", n, " ", i, " ", q[i])
			if i >= 7:
				var u: float = q[i].distance_to(q[i - 7]) / ma.boy[i]
				choz = maxf(choz, u)
				if u > 1.35: kop += 1
			if otda and i >= 7:
				var l: Vector3 = ma.oq.inverse() * (q[i] - ma.ot) + ma.asos[28]
				qdm += 1
				if l.z > 0.0 and l.z < 0.62 and Vector2(l.x / 0.36, (l.y - 1.02) / 0.575).length() < 0.93: kir += 1
	print("Qoida: plash ipi eng ko'p %.2f barobar cho'zildi, 1.35 dan ortig'i %.2f%%, ot ichida %.2f%%, bir kadr %d mks" % [choz, 100.0 * kop / 6000 / 49, 100.0 * kir / qdm, mks / 6000])
	if choz > 2.5 or kop > 6000 * 49 * 0.005 or kir > qdm * 0.01: print("XATO: plash cho'zilib ketdi yoki ot ichiga kirdi")
	for x: Array in [["ot", 1.9, "tik", "qadam"], ["ot", 5.0, "qadam", "yort"], ["ot", 9.2, "yort", "chop"], ["ot", 18.0, "chop", "yeldir"], ["qilich", 1.4, "tik", "yur"], ["qilich", 4.5, "yur", "yugur"]]:
		var m: ArrayMesh = J.model(x[0])
		var o = J.Mato.new(m) # suyaklarni shader bilan bir xil hisoblaydi
		var yp := 0.0
		var son := 0
		var uch := {}
		var a := m.surface_get_arrays(0)
		for b: int in [7, 10, 14, 18] if x[0] == "ot" else [11, 14]:
			uch[b] = []
			for i in a[Mesh.ARRAY_VERTEX].size():
				if a[Mesh.ARRAY_CUSTOM0][i * 4] == b and a[Mesh.ARRAY_CUSTOM1][i * 4] > 200 and a[Mesh.ARRAY_VERTEX][i].y < 0.05 and i % 5 == 0: uch[b].append(a[Mesh.ARRAY_VERTEX][i] - o.asos[b])
			var w := [] # har fazada tovon nuqtalari
			for f in 65:
				o.K = [o.klip.find(x[2]), o.klip.find(x[3]), 1.0, 0.0, fmod(f / 64.0, 1.0), -1, 0.0, 0.0, 0.0, false]
				var s: Array = o.suyak(b)
				w.append(uch[b].map(func(u): return s[0] * u + s[1]))
			var past: float = w.map(func(l): return l.map(func(u): return u.y).min()).min()
			for f in 64: for u in uch[b].size():
				if w[f][u].y > past + 0.008: continue
				yp += (w[f + 1][u].z - w[f][u].z) * 64.0 # yerga tekkan nuqta bir davrda tanaga nisbatan qancha orqaga ketadi
				son += 1
		var kerak: float = x[1] / (J.qadam(x[1]) if x[0] == "ot" else J.odam(x[1]))
		if son < 10 or absf(yp / maxi(1, son) / kerak - 1.0) > 0.12: print("XATO: oyoq yerda sirpanadi ", x, " ", yp / maxi(1, son), " kerak ", kerak)
	for f in DirAccess.get_files_at("res://model/odam"): # etik tagi yerga tegib turadi
		if f.get_extension() != "res" or f.get_basename() in ["ot", "zirh"]: continue
		var a: Array = load("res://model/odam/" + f).surface_get_arrays(0)
		var y := 9.0
		for i in a[Mesh.ARRAY_VERTEX].size(): if a[Mesh.ARRAY_CUSTOM0][i * 4] in [11, 14]: y = minf(y, a[Mesh.ARRAY_VERTEX][i].y)
		if absf(y) > 0.015: print("XATO: oyog'i yerda emas ", f, " ", y)
	H.s.merge({"otliq": 900, "kamonchi": 300, "oltin": 5000}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("jang", {"joy": "ilyos"})
	var j = A.joriy
	await process_frame
	j.boshla()
	var tur := {}
	var eski := -1
	for n in 60:
		j.tolim = -1.0
		j.tjon = 100.0
		j.zarba_ber()
		if j.tusl == eski: print("XATO: bir xil zarba ketma-ket")
		eski = j.tusl
		tur[eski] = 1
		for k in 8: await process_frame
		j.zarba_ber() # zarba paytida bosilgani navbatga turadi
		if not j.tnavbat: print("XATO: ikkinchi bosish yo'qoldi")
		for k in 40:
			await process_frame
			if not j.tnavbat: break
		if j.tnavbat or j.tzarba <= 0.0 or j.tusl == eski: print("XATO: navbatdagi zarba boshlanmadi")
		eski = j.tusl
		for k in 60:
			await process_frame
			if j.tzarba <= 0.0 and j.tzarba_kut <= 0.0: break
	if tur.size() < 3: print("XATO: zarba turlari ", tur.keys())
	print("Qoida: harakatlar tekshirildi")
	quit()

func _garnizon(H, t: Callable) -> void: # shahar himoyasi, uzoq qamal, sarkardaning o'z qo'shini, vorislar
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"boshlangan": true, "otliq": 5000, "oltin": 9000, "egalik": {"samarqand": "temur"}}, true)
	var pos: int = H.posbon("samarqand")
	H.s.yurish = [{"dan": "toshkent", "ga": "samarqand", "davlat": "mogul", "n": int(pos * 0.5), "kun": H.s.kun - 2}]
	H._qamal(H.s.yurish[0])
	t.call(pos >= 1500 and H.meniki("samarqand") and H.posbon("samarqand") < pos, "garnizon kuchsiz yovni o'zi qaytaradi: %d -> %d" % [pos, H.posbon("samarqand")])
	H._qamal({"dan": "toshkent", "ga": "samarqand", "davlat": "mogul", "n": 30000, "kun": H.s.kun})
	t.call(not H.meniki("samarqand"), "katta qo'shinga garnizon yetmaydi")
	H.s.egalik.samarqand = "temur"
	t.call(H.tuman_ber(0, 800) == "" and H.tuman(0) == 800 and H.s.otliq == 4200, "sarkardaga o'z qo'shini berildi")
	H._yordam("samarqand", 90000)
	t.call(H.s.buyruq.size() == 1 and H.s.buyruq[0].n == 800 and H.s.otliq == 4200, "sarkarda buyruqsiz himoyaga jo'nadi: %s" % [H.s.buyruq])
	H.qaytar(H.s.buyruq[0])
	for i in 8: H.kunlar(1)
	t.call(H.tuman(0) >= 700 and H.s.buyruq.is_empty(), "qo'shini o'zi bilan qaytdi: %d" % H.tuman(0))
	for u: String in H.QAMAL:
		H.s.merge({"otliq": 40000, "oltin": 90000}, true)
		if H.garnizon("hirot") < 200 or H.meniki("hirot"): H.s.merge({"egalik": H.s.egalik.merged({"hirot": "kart"}, true), "kuch": H.s.kuch.merged({"hirot": 1500}, true), "qamal": {}}, true) # oldingi usul uni allaqachon olgan
		H.kunlar(1) # raqib garnizoni Temur kuchiga moslashadi: avval qo'shin, keyin o'lchov
		var g: int = H.garnizon("hirot")
		var kimniki: String = H.egasi("hirot")
		H.qamal_qil("hirot", u)
		t.call(H.egasi("hirot") != kimniki or H.garnizon("hirot") < g, "qamal kuni garnizonni kamaytiradi: %s %d -> %d" % [u, g, H.garnizon("hirot")])
	H.s.otliq = 10
	var dh: String = H.qamal_qil("hirot", "och")
	t.call(H.meniki("hirot") or "yetmaydi" in dh, "oz qo'shin qamal qila olmaydi")
	t.call(H.SARKARDA.size() + H.YANGI_SARKARDA == 30, "30 sarkarda")
	H.s.kun = 61
	H.vorislar()
	t.call("Boyazid" in H.Olam.J.davlat.usmonli.hukmdor, "Boyazid taxtga o'tirdi")
	H.s.choqqi = 0
	H._zor = [-1, 1.0]
	var z0: float = H.zor()
	for k: String in H.Olam.J.joy.keys().slice(0, 50): H.s.egalik[k] = "temur"
	t.call(z0 < 1.2 and H.zor() > 2.9, "raqiblar sizga qarab kuchayadi: %.2f -> %.2f" % [z0, H.zor()])
	H.s.kun = 1
	H.vorislar()

func _itoat(H) -> void: # sarkardalar buyruqni o'zicha o'zgartirmaydi: chekin hujumga, kut quvishga aylanmaydi
	H.s = H.YANGI.duplicate(true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	for hol: String in ["chekin", "kut", "ergash", "hujum"]:
		seed(3)
		H.s = H.YANGI.duplicate(true)
		H.s.merge({"otliq": 1500, "kamonchi": 300, "oltin": 5000}, true)
		A.och("jang", {"joy": "ilyos"})
		var j = A.joriy
		await process_frame
		j.boshla()
		for n in 6 * 20: await process_frame
		j._buyruq(hol)
		var buzdi := 0
		var jami := 0
		var hujum := 0
		for n in 40 * 20:
			await process_frame
			if j.bosqich != "jang" or j.tolim >= 0.0: break
			for g in j.guruh:
				if g.tomon != 0 or g.husayn or g.tirik == 0 or g.hol == "qoch": continue
				jami += 1
				if g.hol == "hujum": hujum += 1
				if g.amr != hol: buzdi += 1
				elif hol in ["chekin", "ergash"] and g.hol == "hujum": buzdi += 1
				elif hol == "kut" and g.mar.distance_to(g.joyi) > 60.0: buzdi += 1
		print("Qoida itoat ga %s: buzilgan %.1f%%, hujumda %.0f%%" % [hol, 100.0 * buzdi / maxi(1, jami), 100.0 * hujum / maxi(1, jami)])
		if jami < 100 or buzdi > jami * 0.03 or hol == "hujum" and hujum < jami * 0.5: print("XATO: buyruqqa bo'ysunmadi: ", hol)
	quit()

func _yuz() -> void: # har yozuvning har tovushi og'iz shakliga ega, b/p/m da lab yopiladi, a da ochiladi
	var Y = load("res://kod/yuz.gd")
	Y.lab = JSON.parse_string(FileAccess.get_file_as_string("res://malumot/lab.json"))
	var yopiq := 0
	var m_soni := 0
	for n: String in Y.lab:
		var y: Array = Y.lab[n]
		for i in y[2].size():
			var g: Dictionary = Y.ovoz_lab(n, (float(y[2][i]) - 3.0) / 100.0)
			if y[1][i] == "m":
				m_soni += 1
				if g.get(Y.LAB, 0.0) > 0.9 and g.get(Y.JAG, 0.0) < 0.1: yopiq += 1
		if not Y.ovoz_lab(n, float(y[0]) / 1000.0 + 0.1).is_empty(): print("XATO: gap tugagach og'iz ochiq ", n)
	if m_soni < 50 or yopiq < m_soni * 0.95: print("XATO: b, p, m da lab yopilmadi: ", yopiq, "/", m_soni)
	if Y.tovushlar("O'g'lim, shoh!") != "wktim___xoh___": print("XATO: matndan tovush: ", Y.tovushlar("O'g'lim, shoh!"))
	print("Qoida yuz ga ", Y.lab.size(), " yozuv, lab yopilishi ", yopiq, "/", m_soni)
	quit()

func _bosh(j, n: String) -> void: # tugmani haqiqiy barmoq hodisasi bilan bosadi
	for b: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 7
		e.pressed = b
		e.position = j.hud.get_global_transform_with_canvas() * j.hud._joylar()[n][0]
		j.hud._input(e)

func _tugma(H) -> void: # har ekranda tugmalar ustma-ust tushmaydi, hammasi bosiladi, otdan tushib-minadi; otni kuchaytirish chidamlilik beradi
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 40, "kamonchi": 20, "nayzachi": 20, "oltin": 5000, "organdi": true, "dunyo_organdi": true}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var tek := func(j, nima: String) -> void:
		var eski: Vector2 = j.hud.size
		for en: float in [1280.0, 1440.0, 1600.0, 1700.0]:
			j.hud.size = Vector2(en, 720)
			var t: Dictionary = j.hud._joylar()
			for a: String in t:
				if a != "xarita" and not Rect2(0, 0, en, 720).encloses(Rect2(t[a][0] - Vector2.ONE * t[a][1], Vector2.ONE * 2.0 * t[a][1])): print("XATO: tugma ekrandan chiqib ketdi ", nima, " ", en, " ", a)
				if t[a][0].distance_to(Vector2(150, 580)) < t[a][1] + 78.0: print("XATO: tugma joystik ustida ", nima, " ", en, " ", a)
				for b: String in t: if a < b and t[a][0].distance_to(t[b][0]) < t[a][1] + t[b][1]: print("XATO: tugmalar ustma-ust ", nima, " ", en, " ", a, " ", b)
		j.hud.size = eski
	A.och("dunyo")
	var j = A.joriy
	j.toxta = 1e9
	for i in 20: await process_frame
	j.yol_ch = PackedVector2Array([j.tp + Vector2(200, 0)])
	j.yaqin = "kesh"
	tek.call(j, "dunyo otda")
	_bosh(j, "sakra")
	_bosh(j, "chop")
	_bosh(j, "chop")
	for i in 60: await process_frame
	_bosh(j, "ot")
	for i in 160: await process_frame
	if not j.piyoda or j.min_y: print("XATO: dunyoda tugma bilan otdan tushmadi")
	H.s.kuch_ot = 50.0
	tek.call(j, "dunyo piyoda")
	_bosh(j, "yem")
	_bosh(j, "olov")
	_bosh(j, "ot")
	for i in 300: await process_frame
	if j.piyoda: print("XATO: dunyoda tugma bilan otga minmadi")
	var sarf := []
	for n: int in [0, 5, 20]: # otni kuchaytirish
		load("res://kod/shaxs.gd").x().qurol["ot_kuch"] = n
		H.s.kuch_ot = 100.0
		for i in 40:
			j.tez = 17.0
			j.hud.joy = Vector2(0, -1)
			j.chop = true
			j._ot_yur(0.05, j.hud.joy)
		sarf.append(100.0 - H.s.kuch_ot)
	if not (sarf[0] > sarf[1] * 1.6 and sarf[1] > sarf[2] * 1.6): print("XATO: otni kuchaytirish chidam bermadi ", sarf)
	j.hud.joy = Vector2.ZERO
	A.och("jang", {"joy": "ilyos"})
	j = A.joriy
	await process_frame
	j.boshla()
	for i in 20: await process_frame
	tek.call(j, "jang otda")
	for n: String in j.hud.AMR:
		_bosh(j, n)
		if j.hud._amr() != n: print("XATO: buyruq o'tmadi ", n, " ", j.hud._amr())
	_bosh(j, "saf")
	j.tp = Vector2(60, 90)
	j.hud.joy = Vector2(0, -1)
	j.kyon = PI / 2
	for i in 30: await process_frame
	var v0: float = j.tv.length()
	_bosh(j, "ot") # yugurib ketayotib: ot o'zi to'xtaydi
	for i in 100: await process_frame
	j.hud.joy = Vector2.ZERO
	if not j.tpiy: print("XATO: jangda tugma bilan otdan tushmadi ", v0)
	tek.call(j, "jang piyoda")
	for n: String in ["qilich", "ogir", "kamon", "qalqon", "sakra", "avto", "avto", "ot"]:
		_bosh(j, n)
		await process_frame
	A.och("saroy")
	for i in 400:
		await process_frame
		if A.joriy != j and A.joriy.get("hud"): break
	j = A.joriy
	for i in 5: await process_frame
	j.yaqin_ish = ["a", 0, "b"]
	tek.call(j, "saroy")
	print("Qoida tugma ga sarf %.1f / %.1f / %.1f, jang tezligi %.1f" % [sarf[0], sarf[1], sarf[2], v0])
	quit()

func _piyoda(H) -> void: # nayzachi otliqni to'xtatadi, qalqonchi o'qni to'sadi, saf himoyasi, Temur tushadi, uradi, chap beradi, minadi
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 40, "kamonchi": 0, "nayzachi": 30, "qalqonchi": 30, "oltin": 5000, "organdi": true}, true)
	A.och("jang", {"joy": "ilyos"})
	var j = A.joriy
	await process_frame
	j.boshla()
	for n in 10: await process_frame
	var g := {}
	var yov = null
	for q in j.guruh:
		if q.xil: g[q.xil] = q
		elif q.tomon == 1 and q.tur == "otliq": yov = q
	if g.size() != 2 or g.nayzachi.tirik < 3: print("XATO: piyodalar maydonga chiqmadi ", g.keys())
	var a = yov.a[1]
	var b = g.nayzachi.a[0]
	b.yon = 0.0 # nayza -y tomonga
	a.p = b.p + Vector2(0, -2.0)
	a.v = Vector2(0, 8.0)
	var j0: float = a.jon
	j._toqnash(a, b)
	if a.jon > j0 - 20.0 or a.v.y > 0.0 or b.yiq > 0.0: print("XATO: nayza otliqni to'xtatmadi ", a.jon, a.v)
	var q0: Vector2 = g.qalqonchi.mar
	if j._panoh(q0, q0 + Vector2(0, -40), 0) > 0.3 or j._panoh(q0 + Vector2(0, 12), q0 + Vector2(0, -40), 0) > 0.5 or j._panoh(q0 + Vector2(0, -30), q0 + Vector2(0, -70), 0) < 1.0: print("XATO: qalqon o'qdan to'smadi")
	j.saf_qoy()
	var hal: float = j._orin(g.nayzachi, 0, 30).length()
	if g.nayzachi.saf != 1 or absf(hal - j._orin(g.nayzachi, 11, 30).length()) > 0.01: print("XATO: halqa saf")
	j.tp = Vector2(60, 90)
	j.tv = Vector2.ZERO
	j.ot_tugma()
	for n in 40: await process_frame
	if not j.tpiy or j.tmin_y or j.tp.distance_to(j.ot[0]) > 1.5: print("XATO: Temur otdan tushmadi")
	j.hud.joy = Vector2(0, -1)
	var p0: Vector2 = j.tp
	for n in 40: await process_frame
	var y: float = j.tp.distance_to(p0)
	if y < 6.0 or y > 13.0: print("XATO: piyoda yurishi ", y)
	j.hud.joy = Vector2.ZERO
	for n in 10: await process_frame
	a.olim = -1.0
	a.jon = 60.0
	a.yiq = 0.0
	a.havo = false
	a.h = 0.0
	a.p = j.tp + Vector2(-sin(j.tyon), -cos(j.tyon)) * 2.0
	j.tzarba_kut = 0.0
	j.zarba_ber(true)
	for n in 30: await process_frame
	if a.olim < 0.0 and a.jon >= 60.0: print("XATO: og'ir zarba tegmadi")
	j.tchap = -1.0
	j._sakra()
	var tj: float = j.tjon
	j._temur_zarar(50.0, j.tp + Vector2(1, 0))
	if j.tjon != tj: print("XATO: chap bergan Temurga zarba tegdi")
	j.ot_tugma()
	for n in 200:
		await process_frame
		if not j.ot_kel: break
	j.ot_tugma()
	for n in 60: await process_frame
	if j.tpiy: print("XATO: Temur otga minmadi ", j.tp.distance_to(j.ot[0]))
	j.tamom(true)
	if H.s.nayzachi < 20 or H.s.nayzachi > 30: print("XATO: jangdan keyin nayzachilar soni ", H.s.nayzachi)
	print("Qoida piyoda ga yurdi %.1f m, nayza zarari %.0f" % [y, j0 - a.jon])
	quit()

func _sarkarda(H) -> void: # yaratish, saqlash va jang: Temur yiqilganda sarkardalar qo'shinni ushlab turadi
	H.s = H.YANGI.duplicate(true)
	H.s.oltin = 130
	if H.sarkarda_yarat("  ") == "" or H.sarkarda_yarat("Amir Botir") != "" or H.s.oltin != 90: print("XATO: sarkarda yaratish")
	if H.sarkarda_yarat("Amir Botir") == "" or H.sarkarda_yarat("Amir Rustam") == "": print("XATO: bir xil ism yoki oltinsiz yaratildi")
	H.tajriba(100, 0.5)
	H.s = JSON.parse_string(JSON.stringify(H.s)) # saqlangan o'yin sonlarni kasr qilib qaytaradi
	if H.sarkarda_lar() != [100] or H.sarkarda_nomi(100) != "Amir Botir" or absf(H.mahorat(100) - 3.5) > 0.01: print("XATO: sarkarda saqlanmadi ", H.sarkarda_lar())
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var natija := []
	for bor in 2:
		var ruh := 0.0
		var qoch := 0
		var kim := 0
		for urug in 3:
			seed(urug + 5)
			H.s = H.YANGI.duplicate(true)
			H.s.merge({"otliq": 900, "kamonchi": 300, "oltin": 5000}, true)
			if bor: for x in ["Amir Botir", "Amir Rustam", "Amir Tog'ay", "Amir Bahrom"]: H.sarkarda_yarat(x)
			else: H.s.buyruq = [{"kim": 0, "ga": "hirot", "n": 1, "bosh": 1, "kun": 1, "hol": "himoya", "usul": "qurshov"}] # yagona tarixiy amir yurishda
			A.och("jang", {"joy": "ilyos"})
			var j = A.joriy
			await process_frame
			j.boshla()
			for n in 60 * 20:
				if j.guruh.any(func(g): return g.tomon == 0 and g.hol == "hujum"): break
				await process_frame
			j.tjon = 1.0
			j.qalqon = false
			j._temur_zarar(50.0, j.tp + Vector2(0, 5))
			if j.tolim < 0.0: print("XATO: Temur yiqilmadi")
			for n in 12 * 20: await process_frame
			var b: Array = j.guruh.filter(func(g): return g.tomon == 0 and g.tirik > 0)
			for g in b:
				ruh += g.ruh / b.size() / 3.0
				if g.hol == "qoch": qoch += 1
			kim += j.guruh.filter(func(g): return g.a[0].kim >= 0).size()
			if bor and j.tolim >= 1.0 and j._boshliq(j.kuzat) and j.kuzat.distance_to(j._boshliq(j.kuzat).p) > 30.0: print("XATO: kamera sarkardaga o'tmadi")
		natija.append([ruh, qoch, kim])
		print("Sarkarda ga %s: Temur yiqilgach 12 s da o'rtacha ruh %.0f, qochgan guruh %d, sarkardali guruh %d" % ["bor" if bor else "yo'q", ruh, qoch, kim])
	if natija[0][2] != 0 or natija[1][2] < 12: print("XATO: jangda sarkardalar soni")
	if natija[1][0] < natija[0][0] + 10.0 or natija[1][1] > natija[0][1]: print("XATO: sarkardalar qo'shinni ushlamadi")
	quit()

func _maslahat(H) -> void: # vazirlar gapi holatdan chiqadi, takrorlanmaydi; bo'shatish va jasorat
	var M = load("res://kod/maslahat.gd")
	var tek := func(b: bool, m: String) -> void: if not b: print("XATO: ", m)
	var qur := func(x: Dictionary) -> void:
		H.s = H.YANGI.duplicate(true)
		H.s.merge({"boshlangan": true, "otliq": 600, "kamonchi": 100, "oltin": 3000, "kun": 20, "egalik": {"samarqand": "temur"}}, true)
		H.s.merge(x, true)
	var bor := func(k: String) -> bool: return M.mavzular().any(func(t): return t.k.begins_with(k))
	qur.call({"oltin": 0, "otliq": 1500})
	tek.call(bor.call("maosh") and not bor.call("yolla"), "xazina bo'sh: maosh haqida aytilmadi")
	qur.call({})
	tek.call(bor.call("yolla") and not bor.call("maosh") and not bor.call("hujum") and not bor.call("elchi"), "boy xazina: yollash aytilmadi")
	H.s.yurish = [{"dan": "hirot", "ga": "samarqand", "davlat": "kart", "n": 3000, "kun": 19}]
	var t: Dictionary = M.mavzular()[0]
	tek.call(t.k.begins_with("hujum") and t.m.contains("3000"), "hujum birinchi aytilmadi: " + t.m)
	H.s.yurish = []
	H.s.elchi = [{"davlat": "kart", "tur": "tahdid", "kun": 19, "joy": "hirot"}]
	t = M.mavzular()[0]
	tek.call(t.k.begins_with("elchi"), "elchi aytilmadi: " + t.k)
	var olt: int = H.s.oltin
	tek.call(t.ish[0][1].call() == "" and H.s.elchi.is_empty(), "vazir orqali elchiga javob ishlamadi")
	# bir gap ketma-ket qaytmaydi; keyin aytilsa, nima o'zgarganini qo'shadi
	qur.call({})
	var a: Dictionary = M.mavzular()[0]
	M.ayt(a)
	tek.call(M.mavzular()[0].k != a.k, "bir maslahat ketma-ket qaytdi")
	H.s.kun += 1
	H.s.oltin += 5000
	for x: Dictionary in M.mavzular(): if x.k == a.k: tek.call(M.ayt(x).contains("Kecha ham"), "oldin aytgani eslanmadi")
	H.s = JSON.parse_string(JSON.stringify(H.s))
	tek.call(M.mavzular().size() > 2, "saqlashdan keyin maslahat yo'q")
	for i in 60: # har qanday holatda qulamaydi va raqamlar to'g'ri
		seed(i)
		qur.call({"oltin": randi() % 9000, "otliq": randi() % 3000, "kamonchi": randi() % 900, "soliq": i % 2 == 0, "egalik": {"samarqand": "temur", "buxoro": "temur"} if i % 3 else {}})
		for k in randi() % 12: H.kunlar(1)
		for x: Dictionary in M.mavzular():
			M.ayt(x)
			M.xavfi(x)
			for k: String in M.VAZIR: M.boshqa_fikr(k, x)
			tek.call(not (x.m + x.nega).contains("%"), "gapda bo'sh joy qoldi: " + x.m)
			tek.call(x.m.length() < 260, "gap uzun: " + x.m)
		for k: String in ["soqchi", "xizmatkor", "usta"]: M.xalq_gapi(k)
		M.olim_gapi()
	# bo'shatish: boshqalarning buyrug'i o'z egasida qoladi
	qur.call({"oltin": 9000, "otliq": 900})
	for x: String in ["Amir A", "Amir B", "Amir D"]: H.sarkarda_yarat(x)
	var ga: String = H.nishonlar()[0]
	tek.call(H.yubor(102, ga, 100) == "" and H.boshat(102) != "", "yurishdagi sarkarda bo'shatildi")
	tek.call(H.boshat(100) == "" and H.sarkarda_nomi(int(H.s.buyruq[0].kim)) == "Amir D" and H.sarkarda_nomi(100) == "Amir B", "bo'shatishdan keyin raqamlar siljidi")
	tek.call(H.boshat(0) == "" and not 0 in H.sarkarda_lar(), "tarixiy amir bo'shatilmadi")
	H.chaqir(0)
	tek.call(0 in H.sarkarda_lar() and H.boshat(77) != "", "qayta chaqirish")
	# jasorat: bir jangda nomzod bo'lib qolmaydi, bir necha jangda asta ko'tariladi
	qur.call({"oltin": 9000})
	var unvon := []
	for i in 8:
		var x = H.s.jasur[0] if H.s.jasur else {}
		H.jasorat("Samarqand", [{"x": x, "tur": "otliq", "ball": 17.0, "yiqitgan": 5, "ish": ["besh dushmanni yiqitdi"], "halok": false}])
		unvon.append(H.unvon(H.s.jasur[0]))
		if H.nomzodmi(H.s.jasur[0]): break
	tek.call(unvon.size() >= 3 and unvon.size() < 8 and H.s.jasur.size() == 1, "nomzodlik tezligi: %s" % [unvon])
	var nom: String = H.s.jasur[0].ism
	tek.call(H.s.daftar[nom].jang == unvon.size() and H.s.daftar[nom].yiq == 5 * unvon.size() and H.s.daftar[nom].l.size() == unvon.size() and H.daftar(nom).contains("bir jangda eng ko'pi 5"), "jang daftari: " + H.daftar(nom))
	var son: int = H.sarkarda_lar().size()
	tek.call(H.s.jasur[0].ish.size() > 0 and H.tayinla(H.s.jasur[0]) == "" and H.s.jasur.is_empty() and H.sarkarda_lar().size() == son + 1 and H.sarkarda_nomi(100).contains(nom), "nomzod tayinlanmadi")
	tek.call(H.s.daftar.has(H.sarkarda_nomi(100)) and not H.s.daftar.has(nom), "tayinlanganda jang daftari yo'qoldi")
	print("Qoidalar: maslahat tamom, nomzodlik yo'li %s" % [unvon])
	quit()

func _uy(H) -> void: # olingan shaharda har xil uylarga kiradi, hamma bilan gaplashadi, eshikdan chiqib o'sha dunyoga qaytadi; bozorda savdo
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.Olam.yer_yukla()
	var c: Vector2 = H.Olam.joy("samarqand")
	H.s.merge({"boshlangan": true, "dunyo_organdi": true, "otliq": 60, "oltin": 900, "kun": 20, "soat": 10.0, "joyim": [c.x + 6.0, c.y + 118.0]}, true)
	A.och("dunyo")
	var d = A.joriy
	await process_frame
	for i in 25: await process_frame
	var rl: Array = d.mah.joylar.samarqand.uy.filter(func(h): return h[4] == "bozor")
	if rl.size() < 4: print("XATO: Samarqand bozorida rasta kam ", rl.size())
	d.tp = rl[0][1] + Vector2(0, 3).rotated(-rl[0][2])
	d._yaqin_uylar()
	if not d.yaqin_rasta or d.rastalar.size() < 3: print("XATO: rasta oldida savdo tugmasi yo'q")
	if d.yaqin_uy: print("XATO: olinmagan shaharda uyga kirsa bo'ladi")
	H.s.egalik.samarqand = "temur"
	var Oila = d.Oila
	var turlar := {}
	var gaplar := 0
	for i in d.mah.joylar.samarqand.uy.size():
		var h: Array = d.mah.joylar.samarqand.uy[i]
		if h[4] == "bozor": continue
		var u: Dictionary = Oila.tuz("samarqand", i, h[4])
		if str(u) != str(Oila.tuz("samarqand", i, h[4])): print("XATO: oila har safar boshqa")
		if turlar.has(u.kasb): continue
		turlar[u.kasb] = 1
		if turlar.size() == 2: u.tur = 3 # o'tov ham sinaladi
		d.tp = h[1]
		d.piyoda = true
		d._yaqin_uylar()
		if not d.yaqin_uy or d.yaqin_uy[1] != i: print("XATO: uy topilmadi ", u.nom)
		if turlar.size() <= 3: # eshikkacha o'zi yuradi, eshik ochiladi, keyin ichkarida
			d.otp = h[1] + Vector2(60, 60)
			d.tp = h[1] + Vector2(0.6, 9.4).rotated(-h[2])
			d.yaqin_uy = [d.yaqin_uy[0], i, h[4], u, d.yaqin_uy[4]]
			d._uyga()
			var es: Vector2 = d.yaqin_uy[4].p if d.yaqin_uy else d.kir.e.p if d.kir else Vector2.INF
			var kd := 0
			while A.joriy == d and kd < 500:
				var e0: Vector2 = d.tp
				await process_frame
				if A.joriy == d and d.tp.distance_to(e0) > 0.6: print("XATO: eshik oldida sakrab ketdi ", d.tp.distance_to(e0))
				kd += 1
			if A.joriy == d or d.tp.distance_to(es) > 1.3: print("XATO: eshikdan kirolmadi ", h[4], " ", d.tp.distance_to(es))
		else: d.och("uy", {"uy": u})
		var j = A.joriy
		await process_frame
		if j == d or not j.tayyor or d.is_inside_tree(): print("XATO: uyga kirilmadi")
		for q in 200: # odamlar yuradi, hech kim devor ichida emas
			j._process(0.1)
			for o: Dictionary in j.odam: if o.v > 0.3 and o.get("tiq", 0.0) < 0.5 and j.tos.itar(o.p, 0.2).distance_to(o.p) > 0.05: print("XATO: uyda odam to'siq ichida ", o.nom, o.p)
		for r: Rect2 in j.bino.xonalar(): if not j._ochiqmi(j.tp, r.get_center()) and j.yol(j.tp, r.get_center()).size() < 2: print("XATO: xonaga yo'l yo'q ", u.nom)
		for o: Dictionary in j.odam.duplicate():
			j._suhbat(o)
			for x: Array in j._tugma(o).slice(0, 2):
				x[1].call()
				gaplar += 1
			j._suhbat_tugat()
		j.tp = j.bino.eshigi() - Vector2(0, 0.7)
		j.yaqin = {}
		j._yaqinlar()
		if not j.yaqin_ish: print("XATO: eshikda chiqish tugmasi yo'q ", u.nom)
		else: j.bajar()
		for q in 400: if A.joriy == j: await process_frame
		if turlar.size() <= 3:
			for q in 90: await process_frame
			if d.kir or d.parda.color.a > 0.05: print("XATO: uydan chiqish tugamadi")
		if A.joriy != d or not d.is_inside_tree() or not d.kam.current: print("XATO: uydan chiqib dunyoga qaytmadi")
	if turlar.size() < 6: print("XATO: uylar bir xil ", turlar)
	var B = d.Bozor
	for k: String in H.Olam.J.joy: for m: String in B.MOL:
		H.s.oltin = 1000
		B.ol(k, m, 10)
		B.sot(k, m)
		if H.s.oltin >= 1000 or H.s.oltin < 0: print("XATO: shu joyda olib sotib foyda ", k, m, H.s.oltin)
	var foyda := []
	for m: String in B.MOL: foyda.append(B.sotish(B.qayerda("samarqand", m), m) - B.narx("samarqand", m))
	if foyda.max() <= 0: print("XATO: savdodan foyda yo'q ", foyda)
	for t in 4: B.oyna(d, "samarqand", t)
	print("Qoidalar: uy tamom, %d xil uy, %d gap, foyda %s" % [turlar.size(), gaplar, foyda])
	quit()

func _saroy(H) -> void: # Temur hamma xonaga yurib kiradi, hamma bilan gaplashadi, xona ishlari ochiladi
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.Olam.yukla()
	H.s.merge({"boshlangan": true, "otliq": 600, "kamonchi": 200, "oltin": 5000, "kun": 30, "egalik": {"samarqand": "temur"}, "elchi": [{"davlat": "kart", "tur": "tahdid", "kun": 29, "joy": "hirot"}]}, true)
	H.s.jasur = [{"ism": "Sherzod", "yurt": "Kesh", "tur": "otliq", "ball": 70.0, "jang": 4, "yiqitgan": 21, "ish": [[20, "Samarqand", "sarkardani yiqitdi"]]}]
	A.och("saroy")
	var j = A.joriy
	await process_frame
	var n := 0
	var bir := func() -> void: j._process(0.1) # tezroq: kadr kutilmaydi
	for q: Array in j.ISH: # taxtdan boshlab hamma ish joyiga oyoqda boradi
		var y: PackedVector2Array = j.yol(j.tp, q[1])
		var kut := 0
		for i in y.size():
			while j.tp.distance_to(y[i]) > (0.5 if i < y.size() - 1 else q[4] * 0.9) and kut < 3000:
				var m: Vector2 = y[i] - j.tp
				j.kyon = atan2(-m.x, -m.y)
				j.hud.joy = Vector2(0, -1)
				bir.call()
				kut += 1
				if j.tos.itar(j.tp, 0.2).distance_to(j.tp) > 0.02: print("XATO: Temur devor ichida ", j.tp)
		j.hud.joy = Vector2.ZERO
		for i in 20: bir.call()
		if j.xona != q[0]: print("XATO: %s ga kirilmadi, turgan joyi %s %s" % [q[0], j.xona, j.tp])
		else: n += 1
		if q[1].distance_to(j.tp) > q[4]: print("XATO: ish joyiga yetilmadi ", q[2])
		j.yaqin = {}
		j.yaqin_ish = q
		if q[3] in ["xarita", "uxla", "dam", "chiq"]: continue
		var oldin: int = j.ui.get_child_count()
		if q[3] == "ziyofat":
			j.bajar()
			if not H.ziyofatda(): print("XATO: ziyofat berilmadi")
			continue
		j.bajar()
		if j.ui.get_child_count() <= oldin: print("XATO: oyna ochilmadi ", q[2])
		if q[3] == "taxt":
			_bos(j.ui, "Vazirlarni chorlash")
			for i in 300: bir.call()
			for o in j.odam: if o.kalit in ["moliya", "lashkar", "tashqi"] and o.p.y > -30.0: print("XATO: vazir kelmadi ", o.nom, o.p)
		else: _bos(j.ui, "Yopish" if q[3] != "yolla" else "Tayyor")
		await process_frame
	var gaplar := 0
	for o: Dictionary in j.odam.duplicate():
		if not o in j.odam: continue
		j.tp = o.p + Vector2(1.0, 0.0)
		j._suhbat(o)
		for i in 5: # turli savollar beriladi
			await process_frame
			if not j.suhbat or not is_instance_valid(j.sp): break
			var tg: Array = j.sp.find_children("*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion())
			if tg.is_empty(): print("XATO: suhbatda javob yo'q ", o.nom)
			else: tg[i % tg.size()].pressed.emit()
			gaplar += 1
		for c in j.ui.get_children(): if c is ColorRect and c != j.parda: c.queue_free()
		j._suhbat_tugat()
		await process_frame
	var bosh := {}
	for o: Dictionary in j.odam: bosh[o.kalit] = o.p
	var yurgan := {}
	for i in 900: # odamlar o'zi yuradi, devordan o'tmaydi
		bir.call()
		for o: Dictionary in j.odam:
			if bosh.has(o.kalit) and o.p.distance_to(bosh[o.kalit]) > 3.0: yurgan[o.kalit] = true
			if i % 40 == 0 and o.v > 0.1 and o.get("tiq", 0.0) < 0.5 and j.tos.itar(o.p, 0.15).distance_to(o.p) > 0.05: print("XATO: odam devorda ", o.nom, o.p)
	if yurgan.size() < 4: print("XATO: saroyda odamlar yurmayapti: ", yurgan.keys())
	H.s.elchi = []
	j._odamlar()
	if j.odam.any(func(o): return o.kim == "elchi"): print("XATO: ketgan elchi saroyda")
	print("Qoidalar: saroy tamom, xonalar %d/%d, suhbat qadami %d, o'zi yurganlar %d/%d" % [n, j.ISH.size(), gaplar, yurgan.size(), j.odam.size()])
	quit()

func _hamroh(H) -> void: # hamrohlar Temurni takrorlamasin: har birining yurishi, to'xtashi va qadami boshqacha; ko'pi kamerada; dunyoda rasm-askar yo'q
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 400, "dunyo_organdi": true, "grafika": 1}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy("samarqand") + Vector2(900, 700)
	H.s.joyim = [c.x, c.y]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.toxta = 1e9
	j.todalar.clear()
	for f in 100: await process_frame
	var n: int = j.hamroh.size()
	var bosh := []
	var tur := []
	bosh.resize(n)
	tur.resize(n)
	var kor := 0
	var bir := 0
	var juft := 0
	for f in 500: # 14 s yo'l, keyin to'xtash
		H.s.kuch_ot = 100.0
		j.hud.joy = Vector2(0, -1) if f < 280 else Vector2.ZERO
		await process_frame
		var kf := Vector2(-sin(j.kam.rotation.y), -cos(j.kam.rotation.y))
		for i in n:
			var h: Array = j.hamroh[i]
			if bosh[i] == null and h[1].length() > 1.5: bosh[i] = f
			if f >= 280 and tur[i] == null and h[1].length() < 0.3: tur[i] = f
			if f > 140 and f < 280:
				var u: Vector2 = h[0] - Vector2(j.kam.position.x, j.kam.position.z)
				if u.length() > 3.4 and absf(u.angle_to(kf)) < 0.75: kor += 1
				juft += 1 # Temur bilan bir vaqtda, bir xil tezlikda va bir xil qadamdami
				if absf(h[1].length() - j.tv.length()) < 0.1 and absf(fposmod(h[3] - j.tfaza + 0.5, 1.0) - 0.5) < 0.05: bir += 1
	var bx := bosh.filter(func(x): return x != null)
	var tx := tur.filter(func(x): return x != null)
	bx.sort()
	tx.sort()
	var olis := 0.0
	for h in j.hamroh: olis = maxf(olis, h[0].distance_to(j.tp))
	print("Hamroh ga %d: qo'zg'alish %.1f-%.1f s, to'xtash %.1f-%.1f s, kamerada o'rtacha %.1f, Temurni takrorlash %.1f%%, eng olisi %.0f m" % [n, bx[0] / 20.0, bx[-1] / 20.0, (tx[0] - 280) / 20.0 if tx else -1.0, (tx[-1] - 280) / 20.0 if tx else -1.0, kor / 139.0, 100.0 * bir / juft, olis])
	if bx.size() < n or tx.size() < n: print("XATO: %d hamroh qo'zg'almadi, %d tasi to'xtamadi" % [n - bx.size(), n - tx.size()])
	for i in n: if tur[i] == null: print("   ga to'xtamagan %d: tezligi %.1f, joyidan %.1f m, Temurdan %.1f m" % [i, j.hamroh[i][1].length(), (j._saf(i, j.hamroh[i][8]) + j.tp).distance_to(j.hamroh[i][0]), j.hamroh[i][0].distance_to(j.tp)])
	if n != 5: print("XATO: safarda 5 otliq emas, ", n)
	if bx[-1] - bx[0] < 6 or (tx and tx[-1] - tx[0] < 8): print("XATO: hamrohlar baravar harakatlanyapti")
	if kor / 139.0 < 2.0: print("XATO: kamerada kam otliq")
	if bir > juft * 0.03: print("XATO: hamrohlar Temurning harakatini takrorlayapti")
	if olis > 60.0: print("XATO: hamroh ortda qoldi")
	for m in j.find_children("*", "MultiMeshInstance3D", true, false): if m.material_override is ShaderMaterial and m.material_override.shader and m.material_override.shader.resource_path.ends_with("lashkar.gdshader"): print("XATO: dunyoda rasm-askar bor")
	quit()

func _darvoza(H, joy: String) -> void: # o'z shahrining darvozasidan maydongacha kiriladi va qaytib chiqiladi, dushmannikidan kirib bo'lmaydi; ichida odamlar yuradi
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20, "dunyo_organdi": true, "soat": 10.0, "kun": 95}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var yov := ""
	for k: String in W.Olam.J.joy: if yov == "" and H.dushmanmi(W.Olam.J.joy[k].davlat): yov = W.Olam.J.joy[k].davlat
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var c: Vector2 = W.Olam.joy(joy)
	var a: float = W.darvoza(joy)
	var tur: String = W.qolip(joy)
	for meniki in [false, true]:
		H.s.egalik[joy] = "temur" if meniki else yov
		var bosh := c + Vector2(0, W.DEVOR[tur] + 30.0).rotated(-a)
		H.s.joyim = [bosh.x, bosh.y]
		A.och("dunyo")
		var j = A.joriy
		await process_frame
		j.toxta = 1e9
		j.todalar.clear()
		j.kyon = a
		j.tyon = a
		for i in j.hamroh.size(): j.hamroh[i][0] = j.tp + j._saf(i)
		var eng := 1e9
		var orqaga := false
		for f in (1500 if meniki else 700):
			j.chop = not meniki # yopiq darvozaga yeldirib keladi
			H.s.kuch_ot = 100.0
			var masofa: float = j.tp.distance_to(c)
			eng = minf(eng, masofa)
			if masofa < 14.0: orqaga = true
			var m: Vector2 = c + Vector2(0, W.ESHIK[tur][0] + (6.0 if j.tp.distance_to(c) < W.ESHIK[tur][0] else 60.0)).rotated(-a) if orqaga else c
			j.kyon = atan2(j.tp.x - m.x, j.tp.y - m.y)
			if orqaga and masofa > W.DEVOR[tur] + 12.0: break
			j.hud.joy = Vector2(0, -1)
			await process_frame
			if _ichida([j.tos], j.tp, W.Olam.bal(j.tp.x, j.tp.y) + 0.5): print("XATO: Temur to'siq ichida ", joy)
		print("Darvoza ga ", joy, " ", tur, " meniki ", meniki, ": markazga ", snappedf(eng, 0.1), " m, oxirida ", snappedf(j.tp.distance_to(c), 0.1))
		if meniki and (eng > 15.0 or j.tp.distance_to(c) < W.DEVOR[tur]): print("XATO: o'z shahriga kirib chiqolmadi ", joy)
		if not meniki and eng < W.ESHIK[tur][0]: print("XATO: yopiq darvozadan o'tdi ", joy)
		if not meniki: continue
		j.tp = c + Vector2(0, 16).rotated(-a)
		j.hud.joy = Vector2.ZERO
		j.tv = Vector2.ZERO
		for f in 700: await process_frame
		var tashda: int = j.hamroh.filter(func(h): return h[0].distance_to(c) > W.ESHIK[tur][0] + 3.0).size()
		print("   hamroh ga tashqarida ", tashda, " / ", j.hamroh.size())
		if tashda: print("XATO: hamrohlar darvozadan kirolmadi ", joy, " ", j.hamroh.map(func(h): return (h[0] - c).rotated(a)))
		var x: Dictionary = j.aho.joylar.get(joy, {})
		var od: Array = x.get("od", []).filter(func(o): return o.ish == "ichki")
		var eski := od.map(func(o): return o.p)
		var ustida := 0
		for f in 500:
			await process_frame
			if f % 25 == 0: for o in od: if not o.uyda and not o.has("sot") and _ichida([j.tos], o.p, W.Olam.bal(o.p.x, o.p.y) + 0.5): ustida += 1
		var yurdi := 0
		for i in od.size(): if od[i].p.distance_to(eski[i]) > 0.5: yurdi += 1
		print("   ichki odam ga ", od.size(), ", yurgani ", yurdi, ", to'siq ichida ", ustida, " / ", od.size() * 20)
		if od.size() < 8 or yurdi < 4: print("XATO: qal'a ichi jonsiz ", joy)
		if ustida > od.size(): print("XATO: odamlar devor ichidan yuryapti ", joy)
	quit()

func _tosiq(H, joy: String) -> void: # har tomondan shaharga ot choptirib: Temur, hamrohlar va kamera devor, uy, daraxt ichiga kirmasin
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20, "dunyo_organdi": true}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy(joy)
	H.s.joyim = [c.x + 100.0, c.y]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.toxta = 1e9
	j.todalar.clear()
	var t0: Array = W.TOS[W.qolip(joy)][0] # sinovning o'zi ishlayaptimi: to'siq markazi "ichida" chiqishi shart
	if not _ichida([j.tos], c + Vector2(t0[0], t0[1]).rotated(-W.darvoza(joy)), W.Olam.bal(c.x, c.y) + 0.5): print("XATO: to'siqlar yuklanmadi")
	var xato := {"temur": 0, "hamroh": 0, "kamera": 0, "ustma-ust": 0}
	var n := 0
	for k in 12:
		var a := k * TAU / 12.0 + 0.13
		j.piyoda = k % 4 == 3
		j.tp = c + Vector2(sin(a), cos(a)) * (30.0 if j.piyoda and W.DEVOR[W.qolip(joy)] <= 0.0 else 95.0)
		j.otp = j.tp + Vector2(3, 0)
		j.otyon = a
		j.tyon = a
		j.kyon = a
		j.tez = 0.0
		j.tv = Vector2.ZERO
		for i in j.hamroh.size(): j.hamroh[i][0] = j.tp + j._saf(i)
		for f in 150:
			j.chop = true
			H.s.kuch_ot = 100.0
			j.hud.joy = Vector2(0, -1) if f < 90 else Vector2(1, 0) # taqaladi, keyin yon tomonga buriladi
			await process_frame
			if f < 12: continue
			n += 1
			var l := [j.tos, j.kat_t.get(Vector2i((j.tp / 64.0).floor()))]
			var y: float = W.Olam.bal(j.tp.x, j.tp.y) + 0.5
			var o := Vector2(-sin(j.tyon), -cos(j.tyon))
			for s in ([1.0, 0.0, -0.9] if not j.piyoda else [0.0]): if _ichida(l, j.tp + o * s, y): xato.temur += 1
			if _ichida([j.tos], Vector2(j.kam.position.x, j.kam.position.z), j.kam.position.y): xato.kamera += 1
			for h in j.hamroh:
				if _ichida([j.tos], h[0], y): xato.hamroh += 1
				if h[0].distance_to(j.tp) < 0.8: xato["ustma-ust"] += 1
	# karvon yo'lni to'sib tursa, o'zi yurayotgan ot aylanib o'tadi
	j.piyoda = false
	j.hud.joy = Vector2.ZERO
	j.odamlar.clear()
	for i in 400: # shahar devori ichida emas, ochiq yo'lda
		if j.odamlar.is_empty(): j._odam_qosh(100.0, 500.0)
		if j.odamlar.size() and j.shaharlar.keys().any(func(k): return (j.qishloqlar[k][0] if j.qishloqlar.has(k) else W.Olam.joy(k)).distance_to(j.odamlar[0].p) < 130.0): j.odamlar.clear()
		if j.odamlar.size(): # boshlash va yetib borish joyi quruq va ochiq bo'lsin
			var q: Dictionary = j.odamlar[0]
			var y := Vector2(-sin(q.yon), -cos(q.yon))
			for p: Vector2 in [q.p - y * 40.0, q.p + y * 48.0]: if W.Olam.tur(p.x, p.y).x > 0.5 or W.Olam.qiya(p).length() >= j.TIK or j._ichkari(p): j.odamlar.clear()
	var o: Dictionary = j.odamlar[0]
	o.merge({"tur": "karvon", "son": 4, "hol": "kut", "oy": 1e9, "v": Vector2.ZERO}, true)
	j.odamlar = [o]
	j.tp = o.p + Vector2(-sin(o.yon), -cos(o.yon)) * -40.0
	j.tez = 0.0
	j.aylanma.clear()
	j.yol_ch = PackedVector2Array([o.p + (o.p - j.tp) * 1.2])
	var m: Vector2 = j.yol_ch[0]
	j.avto = true
	var f := 0
	while f < 600 and j.tp.distance_to(m) > 17.0:
		f += 1
		o.hol = "salom"
		await process_frame
	if f >= 600: print("XATO: karvondan o'ta olmadi ", j.tp, m)
	print("   to'siq ga ", joy, " ", n, " kadr, ichiga kirgan: ", xato)
	for k in xato: if xato[k] > n * 0.01: print("XATO: ", k, " ichiga kiryapti")
	quit()

func _motor(H) -> void: # dunyo motori: mintaqalar, orqa ip, hisob masofasi. Natija eski usuldagidan farq qilmasligi kerak
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20, "dunyo_organdi": true, "soat": 9.0, "kun": 95}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy("samarqand")
	H.s.joyim = [c.x + 100.0, c.y + 100.0]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.set_process(false)
	j.toxta = 1e9
	var mt = j.mah.motor
	mt.kut()
	mt.navbat.clear()
	var x := func(ok: bool, nima: String) -> void: if not ok: print("XATO: motor, ", nima)
	seed(5)
	# 1) mintaqa indeksi butun ro'yxatni aylanish bilan bir xil
	x.call(mt.nomlar.size() == W.Olam.J.joy.size() + j.qishloqlar.size(), "indeksda %d joy" % mt.nomlar.size())
	for i in 400:
		var p: Vector2 = mt.joyi[randi() % mt.joyi.size()] + Vector2(randf_range(-2000, 2000), randf_range(-2000, 2000))
		var r := randf_range(50.0, 4200.0)
		var q := []
		for n in mt.nomlar.size(): if mt.joyi[n].distance_squared_to(p) <= r * r: q.append(mt.nomlar[n])
		x.call(Array(mt.atrof(p, r)) == q, "atrof %s %d" % [p.round(), r])
	# 2) joylar va daraxt kataklari orqa ipda ham, asosiy ipda ham, qayta qurilganda ham bir xil
	var surat := func(m: Dictionary) -> int: return hash([m.uy, m.by, m.ich, m.kat, m.ib, m.din])
	for k: String in ["samarqand", "kesh", "xonbaliq", "moskva", "qaroqchi", "q3_1", "q40_0"]:
		if not j.mah.joylar.has(k): continue
		var m: Dictionary = j.mah.joylar[k]
		if not m.tayyor: j.mah._yasa(m)
		var h: int = surat.call(m)
		j.mah.bosh(k)
		x.call(m.uy.is_empty() and not m.tayyor, "chiqarilmadi " + k)
		mt.ber(1, "joy", j.mah._yasa.bind(m), func(_n): pass)
		mt.yur()
		mt.kut()
		x.call(m.tayyor and surat.call(m) == h, "qayta qurilgani boshqacha " + k)
	var kt := Vector2i((j.tp / 64.0).floor())
	for i in 12:
		var k := kt + Vector2i(i % 4 - 2, i / 4 - 1)
		var a: Array = j._katak_yarat(k)
		mt.ber(1, "katak", j._katak_yarat.bind(k), func(n): x.call(hash([n[1], n[3]]) == hash([a[1], a[3]]), "daraxt katagi %s" % k))
		mt.yur()
		mt.kut()
	# 3) yuklash va chiqarish: uzoqda hech narsa qolmaydi, chegarada yuklab-chiqarib turmaydi
	for k: String in j.mah.joylar: j.mah.bosh(k)
	mt.faol.clear()
	for k: String in ["xonbaliq", "samarqand"]:
		var p: Vector2 = W.Olam.joy(k)
		j.mah.mintaqalar(p)
		while mt.navbat:
			mt.yur()
			mt.kut()
		var bor: Array = j.mah.joylar.keys().filter(func(n): return j.mah.joylar[n].tayyor)
		var eng: float = bor.map(func(n): return j.mah.joylar[n].c.distance_to(p)).max()
		x.call(bor.has(k) and eng < 4500.0, "%s atrofida %d joy qoldi, eng uzog'i %d m" % [k, bor.size(), eng])
		j.mah.mintaqalar(p + Vector2(250, 0))
		j.mah.mintaqalar(p)
		x.call(not bor.any(func(n): return not j.mah.joylar[n].tayyor), "chegarada joy chiqib ketdi")
	# 4) hisob masofasi: uzoqdagi jang yaqindagidek tugaydi, yo'ldagi to'da bir xil joyga yetadi (yo'l uchida burilganda yarim soniyalik qadamga, 5 m gacha farq qiladi)
	var jang := func(uzoq: bool) -> Array: # [birinchi tomon yutgan ulushi, yutganida qolgani, davomiyligi]
		var g := 0
		var qol := 0.0
		var vaqt := 0.0
		for i in 400:
			var l := PackedVector2Array([Vector2.ZERO, Vector2(500, 0)])
			var o: Vector2 = j.tp + Vector2(3000 if uzoq else 0, 5000)
			var a: Dictionary = j._toda_yasa("j", "buxoro", 30, l)
			var b: Dictionary = j._toda_yasa("k", "qaroqchi", 24, l)
			a.merge({"p": o, "raqib": b, "n": 30, "bosh": 30}, true)
			b.merge({"p": o + Vector2(8, 0), "raqib": a, "n": 24, "bosh": 24}, true)
			while a.has("raqib") and vaqt < 1e6:
				j._urish(a, 0.5 if uzoq else 1.0 / 60.0)
				if b.has("raqib"): j._urish(b, 0.5 if uzoq else 1.0 / 60.0)
				vaqt += 0.5 if uzoq else 1.0 / 60.0
			if b.hol == "qoch":
				g += 1
				qol += a.n
		return [g / 400.0, qol / maxi(g, 1), vaqt / 400.0]
	var y1: Array = jang.call(false)
	var y2: Array = jang.call(true)
	x.call(absf(y1[0] - y2[0]) < 0.1 and absf(y1[1] - y2[1]) < 1.5 and absf(y1[2] - y2[2]) < 1.5, "uzoqdagi jang boshqacha: %s %s" % [y1, y2])
	j.todalar = j.todalar.filter(func(t): return t.p.distance_to(j.tp) > 800.0 and not t.has("ga")).slice(0, 6)
	var bosh := []
	for t: Dictionary in j.todalar:
		var n := t.duplicate(true)
		for i in 1200: j._qadam(n, 5.0, 1.0 / 60.0)
		bosh.append([n.p, n.n, n.u])
	for i in 1200:
		j.kadr += 1
		j.jang_kut = 99.0
		j._toda_yur(1.0 / 60.0)
	for i in bosh.size(): x.call(j.todalar[i].p.distance_to(bosh[i][0]) < 6.0 and j.todalar[i].n == bosh[i][1], "uzoqdagi to'da adashdi %s %s, yo'lda %.1f %.1f" % [j.todalar[i].p, bosh[i][0], j.todalar[i].u, bosh[i][2]])
	# 5) joydan chiqib qaytganda odamlar qoldirilgan holida
	j.kadr += 1
	j.aho.chiz(1.0 / 60.0, Vector2.ZERO, Vector2.DOWN)
	var ku: String = j.aho.joylar.keys()[0]
	var od: Array = j.aho.joylar[ku].od.map(func(o): return o.p)
	j.aho._chiq(ku)
	x.call(j.aho._kir(ku).od.map(func(o): return o.p) == od, "odamlar holati saqlanmadi")
	# tayyor yozuv sanoq boshi ko'chgach ham o'sha joyda chiziladi
	var son := PackedFloat32Array(range(20))
	var qat := [null, PackedFloat32Array()]
	var eski: Vector2 = j.jch.asl
	j.jch.asl = eski + Vector2(40, -30)
	j.jch.qayta([[qat, 1, son]], eski)
	x.call(qat[1].size() == 20 and qat[1][3] == 3.0 - 40.0 and qat[1][11] == 11.0 + 30.0 and qat[1][12] == 12.0, "yozuv siljimadi %s" % qat[1])
	# 6) ikki masofa bir-biridan mustaqil
	var M = load("res://kod/motor.gd")
	for a in 4: for b in 3:
		H.s.korish = a
		H.s.hisob = b
		x.call(is_equal_approx(M.korish(), [0.7, 1.0, 1.35, 1.7][a]) and is_equal_approx(M.hisob(), [0.6, 1.0, 1.6][b]), "masofalar")
	for q: Array in [[8, 2840, 1], [8, 2730, 1], [8, 3390, 2], [8, 1800, 0], [4, 2400, 0], [8, 0, 1]]: x.call(A.protsessor(q[0], q[1]) == q[2], "protsessor %s" % [q])
	A.issiq = 3
	x.call(A.maqsad(120.0) == 60, "qizigan telefonda 60 emas")
	A.issiq = 4
	x.call(A.maqsad(120.0) == 30, "juda qizigan telefonda 30 emas")
	print("Qoidalar: motor tamom, uzoqdagi jang %s, yaqindagisi %s" % [y2, y1])
	quit()

func _mahalla(H) -> void: # hovlilar yo'l, suv va qo'shni shahar ustida emas; to'p, tovuq va bolalar jonli
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20, "dunyo_organdi": true, "soat": 9.0, "kun": 95}, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy("samarqand")
	H.s.joyim = [c.x + 100.0, c.y + 100.0]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.toxta = 1e9
	var uy := 0
	var bosh := 0
	var by := 0
	var yb := {} # yo'l bo'laklari 150 m lik ustunlar bo'yicha: har uy uchun hamma yo'lni ko'rmaslik uchun
	for y: Array in W.Olam.J.yol: for i in range(3, y.size()): yb.get_or_add(floori(y[i][0] / 150.0), []).append([Vector2(y[i - 1][0], y[i - 1][1]), Vector2(y[i][0], y[i][1])])
	for k: String in j.mah.joylar:
		var m: Dictionary = j.mah.joylar[k]
		if not m.tayyor: j.mah._yasa(m)
		uy += m.uy.size()
		if m.uy.is_empty() and m.q.uy.size(): bosh += 1
		var qosh: Array = j.mah.joylar.values().filter(func(o): return o != m and o.c.distance_to(m.c) < 4000.0)
		for u: Array in m.uy:
			if W.Olam.tur(u[1].x, u[1].y).x > 0.1: print("XATO: uy suvda ", k)
			for o: Dictionary in qosh: if o.c.distance_to(u[1]) < m.c.distance_to(u[1]): print("XATO: uy qo'shni joyda ", k)
			if u[4] == "bozor": continue
			for d in [-1, 0, 1]: for y: Array in yb.get(floori(u[1].x / 150.0) + d, []):
				if absf(y[1].x - u[1].x) < 150.0 and Geometry2D.get_closest_point_to_segment(u[1], y[0], y[1]).distance_to(u[1]) < 17.0: print("XATO: uy yo'lda ", k)
		for b: Array in m.by:
			by += 1
			if W.Olam.tur(b[1].x, b[1].y).x > 0.1 and not b[4] in ["chigir_g", "chigir", "kema", "kir"]: print("XATO: buyum suvda ", k, " ", b[4])
			if absf(W.Olam.bal(b[1].x, b[1].y) - b[3]) > (4.6 if b[4] == "fasadd" else 2.4 if b[4] == "chigir" else 1.2): print("XATO: buyum havoda ", k, " ", b[4])
			if b[4] != "buyum4" and b[1].distance_to(m.c) > W.DEVOR.get(m.tur, 0.0): for d in [-1, 0, 1]: for y: Array in yb.get(floori(b[1].x / 150.0) + d, []):
				if absf(y[1].x - b[1].x) < 150.0 and Geometry2D.get_closest_point_to_segment(b[1], y[0], y[1]).distance_to(b[1]) < 5.0: print("XATO: buyum yo'lda ", k, " ", b[4])
	if by < 5000: print("XATO: ko'cha buyumlari kam ", by)
	if uy < 5000 or bosh > j.mah.joylar.size() / 10: print("XATO: uylar kam ", uy, " bo'sh joy ", bosh)
	j.tp = c + Vector2(110, 30).rotated(-W.darvoza("samarqand"))
	j.todalar.clear()
	for i in 200: await process_frame
	var x: Dictionary = j.aho.joylar.get("samarqand", {})
	if x.is_empty():
		print("XATO: shahar odamlari chiqmadi")
		quit()
		return
	for ish in ["dala", "otla", "gap", "varrak", "it", "suruv"]: if not x.od.any(func(o): return o.ish == ish): print("XATO: hech kim yo'q: ", ish)
	var eski: Array = x.od.map(func(o): return o.p)
	var top: Vector3 = x.top
	var yurgan := {}
	for f in 300:
		await process_frame
		if x.top.y < W.Olam.bal(x.top.x, x.top.z) - 0.05 or not x.top.is_finite(): print("XATO: to'p yer ostida ", x.top)
		if x.top.distance_to(top) > 1.0: yurgan["top"] = 1
	for i in x.od.size(): if x.od[i].p.distance_to(eski[i]) > 0.5: yurgan[x.od[i].ish] = 1
	for k in ["top", "kocha", "quv", "don"]: if not yurgan.has(k): print("XATO: qimirlamayapti ", k)
	# har kim o'z maqsadi bilan yuradi, bitta ishda qotib qolmaydi; bola tug'ilsa qo'shnilar yig'iladi
	var holat := {}
	var almashdi := {}
	var kc: Array = x.od.filter(func(o): return o.ish == "kocha")
	for i in kc.size(): almashdi[i] = kc[i].hol
	var alm := 0
	var otdi := 0
	for f in 900:
		for i in kc.size():
			holat[kc[i].hol] = true
			if kc[i].hol != almashdi[i]:
				alm += 1
				almashdi[i] = kc[i].hol
		await process_frame
	if holat.size() < 4 or alm < 12: print("XATO: odamlar maqsadsiz ", holat, " ", alm)
	H.s.kun += 9
	j.aho._tugildi(x, "samarqand")
	for f in 2400: # qo'shni 90 m gacha uzoqda bo'lishi mumkin: piyoda 80 soniya yo'l
		await process_frame
		if kc.any(func(o): return o.hol == "shod"): break
	if not kc.any(func(o): return o.hol == "shod"): print("XATO: tug'ilgan bola uyiga hech kim bormadi")
	for i in 300: # chetda qolgan odamning harakati Temurga o'tmasin: u egarda qoladi
		if i % 30 == 0: j.kyon += 1.0
		await process_frame
		if not j.piyoda and j.jch.odam_amal[0] != "": otdi += 1
	if otdi: print("XATO: Temurga birovning harakati o'tdi ", otdi)
	var t: Dictionary = x.od.filter(func(o): return o.ish == "don")[0] # ot kelsa tovuq qochadi
	j.tp = t.p + Vector2(1.5, 0)
	for i in 40: await process_frame
	if t.p.distance_to(j.tp) < 2.0: print("XATO: tovuq otdan qochmadi ", H.s.soat, " ", t.uyda, " ", t.get("nima"), " ", x.xavf, " ", is_same(x, j.aho.joylar.get("samarqand")))
	var g: Vector2 = j.tp + Vector2(0, -1) # ot tepgan to'p uchadi
	x.top = Vector3(g.x, W.Olam.bal(g.x, g.y) + 0.17, g.y)
	x.tv = Vector3.ZERO
	j.tv = Vector2(0, -10)
	j.aho._top(x, 0.05, true)
	if x.tv.z > -6.0 or x.tv.y < 1.0: print("XATO: to'p otga javob bermadi ", x.tv)
	var qz: Array = x.od.filter(func(o): return o.ish == "suruv" and o.tur == "qoy0") # tinchda o'tlaydi; ot kelsa bosh ko'tarib qochadi, yonlama sirg'almaydi
	j.tp = qz[0].p + Vector2(45, 0)
	j.tv = Vector2.ZERO
	for i in 400: await process_frame
	if not qz.any(func(o): return o.zb > 0.7): print("XATO: hech bir qo'y o'tlamayapti")
	j.tp = qz[0].p + Vector2(3, 0) # hurkish chegarasi 4 m: aynan 4 da natija tasodifiy edi
	var qoch := 0.0
	for i in 40:
		await process_frame
		for o in qz:
			qoch = maxf(qoch, o.v.length())
			if o.v.length() > 0.3 and o.v.normalized().dot(Vector2(-sin(o.yon), -cos(o.yon))) < 0.9: print("XATO: qo'y yonlama yurdi")
	if qoch < 2.0 or qz[0].zb > 0.3: print("XATO: suruv hurkmadi ", qoch, " ", qz[0].zb)
	print("Qoidalar: mahalla tamom, ", j.mah.joylar.size(), " joy, ", uy, " uy, bo'sh ", bosh)
	quit()


func _ochiq(H, m: Dictionary, siljish: Vector2): # ochiq dunyoni shu holatda ochadi
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 40, "dunyo_organdi": true, "boshlangan": true, "kun": 95}, true)
	H.s.merge(m, true)
	var W = load("res://kod/dunyo.gd")
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy("samarqand") + siljish.rotated(-W.darvoza("samarqand"))
	H.s.joyim = [c.x, c.y]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.toxta = 1e9
	for i in 400: if not j.aho.joylar.has("samarqand"): await process_frame
	return j

func _silliq() -> void: # harakat almashganda kuchi sakramaydi, yangisi eskisi so'ngach boshlanadi
	var J = load("res://kod/jangchilar.gd")
	var h := ["", 0.0, 0.0]
	var eski := h.duplicate()
	for i in 400:
		J.silliq(h, ["gap", "ish", "", "otla"][(i / 37) % 4], fmod(i * 0.02, 1.0), 1.0 if (i / 37) % 4 != 2 else 0.0, 0.016, 5.0)
		if absf(h[2] - eski[2]) > 0.09 or h[0] != eski[0] and eski[2] > 0.09: print("XATO: harakat silliq emas ", eski, " ", h)
		eski = h.duplicate()

func _aholi(H) -> void: # kun tartibi: kechasi uyda, tongda chiqadi, ibodatda saf tortadi, bozorda xaridor, kechqurun qaytadi
	_silliq()
	var j = await _ochiq(H, {"soat": 2.0, "egalik": {"samarqand": "temur"}}, Vector2(6, 100))
	j.set_process(false) # vaqtni o'zimiz yurgizamiz: dunyoning qolgan qismi kerak emas
	var x: Dictionary = j.aho.joylar.samarqand
	var kf := Vector2(0, 1)
	var yur := func(soat: float, son: int):
		H.s.soat = soat
		for i in son:
			j.kadr += 1
			j.sek += 0.05
			j.jch.boshla()
			j.aho.chiz(0.05, j.tp, kf)
			j.jch.tugat()
	var tashqari := func(): return x.od.filter(func(o): return o.has("azo") and not o.uyda and o.ish != "posbon")
	var orol: Dictionary = j.mah.joylar.issiqkol # bozori bor, uyi yo'q joy
	if not orol.tayyor: j.mah._yasa(orol)
	if j.aho._kir("issiqkol").od.any(func(o): return not o.has("eshik") and (o.uyda or o.ish == "xaridor")): print("XATO: uysiz joyda xaridor bor")
	yur.call(2.0, 60)
	var kech: Array = tashqari.call().filter(func(o): return not o.has("tungi") and not o.has("toy"))
	if kech.size() or not x.od.any(func(o): return o.has("tungi") and not o.uyda): print("XATO: kechasi ko'chada ", kech.size())
	var posbon: Array = x.od.filter(func(o): return o.ish == "posbon" and not o.uyda and o.p.distance_to(o.uy) < 3.5)
	if posbon.size() != 2 or x.od.filter(func(o): return o.get("lavozim", "") == "Mirshab" and not o.uyda).size() != 2: print("XATO: darvozabon yoki mirshab yo'q ", posbon.size())
	var tash: Vector2 = j.tp
	j.tp = x.j.c # qal'a ichidagilar faqat Temur ichkarida bo'lsa yashaydi
	yur.call(9.0, 300)
	j.tp = tash
	yur.call(9.0, 900)
	if x.od.any(func(o): return o.get("lavozim", "") == "Mirshab" and not o.uyda and o.get("nima", "") != "uyga") or not x.od.any(func(o): return o.get("lavozim", "") == "Jarchi" and not o.uyda): print("XATO: kunduzi mirshab yoki jarchi noto'g'ri")
	H.s.xabar = [[H.s.kun, "Sinov yangiligi"]]
	if not j.aho.jar(x).contains("Sinov yangiligi"): print("XATO: jarchi yangilikni aytmadi")
	var kunduz: int = tashqari.call().size()
	if kunduz < 60: print("XATO: tongda kam odam chiqdi ", kunduz)
	yur.call(11.0, 1200)
	var dala: Array = x.od.filter(func(o): return o.ish == "dala")
	if dala.is_empty() or not dala.any(func(o): return o.p.distance_to(o.uy) < 8.0): print("XATO: dehqon dalasiga yetmadi")
	var xar := 0 # rastadan rastaga o'tayotgan payti ham bor: uch onning eng ko'pi
	for i in 3:
		yur.call(11.0, 80)
		xar = maxi(xar, x.od.filter(func(o): return o.ish == "xaridor" and x.rasta.any(func(r): return r[1].distance_to(o.p) < 9.0)).size())
	if xar < 8: print("XATO: bozor bo'sh ", xar)
	for o: Dictionary in x.od: if o.has("azo") and (not x.oila.has(o.uy_i) or not is_same(o.azo, x.oila[o.uy_i].azo[x.oila[o.uy_i].azo.find(o.azo)])): print("XATO: odam oilasiz")
	yur.call(12.5, 700)
	var ib: Array = x.od.filter(func(o): return o.get("nima", "") == "ibodat")
	var saf: Array = ib.filter(func(o): return o.nj[2] > 0 and o.p.distance_to(o.nj[0]) < 1.0)
	if ib.size() < 12 or saf.size() < 3: print("XATO: ibodatda kam odam ", ib.size(), " safda ", saf.size())
	if ib.any(func(o): return o.bo < 0.85 or o.ish == "don"): print("XATO: ibodatda bola yoki tovuq")
	yur.call(15.0, 100)
	if x.od.any(func(o): return o.get("nima", "") == "ibodat"): print("XATO: ibodat tugamadi")
	for kn in 12: # to'y: uch kunning birida
		H.s.kun = 95 + kn
		if x.toy.is_empty(): yur.call(17.0, 130)
	if x.toy.is_empty(): print("XATO: to'y bo'lmadi")
	else:
		yur.call(18.0, 1200)
		if x.od.filter(func(o): return o.has("toy") and o.p.distance_to(x.toy.p) < 9.0).size() < 6: print("XATO: to'yga kelishmadi ", int(x.toy.p.distance_to(j.tp)), " ", x.od.filter(func(o): return o.has("toy")).map(func(o): return [o.ish, int(o.p.distance_to(x.toy.p)), o.uyda, o.nima, o.get("yi", -1), o.get("yol", []).size()]))
	for o: Dictionary in x.od: if o.has("azo") and o.ish != "don": # har bir odam bilan suhbat ochiladi
		j.yaqin_aholi = {"o": o, "x": x, "k": "samarqand"}
		j._aholi_oyna()
		for t: Button in root.find_children("*", "Button", true, false): if t.text.begins_with("Qanday") or t.text.begins_with("Kim bo") or t.text.begins_with("Atrofda"): t.pressed.emit()
		for t: Button in root.find_children("*", "Button", true, false): if t.text == "Omon bo'ling" and is_instance_valid(t): t.pressed.emit()
		await process_frame
	j.tp = x.j.c
	yur.call(22.45, 1200)
	j.tp = tash
	yur.call(22.45, 2400)
	var qoldi: Array = tashqari.call().filter(func(o): return not o.has("tungi"))
	if qoldi.size() > 6: print("XATO: kechqurun ko'chada qoldi ", qoldi.size(), " ", qoldi.map(func(o): return o.ish))
	var t0 := Time.get_ticks_usec()
	yur.call(11.0, 200)
	print("Qoidalar: aholi tamom, tongda ", kunduz, ", ibodatda ", ib.size(), " (safda ", saf.size(), "), kechqurun qoldi ", qoldi.size(), ", kadrga ", (Time.get_ticks_usec() - t0) / 200, " us")
	quit()

func _karvon(H) -> void: # karvonlar: yetib boradi, narxni o'zgartiradi, jonlisi xaritadagisi bilan bitta, talansa yo'qoladi
	var K = load("res://kod/karvon.gd")
	var B = load("res://kod/bozor.gd")
	var j = await _ochiq(H, {"soat": 9.0, "mol": {"ipak": 60}}, Vector2(6, 100))
	if H.s.karvon.size() < K.SON: print("XATO: karvon kam ", H.s.karvon.size())
	for kv: Dictionary in H.s.karvon:
		var c: Array = K.chiziq(kv)
		if c[1].size() < 3 or c[2][-1] < 300.0: print("XATO: karvon yo'li ", kv.dan, " ", kv.ga)
	var kv: Dictionary = H.s.karvon[0] # Temurning yoniga keltiramiz
	kv.merge({"dan": "samarqand", "ga": "buxoro", "m": "ipak", "u": 30.0, "hol": "yol", "soq": 0, "ozim": 0, "r": 77}, true)
	j.todalar = j.todalar.filter(func(q): return q.davlat != "qaroqchi") # quvib kelgan to'da karvonni qochirsa, tunashini tekshirib bo'lmaydi
	j.odamlar.clear()
	K.jonli.clear()
	j._karvonlar()
	var o: Dictionary = {}
	for q: Dictionary in j.odamlar: if q.has("kv") and int(q.kv.id) == int(kv.id): o = q
	if o.is_empty(): print("XATO: karvon jonlanmadi")
	else:
		for i in 400: await process_frame
		if kv.u < 60.0 or o.p.distance_to(K.joyi(kv)) > 12.0: print("XATO: jonli karvon yurmadi ", kv.u, " ", o.p.distance_to(K.joyi(kv)))
		H.s.soat = 23.0
		for i in 200: await process_frame
		if o.v.length() > 0.2 or o.dam < 1.0: print("XATO: karvon tunamadi")
		H.s.soat = 9.0
	var n0: int = B.narx("buxoro", "ipak")
	var ol: int = H.s.oltin
	K.yetdi(kv)
	if B.narx("buxoro", "ipak") > n0 or kv.hol != "tur": print("XATO: karvon yetdi, narx tushmadi")
	kv.merge({"hol": "yol", "u": 10.0}, true)
	K.talandi(kv)
	if B.narx("buxoro", "ipak") <= n0: print("XATO: karvon talandi, narx oshmadi")
	var g: String = K.yubor("samarqand", "ipak") # o'z molimiz
	if g == "" or H.s.otliq != 35 or H.s.mol.has("ipak"): print("XATO: mol jo'natilmadi ", g)
	var men: Array = H.s.karvon.filter(func(q): return int(q.ozim) > 0)
	ol = H.s.oltin
	K.yetdi(men[0])
	if H.s.oltin <= ol or H.s.otliq != 40 or H.s.karvon.any(func(q): return int(q.ozim) > 0): print("XATO: mol puli kelmadi")
	H.s = JSON.parse_string(JSON.stringify(H.s)) # saqlovdan keyin ham ishlaydi
	K._chiz.clear()
	for i in 40: H.soat_ot(6.0)
	if H.s.karvon.size() != K.SON or H.s.karvon.any(func(q): return not H.Olam.J.joy.has(q.ga)): print("XATO: karvonlar buzildi")
	print("Qoidalar: karvon tamom")
	quit()

func _ot(H) -> void: # ot fizikasi: og'irlik, sirpanish, to'xtash
	H.s = H.YANGI.duplicate(true)
	var W = load("res://kod/dunyo.gd")
	H.s.merge({"otliq": 5, "dunyo_organdi": true, "kun": 95, "soat": 9.0}, true)
	W.Olam.yer_yukla()
	var c: Vector2 = W.Olam.joy("marv") + Vector2(900, 500)
	H.s.joyim = [c.x, c.y]
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	await process_frame
	j.toxta = 1e9
	j.set_process(false)
	var dt := 1.0 / 60.0
	var n := {}
	for ob in ["quruq", "yomgir"]:
		j.yer.namlik = 1.0 if ob == "yomgir" else 0.0
		j.tp = c
		j.tb = W.Olam.bal(c.x, c.y)
		j.tez = 18.0
		j.tyon = 0.0
		j.kyon = 0.0
		j.burt = 0.0
		j.tv = Vector2(0, -18)
		H.s.kuch_ot = 100.0
		j.chop = true
		var eski := 0.0
		var sirg := 0.0
		for i in 60: # chopib ketayotib yonga buriladi
			j._ot_yur(dt, Vector2(1, 0))
			if absf(j.burt - eski) > 0.25: print("XATO: ot bir zumda burildi ", j.burt - eski)
			eski = j.burt
			sirg = maxf(sirg, absf(j.tv.angle_to(Vector2(-sin(j.tyon), -cos(j.tyon)))))
		var yol := 0.0
		for i in 400: # qo'yib yuborilsa to'xtaydi
			j._ot_yur(dt, Vector2.ZERO)
			yol += j.tez * dt
			if j.tez < 0.05: break
		n[ob] = [sirg, yol]
		if j.tez > 0.05 or absf(j.burt) > 0.2 or absf(j.gavda) > 0.1: print("XATO: ot to'xtamadi ", j.tez, " ", j.burt, " ", j.gavda)
	if n.quruq[0] < 0.02 or n.quruq[0] > 0.2 or n.yomgir[0] < n.quruq[0] * 1.3 or n.yomgir[0] > 0.45: print("XATO: sirpanish ", n)
	if n.quruq[1] < 8.0 or n.quruq[1] > 25.0 or n.yomgir[1] < n.quruq[1] * 1.15: print("XATO: to'xtash yo'li ", n)
	print("Qoidalar: ot tamom, sirpanish va to'xtash yo'li: ", n)
	quit()

func _yuklash(H) -> void: # telefondagi haqiqiy yo'l: kirish ekrani, "Yuklanmoqda", bosqichli ochilish, yopilib qolgandan keyingi yengil sozlama
	var x := []
	FileAccess.open("user://yuklash.belgi", FileAccess.WRITE).store_string("dunyo") # o'tgan safar yopilib qolgan
	change_scene_to_file("res://asosiy.tscn")
	while Time.get_ticks_msec() < 40000:
		await process_frame
		if current_scene and "band" in current_scene and current_scene.joriy and not current_scene.band: break
	var A = current_scene
	if not A or not "band" in A:
		print("Qoida yuklash: XATO kirish ochilmadi")
		return quit()
	if A.yiqildi != "" or H.s.grafika != 0: x.append("kirish yoki yengil sozlama ishlamadi")
	for e: Array in [["dunyo", {}], ["jang", {"joy": "chanan"}], ["saroy", {}], ["qarorgoh", {}]]:
		A.och(e[0], e[1])
		A.och("xarita") # yuklash payti bosilgan tugma e'tiborsiz qoladi
		if not A.yuk.visible: x.append(e[0] + ": ekran ko'rinmadi")
		var b := Time.get_ticks_msec()
		while A.band and Time.get_ticks_msec() - b < 30000: await process_frame
		if A.band or A.yuk.visible or root.disable_3d or not A.joriy.can_process() or A.joriy.get_script() != load("res://kod/%s.gd" % e[0]): x.append(e[0] + " ochilmadi")
		if A.joriy.find_children("*", "GeometryInstance3D", true, false).any(func(g): return g.layers == 0): x.append(e[0] + ": ko'rinmas narsa qoldi")
	if A.keng(): # kutib turgan dunyoga va xaritaga yuklanishsiz o'tiladi
		A.och("dunyo")
		if A.band or A.yuk.visible or not A.joriy.can_process() or not A._dunyomi(A.joriy): x.append("dunyoga qaytishda yuklandi")
		A.och("xarita")
		if A.band or A.joriy.get_script() != load("res://kod/xarita.gd") or not A._dunyomi(A.ostki): x.append("xarita ustma-ust ochilmadi")
		A.yop_xarita()
	A.och("qarorgoh") # qamal topshirig'idan qaytish: natija oynasi pauza qo'yadi, yuklanish baribir tugashi kerak
	while A.band: await process_frame
	if is_instance_valid(A.dunyo_k): A.dunyo_k.free()
	A.dunyo_k = null
	H.qamal_q = ["samarqand", "sinov"]
	A.och("dunyo")
	var bq := Time.get_ticks_msec()
	while A.band and Time.get_ticks_msec() - bq < 30000: await process_frame
	if A.band or A.yuk.visible or not paused: x.append("qamaldan qaytishda yuklanish qotdi")
	for i in 80: await process_frame
	if FileAccess.file_exists("user://yuklash.belgi"): x.append("belgi o'chmadi")
	print("Qoida yuklash: ", "joyida" if x.is_empty() else "XATO " + str(x))
	quit()

func _qissa(H) -> void: # voqealar holatdan chiqadi; har tanlov ishlaydi; 300 kunlik o'yin to'xtamaydi; saqlash va oynalar buzilmaydi
	var Q = load("res://kod/qissa.gd")
	H.Olam.yukla()
	var tek := func(b: bool, m: String) -> void: if not b: print("XATO: ", m)
	seed(4)
	H.yangi_oyin()
	tek.call(H.s.qissa.ochiq.size() == 1 and H.s.qissa.ochiq[0].k == "hoji", "yangi o'yin voqeasiz boshlandi")
	var kaliti := {}
	var BOR := ["oltin", "otliq", "foiz", "mun", "husayn", "kuch", "dam", "ahd", "qaytar", "ombor"]
	for k: String in RegEx.create_from_string("\\n\t\t\"([a-z0-9]+)\": return").search_all(FileAccess.get_file_as_string("res://kod/qissa.gd")).map(func(x): return x.get_string(1)) + ["ona"]:
		var o := {"k": k, "joy": "samarqand", "kun": 1, "d": {"dan": "hirot", "ga": "marv", "hujum": "kart", "himoya": "jovun", "m": "ipak"}}
		for i in Q.tarif(o).t.size():
			for urug in 3: # omadli va omadsiz natija
				seed(urug * 5)
				H.s = H.YANGI.duplicate(true)
				H.s.merge({"boshlangan": true, "otliq": 900, "oltin": 5000, "kun": 30, "egalik": {"samarqand": "temur"}}, true)
				o.kun = 30
				H.s.qissa.ochiq = [o]
				for x: Dictionary in ([Q.tarif(o).t[i][1]] + ([Q.tarif(o).t[i][4]] if Q.tarif(o).t[i].size() > 3 else [])):
					for z: String in x: tek.call(z in BOR, "%s: noma'lum ta'sir %s" % [k, z])
					for d: String in x.get("mun", {}): tek.call(H.Olam.J.davlat.has(d), "%s: davlat yo'q %s" % [k, d])
					for d: String in x.get("kuch", {}): tek.call(H.Olam.J.joy.has(d), "%s: joy yo'q %s" % [k, d])
				var m: String = Q.tanla(o, i)
				tek.call(m != "" and not H.s.qissa.ochiq.any(func(z): return z.k == k) and Q.boldi(k, i) and H.s.oltin >= 0 and H.s.otliq >= 3, "%s %d-tanlov ishlamadi" % [k, i])
	# va'da: bajarilsa mukofot, bajarilmasa jazo
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"boshlangan": true, "otliq": 900, "oltin": 500}, true)
	H.s.qissa.ahd = [{"tur": "yeng", "kun": 6, "tugar": 7, "m": "", "nom": "", "yutuq": {"oltin": 100}}, {"tur": "ol", "joy": "samarqand", "kun": 6, "tugar": 7, "m": "", "nom": "", "jazo": {"oltin": -50}}]
	Q.jang("toda", "qaroqchi", true)
	tek.call(H.s.oltin == 600 and H.s.qissa.ahd.size() == 1, "va'da mukofoti berilmadi")
	H.s.kun = 8
	Q.kun_otdi()
	tek.call(H.s.oltin == 550 and H.s.qissa.ahd.is_empty(), "bajarilmagan va'da oqibatsiz qoldi")
	# uzoq o'yin: tasodifiy tanlovlar, ikki kunda bir shahar
	for urug in 2:
		seed(urug + 20)
		H.yangi_oyin()
		var joylar: Array = H.Olam.J.joy.keys().filter(func(k): return not H.JOY.has(k))
		joylar.sort_custom(func(a, b): return H.olis("kesh", a) < H.olis("kesh", b))
		for kun in 100:
			H.kunlar(1)
			if kun > 15 and joylar.size(): H.egalla(joylar.pop_front())
			tek.call(H.s.qissa.ochiq.size() <= Q.ENG_KOP, "voqealar juda ko'p")
			for o: Dictionary in H.s.qissa.ochiq.duplicate():
				tek.call(H.Olam.J.joy.has(o.joy) and Q.tarif(o).nom != "", "voqea joyi yoki nomi yo'q")
				if randf() < 0.4:
					kaliti[o.k] = kaliti.get(o.k, 0) + 1
					Q.tanla(o, randi() % 3 if o.k != "saroymulk" else 0)
			if kun % 50 == 0: # saqlab, qayta o'qish
				H.saqla()
				H.yukla()
	print("Qoida qissa: %d xil voqea chiqdi: %s" % [kaliti.size(), kaliti])
	var A = load("res://oyin.tscn").instantiate() # tugma ovozi uchun
	root.add_child(A)
	A.set_process(false)
	var ui := Control.new()
	A.add_child(ui)
	var S = load("res://kod/solnoma.gd")
	H.s = H.YANGI.duplicate(true)
	H.yangi_oyin()
	S.och(ui)
	var v := VBoxContainer.new()
	ui.add_child(v)
	H.s.oltin = 9999
	S.suhbat(v, {"k": "baraka", "joy": "kesh", "kun": 1, "d": {}}, func(): pass)
	v.get_child(1).pressed.emit()
	tek.call(Q.boldi("baraka", 0), "suhbat tugmasi ishlamadi")
	quit()

func _hovli(H) -> void: # tor eshikli hovlida qolgan ot o'zi chiqib ketadi (0.47-0.51 da abadiy qotib qolardi)
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 20, "dunyo_organdi": true, "boshlangan": true, "rejim": "ochiq", "joyim": [1108.24, -634.05]}, true)
	H.Olam.yukla()
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	A.och("dunyo")
	var j = A.joriy
	for i in 60: await process_frame
	var m := Vector2(1088.463, -719.9617)
	j.todalar.clear()
	j.tp = Vector2(1105.55, -649.62)
	j.yol_ch = PackedVector2Array([m])
	j.avto = true
	j.toxta = 999.0
	var f := 0
	while f < 600 and j.tp.distance_to(m) > 17.0:
		f += 1
		await process_frame
		j.odamlar.clear()
	print("Qoida hovli: ", "joyida, %d kadr" % f if f < 600 else "XATO: chiqa olmadi %s" % j.tp)
	quit()

func _qish(H) -> void: # 0.53: qishda varrak yo'q, ko'cha bo'shaydi, gulxan atrofida isinishadi, mo'rilar tutaydi
	var soni := []
	var varrak := []
	var isin := 0
	for kun: int in [95, 107]: # yoz va qish
		var j = await _ochiq(H, {"soat": 11.0, "kun": kun, "egalik": {"samarqand": "temur"}}, Vector2(6, 100))
		j.set_process(false)
		if H.fasl_nomi() != ["yoz", "qish"][soni.size()]: print("XATO: fasl ", H.fasl_nomi())
		var x: Dictionary = j.aho.joylar.samarqand
		if kun == 107: # gulxan eng yaqin ko'chada: shu yerga boramiz
			var l: Vector2 = j.aho._nuqta(x.j.q.kocha[0], x.kocha[0].bozor)
			j.tp = j.aho.Mahalla.dunyo(x.j, l.x, l.y) + Vector2(14, 0)
		for i in 2600:
			H.s.soat = 11.0
			j.kadr += 1
			j.sek += 0.05
			j.jch.boshla()
			j.aho.chiz(0.05, j.tp, Vector2(0, 1))
			j.jch.tugat()
		if kun == 95: # yog'inda ko'pchilik uyiga kiradi
			var uyga := []
			var el: Array = x.od.filter(func(o): return o.has("kech"))
			for hv: Vector2 in [Vector2.ZERO, Vector2(1, 1)]:
				j.yer.hv = hv
				uyga.append(el.filter(func(o): return j.aho._uyqu(x, o)).size())
			if uyga[1] < uyga[0] + el.size() * 0.3 or uyga[1] > el.size() * 0.95: print("XATO: yomg'irda uyga kirganlar ", uyga, " jami ", el.size())
		var tash: Array = x.od.filter(func(o): return not o.uyda)
		soni.append(tash.size())
		varrak.append(tash.filter(func(o): return o.ish == "varrak").size())
		j.mah.yangila(j.tp)
		for i in 60: j.mah.tuta(0.1, 0.4)
		var tut: int = j.mah.tutun.multimesh.visible_instance_count
		if (tut > 0) != (kun == 107): print("XATO: mo'ri tutuni ", kun, " ", tut, " uylar ", j.mah.kor.size())
		if kun == 107:
			if not x.get("isin"): print("XATO: gulxan yo'q")
			else:
				isin = x.od.filter(func(o): return o.get("hol", "") == "isin" and o.p.distance_to(x.isin.p) < 6.0).size()
				if x.od.any(func(o): return not o.uyda and o.p.distance_to(x.isin.p) < 0.8): print("XATO: olov ichida odam")
		H.asosiy.queue_free()
		await process_frame
		await process_frame
	if varrak[0] == 0 or varrak[1] > 0: print("XATO: varrak ", varrak)
	if soni[1] > soni[0] * 0.65 or soni[1] < 12: print("XATO: qishda ko'chada ", soni)
	if isin < 1: print("XATO: olovda isinayotganlar ", isin)
	print("Qoida qish: ko'chada yozda %d, qishda %d, isinayotgan %d" % [soni[0], soni[1], isin])
	quit()

func _ruxsat(H) -> void: # 0.53: saroy so'rovlari, himoyaga sarkarda, sizga hujumlar kamroq
	var x := []
	var S = load("res://kod/sorov.gd")
	H.Olam.yukla()
	var yangi := func():
		H.s = H.YANGI.duplicate(true)
		H.s.merge({"rejim": "ochiq", "boshlangan": true, "otliq": 3000, "oltin": 60000, "kun": 30}, true)
		for k in ["samarqand", "buxoro", "hirot", "kesh"]: H.s.egalik[k] = "temur"
	yangi.call()
	var turlar := {}
	for i in 1500:
		S._yangi()
		for q: Dictionary in H.s.sorov.duplicate():
			turlar[q.tur] = true
			if S.matn(q)[1].contains("%d") or S.matn(q)[1].contains("%s") or S.matn(q)[2] == "": x.append("matn " + q.tur)
			H.s.oltin = 60000
			var o: int = S.narxi(q)
			var rozi := randf() < 0.5
			var m: String = S.javob(q, rozi)
			if q in H.s.sorov: x.append("javobdan keyin qoldi: %s %s" % [q.tur, m])
			if not rozi and H.s.oltin != 60000: x.append("rad etilganda oltin ketdi")
			if rozi and absi(60000 - H.s.oltin - o) > 1: x.append("narx boshqa: %s %d %d" % [q.tur, o, 60000 - H.s.oltin])
		H.s.talafot["buxoro"] = 900
		H.s.otliq = 3000
		H.s.buyruq.clear()
		H.s.nikoh.clear()
		H.s.shaxs.bino = {}
	for t in ["bino", "tamir", "yengillik", "askar", "nikoh"]: if not turlar.has(t): x.append("so'rov chiqmadi: " + t)
	yangi.call() # puli yetmasa bajarilmaydi
	H.s.oltin = 3
	H.s.sorov = [{"tur": "askar", "n": 100, "oltin": 500, "kun": 30, "kor": false}]
	if not S.javob(H.s.sorov[0], true).contains("yetmaydi") or H.s.otliq != 3000 or H.s.sorov.is_empty(): x.append("oltinsiz ruxsat")
	# himoya: sarkarda tanlanadi va hujumdan oldin yetadi
	yangi.call()
	var n := int(H.posbon("buxoro") * 1.6)
	H.s.yurish = [{"dan": "balx", "ga": "buxoro", "davlat": "husayn", "n": n, "kun": 30}]
	S.himoya("buxoro", n, "husayn")
	var q: Dictionary = H.s.sorov[0]
	var y: Array = S.yordamchilar(q)
	if y.is_empty() or y[0][3] < 0.5: x.append("yordamchi yo'q %s" % [y])
	else:
		if H.yubor(y[0][0], "buxoro", y[0][1]) != "": x.append("sarkarda jo'namadi")
		if S.bormi(q): x.append("yordam yo'lda, so'rov turibdi")
		H.s.kun += 1
		H._buyruqlar()
		if H.s.buyruq.is_empty() or H.s.buyruq[0].hol == "yol": x.append("yordam bir kunda yetmadi %s" % [H.s.buyruq])
	# javob berilmasa, ertasiga sarkarda o'zi yuradi
	yangi.call()
	H.s.yurish = [{"dan": "balx", "ga": "buxoro", "davlat": "husayn", "n": n, "kun": 30}]
	S.himoya("buxoro", n, "husayn")
	H.s.kun += 1
	S.kun_otdi()
	if H.s.sorov.any(func(a): return a.tur == "himoya"): x.append("himoya so'rovi muddati")
	# oyna: himoya va ro'yxat
	var D = load("res://kod/davlat.gd")
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	var ui := Control.new()
	root.add_child(ui)
	yangi.call()
	H.s.yurish = [{"dan": "balx", "ga": "buxoro", "davlat": "husayn", "n": n, "kun": 30}]
	S.himoya("buxoro", n, "husayn")
	var yopildi := [0]
	D.sorov(ui, H.s.sorov[0], func(): yopildi[0] += 1, true)
	await process_frame
	var tg: Array = ui.find_children("*", "Button", true, false)
	if tg.size() < 3: x.append("himoya oynasi %d tugma" % tg.size())
	tg[0].pressed.emit()
	await process_frame
	if H.s.sorov.size() or H.s.buyruq.size() != 1 and y: x.append("himoya tugmasi ishlamadi %s" % [H.s.buyruq])
	for t: Button in ui.find_children("*", "Button", true, false): if t.text == "Davom etish": t.pressed.emit()
	if yopildi[0] != 1: x.append("oyna yopilmadi")
	# sizga necha hujum (davlatlar dushman, 30 ta shaharingiz bor)
	yangi.call()
	for k in H.Olam.J.joy.keys().slice(0, 60): H.s.egalik[k] = "temur"
	for d in H.Olam.J.davlat: H.s.munosabat[d] = -60
	var h := 0
	for i in 400:
		H.s.yurish.clear()
		H._urushlar()
		h += H.s.yurish.filter(func(a): return H.meniki(a.ga)).size()
		H.s.sorov.clear()
	print("Qoida ruxsat: ", "joyida" if x.is_empty() else "XATO " + str(x.slice(0, 6)), ", so'rovlar ", turlar.keys(), ", 400 kunda hujum ", h)
	quit()

func _interfeys(H) -> void: # 0.52: tugma tartibi, bir tur askarga buyruq, hammaga buyruq, qidiruv, xabar turi, sozlama saqlovga bog'liq emasligi
	var x := []
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"rejim": "ochiq", "otliq": 800, "kamonchi": 300, "nayzachi": 200, "oltin": 5000, "organdi": true}, true)
	for k in ["samarqand", "buxoro", "hirot"]: H.s.egalik[k] = "temur"
	var b0: int = H.boj()
	var n: Array = load("res://kod/shaxs.gd").hammasiga("bozor")
	if n[0] < 1 or H.s.oltin != 5000 - n[1] or H.s.oltin < 0 or H.boj() < b0: x.append("hammasiga buyruq %s" % [n])
	var X = load("res://kod/xarita.gd")
	if X.izla("samar")[0] != "samarqand" or X.izla("XOJAND").is_empty() or X.izla("  ").size(): x.append("qidiruv")
	if H.xabar_joyi("Amir Joku Hirotni oldi!") != "hirot" or H.xabar_joyi("Saroyda ziyofat") != "": x.append("xabar joyi")
	if H.xabar_turi("Mo'g'ul qo'shini Buxoro ustiga yurdi: 900 kishi!") != 2 or H.xabar_turi("Amir Joku Hirotni oldi!") != 1: x.append("xabar turi")
	if not (H.yutish(100, 300) < H.yutish(300, 300) and H.yutish(300, 300, true) < H.yutish(300, 300) and H.yutish(900, 300) > 0.8): x.append("g'alaba ehtimoli")
	H.s.yurish = [{"dan": "balx", "ga": "buxoro", "davlat": "husayn", "n": 700, "kun": 1}]
	var D = load("res://kod/davlat.gd")
	D.tartib = 1
	if D.tartiblangan()[0] != "buxoro": x.append("xavfdagi shahar birinchi emas")
	H.s.yurish = []
	A.och("jang", {"joy": "soliqchi"})
	var j = A.joriy
	await process_frame
	j.call("boshla")
	for i in 3: await process_frame
	var hud = j.hud
	var p0: Vector2 = hud._moslash(hud._joylar()).qilich[0]
	H.s.chapaqay = true
	H.s.tugma_k = 1.2
	var q: Dictionary = hud._moslash(hud._joylar())
	if absf(q.qilich[0].x - (hud.size.x - p0.x)) > 1.0 or q.qilich[1] < 90.0 or q.pauza[0].x > 100.0: x.append("chap qo'l tartibi")
	var T = load("res://kod/tugma_sozla.gd").new()
	j.ui.add_child(T)
	await process_frame
	T.sur("kamon", T.size * Vector2(0.5, 0.7))
	if T.joyi("kamon").distance_to(T.size * Vector2(0.5, 0.7)) > 2.0 or hud._moslash(hud._joylar()).kamon[0].distance_to(T.joyi("kamon")) > 4.0: x.append("surilgan tugma joyi %s %s" % [T.joyi("kamon"), hud._moslash(hud._joylar()).kamon[0]])
	T.queue_free()
	j._buyruq("kut")
	j._buyruq("hujum", null, "kamonchi")
	for g in j.guruh: if g.tomon == 0 and not g.husayn and (g.amr == "hujum") != (g.tur == "kamonchi"): x.append("buyruq boshqa turga ham ketdi: " + g.tur)
	H.yangi_oyin("ochiq")
	if not H.s.chapaqay or not H.s.tugma.has("kamon"): x.append("yangi o'yinda tugma tartibi yo'qoldi")
	print("Qoida interfeys: ", "joyida" if x.is_empty() else "XATO " + str(x))
	quit()

func _topshiriq(H, u: String) -> void: # uzoq qamal kunidagi jang: o'zi tugaydi, garnizon kamayadi, natija dunyoda ko'rinadi, keyingi hamla yengillashadi
	var x := []
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"rejim": "ochiq", "otliq": 1500, "kamonchi": 500, "oltin": 9000, "organdi": true, "dunyo_organdi": true}, true)
	H.s.kuch["buxoro"] = 600
	A.och("jang", {"joy": "buxoro", "ish": u})
	var j = A.joriy
	await process_frame
	if j.qm: x.append("topshiriqda devor bor")
	j.call("boshla")
	j.avto_qoy(true)
	var jm: int = H.jami()
	for n in 200 * 20:
		await process_frame
		if u != "otish" and j.ish.ulush < 0.3 and j.bosqich == "jang" and j.kadr % 40 == 0: for g in j._tak_guruh(): if g.hol in ["kut", "yol"]: j._yubor(g, j.ish.joyi)
		if j.bosqich == "tamom": break
	var hol: int = j.ish.holat()
	var vaqt: float = j.vaqt
	if j.bosqich != "tamom": x.append("topshiriq tugamadi")
	for n in 60: await process_frame
	if not H.meniki("buxoro") and H.garnizon("buxoro") >= 600: x.append("garnizon kamaymadi")
	if H.jami() < jm - 110 or H.jami() > jm: x.append("yo'qotish noto'g'ri %d -> %d" % [jm, H.jami()])
	if H.qamal_kuni("buxoro") != 1 and not H.meniki("buxoro"): x.append("qamal kuni yozilmadi")
	if hol > 0 and int(H.s.qamal.usul.get(u, 0)) != 1: x.append("usul yozilmadi")
	H.qamal_q = ["buxoro", "sinov"]
	A.och("dunyo")
	for n in 10: await process_frame
	if not H.qamal_q.is_empty() or A.joriy.ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "O'zim boraman").size() != 3: x.append("qamal oynasi ochilmadi")
	H.s.qamal = {"joy": "buxoro", "kun": 3, "oxir": H.s.kun, "usul": {"och": 2, "suv": 1, "otish": 2}}
	A.och("jang", {"joy": "buxoro"})
	j = A.joriy
	await process_frame
	j.call("boshla")
	await process_frame
	if j.qm.hol.count(2) != 2: x.append("yoriq ochilmadi %s" % j.qm.hol)
	if j.guruh.filter(func(g): return g.tomon == 1 and g.ruh > 75.0).size(): x.append("och qolgan himoyachi ruhi tushmadi")
	print("Qoida topshiriq %s: %s, natija %d, %.0f s, garnizon 600 -> %d, biz %d -> %d" % [u, "joyida" if x.is_empty() else "XATO " + str(x), hol, vaqt, H.garnizon("buxoro"), jm, H.jami()])
	quit()

func _taktika(H, k: String) -> void: # guruhlar reja bo'yicha baravar yuradi, oxirida hamma uradi; boshqa buyruq rejani to'xtatadi
	var T = load("res://kod/taktika.gd")
	var x := []
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 900, "kamonchi": 300, "oltin": 5000, "organdi": true}, true)
	A.och("jang", {"joy": "ilyos"})
	var j = A.joriy
	await process_frame
	j.call("boshla")
	for n in 20: await process_frame
	seed(5)
	var sabab: String = j.taktika(k)
	if sabab: x.append(sabab)
	var eng_q := 0
	var farq := 0.0
	var tutun := 0
	var vaqt := 0.0
	var jipslik := 0.0
	for n in 100 * 20:
		await process_frame
		tutun = maxi(tutun, j.tut._l.size())
		if j.tak == "" or j.bosqich != "jang": break
		vaqt = j.vaqt
		eng_q = maxi(eng_q, j.tak_q)
		if k == "saf" and j.tak_q >= 1: # bir chiziq: guruhlar oldinga-orqaga chiqib ketmaydi
			var l: Array = j._tak_guruh().filter(func(g): return g.tur == "otliq" and g.hol == "reja").map(func(g): return g.mar.dot(j.tak_o[1]))
			if l.size() > 1: farq = maxf(farq, l.max() - l.min())
	if j.tak != "": x.append("reja tugamadi")
	if eng_q < 1: x.append("bosqichlar yurmadi")
	if farq > 14.0: x.append("saf buzildi: %.1f m" % farq)
	if tutun == 0: x.append("otishda chang va tutun yo'q")
	if k == "saf" and j.bosqich == "jang": # boshqa buyruq rejani bekor qiladi
		if j.taktika("saf") == "":
			j._buyruq("chekin")
			if j.tak != "" or j._tak_guruh().any(func(g): return g.amr != "chekin" or g.hol == "reja"): x.append("buyruq rejani to'xtatmadi")
	if j.taktika("charx") == "" and j._tak_guruh().filter(func(g): return g.tur == "kamonchi").is_empty(): x.append("kamonchisiz charxpalak")
	print("Qoida taktika %s: %s, bosqich %d/%d, %.0f s, chiziqdan chiqish %.1f m, tutun %d, biz %.0f%% ular %.0f%%" % [k, "joyida" if x.is_empty() else "XATO " + str(x), eng_q, j.tak_q, vaqt, farq, tutun, 100.0 * j.kuch(0), 100.0 * j.kuch(1)])
	quit()

func _olchov(H) -> void: # Sozlamalar -> Sinov: sekinlashib borayotgan telefonda ham sinovlar to'g'ri solishtiriladi; oxirida o'yin joyiga qaytadi
	var x := []
	var O = load("res://kod/olchov.gd")
	var l := []
	for i in O.SONI: # telefon qizib, har o'lchovda 5% sekinlashadi; 3-sinov ikki barobar yengil
		var ms: float = (20.0 if i != 5 else 10.0) * (1.0 + 0.05 * i)
		l.append({"nom": "n%d" % i, "fps": 1000.0 / ms, "ms": ms, "sekin": ms, "skript": 1.0, "chiz": 1.0, "gpu": 1.0, "uch": 1.0, "buy": 1.0})
	var y: Array = O.yig(l)
	if y.size() != O.TUR.size() or absf(y[3].ms / y[0].ms - 0.5) > 0.01 or absf(y[6].ms / y[0].ms - 1.0) > 0.01: x.append("solishtirish noto'g'ri")
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"grafika": 1, "boshlangan": true, "kun": 77}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	var s: Dictionary = H.s
	var o = O.new()
	o.kut = 0.05
	o.uzun = 0.15
	o.isit = 0.1
	o.call("boshla", A)
	for i in 400:
		await process_frame
		if o.natija.size(): break
	if o.natija.size() != 7: x.append("sinov tugamadi")
	else:
		if o.natija[0].skript <= 0.0 and DisplayServer.get_name() != "headless": x.append("skript o'lchanmadi")
		await o._yop()
	if not is_same(H.s, s) or A.joriy == null: x.append("o'yin joyiga qaytmadi")
	print("Qoida olchov: ", "joyida" if x.is_empty() else "XATO " + str(x))
	quit()

func _rejim(H) -> void: # Hikoya va Ochiq dunyo alohida saqlanadi; voqea bir marta; eski hujum belgisi yo'qoladi
	var x := []
	H.s = H.YANGI.duplicate(true)
	H.yangi_oyin("hikoya")
	H.s.oltin = 777
	if H.s.qissa.ochiq.is_empty(): x.append("hikoyada voqea yo'q")
	H.yangi_oyin("ochiq")
	H.s.oltin = 111
	for i in 30: H.qissa().kun_otdi()
	if H.s.qissa.ochiq.size() or not H.yoqolgan("qaroqchi"): x.append("ochiq dunyoda ssenariy bor")
	if H.rejim("hikoya").is_empty() or not H.rejim_och("hikoya") or H.s.oltin != 777 or H.s.rejim != "hikoya": x.append("hikoya saqlanmadi")
	if not H.rejim_och("ochiq") or H.s.oltin != 111: x.append("ochiq dunyo saqlanmadi")
	H.s.qissa.bolgan["ona"] = [1, 0]
	H.s.kun = 400
	if H.qissa().mumkin().any(func(v): return v[0] == "ona"): x.append("voqea takrorlandi")
	H.s.yurish = [{"dan": "samarqand", "ga": "kesh", "davlat": "mogul", "n": 50, "kun": 400}]
	H.egalla("samarqand")
	if H.s.yurish.size(): x.append("eski hujum qoldi")
	var eski: Dictionary = H.YANGI.duplicate(true) # 0.50 saqlovi: rejimi yozilmagan
	eski.erase("rejim")
	for k: String in H.Olam.J.joy.keys().slice(0, 40): eski.egalik[k] = "temur"
	FileAccess.open(H.FAYL, FileAccess.WRITE).store_string(JSON.stringify(eski))
	H.s = H.YANGI.duplicate(true)
	H.yukla()
	if H.s.rejim != "ochiq": x.append("eski saqlov hikoyaga tushdi")
	print("Qoida rejim: ", "joyida" if x.is_empty() else "XATO " + str(x))
	quit()

func _shaxs(H) -> void: # Temurning o'zi: tajriba, imorat, josus, oziq, oila, hamroh, yakun, boblar va sahnalar ma'lumoti
	H.s = H.YANGI.duplicate(true)
	H.sinov = true
	H.Olam.yukla()
	var S = load("res://kod/shaxs.gd")
	var B = load("res://kod/boblar.gd")
	H.s.merge({"otliq": 3000, "oltin": 100000}, true)
	if S.tajriba(3) != 1 or S.tajriba(4) != 0 or S.tajriba(1) != 1: print("XATO: tajriba ", S.x())
	var b0: int = H.shahar_boji("kesh")
	var p0: int = H.posbon("kesh")
	if S.qur("kesh", "bozor") or S.qur("kesh", "devor"): print("XATO: qurilmadi")
	H.s.soliq = false
	if H.posbon("kesh") != p0 + 350: print("XATO: devor ", H.posbon("kesh"), " ", p0)
	if S.qur("samarqand", "bozor") == "": print("XATO: begona shaharga qurildi")
	var g0: int = H.garnizon("samarqand")
	S.josus("ombor", "samarqand", 0.0)
	if absi(H.garnizon("samarqand") - int(g0 * 0.75)) > 1: print("XATO: ombor ", g0, " ", H.garnizon("samarqand"))
	S.josus("darvoza", "samarqand", 0.0)
	if not S.darvoza_ochiq("samarqand") or S.darvoza_ochiq("buxoro"): print("XATO: darvoza")
	var o0: int = H.s.oltin
	if not "qo'lga" in S.josus("darvoza", "buxoro", 1.0) or H.s.oltin >= o0: print("XATO: josus omadsiz")
	H.s.joyim = [60000.0, 60000.0] # uyidan juda uzoqda
	S.x().oziq = 1
	S.oziq_kun()
	var n0: int = H.jami()
	S.oziq_kun()
	if H.jami() >= n0: print("XATO: ochlik")
	H.s.joyim = []
	for k in S.HAMROH: S.x().hamroh[k] = 1
	S.sana("yarador", 8)
	S.sanoqni_kor()
	if not S.sodiq("dovud") or S.sodiq("joku"): print("XATO: hamroh topshirig'i")
	H.kunlar(45)
	if S.x().bola.size() != 4: print("XATO: farzandlar ", S.x().bola.size())
	S.x().voris = "Shohruh"
	for i in 9:
		S.tarbiya("Shohruh", "ilm")
		S.x().bola[3].kun = -9
	if S.voris_kuchi() != 9: print("XATO: tarbiya ", S.voris_kuchi())
	if S.yakun().size() != 2: print("XATO: yakun")
	for k in H.TURLAR: if S.narx(k) < 1: print("XATO: narx")
	H.s.shaxs = JSON.parse_string(JSON.stringify(H.s.shaxs)) # saqlovdan keyin sonlar kasr bo'lib keladi
	var yt := func(nom: String) -> Array: return S.yutuqlar().filter(func(y): return y[0] == nom)[0]
	var yt0: int = yt.call("Birinchi g'alaba")[2]
	S.jang_tugadi(false, 10, "husayn", 0)
	S.jang_tugadi(true, 10, "husayn", 0)
	if yt.call("Birinchi g'alaba")[2] != yt0 + 1: print("XATO: yutuq g'alabani sanamadi")
	if S.qobil("jang") != 0 or S.kerak() < 3 or S.bino("kesh", "devor") != 1: print("XATO: saqlovdan keyin")
	var Sah = load("res://kod/sahnalar.gd")
	var Odam = load("res://kod/jangchilar.gd").ODAM
	var hiss: Array = load("res://kod/yuz.gd").HISS.keys() + ["baqir"]
	for k in B.B:
		var b: Dictionary = B.B[k]
		if b.has("sahna") and not Sah.S.has(b.sahna) or b.has("keyin") and not Sah.S.has(b.keyin): print("XATO: bob sahnasi ", k)
		if b.has("mashq") and not load("res://kod/mashq.gd").TUR.has(b.mashq): print("XATO: bob mashqi ", k)
		if b.has("jang") and not H.Olam.J.davlat.has(b.jang[0]): print("XATO: bob davlati ", k)
		for d in b.muk.get("kuch", {}): if not H.Olam.J.joy.has(d): print("XATO: bob joyi ", d)
	B.maslahat()
	var ovozsiz := 0
	for k in Sah.S:
		var x: Dictionary = Sah.S[k]
		for a in x.odam: if not Odam.has(a[1].left(-1)): print("XATO: sahna modeli ", k, " ", a[1])
		for g in x.gap:
			if g[0] >= x.odam.size() or not g[2] in hiss: print("XATO: sahna gapi ", k, " ", g)
			if not FileAccess.file_exists(Sah.ovoz(x.odam[g[0]][4], g[1])): ovozsiz += 1
	for k in ["mironshoh", "boyazid", "xoin"]:
		var t: Dictionary = load("res://kod/qissa.gd").tarif({"k": k, "joy": "kesh", "kun": 1, "d": {"kim": 1}})
		if t.t.size() != 3 or t.nom == "Keksa ona": print("XATO: voqea ", k)
	print("shaxs: %d sahna, ovozi yo'q gaplar %d, yakun: %s" % [Sah.S.size(), ovozsiz, S.yakun()[0]])
	quit()

func _bob(H, k: String) -> void: # tarixiy bob boshidan oxirigacha: sahna -> jang -> mukofot -> keyingi ekran. "dunyo": dunyodagi voqea sahnasi va qaytish
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	H.sinov = true
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 5000, "kamonchi": 2500, "sovut": 3, "oltin": 9000, "boshlangan": true, "organdi": true, "dunyo_organdi": true}, true)
	for i in 5: await process_frame
	var B = load("res://kod/boblar.gd")
	if k == "dunyo":
		A.och("dunyo")
		while not (A.joriy and A.joriy.get("tayyor")): await process_frame
		H.asosiy.och("sahna", {"k": "hoji", "voqea": {"k": "hoji", "joy": "kesh", "kun": 1, "d": {}}, "keyin": ["dunyo", {}]})
	else: B.boshla(k)
	var iz := []
	for i in 20 * 330:
		await process_frame
		var j = A.joriy
		if not j or not is_instance_valid(j): continue
		var nom: String = j.get_script().resource_path.get_file()
		if iz.is_empty() or iz[-1] != nom: iz.append(nom)
		if j.get("tayyor") == false: continue
		if nom == "sahna.gd":
			if not j.tugadi: j._tugat()
			for b in j.find_children("*", "Button", true, false): if j.tugadi and b.is_visible_in_tree() and not b.disabled and b.name != "otkaz":
				b.pressed.emit()
				break
		elif nom == "jang.gd":
			if j.bosqich == "reja":
				j.boshla()
				j.avto_qoy(true)
			elif j.bosqich == "tamom":
				var b: Array = j.find_children("*", "Button", true, false).filter(func(x): return x.is_visible_in_tree())
				if b: b[-1].pressed.emit()
		elif iz.size() > 1: break
	print("bob %s: %s, tugagan %s, qoldi %d" % [k, " -> ".join(iz), B.tugagan(k), H.jami()])
	if iz.size() < 2 or iz[-1] == "sahna.gd" or iz[-1] == "jang.gd": print("XATO: bob oxiriga yetmadi")
	quit()

func _mashq(H, tur: String) -> void: # maxsus o'yin: boshlanadi, haqiqiy qo'shin saqlanadi, g'alaba sharti ishlaydi
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.sinov = true
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 777, "kamonchi": 55, "oltin": 500, "organdi": true}, true)
	A.och("mashq", {"mashq": tur})
	var j = A.joriy
	for n in 5: await process_frame
	j.boshla()
	for c in j.ui.get_children(): if c is ColorRect: c.queue_free()
	for n in 60: await process_frame
	if j.bosqich != "jang": print("XATO: boshlanmadi yoki darrov tugadi ", j.bosqich)
	if H.s.otliq == 777 or H.asl_qoshin.get("otliq", 0) != 777: print("XATO: mashq qo'shini ", H.s.otliq)
	var bos := func(p: Vector2) -> void: j.hud.joy = (p - j.tp).normalized().rotated(j.kyon)
	for n in 2400:
		if j.bosqich != "jang": break
		match tur:
			"kopkari":
				if j.uloq.men: bos.call(j.MARRA)
				else:
					bos.call(j.uloq.p)
					if j.tp.distance_to(j.uloq.p) < 4.0: j.zarba_ber()
			"yakka":
				var p = j.pahlavon()
				bos.call(p.p)
				if n % 25 == 0: j.zarba_ber(n % 50 == 0)
				j.qalqon = n % 25 > 14
			"tungi": bos.call(j.DARVOZA)
			"ov":
				j.lochin_sol()
				if j.mol: j.kamon_ot()
				var e = j._eng_yaqin(200.0)
				if e: bos.call(e.p)
			"nishon":
				if j.mol: j.kamon_ot()
				var e = j._eng_yaqin(200.0)
				if e: bos.call(e.p)
			"oquv":
				match j.qadam_n:
					0: j.hud.joy = Vector2(0, -1)
					1: j.kyon += 0.02
					2: j.kamon_ot()
					3:
						j.hud.joy = Vector2.ZERO
						if not j.tmin_y and not j.tpiy: j.ot_tugma()
					4: if not j.tmin_y and j.tpiy: j.ot_tugma()
					5:
						if n % 200 == 0: j._buyruq("hujum")
						var e = j._eng_yaqin(300.0)
						if e: bos.call(e.p)
						j.zarba_ber()
			"askar":
				var e = j._eng_yaqin(300.0)
				if e: bos.call(e.p)
				j.zarba_ber()
		await process_frame
	print("%s: %s, vaqt %.0f, ball %d, ularniki %d, o'quv %d, jon %.0f, sezilish %.2f" % [tur, j.bosqich, j.vaqt, j.ball, j.ularniki, j.qadam_n, j.tjon, j.bezov])
	if j.bosqich == "jang": j.tamom(true)
	if tur == "kopkari" and j.ball == 0: print("XATO: uloqni marraga eltib bo'lmadi")
	if H.s.otliq != 777 or H.s.kamonchi != 55 or H.asl_qoshin: print("XATO: qo'shin qaytmadi ", H.s.otliq)
	for n in 60: await process_frame
	quit()

func _istehkom(H) -> void: # chapar, handaq, yaradorni olib chiqish; qamalda ochiq darvoza va devorga chiqish
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.sinov = true
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"otliq": 120, "kamonchi": 40, "oltin": 5000, "organdi": true}, true)
	A.och("jang", {"joy": "ilyos"})
	var j = A.joriy
	await process_frame
	j.istehkom = {"chapar": 1, "handaq": 1}
	j.boshla()
	if H.s.oltin != 5000 - 180: print("XATO: istehkom narxi ", H.s.oltin)
	if j._panoh(Vector2(0, j.chiziq + 5), Vector2(0, j.chiziq - 40), 0) > 0.5 or j._panoh(Vector2(0, j.chiziq + 5), Vector2(0, j.chiziq + 40), 0) < 1.0: print("XATO: chapar")
	if not j._handaqda(Vector2(0, j.chiziq - 7)) or j._handaqda(Vector2(0, j.chiziq)): print("XATO: handaq")
	var y
	for a in j.hamma: if a.g.tomon == 0 and a.kim < 0 and not a.sarkarda: y = a
	y.olim = 1.0
	y.p = Vector2(70, 92)
	j.tp = Vector2(69, 92)
	for g in j.guruh: g.hol = "kut"
	for a in j.hamma: if a.g.tomon == 1: a.p = Vector2(-90, -90)
	if j.yarador_bor() != y: print("XATO: yarador ko'rinmadi")
	j.yarador_ol()
	for n in 20: await process_frame
	if j.qutqar != 1 or j.yarador: print("XATO: yarador qutqarilmadi ", j.qutqar)
	A.och("qarorgoh")
	for n in 5: await process_frame
	H.shaxs().x().josus["samarqand"] = 99
	A.och("jang", {"joy": "samarqand"})
	j = A.joriy
	for n in 3: await process_frame
	j.boshla()
	for n in 5: await process_frame
	if not j.qm.yol_bor(): print("XATO: josus ochgan darvoza yopiq")
	j.qm.narvon_qoy(30.0)
	j.tp = Vector2(30, -36)
	j.ot = [Vector2(34, -30), 0.0, 0.0, 0.0]
	j.tpiy = true
	if not j.qm.ustida(30.0): print("XATO: 30 da devor yo'q")
	j.ot_tugma()
	for n in 60:
		j.tjon = 100.0
		await process_frame
	if not j.tdev or absf(j.tdevh - 7.5) > 0.1 or j._ttom() != 2: print("XATO: devorga chiqmadi ", j.tdev, j.tdevh)
	j.hud.joy = Vector2(1, 0).rotated(j.kyon)
	for n in 60:
		j.tjon = 100.0
		await process_frame
	if absf(j.tp.x - 30.0) < 3.0 or absf(j.tp.y + 42.0) > 1.3: print("XATO: devorda yurish ", j.tp)
	print("istehkom: bajarildi ", j.tp)
	quit()

func _binolar(H) -> void: # 0.54: har o'lka shahri o'z ko'rinishida; qamalda uch bino ham olinmaguncha g'alaba yo'q
	H.Olam.yukla()
	var W = load("res://kod/dunyo.gd")
	var x := []
	var soni := {}
	for k: String in H.Olam.J.joy: soni[W.uslub(k)] = soni.get(W.uslub(k), 0) + 1
	for u: String in W.USLUB:
		if not soni.has(u): x.append("shahri yo'q uslub " + u)
		for d: String in W.USLUB[u][1]: if not H.Olam.J.davlat.has(d): x.append("noma'lum davlat " + d)
		for uz in ["", "_uzoq"]: if not ResourceLoader.exists("res://model/obida_%s%s.glb" % [u, uz]): x.append("model yo'q " + u)
	if W.uslub("dehli") != "hind" or W.uslub("samarqand") != "saroy" or W.uslub("toshkent") != "": x.append("uslub noto'g'ri")
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"rejim": "ochiq", "boshlangan": true, "otliq": 900, "kamonchi": 200, "kun": 30, "organdi": true}, true)
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	for q: Array in [[1, 9000], [5, 300], [30, 9000], [300, 9000], [300, 40000]]: # holdan toygan garnizon: bo'sh guruh chiqmasin
		H.s.kuch["buxoro"] = q[0]
		H.s.otliq = q[1]
		A.och("jang", {"joy": "buxoro"})
		for i in 3: await process_frame
		if A.joriy.guruh.any(func(g): return g.a.is_empty()) or A.joriy.guruh.filter(func(g): return g.tomon == 1).is_empty(): x.append("bo'sh guruh: garnizon %d" % q[0])
	H.s.otliq = 900
	H.s.kuch["buxoro"] = 400
	A.och("jang", {"joy": "buxoro"})
	for i in 5: await process_frame
	var j = A.joriy
	j.boshla()
	j.qm.darvoza_och(true)
	if j.bin.b.size() != 3 or j.guruh.filter(func(g): return g.bino).size() != 3: x.append("bino yoki soqchisi kam")
	for g in j.guruh: if g.tomon == 1: for a in g.a: a.olim = 0.0
	for i in 60: await process_frame
	if j.bosqich != "jang": x.append("binolar olinmay jang tugadi")
	var t := 0
	while j.bosqich == "jang" and t < 20 * 120:
		t += 1
		await process_frame
	var ol: int = j.bin.b.filter(func(q): return q.ol).size()
	if ol < 3 or t > 20 * 70: x.append("faqat %d bino olindi" % ol)
	print("Qoida binolar: %s; o'z qo'shini uch binoni %d soniyada oldi %s" % [soni, t / 20, x if x else "joyida"])
	if x: print("XATO: ", x)
	quit()

func _havo(H) -> void: # 0.55: ob-havo, kamera rejimlari, o'q yomg'iri, jangni qayta ko'rish
	H.Olam.yukla()
	var x := []
	H.s = H.YANGI.duplicate(true)
	H.s.merge({"rejim": "ochiq", "boshlangan": true, "otliq": 300, "kamonchi": 400, "organdi": true}, true)
	var son := [0, 0, 0]
	for i in 3000:
		H.s.kun = 1 + i / 8
		H.s.soat = fposmod(i * 3.0, 24.0)
		for k in ["samarqand", "marv"]:
			var h: Vector2 = H.havo(H.Olam.joy(k))
			if h.y > 0.4: son[int(h.x)] += 1
			if h.x == 1.0 and (k == "marv" or H.fasl_nomi() == "qish"): x.append("noto'g'ri yomg'ir " + k)
			if h.x == 2.0 and k == "samarqand": x.append("Samarqandda qum bo'roni")
			if h.y < 0.0 or h.y > 1.0: x.append("kuch chegaradan chiqdi")
	if son[1] < 200 or son[2] < 400 or son[1] > 1500 or son[2] > 1500: x.append("ob-havo soni %s" % [son])
	H.s.kun = 8 # bo'ron kuni
	H.s.soat = 9.5
	var A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	A.och("jang", {"joy": "marv"})
	for i in 5: await process_frame
	var j = A.joriy
	j.boshla()
	if j.yer.hv.x != 2.0 or not j.yer.qor.visible or not j.yer.xira(): x.append("bo'ron jangga o'tmadi")
	for r in 4: # kamera rejimlari
		H.s.kamera = r
		j.kuz = H.KAM[r]
		for i in 20: await process_frame
		var uz: float = Vector2(j.kam.position.x, j.kam.position.z).distance_to(j.tp)
		if (uz > 0.5) == (r == 3) or not j.kam.position.is_finite(): x.append("kamera %d uzoqligi %.1f" % [r, uz])
	H.s.kamera = 1
	for g in j.guruh: if g.tomon == 1: for a in g.a: a.jon = 400.0
	var n := 0
	while j.salvo_sabab() != "" and j.bosqich == "jang" and n < 1200:
		if n % 100 == 0: j._buyruq("hujum")
		n += 1
		await process_frame
	var oq: int = j.oqlar.size()
	j.salvo()
	if j.oqlar.size() < oq + 8: x.append("o'q yomg'iri otilmadi %d" % j.oqlar.size())
	if j.salvo_sabab() == "": x.append("o'q yomg'iri darrov takrorlanadi")
	for g in j.guruh: if g.tomon == 1: for a in g.a: a.jon = 1.0
	j.avto_qoy(true)
	n = 0
	while j.bosqich == "jang" and n < 20 * 150:
		n += 1
		await process_frame
	if j.bosqich == "jang": x.append("jang tugamadi")
	var d := Control.new()
	A.add_child(d)
	var kk: int = j.tkr.k.size()
	j.tkr.och(d)
	for i in 120: await process_frame
	if d.visible or j.is_processing() or kk < 10: x.append("qayta ko'rish ochilmadi %d" % kk)
	j.tkr.ui.find_children("*", "Button", true, false)[0].pressed.emit()
	for i in 3: await process_frame
	if not d.visible or not j.is_processing(): x.append("qayta ko'rish yopilmadi")
	var y := {}
	for q in x: y[q] = 1
	x = y.keys()
	print("Qoida havo: ochiq/yomg'ir/qum %s, qayta ko'rish %d kadr %s" % [son, kk, x if x else "joyida"])
	if x: print("XATO: ", x)
	quit()
