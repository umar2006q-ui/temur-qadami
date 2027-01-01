extends "res://kod/hud.gd"
# Ochiq dunyo boshqaruvi: ot, qarash, chopish, xarita va yonidagi joy
const Olam = preload("res://kod/olam.gd")
var kx := preload("res://kod/kichik_xarita.gd").new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(qatlam)
	kx.j = j
	add_child(kx)
	if H.s.dunyo_organdi and H.s.kun > 2: H.s.ishora = ISHORA.size() # eski o'yinchiga o'rgatilmaydi
	H.s.dunyo_organdi = true

const ISHORA := ["Chap barmoq bilan otni yuriting, o'ng barmoq bilan atrofga qarang.", "Uch chiziqli katta tugma: ot yeldiradi. Ot charchasa, biroz sekin yuring.", "Yuqoridagi kichik xaritani bosing va manzil tanlang: sariq belgi yo'l ko'rsatadi.",
	"Odam yoki shahar oldida o'ngda katta tugma chiqadi: gaplashish, kirish yoki minish.", "Davlatim tugmasi: askar yollash, saroy, shaharlar va sozlamalar, hech narsa yuklanmaydi."]
var ish_t := 0.0 # shu ishora qancha turdi
var tinch := 0.0 # tugmalarga oxirgi tegilganidan beri
var maqsad := ""
var _mq := 0

func _ishora_joyi() -> Rect2: return Rect2(size.x * 0.5 - 330, size.y - 104, 660, 66)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and is_visible_in_tree() and not get_tree().paused:
		tinch = 0.0
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		if int(H.s.ishora) < ISHORA.size() and _ishora_joyi().has_point(p):
			H.s.ishora = int(H.s.ishora) + 1
			ish_t = 0.0
			return
		if p.y < 46.0 and absf(p.x - size.x * 0.5) < 290.0: return j._buyruq("uy") # kun, askar, oltin: batafsili Davlatim oynasida
	super._input(e)

func _process(dt: float) -> void:
	super._process(dt)
	tinch = 0.0 if bosilgan.size() else tinch + dt
	qatlam.modulate.a = move_toward(qatlam.modulate.a, 0.4 if tinch > 3.0 and not "ish" in _tugma else 1.0, dt * 2.5)
	if int(H.s.ishora) < ISHORA.size():
		ish_t += dt
		if ish_t > 14.0:
			H.s.ishora = int(H.s.ishora) + 1
			ish_t = 0.0
	_mq += 1
	if _mq % 120 == 1: maqsad = _maqsad()

func _maqsad() -> String: # bitta hozirgi maqsad: kutayotgan odam bo'lsa, masofasi bilan o'sha; bo'lmasa kundalik maslahati
	var eng := INF
	var r := ""
	for o: Dictionary in H.s.qissa.ochiq:
		var uz: float = Olam.joy(o.joy).distance_to(j.tp)
		if uz < eng and uz < 9000.0:
			eng = uz
			r = "Sizni kutishyapti: %s, %d chaqirim" % [Olam.J.joy[o.joy].nom, maxi(1, int(uz * 0.24))]
	return r if r else preload("res://kod/boblar.gd").maslahat().split(". ")[0].trim_suffix(".")

func _joylar() -> Dictionary:
	var w := size.x
	var h := size.y
	var r := {"chop": [Vector2(w - 128, h - 122), 76.0], "xarita": [Vector2(w - 112, 112), 80.0], "uy": [Vector2(w - 262, 58), 40.0], "ot": _yoy(134, 172, 48), "sakra": _yoy(178, 172, 46)}
	kx.position = Vector2(w - 206, 18) # bosilsa, katta xarita ochiladi
	if j.piyoda: r["olov"] = _yoy(146, 300, 42)
	if j.piyoda and not j.yeydi and H.s.kuch_ot < 95.0 and j.tp.distance_to(j.otp) < 4.5: r["yem"] = _yoy(172, 300, 42)
	if j.yol_ch.size() and not j.piyoda: r["avto"] = _yoy(172, 300, 42)
	if not j.yaqin_toda.is_empty() or not j.yaqin_odam.is_empty() or not j.yaqin_qissa.is_empty() or j.yaqin_uy or not j.yaqin_aholi.is_empty() or j.yaqin_rasta or j.yaqin != "" or _minsa(): r["ish"] = [Vector2(w - 128, h - 314), 56.0]
	return r

