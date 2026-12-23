extends SceneTree
# godot --headless --fixed-fps 20 --script asbob/sinov.gd -- <taktika> : jangni ekransiz o'ynatadi va qoidalarni tekshiradi
func _initialize() -> void: _yur.call_deferred()
func _yur() -> void:
	var tak := OS.get_cmdline_user_args()
	var H = load("res://kod/holat.gd")
	if tak[0] == "qoida": return _qoida(H)
	var A = load("res://asosiy.tscn").instantiate()
	root.add_child(A)
	A.set_process(false)
	H.s = H.YANGI.duplicate(true)
	var joy: String = tak[1]
	var son := int(tak[2])
	H.s.merge({"otliq": int(son * 0.75), "kamonchi": son - int(son * 0.75), "obro": 60 if son > 20 else 10}, true)
	if tak[0].ends_with("husayn"): H.s.merge({"ittifoq": true, "husayn": 80}, true)
	A.och("jang", {"joy": joy})
	var j = A.joriy
	await process_frame
	for g in j.guruh: # reja
		if g.tomon == 1 or g.husayn: continue
		if tak[0].begins_with("togri"): g.yol = PackedVector2Array([g.langar, Vector2(g.langar.x * 0.3, 0), Vector2(0, -58)])
		elif tak[0].begins_with("tepalik"): # tepalikda saf tortib, botqoq ortida kutish
			for t: Vector4 in j.yer.tepalar.slice(0, 1): if g.tur == "kamonchi": g.langar = Vector2(t.x, t.y)
			for i in g.a.size(): g.a[i].p = g.langar + j._orin(g, i, g.a.size())
	j.boshla()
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
		if tak[0].contains("hujum") and n == 700: j._buyruq("hujum")
		await process_frame
	var biz := 0
	for g in j.guruh: if g.tomon == 0 and not g.husayn: biz += g.tirik
	print("%-22s %s %3d ga %3d: %s, omon %d, %d soniya, Temur jon %d" % [tak[0], joy, son, j.dushman_jami, "GALABA" if j.kuch(1) <= 0.0 else ("yutqazdi" if j.bosqich == "tamom" else "TUGAMADI!"), biz, n / 20, j.tjon])
	if j.bosqich == "jang": quit(1)
	else: quit()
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
	t.call(H.soni("qaroqchi") == 12, "yengilgan raqib kuchayadi")
	H.s.oltin = 0
	H.yakunla("soliqchi", {"galaba": false, "otliq": 0, "kamonchi": 0, "yaralandi": true})
	t.call(H.jami() == 3 and H.s.obro >= 0, "hammasidan ayrilsa ham 3 sodiq askar qoladi")
	H.s.ittifoq = true
	H.yakunla("husayn", {"galaba": true, "otliq": 3, "kamonchi": 0, "yaralandi": false})
	t.call(not H.s.ittifoq and not H.husayn_tirik(), "yengilgan Husayn ittifoqchi bo'lolmaydi")
	H.saqla()
	var k: Dictionary = H.s.duplicate(true)
	H.s = H.YANGI.duplicate(true)
	H.yukla()
	t.call(H.s.kun == k.kun and H.s.otliq == k.otliq and H.s.yengilgan.size() == 2, "saqlash va yuklash")
	var f := FileAccess.open(H.FAYL, FileAccess.WRITE)
	f.store_string("{buzuq")
	f.close()
	H.yukla()
	var Y = load("res://kod/yangilash.gd")
	t.call(not Y.yaroqli({"versiya": 9}) and not Y.yaroqli(null), "chala yangilanish rad etiladi")
	print("Qoidalar: tamom")
	quit()
