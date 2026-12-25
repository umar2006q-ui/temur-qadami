extends "res://kod/saroy.gd"
# Oddiy uy ichi: saroydagi yurish, kamera va suhbat shu yerda ham ishlaydi. Dunyo chetda kutib turadi, chiqilganda qayta yuklanmaydi (kod/asosiy.gd)
# param: {uy: Oila.tuz natijasi}
const UyBino = preload("res://kod/uy_bino.gd")
const Oila = preload("res://kod/oila.gd")
var u: Dictionary
var chiqyapti := false

func qadam(_f: float, _m: String) -> void: pass

func _ready() -> void:
	H.Olam.yukla()
	u = param.uy
	yer = Yer.new()
	add_child(yer)
	yer.atrof = 1.25
	yer._osmon("kunduz")
	yer.vaqt_qoy(H.s.soat)
	yer.quyosh.light_cull_mask = ~2
	yer.quyosh.directional_shadow_max_distance = 20.0
	bino = UyBino.new()
	bino.tur = u.tur
	bino.kasb = u.kasb
	bino.urug = u.urug
	bino.oila = u.nom
	bino.bola_bor = u.beshik
	bino.kun = 1.0 - yer.tun
	add_child(bino)
	bino.qur(self)
	tos = bino.tos
	_tugunlar()
	jch = Jangchilar.new()
	add_child(jch)
	var turlar := {"temurp0": true}
	for a: Dictionary in u.azo: turlar[a.kal] = true
	for x: String in turlar: jch.qosh(x.left(-1), 0, 6, 0.0)
	kam = Camera3D.new()
	kam.far = 60.0
	kam.near = 0.08
	add_child(kam)
	kam.make_current()
	ui = Ui.ildiz(self)
	hud = preload("res://kod/uy_hud.gd").new()
	hud.j = self
	ui.add_child(hud)
	xona = "uy"
	tp = bino.eshigi() - Vector2(0, 0.6)
	tv = Vector2(0, -1.4)
	ozi = [bino.eshigi() - Vector2(0, 2.5)]
	kuz = 0.8 # xona kichik: kamera yaqinroq
	_odamlar()
	_kamera(1.0)
	bino.yangila(tp, tp, 1.0 - yer.tun, 9.0)
	_koz(9.0)
	_fon()
	parda = ColorRect.new()
	parda.color = Color.BLACK
	parda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(parda)
	var tw := create_tween()
	tw.tween_interval(0.06) # shaderlar birinchi marta parda ortida yig'iladi
	tw.tween_property(parda, "color:a", 0.0, 0.5)
	tw.tween_callback(bino.ostona.bur.bind(false))
	hud.xabar("%s. Uydagilar bilan gaplashing" % u.nom, true)
	tayyor = true

func _kamera(dt: float) -> void:
	if chiqyapti: kyon = lerp_angle(kyon, PI, 1.0 - exp(-4.0 * dt)) # eshikka qaraydi
	super(dt)
	if u.tur == 3: kam.position.y = minf(kam.position.y, 1.5 + (3.9 - Vector2(kam.position.x, kam.position.z).length()) * 0.515) # o'tov tomi chetda past

func _tugunlar() -> void:
	for r: Rect2 in bino.xonalar():
		for x in range(ceili(r.position.x + 0.5), int(r.end.x)):
			for z in range(ceili(r.position.y + 0.5), int(r.end.y)):
				var p := Vector2(x, z)
				if tos.itar(p, 0.36).distance_to(p) < 0.02: tugun.add_point(tugun.get_available_point_id(), p)
	if u.tur in [1, 2]: tugun.add_point(tugun.get_available_point_id(), Vector2(4.7, 0.6))
	var id := tugun.get_point_ids()
	for i in id.size(): for k in range(i + 1, id.size()):
		var a := tugun.get_point_position(id[i])
		var b := tugun.get_point_position(id[k])
		if a.distance_squared_to(b) < 4.0 and _ochiqmi(a, b): tugun.connect_points(id[i], id[k])

func _odamlar() -> void:
	for o: Dictionary in odam: o.bor = false
	var bolalar := 0
	for a: Dictionary in Oila.uyda(u):
		var x := {"a": a, "kezar": 0.2, "bo": a.bo}
		var p: Vector2
		var q := Vector2(0, 1)
		var amal := "tik"
		match a.rol:
			"ota":
				if u.tur in [1, 2]: # ustaxonasida
					p = {"kulol": Vector2(7.6, 0.25), "to'quvchi": Vector2(7.7, 0.95), "temirchi": Vector2(7.7, -0.35)}.get(u.kasb, Vector2(8.6, 0.2))
					q = Vector2(0, -1)
					amal = "ish" if u.tur == 1 else "tik"
					x.kezar = 0.1
				else:
					p = Vector2(-1.7, -1.9)
					amal = "otir"
					x.h = 0.12
			"ona":
				p = {0: Vector2(3.0, 1.7), 1: Vector2(-3.0, 2.0), 3: Vector2(0.8, 0.2)}.get(int(u.tur), Vector2(1.6, 0.4))
				q = (Vector2(3.8, 2.9) if u.tur == 0 else Vector2(-3.8, 3.0) if u.tur == 1 else Vector2(1.5, 0.9) if u.tur == 3 else Vector2(-1, 0) + p) - p
				x.kezar = 0.35
			"bobo":
				p = Vector2(-2.95, -0.5)
				q = Vector2(1, 0)
				amal = "otir"
				x.h = 0.12
				x.kezar = 0.05
			"o'g'il":
				p = Vector2(1.6, -1.6)
				q = Vector2(-1, 0.4)
				x.kezar = 0.3
			_:
				p = [Vector2(0.6, 1.6), Vector2(-0.4, -1.9), Vector2(1.4, -0.3)][bolalar % 3]
				q = Vector2(-0.3, 1)
				amal = "tik" if bolalar != 1 else "otir"
				x.h = 0.12 if bolalar == 1 else 0.0
				x.kezar = 0.95 # bolalar bir joyda turmaydi
				bolalar += 1
		_qosh(a.nom, a.kal, a.nom, "uydagi", tos.itar(p, 0.3) if amal != "otir" else p, q, amal, x)
	odam = odam.filter(func(o): return o.bor)