func _minsa() -> bool: return j.piyoda and not j.min_y and j.tp.distance_to(j.otp) < 4.5 # ot yonida: xuddi shu tugma minadi

func _kalit() -> Array: return [_minsa(), _tugma.keys(), bosilgan.values(), j.chop, j.avto, size, j.yaqin_toda.is_empty(), j.yaqin_odam.is_empty(), j.yaqin_qissa.is_empty(), j.yaqin_uy.is_empty(), j._aholi_oldin(), j.yaqin_rasta.is_empty(), j.piyoda, j.charchadi, _olovda(), j.piyoda and j.tp.distance_to(j.otp) < 4.5]
func _olovda() -> bool: return j.olov != null and j.piyoda and j.tp.distance_to(Vector2(j.olov.position.x, j.olov.position.z)) < 6.0

func _belgi(c: CanvasItem, n: String, m: Vector2, r: float) -> void:
	match n:
		"chop":
			if j.chop: c.draw_circle(m, r - 4.0, Color(0.5, 0.36, 0.1, 0.8))
			for x: float in [-0.35, 0.0, 0.35]: _chiziq(c, m, r, [Vector2(x - 0.18, -0.35), Vector2(x + 0.14, 0), Vector2(x - 0.18, 0.35)], Ui.QOGOZ, 6.0)
			_yoz(c, m + Vector2(0, r + 20), "Yugurish" if j.piyoda else "Yeldirish", 18, Color(1, 0.5, 0.4) if j.charchadi and not j.piyoda else Ui.QOGOZ)
		"avto":
			if j.avto: c.draw_circle(m, r - 3.0, Color(0.5, 0.36, 0.1, 0.8))
			_chiziq(c, m, r, [Vector2(-0.3, 0.5), Vector2(-0.05, 0.1), Vector2(0.3, -0.1), Vector2(0.05, -0.5)], Ui.OLTIN, 5.0)
			_yoz(c, m + Vector2(0, r + 18), "Yo'ldan", 17, Ui.QOGOZ)
		"ot": # ot boshi
			_chiziq(c, m, r, [Vector2(-0.42, 0.5), Vector2(-0.3, -0.05), Vector2(-0.02, -0.4), Vector2(0.06, -0.62), Vector2(0.16, -0.4), Vector2(0.52, 0.02), Vector2(0.4, 0.2), Vector2(0.08, 0.06), Vector2(0.2, 0.5)], Ui.QOGOZ if not j.piyoda else Ui.OLTIN, 4.0)
			_yoz(c, m + Vector2(0, r + 18), "Tushish" if not j.piyoda else ("Minish" if j.tp.distance_to(j.otp) < 4.5 else "Otni chaqir"), 17, Ui.QOGOZ)
		"sakra": _sakra_belgi(c, m, r)
		"olov":
			_chiziq(c, m, r, [Vector2(-0.28, 0.42), Vector2(-0.36, 0.05), Vector2(-0.12, -0.18), Vector2(-0.02, -0.55), Vector2(0.18, -0.2), Vector2(0.36, 0.08), Vector2(0.26, 0.42), Vector2(-0.28, 0.42)], Color(1.0, 0.62, 0.2), 4.0)
			_yoz(c, m + Vector2(0, r + 18), "Dam olish" if _olovda() else "Gulxan", 17, Ui.QOGOZ)
		"yem": # bir bog' o't
			for x: float in [-0.34, -0.12, 0.12, 0.34]: _chiziq(c, m, r, [Vector2(x * 0.35, 0.45), Vector2(x * 0.6, 0.0), Vector2(x * 1.5, -0.5)], Color(0.62, 0.8, 0.3), 4.0)
			_chiziq(c, m, r, [Vector2(-0.24, 0.16), Vector2(0.24, 0.16)], Ui.OLTIN, 5.0)
			_yoz(c, m + Vector2(0, r + 18), "O't berish", 17, Ui.QOGOZ)
		"uy":
			_chiziq(c, m, r, [Vector2(-0.5, 0.4), Vector2(-0.42, -0.05), Vector2(0, -0.45), Vector2(0.42, -0.05), Vector2(0.5, 0.4), Vector2(-0.5, 0.4)])
			_yoz(c, m + Vector2(0, r + 20), "Davlatim", 18, Ui.QOGOZ)
		"ish":
			if _minsa() and not _gap_bor(): return _chiziq(c, m, r, [Vector2(-0.42, 0.5), Vector2(-0.3, -0.05), Vector2(-0.02, -0.4), Vector2(0.06, -0.62), Vector2(0.16, -0.4), Vector2(0.52, 0.02), Vector2(0.4, 0.2), Vector2(0.08, 0.06), Vector2(0.2, 0.5)], Ui.OLTIN, 5.0)
			if j.yaqin_toda.is_empty() and (not (j.yaqin_odam.is_empty() and j.yaqin_qissa.is_empty()) or not j.yaqin_rasta and j._aholi_oldin()): # suhbat
				_chiziq(c, m, r, [Vector2(-0.5, -0.38), Vector2(0.5, -0.38), Vector2(0.5, 0.18), Vector2(0.0, 0.18), Vector2(-0.24, 0.45), Vector2(-0.24, 0.18), Vector2(-0.5, 0.18), Vector2(-0.5, -0.38)], Ui.OLTIN, 5.0)
			elif j.yaqin_toda.is_empty(): _chiziq(c, m, r, [Vector2(-0.4, 0.4), Vector2(-0.4, -0.15), Vector2(-0.25, -0.38), Vector2(0, -0.5), Vector2(0.25, -0.38), Vector2(0.4, -0.15), Vector2(0.4, 0.4)], Ui.OLTIN, 6.0)
			else:
				_chiziq(c, m, r, [Vector2(-0.4, 0.42), Vector2(0.4, -0.45)], Ui.QOGOZ, 7.0)
				_chiziq(c, m, r, [Vector2(0.4, 0.42), Vector2(-0.4, -0.45)], Ui.QOGOZ, 7.0)

