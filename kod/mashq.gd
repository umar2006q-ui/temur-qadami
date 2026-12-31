extends "res://kod/jang.gd"
# Maxsus o'yinlar: jang maydoni, ot, qilich va kamon o'sha, qoidasi boshqa. param: {mashq: turi, bob: kod/boblar.gd kaliti yoki yo'q}
# oquv - o'quv jangi, askar - oddiy yigit bo'lib jang, yakka - olishuv, tungi - yashirin kirish, ov - ov va lochin, nishon - kamon musobaqasi, kopkari - uloq
const TUR := {
	"oquv": ["Ilk mashg'ulot", "kunduz", 8.5, 5, {"otliq": 8, "kamonchi": 4}], "askar": ["Safdagi yigit", "shom", 17.0, 120, {"otliq": 90, "kamonchi": 20, "nayzachi": 10, "qalqonchi": 10}],
	"yakka": ["Yakkama-yakka", "kunduz", 10.0, 9, {"otliq": 8}], "tungi": ["Tungi kirish", "shom", 21.0, 9, {"otliq": 1}], "ov": ["Ov", "kunduz", 7.6, 16, {"otliq": 3}], "nishon": ["Kamon musobaqasi", "kunduz", 11.0, 12, {"otliq": 4}],
	"kopkari": ["Ko'pkari", "kunduz", 10.0, 9, {"otliq": 3}]}
const VAQT := {"ov": 100.0, "nishon": 60.0, "kopkari": 200.0}
const MARRA := Vector2(-8, 44)
const DARVOZA := Vector2(0, -74)
var tur := ""
var asl := {} # haqiqiy qo'shin: mashqdan keyin qaytadi
var ball := 0
var ularniki := 0
var qadam_n := 0 # o'quv qadami
var bas := 0.0 # qadam bajarilgach kutish
var uloq := {"men": false, "kim": null, "p": Vector2.ZERO} # men: Temurda; kim: raqib Askar; ikkalasi ham yo'q bo'lsa yerda
var uloq_t := 0.0
var bezov := 0.0 # tungi: sezilish 0..1
var alahida := false # tungi: hamma uyg'ondi
var lochin: MultiMeshInstance3D
var loch := {} # {a: nishon, p: Vector3, t}
var loch_kut := 0.0
var marra: MeshInstance3D

func _ready() -> void:
	tur = param.mashq
	var x: Array = TUR[tur]
	for t: String in H.TURLAR:
		asl[t] = H.s[t]
		H.s[t] = x[4].get(t, 0)
	H.asl_qoshin = asl
	param.joy = "toda"
	H.toda = {"id": "mashq", "nom": x[0], "davlat": "qaroqchi", "n": x[3], "karvon": false, "yordam": ""}
	await super()
	joy.nom = x[0]
	yer.vaqt_qoy(x[2])
	if tur in ["ov", "kopkari"]: jch.qosh("echki", 0, 40, yer.namlik)
	oddiy = tur == "askar"
	if oddiy:
		tkal = "otliq0"
		tkalp = "piyoda0"
	for c in ui.get_children(): c.queue_free()
	_boshlanish()

func _boshlanish() -> void:
	var o := Ui.oyna(ui, TUR[tur][0])
	o[1].add_child(Ui.matn({"oquv": "Besh nafar mashq askari qarshingizda. Yozuvlarga qarab bajaring.", "askar": "Bugun siz safdagi oddiy yigitsiz. Buyruqni Temur beradi. Tirik qoling va imkon qadar ko'p yovni yiqiting.",
		"yakka": "Ikki qo'shin jim turibdi. Yov pahlavoni bilan yerda olishasiz. Og'ir zarbasidan chap bering, qalqonini og'ir zarba bilan yoring.",
		"tungi": "Qorovullar aylanib yuribdi. Yugursangiz oyoq tovushi eshitiladi, oldidan o'tsangiz ko'radi. Orqasidan bir zarba bilan jimgina yiqitish mumkin. Darvozaga yeting.",
		"ov": "Kiyik ovlaysiz: 100 soniya. Kamon oting yoki Lochin tugmasini bosib, qushni yaqin kiyikka soling.", "nishon": "60 soniyada iloji boricha ko'p nishonni kamon bilan uring. Ot ustida, chopib!",
		"kopkari": "Uloqni yerdan oling (Qilich tugmasi) va bayroqli marraga olib boring. Chavandozlar tortib oladi. Kim uch marta tashlasa, o'sha g'olib."}[tur], 700, 23))
	o[1].add_child(Ui.tugma("Boshlash", func():
		o[0].queue_free()
		boshla(), 700))
	o[1].add_child(Ui.tugma("Qaytish", _chiqish, 700))

