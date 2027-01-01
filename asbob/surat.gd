extends SceneTree
# xvfb-run godot --script asbob/surat.gd -- <papka> : ekranlarni rasmga oladi (saqlovni diskka yozmaydi)
var d: String
var A: Node
func _initialize() -> void: _yur.call_deferred()
func _kut(n: int) -> void:
	RenderingServer.render_loop_enabled = false # oraliq kadrlar chizilmaydi: ancha tez
	for i in n: await process_frame
func _ol(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 2: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(d + "/" + n + ".jpg", 0.88)
	print("rasm ", n, "  uchburchak ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), "  chaqiriq ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  video xotira ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0), " MB")
func _yur() -> void:
	d = OS.get_cmdline_user_args()[0]
	var faqat := OS.get_cmdline_user_args().slice(1)
	A = load("res://oyin.tscn").instantiate()
	root.add_child(A)
	var H = load("res://kod/holat.gd")
	H.s = H.YANGI.duplicate(true)
	A.set_process(false)
	await _kut(14)
	if faqat.is_empty() or "ui" in faqat:
		await _ol("1menyu")
		H.s.merge({"otliq": 22, "kamonchi": 9, "oltin": 300}, true)
		A.och("qarorgoh")
		await _kut(20)
		await _ol("2qarorgoh")
		A.och("xarita")
		await _kut(4)
		await _ol("3xarita")
		A.joriy._tanla("anqara")
		await _kut(3)
		await _ol("3b")
		A.och("qarorgoh")
		await _kut(3)
		A.joriy._yollash()
		await _kut(3)
		await _ol("3c")
	if "ui" in faqat: return quit()
	for f: String in faqat:
		if f.begins_with("saf"):
			await _saf(f)
			return
	if "xarita" in faqat:
		H.s.merge({"egalik": {"samarqand": "temur", "buxoro": "temur"}, "nishon": "hirot", "otliq": 40}, true)
		A.och("xarita")
		await _kut(4)
		A.joriy._tanla("anqara")
		await _kut(4)
		await _ol("x1")
		A.joriy.k = A.joriy.kamk
		A.joriy._joyla()
		A.joriy._yop()
		await _kut(2)
		await _ol("x2")
		A.och("dunyo")
		await _kut(20)
		A.joriy._joy_oyna("hirot")
		await _kut(3)
		await _ol("x3")
		paused = false
		A.joriy._toda_oyna(A.joriy.todalar[0], true)
		await _kut(3)
		await _ol("x4")
		return quit()
	if faqat.size() and faqat[0].begins_with("d_"): # d_joy_masofa_burchak[_kun][_soat][_piyoda|qadam|iz|gulxan] : ochiq dunyoda shu joy oldida; joy o'rnida x,z: aniq nuqta
		var q: PackedStringArray = faqat[0].split("_")
		H.s.merge({"otliq": 14, "kamonchi": 6, "dunyo_organdi": true, "nishon": "hirot"}, true)
		var W = load("res://kod/dunyo.gd")
		W.Olam.yer_yukla()
		if q.size() > 4: H.s.kun = int(q[4])
		if q.size() > 5: H.s.soat = float(q[5])
		var nuqta := q[1].split_floats(",")
		var a: float = (0.0 if nuqta.size() > 1 else W.darvoza(q[1])) + deg_to_rad(float(q[3]))
		var p: Vector2 = Vector2(nuqta[0], nuqta[1]) if nuqta.size() > 1 else W.Olam.joy(q[1]) + Vector2(sin(a), cos(a)) * float(q[2])
		H.s.joyim = [p.x, p.y]
		A.och("dunyo")
		var j: Node = A.joriy
		j.tyon = a
		j.kyon = a
		j.hud.joy = Vector2(0, -1)
		await _kut(40)
		var u := q[6] if q.size() > 6 else ""
		if u == "qadam":
			j.hud.joy = Vector2(0, -0.35)
			await _kut(40)
		elif u == "iz": # yurib o'tgan izga orqaga qarab
			j.hud.joy = Vector2(0, -0.7)
			await _kut(60)
			j.hud.joy = Vector2.ZERO
			j.kyon += PI
			j.kqol = 1.0
			await _kut(12)
		elif u == "sakra": # sakrash lahzasi, yondan
			await _kut(60)
			j.kyon = j.tyon + 1.1
			j.kqol = 1e9
			j._buyruq("sakra")
			await _kut(8)
		elif u == "qush": # oldida qarg'alar uchadi
			for i in 40: if j.qush.joy == Vector2.INF or Vector2(-sin(j.tyon), -cos(j.tyon)).dot((j.qush.joy - j.tp).normalized()) < 0.96: j.qush._qon(j.tp, j.tv)
			while j.qush.uch < 0.9: await process_frame
		elif u == "yem": # otga o't berish
			j.hud.joy = Vector2.ZERO
			j._buyruq("ot")
			await _kut(80)
			H.s.kuch_ot = 5.0
			j._buyruq("yem")
			j.kyon = j.otyon + 1.2
			j.kqol = 1e9
			await _kut(45)
		elif u == "jang": # yo'lda ikki davlat jangi
			for i in 60:
				if j.todalar.any(func(t): return t.has("raqib")): break
				j._begona_jang()
			j.toxta = 1e9
			for t in j.todalar:
				if not t.has("raqib"): continue
				var m: Vector2 = (t.p + t.raqib.p) / 2.0
				j.hud.joy = Vector2.ZERO
				j.tp = m + Vector2(34, 0)
				j.tyon = PI / 2
				j.kyon = PI / 2 - 0.25
				j.kqol = 1e9
				break
			await _kut(150)
		elif u == "qoshin": # ortidagi katta qo'shin
			H.s.otliq = 4000
			await _kut(300)
			j.hud.joy = Vector2.ZERO
			j.kyon = j.tyon + PI - 0.35
			j.kqiya = 0.25
			j.kqol = 1e9
			await _kut(30)
		elif u != "":
			j.hud.joy = Vector2.ZERO
			j._buyruq("ot")
			await _kut(80)
			j.hud.joy = Vector2(0.5, -0.6)
			await _kut(50)
			j.hud.joy = Vector2.ZERO
			if u == "gulxan": j._buyruq("olov")
			await _kut(40)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("h_"): # h_min | h_tush | h_yur | h_yugur | h_sakra | h_otsakra | h_chop | h_ozi: Temurning harakati yondan, 8 lahza
		var u: String = faqat[0].substr(2)
		H.s.merge({"otliq": 3, "kamonchi": 0, "dunyo_organdi": true, "kun": 95, "soat": 10.0}, true)
		var W = load("res://kod/dunyo.gd")
		W.Olam.yer_yukla()
		var p: Vector2 = W.eshik("kesh") + Vector2(60, 330)
		H.s.joyim = [p.x, p.y]
		A.och("dunyo")
		var j: Node = A.joriy
		j.hud.visible = false
		j.hamroh.clear()
		await _kut(30)
		var otda := u in ["tush", "otsakra", "chop"]
		if not otda:
			j._buyruq("ot")
			await _kut(60)
		if u == "min": j._buyruq("ot")
		if u in ["yur", "yugur", "sakra", "chop", "otsakra"]: j.hud.joy = Vector2(0, -0.6 if u == "yur" else -1.0)
		if u in ["yugur", "chop"]: j._buyruq("chop")
		if u in ["yur", "yugur", "sakra"]: await _kut(30)
		if u in ["chop", "otsakra"]: await _kut(90)
		if u in ["sakra", "otsakra"]: j._buyruq("sakra")
		if u == "tush": j._buyruq("ot")
		if u == "ozi": j.ot_kut = 0.0
		for k in 8:
			j.kyon = (j.otyon if u in ["min", "tush", "ozi"] else j.tyon) + (-1.9 if u in ["min", "tush"] else -1.4)
			j.kqol = 1e9
			await _kut({"min": 7, "tush": 4, "yur": 3, "yugur": 2, "chop": 2, "ozi": 24}.get(u, 3))
			await _ol(faqat[0] + str(k))
		return quit()
	if faqat.size() and faqat[0].begins_with("a_"): # a_joy_ish_masofa : shahar odamlari yaqindan (ish: quv, top, kocha, dala, gap, don, otla, suruv, varrak)
		var q: PackedStringArray = faqat[0].split("_")
		var W = load("res://kod/dunyo.gd")
		H.s.merge({"otliq": 5, "kamonchi": 3, "dunyo_organdi": true, "kun": 95, "soat": 9.0}, true)
		W.Olam.yer_yukla()
		var c: Vector2 = W.Olam.joy(q[1])
		H.s.joyim = [c.x + 120.0, c.y + 60.0]
		A.och("dunyo")
		var j = A.joriy
		j.toxta = 1e9
		j.hud.visible = false
		for i in 60: await process_frame
		j.tp = j.aho.joylar[q[1]].od.filter(func(o): return o.ish == q[2] or o.get("hol", "") == q[2])[0].p + Vector2(0.75, 0.66) * (float(q[3]) + 6.0) + Vector2(4, -4)
		for i in 40: await process_frame
		var od: Array = j.aho.joylar[q[1]].od.filter(func(o): return o.ish == q[2] or o.get("hol", "") == q[2])
		var m := Vector2.ZERO
		for o: Dictionary in od.slice(0, 7): m += o.p / mini(7, od.size())
		if q[2] in ["kocha", "otir", "gap", "ish", "dala", "otla", "varrak"]: m = od[0].p
		var y: float = W.Olam.bal(m.x, m.y)
		var kj := Vector3(m.x, y + 1.7, m.y) + Vector3(0.75, 0, 0.66) * float(q[3])
		j.set_process(false)
		j.kam.position = Vector3(kj.x, W.Olam.bal(kj.x, kj.z) + 1.9, kj.z)
		j.kam.look_at(Vector3(m.x, y + 0.9, m.y))
		j._yer_tanla()
		j._chiz(0.0)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("k_"): # k_joy_model_masofa_burchak[_balandlik] : shu joyga yaqin, shu modeldagi qishloq (model "=": shaharning o'zi); balandlik berilsa tepadan
		var q: PackedStringArray = faqat[0].split("_")
		var W = load("res://kod/dunyo.gd")
		H.s.merge({"otliq": 5, "kamonchi": 3, "dunyo_organdi": true, "kun": 95, "soat": 9.0}, true)
		W.Olam.yer_yukla()
		var qs := load("res://kod/dunyo.gd").new() as Node3D
		qs.mah = load("res://kod/mahalla.gd").new()
		qs._qishloqlar()
		print("QISHLOQ soni ", qs.qishloqlar.size())
		var m: Vector2 = W.Olam.joy(q[1])
		var ro: Array = qs.qishloqlar.values().filter(func(x): return x[2] == q[2])
		ro.sort_custom(func(a, b): return a[0].distance_to(m) < b[0].distance_to(m))
		if q[2] == "=": ro = [[m, W.darvoza(q[1])]]
		if q[2] == "suv": # shaharga eng yaqin daryo
			var e := Vector2.INF
			for z in range(-150, 151): for x in range(-150, 151):
				var s := m + Vector2(x, z) * 10.0
				if W.Olam.tur(s.x, s.y).x > 0.3 and s.distance_to(m) < e.distance_to(m) and s.distance_to(m) > 120.0: e = s
			ro = [[e, 0.6]]
		var c: Vector2 = ro[0][0]
		var a: float = ro[0][1] + deg_to_rad(float(q[4]))
		var p := c + Vector2(sin(a), cos(a)) * float(q[3])
		qs.free()
		H.s.joyim = [p.x, p.y]
		A.och("dunyo")
		A.joriy.tyon = a
		A.joriy.kyon = a
		A.joriy.kqiya = 0.16
		A.joriy.kqol = 1e9
		if q.size() > 5:
			var km := Camera3D.new()
			km.far = 4200.0
			A.joriy.add_child(km)
			km.look_at_from_position(Vector3(p.x, W.Olam.bal(p.x, p.y) + float(q[5]), p.y), Vector3(c.x, W.Olam.bal(c.x, c.y), c.y) if q[2] == "=" or float(q[5]) > 20.0 else Vector3(p.x - sin(a) * 20.0, W.Olam.bal(p.x, p.y) + float(q[5]) * 0.8, p.y - cos(a) * 20.0))
			km.current = true
		await _kut(60)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("m_"): # m_joy_kattalik : xarita shu joy ustida
		H.s.nishon = ""
		A.och("xarita")
		A.joriy.k = A.joriy.kamk * float(faqat[0].get_slice("_", 2))
		A.joriy.m = load("res://kod/olam.gd").joy(faqat[0].get_slice("_", 1))
		A.joriy._joyla()
		await _kut(4)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("o_"): # o_tur : yo'ldagi odamlar Temurning oldida
		H.s.merge({"otliq": 14, "kamonchi": 6, "dunyo_organdi": true}, true)
		A.och("dunyo")
		var j: Node = A.joriy
		for i in 3000: if j.odamlar.size() < 1 or j.odamlar[-1].tur != faqat[0].get_slice("_", 1): j._odam_qosh(30.0, 9000.0)
		var o: Dictionary = j.odamlar[-1]
		j.odamlar = [o]
		j.toxta = 1e9
		var f := Vector2(-sin(j.tyon), -cos(j.tyon))
		o.p = j.tp + f * 15.0 - f.orthogonal() * 3.0
		o.hol = "yol"
		o.uy = o.p
		o.yon = j.tyon + 1.9
		o.oy = 0.2
		await _kut(16)
		print("odam: ", o.tur, " ", o.hol, " ", o.son)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("q_"): # q_joy_soniya_x_z_burchak_usul: qamalning shu lahzasi
		var q: PackedStringArray = faqat[0].split("_")
		H.s.merge({"otliq": 80, "kamonchi": 30, "oltin": 900, "organdi": true}, true)
		A.och("jang", {"joy": q[1]})
		var j: Node = A.joriy
		await _kut(3)
		j.jihoz = {"manjaniq": 3, "narvon": 6, "taran": 1}
		for g in j.guruh:
			if g.tomon == 0 and g.tur == "otliq" and q[6] != "tosh": g.yol = PackedVector2Array([g.langar, Vector2((24.0 if g.langar.x >= 0 else -24.0) if q[6] == "narvon" else 0.0, -34)])
			j._tasma(g)
		await _kut(3)
		if q[2] == "0":
			await _ol(faqat[0])
			return quit()
		j.boshla()
		RenderingServer.render_loop_enabled = false
		for n in int(q[2]) * 24:
			j.tp = Vector2(float(q[3]), float(q[4]))
			j.tjon = 100.0
			j.kyon = deg_to_rad(float(q[5]))
			j.tyon = j.kyon
			j.kqol = 1.0
			if j.bosqich == "jang": await process_frame
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("l_"): # l_joy_askar_soniya_x_z_burchak: katta qo'shin (soniya "r": reja, manfiy: tepadan)
		var q: PackedStringArray = faqat[0].split("_")
		H.s.merge({"otliq": int(int(q[2]) * 0.75), "kamonchi": int(int(q[2]) * 0.25), "yengilgan": {"ilyos": int(q[2]) / 250}, "oltin": 900, "organdi": true}, true)
		A.och("jang", {"joy": q[1]})
		var j: Node = A.joriy
		await _kut(3)
		if q[3] != "r":
			j.boshla()
			for g in j.guruh: if g.tomon == 0: g.hol = "hujum"
			for n in absi(int(q[3])) * 24:
				j.tp = Vector2(float(q[4]), float(q[5]))
				j.tjon = 100.0
				j.kyon = deg_to_rad(float(q[6]))
				j.tyon = j.kyon
				j.kqol = 1.0
				await process_frame
			if int(q[3]) < 0: j.tepadan(true)
			if q.size() > 8: # kamera uzoqligi va qiyaligi
				j.kuz = float(q[7])
				j.kqiya = float(q[8])
				j.kqol = 9.0
			await _kut(2)
		await _ol(faqat[0])
		return quit()
	if faqat.size() and faqat[0].begins_with("t_"): # t_joy_soniya : tepadan ko'rinish
		var q: PackedStringArray = faqat[0].split("_")
		H.s.merge({"otliq": 66, "kamonchi": 24, "oltin": 900, "organdi": true}, true)
		A.och("jang", {"joy": q[1]})
		var j: Node = A.joriy
		await _kut(3)
		j.boshla()
		await _kut(int(q[2]) * 24)
		await _ol(faqat[0] + "a")
		j.tepadan(true)
		j._tepa_bos(j.guruh[0].mar)
		for i in 5: j.guruh[0].yol.append(j.guruh[0].mar + Vector2(-6 * i, -11 * i - 6))
		j._tepa_qoy()
		j._tasma(j.guruh[0])
		await _kut(3)
		await _ol(faqat[0])
		for y: float in [0.35, 0.65, 1.0]:
			j.yaq = y
			j.tep_m = j.guruh[0].mar
			j._tepa_kamera()
			await _kut(2)
			await _ol(faqat[0] + "y%d" % (y * 100))
		return quit()
	if faqat.size() and faqat[0].begins_with("saroy"): # saroy[_sark|_elchi|_nishon]
		H.Olam.yukla()
		H.s.merge({"otliq": 9000, "kamonchi": 900, "oltin": 9000, "boshlangan": true, "egalik": {"samarqand": "temur", "buxoro": "temur", "hirot": "temur", "termiz": "temur", "marv": "temur"}}, true)
		for x: Array in [["mogul", "tahdid", "samarqand"], ["usmonli", "ittifoq", "hirot"], ["min", "sulh", "marv"]]: H.elchi_kel(x[0], x[1] if x[0] == "mogul" else "sulh", {"joy": x[2]})
		A.och("saroy")
		var j: Node = A.joriy
		await _kut(30)
		if faqat[0].ends_with("sark"): j._sarkardalar()
		if faqat[0].ends_with("elchi"): j._elchilar()
		if faqat[0].ends_with("nishon"): j._nishon(0)
		await _kut(4)
		await _ol(faqat[0])
		return quit()
	if "kunduz" in faqat or "shom" in faqat:
		H.s.merge({"otliq": 24, "kamonchi": 8}, true)
		A.och("jang", {"joy": "samarqand" if "kunduz" in faqat else "soliqchi"})
		await _kut(3)
		A.joriy.boshla()
		A.joriy.hud.joy = Vector2(0.3, -1)
		await _kut(110)
		await _yaqin(faqat[0])
		return
	H.s.merge({"otliq": 66, "kamonchi": 24, "ittifoq": true, "husayn": 70}, true)
	A.och("jang", {"joy": "ilyos"})
	var j: Node = A.joriy
	await _kut(4)
	for x: Array in [[0, [Vector2(-34, 58), Vector2(-60, 40), Vector2(-62, 10), Vector2(-50, -30), Vector2(-20, -56)]], [2, [Vector2(34, 58), Vector2(46, 30), Vector2(40, 0)]]]:
		j.guruh[x[0]].yol = PackedVector2Array(x[1])
		j._tasma(j.guruh[x[0]])
	await _kut(4)
	await _ol("4reja")
	if "reja" in faqat:
		j._natija(true, {"yaralandi": true}, {"yoqotish": 12, "oltin": 450, "asir": 26, "ketdi": 0})
		await _kut(3)
		await _ol("4b")
		return quit()
	j.boshla()
	await _kut(50)
	await _ol("5boshlanish")
	j.hud.joy = Vector2(0.0, -1)
	await _kut(60)
	await _ol("6yugurish")
	j.kyon += 1.35
	RenderingServer.render_loop_enabled = false
	for q in 12:
		j.kqol = 1.0
		await process_frame
	await _ol("6yon")
	for i in 5:
		RenderingServer.render_loop_enabled = false
		for k in 45:
			if j.mol: # eng yaqin dushmanga burilamiz
				var m: Vector2 = j.mol.p - j.tp
				j.kyon = lerp_angle(j.kyon, atan2(-m.x, -m.y), 0.1)
				j.hud.joy = Vector2(0, -1) if m.length() > 3.0 else Vector2(0, -0.2)
				if m.length() < 5.0: j.zarba_ber()
				elif k == 20: j.kamon_ot()
			await process_frame
		await _ol("7jang%d" % i)
	quit()