func _gap_bor() -> bool: return not j.yaqin_toda.is_empty() or not j.yaqin_odam.is_empty() or not j.yaqin_qissa.is_empty() or j.yaqin_uy or not j.yaqin_aholi.is_empty() or j.yaqin_rasta or j.yaqin != ""

func _yuqori(w: float) -> void: # kun, askar, oltin: belgi va son
	var l := ["%d-kun, %s  %02d:%02d" % [H.s.kun, H.fasl_nomi(), int(H.s.soat), int(fmod(H.s.soat, 1.0) * 6.0) * 10], "%d" % H.jami(), "%d" % H.s.oltin]
	var en := l.map(func(m): return Ui.MATN.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * Ui.k)).x + 58.0)
	var x: float = w / 2 - (en[0] + en[1] + en[2]) / 2.0
	draw_rect(Rect2(x - 4, 8, en[0] + en[1] + en[2], 38), Color(0.04, 0.08, 0.18, 0.5))
	for i in 3:
		var m := Vector2(x + 16, 27)
		match i:
			0: # quyosh yoki oy
				draw_circle(m, 7.0, Ui.OLTIN)
				if H.s.soat > 6.0 and H.s.soat < 19.0: for q in 8: draw_line(m + Vector2.from_angle(q * PI / 4.0) * 9.0, m + Vector2.from_angle(q * PI / 4.0) * 12.0, Ui.OLTIN, 2.0)
				else: draw_circle(m + Vector2(4, -3), 6.0, Color(0.04, 0.08, 0.18))
			1: # dubulg'a
				draw_colored_polygon(PackedVector2Array([m + Vector2(-9, 5), m + Vector2(-7, -3), m + Vector2(0, -12), m + Vector2(7, -3), m + Vector2(9, 5)]), Color(0.7, 0.78, 0.9))
				draw_line(m + Vector2(-10, 7), m + Vector2(10, 7), Ui.OLTIN, 3.0)
			2: # tanga
				draw_circle(m, 10.0, Ui.OLTIN)
				draw_circle(m, 6.5, Color(0.62, 0.44, 0.12))
		_yoz(self, Vector2(x + (en[i] - 58.0) / 2.0 + 34.0, 35), l[i], 22, Ui.QOGOZ)
		x += en[i]