func _chiqish() -> void:
	_qaytar()
	H.asosiy.och("qarorgoh")

func _qaytar() -> void: # haqiqiy qo'shin joyiga keladi
	for t: String in asl: H.s[t] = asl[t]
	asl = {}
	H.asl_qoshin = {}

func _exit_tree() -> void:
	_qaytar()
	super()

func orqaga() -> void:
	if bosqich == "reja": _chiqish()
	elif tepa: tepadan(false)
	else: _chekinish_oynasi()

func _kal(a: Askar) -> void:
	super(a)
	if a.g.tomon == 1:
		if tur == "kopkari": a.kal = "savdogar%d" % a.g.rang

func boshla() -> void:
	super()
	odat = ""
	avto = false
	var y: Array[Guruh] = []
	for g in guruh: if g.tomon == 1: y.append(g)
	match tur:
		"oquv": for g in guruh: if g.tomon == 1: g.hol = "kut"
		"askar":
			avto = true
			tjon = 80.0
			tp = guruh[0].langar + Vector2(4, 2)
			hud.xabar("Temur markazda, bayroq ostida turibdi", true)
		"yakka":
			for g in guruh: g.hol = "betaraf"
			for a in hamma:
				a.p = Vector2(randf_range(-26, 26), 34.0 if a.g.tomon == 0 else -34.0)
				a.g.langar = a.p
				a.piyoda = true
				a.kal = "piyoda%d" % a.g.rang
			for g in guruh: for i in g.a.size(): g.a[i].p = Vector2(-20.0 + i * 5.0, 26.0 if g.tomon == 0 else -26.0)
			var p := pahlavon()
			p.p = Vector2(0, -7)
			p.toliq = 420.0
			p.jon = 420.0
			p.olcham = 1.12
			tp = Vector2(0, 7)
			tpiy = true
			ot = [Vector2(6, 24), 0.4, 0.0, 0.0]
		"tungi":
			tpiy = true
			tp = Vector2(0, 82)
			ot = [Vector2(5, 90), 0.0, 0.0, 0.0]
			kyon = 0.0
			var i := 0
			for a in hamma:
				if a.g.tomon == 0:
					a.p = Vector2(-9, 92)
					continue
				a.piyoda = true
				a.kal = "piyoda1"
				a.jon = 30.0
				a.toliq = 30.0
				a.p = Vector2([-22, 18, -6, 30, -34, 8, -14, 24, 0][i % 9], 56.0 - i * 14.0)
				a.orin = a.p
				a.sarkarda = false
				i += 1
			for g in guruh: g.hol = "betaraf" if g.tomon == 0 else "kut"
			_darvoza_qoy()
		"ov", "nishon", "kopkari":
			var i := 0
			for a in hamma:
				if a.g.tomon == 0:
					a.g.hol = "betaraf"
					a.p = Vector2(-60 - i % 4 * 3, 80)
				else:
					a.sarkarda = false
					a.piyoda = tur != "kopkari"
					a.p = Vector2.from_angle(i * 2.4) * (20.0 + i * 3.4) if tur != "kopkari" else Vector2(-18 + i * 4.5, -26)
					a.olcham = 1.0 if tur != "ov" else 1.25
					a.jon = 40.0 if tur != "nishon" else 10.0
					a.toliq = a.jon
					a.kal = {"nishon": "piyoda1", "ov": "echki0"}.get(tur, a.kal)
					a.orin = a.p
				i += 1
			if tur == "kopkari":
				tp = Vector2(0, 26)
				_marra_qoy()
			else: tp = Vector2(0, 0) if tur == "ov" else Vector2(0, 40)
			toq = 60
	for a in hamma: a.g.mar = a.p
	if tur in ["ov"]:
		lochin = preload("res://kod/qushlar.gd").new()
		lochin.set_process(false)
		lochin.multimesh.visible_instance_count = 1
		lochin.multimesh.set_instance_color(0, Color(0.32, 0.22, 0.13))
		add_child(lochin)

func pahlavon() -> Askar:
	for g in guruh: if g.tomon == 1: return g.a[0]
	return null