func _yaqin(n: String) -> void: # yon tomondan yaqin kadr: model va qadamni tekshirish uchun
	await _ol("8" + n)
	var j: Node = A.joriy
	j.hud.hide()
	for i in 4:
		await _kut(4)
		j.set_process(false)
		var q := Vector3(j.tp.x, j.yer.bal(j.tp.x, j.tp.y) + 1.3, j.tp.y)
		j.kam.position = q + Vector3([4.2, -3.6, 3.0, 0.4][i], 0.9, [0.6, -2.4, 3.0, -4.6][i])
		j.kam.look_at(q)
		await _ol("8%s%d" % [n, i])
		j.set_process(true)
	j.set_process(false)
	var bk := Vector3(j.tp.x, j.yer.bal(j.tp.x, j.tp.y) + 2.4, j.tp.y) + Vector3(-sin(j.tyon), 0, -cos(j.tyon)) * 0.0
	for i in 2:
		var o := Vector3(-sin(j.tyon + [0.5, -1.1][i]), 0.08, -cos(j.tyon + [0.5, -1.1][i])) * 1.25
		j.kam.fov = 45
		j.kam.position = bk + o
		j.kam.look_at(bk)
		await _ol("9%s%d" % [n, i])
	for a in j.hamma: # eng yaqin askarning yuzi
		if a.g.tomon == 0 and a.olim < 0.0:
			var q := Vector3(a.p.x, j.yer.bal(a.p.x, a.p.y) + 2.35, a.p.y)
			j.kam.position = q + Vector3(-sin(a.yon + 0.5), 0.1, -cos(a.yon + 0.5)) * 1.7
			j.kam.look_at(q)
			j.tp = a.p + Vector2(4, 4)
			j._askarlar(0.0)
			await _ol("9%saskar" % n)
			break
	quit()

