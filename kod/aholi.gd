extends Node3D
# Qishloq va shahar odamlari: ko'chada yurganlar, dalada ketmon chopayotganlar, o'ynayotgan bolalar, mol, tovuq va itlar.
# Eng yaqin ikki joyniki jonli hisoblanadi; tunda va qaroqchi kelganda hamma uyida
const Mahalla = preload("res://kod/mahalla.gd")
const Olam = preload("res://kod/olam.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const H = preload("res://kod/holat.gd")
const TOLA := {"tovuq": 0.9, "xoroz": 0.9, "it": 5.0, "sigir": 3.2, "qoy": 3.0, "echki": 3.0, "tuya": 3.0}
const CHAQQON := {"it": 6.0, "sigir": 1.3, "qoy": 3.6, "echki": 4.2, "tuya": 1.0} # burilish tezligi, rad/s: faqat bosh qaragan tomonga yuradi
var d: Node3D # dunyo sahnasi
var joylar := {} # nom -> {od: odamlar, top, varrak...}
var top_m: MeshInstance3D
var var_m: MeshInstance3D
var ip_m: MeshInstance3D

func _ready() -> void:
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

func _nuqta(kocha: Array, u: float) -> Vector2: # ko'cha bo'ylab u metrdagi nuqta, oxirida ortiga qaytadi
	var L := 0.0
	for i in range(1, kocha.size()): L += Vector2(kocha[i][0], kocha[i][1]).distance_to(Vector2(kocha[i - 1][0], kocha[i - 1][1]))
	u = pingpong(u, L)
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

func _tuz(k: String) -> Dictionary: # shu joyning odamlari: har safar bir xil
	var j: Dictionary = d.mah.joylar[k]
	var q: Dictionary = j.q
	var g := RandomNumberGenerator.new()
	g.seed = hash(k)
	var x := {"j": j, "od": [], "quv": 0, "top": Vector3.INF, "tv": Vector3.ZERO, "burul": Basis()}
	var katta: bool = q.R > 150.0
	var dasht: bool = q.dala.is_empty()
	var ona := Mahalla.dunyo(j, 0.0, 34.0 if not katta else 96.0) # bolalar maydoni: qishloq oldida, shaharda darvoza ko'chasida
	x.maydon = ona
	x.top_joy = Mahalla.dunyo(j, 22.0, 24.0) if not katta else Mahalla.dunyo(j, 27.0, q.kocha[1][0][1] if q.kocha.size() > 1 else 104.0)
	var qosh := func(tur: String, ish: String, p: Vector2, bo: float, m := {}) -> Dictionary:
		var o := {"tur": tur + "0", "ish": ish, "p": p, "v": Vector2.ZERO, "yon": g.randf() * TAU, "f": g.randf() * 9.0, "r": g.randf_range(0.72, 1.15), "bo": bo, "u": g.randf() * 200.0, "t": g.randf_range(0.0, 6.0), "uy": p, "zb": 0.0}
		o.merge(m, true)
		if Olam.tur(p.x, p.y).x < 0.2: x.od.append(o) # daryoda odam turmaydi
		return o
	for i in (26 if katta else 9): # ko'chada yurganlar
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
	for o: Dictionary in x.od:
		if o.ish != "kocha": continue
		var L: float = x.kocha[o.k].L
		o.u = pingpong(o.u, L)
		o.merge({"uyi": g.randf() * L, "ishi": g.randf() * L, "hol": "", "t": 0.0}, true)
		if g.randf() < 0.65: # yarmidan ko'pi allaqachon ishining ustida
			var n := _niyat(x, o)
			var l := _nuqta(q.kocha[o.k], n[1])
			o.merge({"u": n[1], "hol": n[0], "t": randf() * n[2], "p": Mahalla.dunyo(j, l.x + n[3], l.y + 1.0)}, true)
	var dl: Array = q.dala.filter(func(e): return int(e[2]) in [0, 2, 3, 4, 6])
	for i in mini(5, dl.size()): # dalada ishlayotganlar
		var e: Array = dl[g.randi() % dl.size()]
		var lx := g.randf_range(-e[3], e[3])
		var lz := g.randf_range(-e[4], e[4])
		qosh.call("ketmonchi", "dala", Mahalla.dunyo(j, e[0] + lx, e[1] + lz), g.randf_range(0.95, 1.05))
	for i in 7: qosh.call("qiz" if i % 3 == 2 else "bola", "quv", ona + Vector2.from_angle(i * 0.9) * g.randf_range(2.0, 7.0), g.randf_range(0.60, 0.76)) # quvlashmachoq
	for i in 5: qosh.call("bola", "top", x.top_joy + Vector2.from_angle(i * 1.25) * 5.0, g.randf_range(0.62, 0.78))
	qosh.call("bola", "varrak", ona + Vector2(11, 3).rotated(-j.a), 0.74)
	for i in (3 if not dasht else 5):
		var o: Array = dl[g.randi() % dl.size()] if not dl.is_empty() else [g.randf_range(-70, 70), g.randf_range(55, 85), 0, 6, 6]
		qosh.call("sigir", "otla", Mahalla.dunyo(j, o[0] + o[3] + 1.8, o[1] + g.randf_range(-6, 6)), g.randf_range(0.88, 1.02))
	var qr := Mahalla.dunyo(j, -46.0 if not katta else -30.0, 62.0 if not katta else 120.0)
	for i in (3 if dasht else 0): qosh.call("tuya", "otla", Mahalla.dunyo(j, g.randf_range(-75, 75), g.randf_range(60, 90)), g.randf_range(0.94, 1.04))
	for i in (22 if dasht else 12): qosh.call("echki" if i % 4 == 3 else "qoy", "suruv", qr + Vector2(g.randfn(0.0, 3.5), g.randfn(0.0, 3.5)), g.randf_range(0.85, 1.05), {"cho": qr})
	qosh.call("yolovchi", "gap", qr + Vector2(6, 2), 1.0)
	qosh.call("it", "it", qr + Vector2(4, 4), 1.08)
	for i in 9:
		var t := Mahalla.dunyo(j, (-9.0 if i < 5 else 14.0) + g.randf_range(-2, 2), (18.0 if not katta else 104.0) + g.randf_range(-2, 2))
		qosh.call("xoroz" if i % 5 == 0 else "tovuq", "don", t, g.randf_range(0.95, 1.15))
	for i in 2: qosh.call("it", "it", Mahalla.dunyo(j, 4.0 - i * 24.0, 27.0 if not katta else 108.0), g.randf_range(0.92, 1.08))
	x.top = Vector3(x.top_joy.x, Olam.bal(x.top_joy.x, x.top_joy.y) + 1.0, x.top_joy.y)
	return x

func chiz(dt: float, kp: Vector2, kf: Vector2) -> void:
	var kerak := []
	if d.yer.tun <= 0.5:
		for k: String in d.mah.yaqin.slice(0, 2):
			var j: Dictionary = d.mah.joylar[k]
			if j.c.distance_to(d.tp) < j.q.R + 90.0 and not d.todalar.any(func(t): return t.davlat == "qaroqchi" and t.p.distance_to(j.c) < 90.0): kerak.append(k)
	for k: String in joylar.keys(): if not k in kerak: joylar.erase(k)
	for m in [top_m, var_m, ip_m]: m.visible = false
	for i in kerak.size():
		var k: String = kerak[i]
		if not joylar.has(k): joylar[k] = _tuz(k)
		var x: Dictionary = joylar[k]
		_top(x, dt, i == 0)
		if i == 0 and d.kadr % 120 == 0: _tugildi(x, k)
		var n := 0
		for o: Dictionary in x.od:
			var uz: float = o.p.distance_to(d.tp)
			n += 1
			if uz < 25.0 or (uz < 170.0 and (d.kadr + n) % 4 == 0): _yur(x, o, dt if uz < 25.0 else dt * 4.0, uz, i == 0, dt)
			elif uz < 170.0: # uzoqdagisi to'rt kadrda bir o'ylaydi, orada to'g'ri yuradi
				if o.ish != "varrak" and o.ish != "dala": o.p += o.v * dt
				if o.ish == "varrak" and i == 0: _varrak(o)
			if uz < 230.0 and (uz < 16.0 or (o.p - kp).dot(kf) > (o.p - kp).length() * 0.4): # kadrda bo'lsagina
				var a: String = o.tur.left(-1)
				if o.get("hol", "") == "otir" or o.get("orom", false): d.jch.odam_amal = ["otir", 1.0, clampf(minf(o.t, 1.0), 0.0, 1.0)]
				elif o.ish == "dala" or o.get("hol", "") == "ish": d.jch.odam_amal = ["ish", o.zb, 1.0]
				elif o.get("hol", "") == "shod": d.jch.odam_amal = ["gap", fmod(d.sek * 0.45 + o.r, 1.0), 1.0]
				elif o.ish == "kocha":
					if o.get("suhbat", false) and o.hol == "gap": d.jch.odam_amal = ["gap", fmod(d.sek * 0.17 + o.r * 7.0, 1.0), smoothstep(-0.2, 0.3, sin(d.sek * 0.45 + o.r * 20.0))]
				elif o.ish == "gap" or o.get("tur_", false): d.jch.odam_amal = ["gap", fmod(d.sek * 0.17 + o.u, 1.0), smoothstep(-0.2, 0.3, sin(d.sek * 0.45 + o.u))] # navbat bilan gapirishadi
				d._ot_chiz(o.tur, o.p, o.yon, o.r, o.f, o.get("qad", o.v.length()), kp, kf, TOLA.get(a, 3.6 if o.bo < 0.85 else 4.4), uz > 60.0, o.zb if TOLA.has(a) else 0.0, 0.0, o.bo)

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
	if o.bo < 0.85: # bola: bozorga, uyga yoki katta odamning yoniga chopadi
		return ["gap" if randf() < 0.6 else "tur", randf() * kx.L, randf_range(3.0, 12.0), yon]
	var s: float = H.s.soat
	var ish := 1.0 if s > 6.0 and s < 11.5 or s > 14.0 and s < 17.5 else 0.3
	var bozor := 1.0 if s > 9.0 and s < 16.0 else 0.35
	var uy := 1.2 if s > 17.0 or s < 6.5 or s > 11.5 and s < 14.0 else 0.35
	var tan := randf() * (ish + bozor + uy + 0.9)
	if tan < ish: return ["ish", o.ishi, randf_range(18.0, 45.0), 1.7]
	if tan < ish + bozor: return ["gap", clampf(kx.bozor + randf_range(-3.0, 3.0), 0.0, kx.L), randf_range(14.0, 40.0), yon]
	if tan < ish + bozor + uy: return ["otir", o.uyi, randf_range(15.0, 40.0), -1.8]
	if randf() < 0.5: return ["tur", clampf(kx.quduq + randf_range(-1.5, 1.5), 0.0, kx.L), randf_range(6.0, 12.0), yon]
	var mezbon: Array = x.od.filter(func(b): return b != o and b.ish == "kocha" and b.k == o.k and b.get("hol", "") in ["gap", "otir", "ish"])
	return ["gap", clampf(mezbon.pick_random().u + 1.0, 0.0, kx.L) if mezbon.size() else kx.bozor, randf_range(10.0, 25.0), yon] # tanishini ko'rgani boradi

func _tugildi(x: Dictionary, k: String) -> void: # shu qishloqda bola tug'ildi: qo'shnilar o'sha uyga yig'iladi
	var b: Array = H.tugilish(k)
	if b.is_empty(): return
	var y: Array = b[-1]
	d.hud.xabar("%s: bir xonadonda %s tug'ildi, ismini %s qo'yishdi" % [Olam.J.joy[k].nom if Olam.J.joy.has(k) else "Qishloqda", "qiz" if y[2] else "o'g'il", y[1]], true)
	var ota: Array = x.od.filter(func(o): return o.ish == "kocha" and o.bo >= 0.85)
	if ota.is_empty(): return
	var yaqin := func(q: Vector2) -> bool: return q.distance_to(d.tp) < 150.0 # chiz() 170 m dan naridagilarni yurgizmaydi
	var uyda: Array = ota.filter(func(o):
		var l := _nuqta(x.j.q.kocha[o.k], o.uyi)
		return absf(o.u - o.uyi) < 90.0 and yaqin.call(o.p) and yaqin.call(Mahalla.dunyo(x.j, l.x, l.y)))
	var uy: Dictionary = (uyda if uyda else ota).pick_random()
	for o: Dictionary in ota:
		if o != uy and (o.k != uy.k or absf(o.u - uy.uyi) > 90.0): continue # ota-onaning o'zi albatta boradi
		o.hol = ""
		o.t = 0.0
		o["niyat"] = ["shod", clampf(uy.uyi + randf_range(-3.5, 3.5), 0.0, x.kocha[o.k].L), randf_range(25.0, 45.0), randf_range(-2.0, 2.0)]

func _yur(x: Dictionary, o: Dictionary, dt: float, uz: float, korin: bool, yd: float) -> void: # yd: shu kadrning o'zi
	var ist := Vector2.ZERO # xohlagan tezligi
	var tez := 3.0 # shu tezlikda yo'nalishini o'zgartiradi
	o.t -= dt
	var qoch: Vector2 = o.p - d.tp
	match o.ish:
		"kocha": # maqsadli hayot: niyat qiladi, boradi, ishini qiladi, keyin yangi niyat
			if o.hol != "" and o.t < 0.0: o.hol = "" # ishi tugadi
			if o.hol == "" and not o.has("niyat"): o["niyat"] = _niyat(x, o)
			if o.hol == "":
				var n: Array = o.niyat # [ish, ko'cha metri, davomi, yondan siljish]
				var du: float = n[1] - o.u
				var qadam: float = absf(o.tz) * dt
				if o.t < -240.0: du = 0.0 # yo'li to'silgan: boshqa niyat qiladi
				o.u = move_toward(o.u, n[1], qadam if o.p.distance_to(o.get("nuq", o.p)) < 5.0 else 0.0)
				var l := _nuqta(x.j.q.kocha[o.k], o.u)
				var m := Mahalla.dunyo(x.j, l.x + (1.3 * signf(du) if absf(du) > 2.0 else n[3]), l.y + 1.0)
				o["nuq"] = m
				ist = ((m - o.p) * 1.2).limit_length(absf(o.tz) * 1.25)
				if absf(du) < 0.1 and (o.p.distance_to(m) < 0.6 or o.t < -240.0):
					o.hol = n[0]
					o.t = n[2]
					o.erase("niyat")
			else:
				var qar: Dictionary = {}
				if o.hol == "gap": # yonidagi odamga yuzlanib gaplashadi; hech kim bo'lmasa kutadi
					for b: Dictionary in x.od: if b != o and b.ish == "kocha" and b.v.length() < 0.3 and b.p.distance_to(o.p) < 4.5 and (qar.is_empty() or b.p.distance_to(o.p) < qar.p.distance_to(o.p)): qar = b
				o["suhbat"] = not qar.is_empty()
				if o.suhbat:
					var f: Vector2 = qar.p - o.p
					o.yon = lerp_angle(o.yon, atan2(-f.x, -f.y), minf(1.0, 4.0 * dt))
					if f.length() > 1.8: ist = f.normalized() * 0.7
				elif o.hol == "ish": o.zb = fmod(o.zb + dt * 0.5, 1.0)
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
			if o.p.distance_to(o.uy) > 5.0: o.yon = atan2(o.p.x - o.uy.x, o.p.y - o.uy.y)
		"quv": # quvlashmachoq: bittasi quvadi, tegsa navbat almashadi
			var men: int = x.od.find(o)
			if x.quv <= 0 or x.quv >= x.od.size() or x.od[x.quv].ish != "quv": x.quv = men
			var qv: Dictionary = x.od[x.quv]
			if qv == o:
				var eng: Dictionary = {}
				for b: Dictionary in x.od: if b.ish == "quv" and b != o and b.get("dam", 0.0) <= 0.0 and (eng.is_empty() or b.p.distance_to(o.p) < eng.p.distance_to(o.p)): eng = b
				if not eng.is_empty():
					ist = (eng.p - o.p).normalized() * 3.7
					if eng.p.distance_to(o.p) < 0.95:
						o["dam"] = 2.5
						x.quv = x.od.find(eng)
			else:
				var f: Vector2 = o.p - qv.p
				ist = f.normalized() * 3.5 if f.length() < 6.0 else Vector2.from_angle(d.sek * 0.5 + o.u) * 0.7
			o["dam"] = maxf(0.0, o.get("dam", 0.0) - dt)
			var m: Vector2 = o.p - x.maydon
			if m.length() > 8.0: ist = (ist - m.normalized() * (m.length() - 7.0) * 2.0).limit_length(3.6)
			tez = 9.0
		"top": # to'pga eng yaqini chopib borib tepadi, qolgani joy oladi
			var b := Vector2(x.top.x, x.top.z)
			var eng := true
			for e: Dictionary in x.od: if e.ish == "top" and e != o and e.p.distance_to(b) < o.p.distance_to(b) - 0.2: eng = false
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
					for b: Dictionary in x.od: if b.ish == "suruv":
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
	if o.bo < 0.85 or o.ish == "kocha": # tez kelayotgan otdan chetlanadi
		var tz: float = d.tv.length()
		if tz > 4.0 and uz < 4.0 + tz * 0.5 and qoch.dot(d.tv) > 0.0: ist = d.tv.orthogonal().normalized() * signf(d.tv.orthogonal().dot(qoch) + 0.01) * 4.0
	if uz < 25.0 and (d.kadr + int(o.u)) % 2 == 0 and o.ish != "dala": for b: Dictionary in x.od: if b != o and absf(b.p.x - o.p.x) < 0.7 and absf(b.p.y - o.p.y) < 0.7: ist += (o.p - b.p).normalized() * 1.6
	var tur: String = o.tur.left(-1)
	var buril := 0.0
	if CHAQQON.has(tur): # to'rt oyoqli: avval buriladi, yonlama sirg'almaydi
		var farq := wrapf(atan2(-ist.x, -ist.y) - o.yon, -PI, PI) if ist.length() > 0.15 else 0.0
		buril = clampf(farq * 4.0, -CHAQQON[tur], CHAQQON[tur])
		o.yon = wrapf(o.yon + buril * dt, -PI, PI)
		o.v = Vector2(-sin(o.yon), -cos(o.yon)) * move_toward(o.v.length(), ist.length() * clampf(1.2 - absf(farq) * 0.6, 0.0, 1.0), tez * dt)
	else: o.v = o.v.move_toward(ist, tez * dt)
	o["qad"] = maxf(o.v.length(), absf(buril) * 0.3 * o.bo) # joyida burilganda ham oyoq almashtiradi
	if o.ish == "gap" and o.v.length() < 0.2: o.v = Vector2.ZERO
	var yp: Vector2 = o.p + o.v * yd
	if Olam.tur(yp.x, yp.y).x > 0.25: # suvga kirmaydi, ortiga qaytadi
		if o.ish == "kocha": o.t = minf(o.t, -241.0) if o.hol == "" else o.t
		o.v = Vector2.ZERO
		return
	o.p = d._sig(yp, o.yon, o.ish == "otla")
	var s: float = o.v.length()
	if s > 0.25 and o.ish != "dala" and not CHAQQON.has(tur): o.yon = lerp_angle(o.yon, atan2(-o.v.x, -o.v.y), minf(1.0, 7.0 * dt))
	o.f = fmod(o.f + dt * (Jangchilar.tort(tur, o.qad, TOLA[tur], o.bo) if TOLA.has(tur) else Jangchilar.odam(s, o.bo, 3.6 if o.bo < 0.85 else 4.4)), 64.0)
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