func _darvoza_qoy() -> void: # uzoqda qal'a darvozasi va devori: faqat ko'rinishi
	for x: Array in [["qamal_darvoza", 0.0]] + range(1, 7).map(func(i): return ["qamal_devor0", (i - int(i > 3) * 7 + int(i > 3) * 0) * 12.0]):
		var m := MeshInstance3D.new()
		m.mesh = Yer.mesh_ol(load("res://model/%s.glb" % x[0]))
		m.position = Vector3(x[1], yer.bal(x[1], DARVOZA.y) - 0.3, DARVOZA.y - 4.0)
		m.material_override = Yer.tosh_mat()
		add_child(m)
	for i in 4:
		var q := Vector2([-16, 16, -30, 28][i], [-62, -62, -14, 10][i])
		Yer.gulxan(self, Vector3(q.x, yer.bal(q.x, q.y), q.y), 0.6)

func _marra_qoy() -> void:
	marra = MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 5.4
	t.outer_radius = 6.0
	marra.mesh = t
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.85, 0.7)
	marra.material_override = m
	marra.position = Vector3(MARRA.x, yer.bal(MARRA.x, MARRA.y) + 0.05, MARRA.y)
	add_child(marra)

# ---------- Qoidalar ----------
func _otsiz() -> bool: return tur in ["ov", "nishon", "kopkari", "tungi", "yakka"]

func _aql(tomon: int) -> void:
	if not _otsiz() and not (tur == "oquv" and tomon == 1 and qadam_n < 5): super(tomon)

func _guruhlar(dt: float) -> void:
	if not _otsiz(): return super(dt)
	for g in guruh:
		g.tirik = g.a.filter(func(a): return a.olim < 0.0).size()
		g.bayroq.visible = tur == "yakka"
		if g.a.size(): g.mar = g.a[0].p

func _temur_avto() -> Vector2: return Vector2.ZERO if oddiy or _otsiz() else super()

func _oyla(a: Askar, i: int, dt: float) -> void:
	if not _otsiz(): return super(a, i, dt)
	a.nish = null
	a.d = Vector2.ZERO
	a.su = Vector2.ZERO
	if a.g.tomon == 0: return
	var m := tp - a.p
	match tur:
		"ov": # kiyik: yaqinlashsa qochadi, aks holda o'tlab yuradi
			if m.length() < 34.0 or a.jon < a.toliq: a.d = (-m.normalized().rotated(sin(vaqt * 0.7 + a.rang * 40.0) * 0.8) * 9.2 - a.p * 0.03)
			elif fposmod(vaqt * 0.1 + a.rang * 7.0, 1.0) < 0.3: a.d = Vector2.from_angle(a.rang * 90.0 + floorf(vaqt * 0.1)) * 1.1
		"kopkari":
			var m2: Vector2 = MARRA - a.p if uloq.kim == a else (Vector2(uloq.p) - a.p).rotated((i % 3 - 1) * 0.35)
			a.d = m2.normalized() * (7.6 if uloq.kim == a else 8.6)
			for b in hamma: if b != a and b.g.tomon == 1 and b.p.distance_squared_to(a.p) < 6.0: a.su += (a.p - b.p) * 0.8
		"yakka":
			if a != pahlavon() or tolim >= 0.0: return
			var n := 1.7 if fposmod(vaqt, 6.0) < 4.4 else 4.5 # hamla qiladi, keyin nafas rostlab aylanadi
			a.d = m.normalized() * (4.6 if m.length() > n else 0.0) + m.orthogonal().normalized() * (1.3 if n > 2.0 else 0.0)
			a.yon = lerp_angle(a.yon, atan2(-m.x, -m.y), 0.5)
		"tungi": _qorovul(a, m, dt)