func _xavflar(k: Camera3D) -> void: # ekrandan tashqaridagi yov to'dasi: chetda qizil belgi
	for t: Dictionary in j.todalar:
		if t.p.distance_to(j.tp) > 320.0 or not (t.davlat == "qaroqchi" or H.dushmanmi(t.davlat)): continue
		var v: Vector2 = (t.p - j.tp).rotated(j.kyon)
		if absf(atan2(v.x, -v.y)) < 0.62: continue
		var o := v.normalized()
		var e := size / 2.0 + o * size / maxf(absf(o.x), absf(o.y)) * 0.5
		e = e.clamp(Vector2(30, 60), size - Vector2(30, 40))
		var c := Color(1, 0.3, 0.2, 0.95 if t.hol == "quv" else 0.6)
		draw_colored_polygon(PackedVector2Array([e + o * 20, e - o * 8 + o.orthogonal() * 15, e - o * 8 - o.orthogonal() * 15]), c)
		_yoz(self, e - o * 34 + Vector2(0, 6), "%d m" % int(t.p.distance_to(j.tp)), 16, c)

func _draw() -> void:
	_joystik()
	var w := size.x
	_yuqori(w)
	_xavflar(j.kam)
	if H.s.kuch_ot < 99.0 or j.chop: # otning kuchi
		_shkala(Rect2(48 if H.s.chapaqay else w - 188.0, size.y - 22, 140, 9), H.s.kuch_ot / 100.0, Color(0.8, 0.25, 0.15) if j.charchadi else Color(0.85, 0.66, 0.25))
	if "ish" in _tugma:
		var t: Vector2 = _tugma.ish[0]
		var uyda: bool = j.yaqin_toda.is_empty() and j.yaqin_qissa.is_empty() and j.yaqin_odam.is_empty()
		if not _gap_bor(): _yoz(self, t + Vector2(0, 78), "Minish", 20, Ui.QOGOZ)
		elif uyda and not j.yaqin_rasta and j._aholi_oldin(): _yoz(self, t + Vector2(0, 78), j.yaqin_aholi.o.get("lavozim", j.yaqin_aholi.o.azo.nom) if j.yaqin_aholi.o.ish != "imom" else "Imom", 20, Ui.QOGOZ)
		elif uyda and (j.yaqin_rasta or j.yaqin_uy):
			_yoz(self, t + Vector2(0, 78), j.Bozor.RASTA[j.yaqin_rasta[1]][0] if j.yaqin_rasta else j.yaqin_uy[3].nom, 20, Ui.QOGOZ)
		else: _yoz(self, t + Vector2(0, 78), "Suhbat" if j.yaqin_toda.is_empty() and not j.yaqin_qissa.is_empty() else (j.ODAM[j.yaqin_odam.tur][2] if not j.yaqin_odam.is_empty() else Olam.J.joy[j.yaqin].nom) if j.yaqin_toda.is_empty() else "%s: %d" % [Olam.J.davlat[j.yaqin_toda.davlat].nom, j.yaqin_toda.n], 20, Ui.OLTIN)
	# kompas: tomonlar, yaqin joylar va manzil
	var y := 62.0
	var x0 := w * 0.5 - 250.0
	draw_rect(Rect2(x0, y, 500, 26), Color(0.04, 0.08, 0.18, 0.5))
	for i in 8:
		var o := _kompas(PI - i * PI / 4.0 + PI)
		if absf(o) < 250.0: _yoz(self, Vector2(w * 0.5 + o, y + 20), ["Sh", "·", "Shq", "·", "J", "·", "G'", "·"][i], 18, Color(Ui.QOGOZ, 0.8))
	draw_line(Vector2(w * 0.5, y), Vector2(w * 0.5, y + 26), Ui.OLTIN, 2.0)
	var k: Camera3D = j.kam
	var band: Array[float] = []
	var yaqinlar := [] # [masofa, nomi, o'rni]: faqat kompasga chiqadiganlari
	for n: String in j.shaharlar:
		if n == H.s.nishon or j.qishloqlar.has(n): continue
		var p: Vector2 = Olam.joy(n)
		var uz: float = p.distance_to(j.tp)
		if uz <= 1500.0 and uz >= 100.0: yaqinlar.append([uz, n, p])
	yaqinlar.sort()
	for q: Array in yaqinlar:
		var n: String = q[1]
		var uz: float = q[0]
		var o := _yonalish(q[2])
		if absf(o) > 240.0 or band.any(func(q): return absf(q - o) < 95.0): continue
		band.append(o)
		_yoz(self, Vector2(w * 0.5 + o, y + 46), Olam.J.joy[n].nom, 16, Color(_rang(n), clampf(1.6 - uz / 1100.0, 0.25, 1.0)))
	if j.nishon != Vector2.INF and j.tp.distance_to(j.nishon) > 90.0:
		var q: Vector2 = j.yol_ch[mini(1, j.yol_ch.size() - 1)] if j.yol_ch.size() else j.nishon
		var o := clampf(_yonalish(q), -240.0, 240.0)
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.5 + o, y - 2), Vector2(w * 0.5 + o - 11, y - 18), Vector2(w * 0.5 + o + 11, y - 18)]), Color(1.0, 0.82, 0.25))
		_yoz(self, Vector2(w * 0.5, y + 70), "%s: %d chaqirim" % [Olam.J.joy[H.s.nishon].nom, maxi(1, int(j.tp.distance_to(j.nishon) * 0.24))], 19, Color(1.0, 0.86, 0.4))
	for q: Array in j.qissalar: # Temurni kutayotgan odam: oltin belgi va voqea nomi
		var uz: float = q[1].distance_to(j.tp)
		var p := Vector3(q[1].x, Olam.bal(q[1].x, q[1].y) + (4.4 if q[2].kal == "savdogar0" else 2.7), q[1].y)
		if uz > 420.0 or k.is_position_behind(p): continue
		var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
		draw_colored_polygon(PackedVector2Array([e, e + Vector2(-9, -13), e + Vector2(0, -26), e + Vector2(9, -13)]), Color(1.0, 0.82, 0.25))
		if uz < 160.0: _yoz(self, e - Vector2(0, 34), q[2].nom, 19, Color(1.0, 0.88, 0.5))
	# yaqindagi to'dalar ustida belgi
	for t: Dictionary in j.todalar:
		var uz: float = t.p.distance_to(j.tp)
		if uz > 320.0: continue
		var p := Vector3(t.p.x, Olam.bal(t.p.x, t.p.y) + 4.6, t.p.y)
		if k.is_position_behind(p): continue
		var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
		var yov: bool = t.davlat == "qaroqchi" or H.dushmanmi(t.davlat)
		var c := Color(1, 0.42, 0.32) if yov else Color(0.6, 0.9, 0.65)
		c.a = clampf(1.7 - uz / 200.0, 0.2, 1.0)
		_yoz(self, e, "%s %d%s" % [Olam.J.davlat[t.davlat].nom, t.n, "  !" if t.hol == "quv" else ""], 18, c)
	for o: Dictionary in j.odamlar: # boshi ustidagi gapi
		var uz: float = o.p.distance_to(j.tp)
		if o.gap_t <= 0.0 or uz > 90.0: continue
		var p := Vector3(o.p.x, Olam.bal(o.p.x, o.p.y) + (4.2 if o.tur != "yolovchi" and o.tur != "chopon" else 2.7), o.p.y)
		if not k.is_position_behind(p): _yoz(self, get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p), o.gap, 20, Color(Ui.QOGOZ, clampf(o.gap_t, 0.0, 1.0)))
	if not (j.nishon != Vector2.INF and j.tp.distance_to(j.nishon) > 90.0) and maqsad: _yoz(self, Vector2(w * 0.5, y + 70), maqsad, 18, Color(1.0, 0.86, 0.4, 0.9))
	if int(H.s.ishora) < ISHORA.size():
		var r := _ishora_joyi()
		draw_rect(r, Color(0.03, 0.06, 0.14, 0.86))
		draw_rect(r, Ui.OLTIN, false, 2.0)
		_yoz(self, r.position + Vector2(r.size.x / 2, 28), ISHORA[int(H.s.ishora)], 18, Ui.QOGOZ)
		_yoz(self, r.position + Vector2(r.size.x / 2, 54), "%d / %d    bosib o'tkazing" % [int(H.s.ishora) + 1, ISHORA.size()], 15, Color(Ui.OLTIN, 0.9))
	_xabarlar()

func _kompas(a: float) -> float: return wrapf(j.kyon - a, -PI, PI) * 230.0
func _yonalish(p: Vector2) -> float: return _kompas(atan2(-(p.x - j.tp.x), -(p.y - j.tp.y)))
func _rang(n: String) -> Color: return Color(0.5, 0.75, 1.0) if H.meniki(n) else (Color(1, 0.55, 0.45) if H.dushmanmi(H.egasi(n)) else Ui.QOGOZ)