func _saf(f: String) -> void: # model ko'rigi: saf_<tur>_<daraja>_<masofa>_<burchak>_<ko'z balandligi>
	var q := f.split("_")
	A.joriy.queue_free()
	await _kut(2)
	var y: Node3D = load("res://kod/yer.gd").new()
	root.add_child(y)
	y.qur(77, "kunduz")
	var j: Node3D = load("res://kod/jangchilar.gd").new()
	root.add_child(j)
	for r in 2: j.qosh(q[1], r, 40, 0.0)
	var k := Camera3D.new()
	root.add_child(k)
	k.make_current()
	k.fov = 40.0
	var m := float(q[3])
	var b := deg_to_rad(float(q[4]))
	var h := float(q[5])
	k.position = Vector3(0, y.bal(0, 0) + h + m * 0.08, m)
	k.look_at(Vector3(0, y.bal(0, 0) + h, 0))
	for kd in 3:
		j.boshla()
		for i in 8 if q[1] != "temur" else 1:
			var a: float = (i % 8 - 3.5) * m * 0.165 if q[1] != "temur" else 0.0
			j.chiz("%s%d" % [q[1], int(i >= 4)], int(q[2]), a, y.bal(a, 0), 0, PI + b, 1.0, 0, 0, 0.72 + fmod(i * 0.0831 + float(q[6]) * 0.0177, 0.43), i * 0.13, float(q[7]) if q.size() > 7 else 0.0, 0.0, 0.0)
		j.tugat()
		await process_frame
	await _ol(f)
	quit()