func _qorovul(a: Askar, m: Vector2, dt: float) -> void:
	if alahida:
		a.d = m.normalized() * (4.7 if m.length() > 1.6 else 0.0)
		return
	var u := fposmod(vaqt * 0.045 + a.rang * 3.0, 1.0) # o'z yo'lida borib keladi
	var q := a.orin + Vector2(sin(u * TAU) * 13.0, cos(u * TAU * 2.0) * 3.0) - a.p
	a.d = q.normalized() * 1.5 if q.length() > 0.7 else Vector2.ZERO
	if tolim >= 0.0: return
	var old := Vector2(-sin(a.yon), -cos(a.yon))
	var sez := 0.0
	if m.length() < 17.0 and old.dot(m.normalized()) > 0.62: sez = 1.5 - m.length() / 14.0 # ko'rdi
	if tv.length() > 3.2 and m.length() < 9.0: sez = maxf(sez, 0.8) # oyoq tovushi
	for b in hamma: if b.g.tomon == 1 and b.olim >= 0.0 and b.p.distance_to(a.p) < 7.0 and old.dot((b.p - a.p).normalized()) > 0.3: sez = maxf(sez, 0.9) # yotgan sherigini ko'rdi
	if sez > 0.0:
		bezov += sez * dt * 0.9
		a.yon = lerp_angle(a.yon, atan2(-m.x, -m.y), 0.4)
	if bezov >= 1.0:
		alahida = true
		O.chal("karnay", 1.0, 1.2)
		hud.xabar("Sezishdi! Olishib, darvozaga yuguring!", false)

func _urush(a: Askar, dt: float) -> void:
	if not _otsiz(): return super(a, dt)
	if a.g.tomon == 0 or tur in ["ov", "nishon", "kopkari"] or a.kut > 0.0 or tolim >= 0.0: return
	if tur == "tungi" and not alahida or tur == "yakka" and a != pahlavon(): return
	if a.p.distance_to(tp) > 2.6: return
	if a.zarba > 0.0 or tur == "tungi":
		a.kut = randf_range(1.0, 1.5)
		a.zarba = 0.01
		_temur_zarar(8.0, a.p)
		return
	a.zarba = 0.01 # pahlavon: qilichini ko'targani ko'rinadi, chap berishga ulgurasiz
	a.kut = randf_range(1.3, 2.1)
	var ogir := randf() < 0.35
	if ogir: _ov("nara", a, 0.9, 0.8, 0.4)
	get_tree().create_timer(0.42 if not ogir else 0.62, false).timeout.connect(func():
		if bosqich == "jang" and a.olim < 0.0 and a.p.distance_to(tp) < 3.0: _temur_zarar(21.0 if ogir else 11.0, a.p))

func zarba_ber(ogir := false) -> void:
	if tur == "kopkari": return _uloq_ol()
	super(ogir)

func _zarar(a: Askar, z: float, dan: Vector2, urgan: Askar = null) -> void:
	if tur == "kopkari": return
	if tur == "yakka" and a != pahlavon(): return
	if tur == "tungi" and not alahida: z = 999.0 if Vector2(-sin(a.yon), -cos(a.yon)).dot((dan - a.p).normalized()) < 0.3 else z
	super(a, z, dan, urgan)
	if a.olim >= 0.0 and a.g.tomon == 1:
		if tur in ["ov", "nishon"]:
			ball += 1
			hud.xabar(("Kiyik: %d" if tur == "ov" else "Nishon: %d") % ball, true)
		elif tur == "tungi" and not alahida: bezov = maxf(bezov, 0.25)

func _uloq_ol() -> void:
	if uloq.men or tolim >= 0.0 or tzarba_kut > 0.0: return
	tzarba_kut = 0.7
	O.chal("siltash", 0.6)
	if Vector2(uloq.p).distance_to(tp) > 4.2: return
	if uloq.kim == null or randf() < 0.45:
		uloq.kim = null
		uloq.men = true
		uloq_t = 0.0
		hud.xabar("Uloq sizda! Marraga!", true)
	else: hud.xabar("Tortishuv! Yana urinib ko'ring", false)

func _kopkari(dt: float) -> void:
	uloq_t += dt
	if uloq.men: uloq.p = tp
	elif uloq.kim != null: uloq.p = uloq.kim.p
	var ol: Vector2 = uloq.p
	for a in hamma:
		if a.g.tomon == 0 or a == uloq.kim: continue
		if a.p.distance_to(ol) < 3.0 and uloq_t > 1.4 and randf() < dt * (0.22 if uloq.men or uloq.kim != null else 0.6):
			if uloq.men: hud.xabar("Uloqni tortib olishdi!", false)
			uloq.kim = a
			uloq.men = false
			uloq_t = 0.0
			break
	if (uloq.men or uloq.kim != null) and ol.distance_to(MARRA) < 6.0:
		if uloq.men: ball += 1
		else: ularniki += 1
		O.chal("karnay", 0.8, 1.2 if uloq.men else 0.8)
		hud.xabar("Marra! Siz %d, ular %d" % [ball, ularniki], uloq.men)
		uloq = {"men": false, "kim": null, "p": Vector2(randf_range(-14, 14), randf_range(-34, -12))}
		uloq_t = 0.0