func _odam_yur(o: Dictionary, dt: float) -> void:
	super(o, dt)
	if o.a.rol == "bola": o.kut = minf(o.kut, 7.0)

func _fon() -> void:
	var d := {"kuy": 0.25, "dam": 40.0}
	if u.tur != 2: d.gulxan = 0.22
	d["tun" if yer.tun > 0.5 else "kunduz"] = 0.12
	O.fonlar(d)

func _koz(dt: float) -> void: yer.muhit.tonemap_exposure = lerpf(yer.muhit.tonemap_exposure, lerpf(2.0, 2.6, yer.tun), 1.0 - exp(-2.2 * dt))

func _yaqinlar() -> void:
	super()
	yaqin_ish = []
	if suhbat: return
	var e: Vector2 = bino.eshigi()
	if e.distance_to(tp) < 1.6 and (yaqin.is_empty() or yaqin.p.distance_to(tp) > e.distance_to(tp)): yaqin_ish = ["uy", e, "Uydan chiqish", "chiq", 1.6]

func orqaga() -> void:
	if suhbat: _suhbat_tugat()
	else: _chiq()

func _chiq() -> void: # eshikka borib, uni ochib chiqadi
	if chiqyapti: return
	chiqyapti = true
	var e: Vector2 = bino.eshigi()
	var yo := yol(tp, e - Vector2(0, 0.8))
	ozi = yo if yo.size() else PackedVector2Array([e - Vector2(0, 0.8)])
	var kut := 0.0
	while ozi and tp.distance_to(ozi[-1]) > 0.3 and kut < 8.0:
		await get_tree().process_frame
		kut += get_process_delta_time()
	if not ozi and tp.distance_to(e) > 1.3: # o'yinchi fikridan qaytdi
		chiqyapti = false
		return
	ozi.clear()
	await bino.ostona.bur(true).finished
	ozi = [e + Vector2(0, 3.0)]
	await create_tween().tween_property(parda, "color:a", 1.0, 0.4).finished
	H.asosiy.och("dunyo")

# ---------- Suhbat ----------
func _salom(o: Dictionary) -> void:
	_ovoz(o, "Assalomu alaykum, amir!")
	var bola: bool = o.a.rol == "bola"
	_gap(["Assalomu alaykum, amir! Kulbamizga xush kelibsiz.", "Voy, amirning o'zlari-ku! Kiring, to'rga o'ting.", "Uyimizga fayz kirdi, amir."].pick_random() if not bola else ["Voy! Bu Amir Temur!", "Assalomu alaykum, amir bobo!"].pick_random(), _tugma(o))

func _tugma(o: Dictionary) -> Array:
	var a: Dictionary = o.a
	var tg := [["Siz kimsiz?" if a.rol != "bola" else "Ismingiz nima?", func(): _gap(Oila.kim(u, a), _tugma(o))],
		["Hayotingiz qanday?" if a.rol != "bola" else "Nima qilyapsiz?", func(): _gap(Oila.hayot(u, a), _tugma(o))]]
	if a.rol in ["ota", "ona", "bobo"]:
		tg.append(["Sovg'a berish (%d oltin)" % Oila.SOVGA, func():
			var x := Oila.sovga(u)
			if not x: O.chal("tanga", 0.6)
			_gap(x + "." if x else ["Xudo umringizni uzoq qilsin, amir! Buni unutmaymiz.", "Bolalarga kiyim olamiz. Rahmat, amirim!"].pick_random(), _tugma(o))])
	if a.rol == "o'g'il": tg.append(["Safimga qo'shil", func():
		if H.jami() >= H.sigim():
			_gap("Askar sig'imi to'lgan: yangi shahar oling.", _tugma(o))
			return
		if not Oila.askar(u):
			_gap("Ota-onam rozi emas, amirim. Avval ularning ko'nglini oling.", _tugma(o))
			return
		O.chal("olqish", 0.4)
		_suhbat_tugat("%s safingizga qo'shildi: +1 otliq" % a.nom)])
	tg.append(_xayr())
	return tg

func _ovoz(o: Dictionary, m: String) -> void:
	if o.a.rol in ["ota", "bobo", "o'g'il"]: O.gap("savdogar" if o.a.rol != "bobo" else "chopon", [m], 0.9, 0.96 + 0.08 * o.r)