func lochin_sol() -> void:
	if loch_kut > 0.0 or loch: return
	var eng: Askar
	for a in hamma: if a.g.tomon == 1 and a.olim < 0.0 and a.p.distance_to(tp) < 60.0 and (not eng or a.p.distance_to(tp) < eng.p.distance_to(tp)): eng = a
	if not eng: return hud.xabar("Yaqinda kiyik yo'q", false)
	loch = {"a": eng, "t": 0.0, "p": Vector3(tp.x, yer.bal(tp.x, tp.y) + 2.4, tp.y)}
	loch_kut = 11.0
	O.chal("pishqiriq", 0.3, 1.7)

func _lochin(dt: float) -> void:
	loch_kut -= dt
	var p := Vector3(tp.x + cos(vaqt * 0.7) * 9.0, yer.bal(tp.x, tp.y) + 14.0, tp.y + sin(vaqt * 0.7) * 9.0) # bo'sh paytda tepada aylanadi
	var old := Vector3(-sin(vaqt * 0.7), 0, cos(vaqt * 0.7))
	if loch:
		loch.t += dt
		var a: Askar = loch.a
		var n := Vector3(a.p.x, yer.bal(a.p.x, a.p.y) + 0.7, a.p.y)
		if loch.t < 0.9: n.y += 16.0
		old = (n - loch.p).normalized()
		loch.p += old * (24.0 if loch.t > 0.9 else 15.0) * dt
		p = loch.p
		if loch.t > 0.9 and p.distance_to(n) < 1.2:
			if a.olim < 0.0: _zarar(a, 99.0, a.p + Vector2(0.1, 0))
			loch = {}
		elif loch.t > 7.0: loch = {}
	var b := Basis.looking_at(old if absf(old.y) < 0.98 else Vector3(0.1, old.y, 0).normalized(), Vector3.UP) if old.length() > 0.1 else Basis()
	lochin.multimesh.set_instance_transform(0, Transform3D(b.scaled(Vector3.ONE * 1.7), p))
	lochin.multimesh.set_instance_custom_data(0, Color(fposmod(vaqt * 9.0, TAU), 1.0, 0.35 if loch and loch.t > 0.9 else 1.0, 0))

func _oquv(dt: float) -> void: # qadamma-qadam: oldingisi bajarilmaguncha keyingisi chiqmaydi
	bas -= dt
	if bas > 0.0: return
	var m := [["Chap barmoq bilan otni yurgizing", func(): return tv.length() > 5.0], ["O'ng barmoq bilan atrofga qarang", func(): return absf(kyon) > 0.5], ["Kamon tugmasi: uzoqdagi yovga o'q oting", func(): return toq < 24 + H.s.oq],
		["Otni sekinlatib, Tushish tugmasini bosing", func(): return tpiy and tmin_y == 0], ["Yana Minish tugmasi bilan otga mining", func(): return not tpiy], ["Hujum tugmasi: qo'shin yovga tashlanadi. Qilichni bosib turing!", func(): return kuch(1) <= 0.0]]
	if qadam_n >= m.size(): return
	if m[qadam_n][1].call():
		qadam_n += 1
		bas = 0.6
		O.chal("tanga", 0.5)
	elif hud.xab.is_empty(): hud.xabar("%d/%d. %s" % [qadam_n + 1, m.size(), m[qadam_n][0]], true)

func _process(dt: float) -> void:
	super(dt)
	if not hud or bosqich != "jang" or get_tree().paused: return
	dt = minf(dt, 0.05)
	match tur:
		"oquv": _oquv(dt)
		"kopkari": _kopkari(dt)
		"ov": _lochin(dt)
		"tungi":
			if not alahida: bezov = maxf(0.0, bezov - dt * 0.09)

func _qoshimcha() -> void: # uloqning o'zi: olib ketayotganning egarida yoki yerda
	if tur == "kopkari" and hud:
		var y: float = yer.bal(uloq.p.x, uloq.p.y) + (0.95 if uloq.men or uloq.kim != null else 0.0)
		jch.chiz("echki0", 0, uloq.p.x + 0.45, y, uloq.p.y, tyon + PI / 2.0, 1.0, 0.0, 0.0, 0.3, 0.0, 0.0, 0.0, 1.0)

func qoldi() -> String: # ekran tepasidagi hisob
	match tur:
		"ov", "nishon": return "%s: %d     Vaqt: %d" % ["Kiyik" if tur == "ov" else "Nishon", ball, maxi(0, int(VAQT[tur] - vaqt))]
		"kopkari": return "Siz %d : %d Ular     Vaqt: %d" % [ball, ularniki, maxi(0, int(VAQT[tur] - vaqt))]
		"tungi": return "Darvozagacha %d m     Sezilish: %d%%" % [int(tp.distance_to(DARVOZA)), int(minf(bezov, 1.0) * 100.0)]
		"yakka": return "Pahlavon: %d%%" % int(100.0 * pahlavon().jon / pahlavon().toliq)
	return ""

func _tekshir() -> void:
	match tur:
		"ov", "nishon":
			if vaqt > VAQT[tur] or kuch(1) <= 0.0: tamom(ball >= (4 if tur == "ov" else 8))
		"kopkari": if ball >= 3 or ularniki >= 3 or vaqt > VAQT[tur]: tamom(ball > ularniki)
		"yakka":
			if pahlavon().olim >= 0.0: tamom(true)
			elif tolim >= 0.0: tamom(false)
		"tungi":
			if tolim >= 0.0: tamom(false)
			elif tp.distance_to(DARVOZA) < 9.0: tamom(true)
		"askar": # o'yinchi yiqilsa, uning jangi tugaydi
			if tolim >= 0.0: tamom(false)
			else: super()
		_: super()

func tamom(galaba: bool) -> void:
	if bosqich != "jang": return
	bosqich = "tamom"
	if tepa: tepadan(false)
	hud.joy = Vector2.ZERO
	hud.hide()
	O.chal("karnay", 0.9, 1.1 if galaba else 0.8)
	_qaytar()
	var m := ""
	var k: String = param.get("bob", "")
	var rk: Dictionary = Shaxs.x().rekord
	match tur:
		"yakka": if galaba: Shaxs.sana("yakka")
		"askar": m = "Siz %d yovni yiqitdingiz. %s" % [men_yiq, "Yuzboshi ismingizni yozib oldi." if men_yiq >= 4 else "Safda turishning o'zi ham jasorat."]
		"ov", "nishon", "kopkari":
			var yangi: bool = ball > int(rk.get(tur, 0))
			if yangi: rk[tur] = ball
			var ol: int = ball * {"ov": 6, "nishon": 5, "kopkari": 15}[tur]
			if int(rk.get(tur + "_kun", -9)) == int(H.s.kun): ol = 0 # mukofot kuniga bir marta
			rk[tur + "_kun"] = int(H.s.kun)
			H.s.oltin += ol
			if tur == "ov": Shaxs.x().oziq = mini(Shaxs.sigim(), int(Shaxs.x().oziq) + int(ball / 2.0))
			m = "Natija: %d.%s%s" % [ball, " Yangi rekord!" if yangi else " Rekord: %d." % rk.get(tur, 0), " Mukofot: %d oltin." % ol if ol else " Bugungi mukofot olingan."]
			H.soat_ot(3.0)
	var ket: Array = ["qarorgoh", {}]
	if param.has("qala"): # shahar oldidan yashirin kirish
		ket = ["dunyo", {}]
		if galaba:
			Shaxs.x().josus[param.qala] = H.s.kun + 2
			m = "Darvozabonlar jim bo'ldi. Ikki kun ichida hujum qilsangiz, darvoza ochiq."
		else:
			H.s.kuch[param.qala] = int(H.garnizon(param.qala) * 1.1)
			m = "Qorovullar sizni ko'rdi. Qal'a hushyor tortdi."
	elif k: ket = Boblar.tugat(k, galaba)
	H.saqla()
	await get_tree().create_timer(1.8).timeout
	var o := Ui.oyna(ui, "G'ALABA" if galaba else "BU SAFAR BO'LMADI")
	if m: o[1].add_child(Ui.matn(m, 640, 25))
	if k and galaba: o[1].add_child(Ui.matn("Bob tugadi: %s" % Boblar.B[k].nom, 640, 25))
	if not galaba: o[1].add_child(Ui.tugma("Yana urinish", func(): H.asosiy.och("mashq", param.duplicate()), 640))
	o[1].add_child(Ui.tugma("Davom etish", func(): H.asosiy.och(ket[0], ket[1]), 640))
