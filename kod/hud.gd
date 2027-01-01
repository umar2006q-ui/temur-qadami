extends Control
# Jang boshqaruvi. Bir nechta barmoq bilan ishlashi uchun tugmalar o'zi chiziladi.
const Ui = preload("res://kod/ui.gd")
const H = preload("res://kod/holat.gd")
var j: Node # jang.gd
var joy := Vector2.ZERO
var joy_b := -1
var joy_m := Vector2.ZERO
var kam_b := -1
var kam_b2 := -1 # ikkinchi barmoq: kamerani uzoqlashtirish
var kam_p := {} # barmoq -> joyi
var bosilgan := {} # barmoq -> tugma
var xab: Array = [] # [matn, vaqt, yaxshimi]
var _tugma := {}
var qatlam := Control.new() # tugmalar alohida qatlamda: faqat o'zgarganda qayta chiziladi
var _eski: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(qatlam)
	if not H.s.organdi:
		xabar("Chap barmoq: ot. O'ng barmoq: qarash. Qilichni bosib turing: Temur o'zi nishonga oladi", true)
		H.s.organdi = true

func xabar(m: String, yaxshi: bool) -> void:
	xab.append([m, 4.0, yaxshi])
	if xab.size() > 3: xab.pop_front()

var tur := "" # buyruq faqat shu askarlarga: otliq, kamonchi, piyoda; bo'sh: hammaga
var _uzoq := 0.0 # buyruq tugmasi qancha bosib turildi: uzoq bosilsa taktikalar ochiladi
const TURI := {"t_otliq": "otliq", "t_kamonchi": "kamonchi", "t_piyoda": "piyoda"}

func _moslash(r: Dictionary) -> Dictionary: # o'yinchi surgan, kattalashtirgan yoki chap qo'lga o'girgan tartib (kod/tugma_sozla.gd)
	for n: String in r:
		if r[n][0].y < size.y * 0.4 or n in ["xarita", "uy"]: continue
		var t: Array = H.s.tugma.get("qilich" if n == "chop" else n, [0, 0])
		r[n][0] += Vector2(t[0], t[1])
		r[n][1] *= H.s.tugma_k
		if H.s.chapaqay: r[n][0].x = size.x - r[n][0].x
	return r

const AMR := ["hujum", "ergash", "kut", "chekin"]
func _yoy(burchak: float, uz := 172.0, r := 54.0) -> Array: # asosiy tugma atrofida: 90 tepasi, 180 chapi. Hamma ekranda bir xil tartib
	return [Vector2(size.x - 128, size.y - 122) + Vector2.from_angle(-deg_to_rad(burchak)) * uz, r]

static func turi(t: String) -> String: return "piyoda" if t in ["nayzachi", "qalqonchi"] else t

func _amr() -> String: # qo'shinning hozirgi buyrug'i: tugmasi yonib turadi
	for g in j.guruh: if g.tomon == 0 and not g.husayn and g.tirik > 0 and g.hol != "qoch": return g.amr if g.amr is String else ""
	return ""

func _joylar() -> Dictionary: # nom -> [markaz, radius]
	var w := size.x
	var h := size.y
	var r := {"qilich": [Vector2(w - 128, h - 122), 82.0], "kamon": _yoy(178), "qalqon": _yoy(134), "sakra": _yoy(90, 172, 46), "ot": _yoy(118, 300, 42), "pauza": [Vector2(44, 44), 30.0],
		"tepa": [Vector2(w - 212, 58), 36.0], "avto": [Vector2(w - 302, 58), 36.0]}
	if j.yarador_bor(): r["yarador"] = _yoy(146, 300, 42)
	if j.get("tur") == "ov": r["lochin"] = _yoy(146, 300, 42)
	if j.tpiy: r["ogir"] = _yoy(172, 300, 46)
	var x0 := 352.0 # qo'shin buyruqlari joystik yonida: chap bosh barmoq qo'lni siljitmay yetadi
	r["saf"] = [Vector2(x0 + 4 * 90.0, h - 64), 38.0]
	if j.get("qm") and j.qm.mashina.size(): r["nishon"] = [Vector2(w - 392, 58), 36.0]
	for i in 4: r[AMR[i]] = [Vector2(x0 + i * 90.0, h - 64), 38.0] # qo'shin buyruqlari bitta qatorda, joystik bilan zarba tugmalari orasida
	if j.get("bosqich") != null and not (j.has_method("_otsiz") and j._otsiz()): # kimga buyruq: uch tur askar
		var i := 0
		for n: String in TURI:
			if not j.guruh.any(func(g): return g.tomon == 0 and g.tirik > 0 and turi(g.tur) == TURI[n]): continue
			r[n] = [Vector2(x0 + i * 74.0, h - 150), 28.0]
			i += 1
	if j.has_method("_otsiz") and j._otsiz(): for n: String in AMR + ["tepa", "avto", "saf"]: r.erase(n)
	return r

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or j.get("tepa"): return
	if j.has_method("kut"): j.kut()
	if e is InputEventScreenTouch:
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		if e.pressed and not e.canceled:
			_uzoq = 0.0
			for n: String in _tugma:
				if p.distance_to(_tugma[n][0]) < _tugma[n][1] * 1.2:
					bosilgan[e.index] = n
					match n:
						"qilich": j.zarba_ber()
						"kamon": j.kamon_ot()
						"yarador": j.yarador_ol()
						"lochin": j.lochin_sol()
						"ogir": j.zarba_ber(true)
						"ot": j.ot_tugma()
						"saf":
							bosilgan.erase(e.index)
							j.taktika_oyna()
						"qalqon": j.qalqon = true
						"pauza":
							bosilgan.erase(e.index)
							j.orqaga()
						"nishon": j.nishon_qoy()
						"sakra": j._sakra()
						"avto" when j.get("bosqich"): j.avto_qoy(not j.avto)
						"tepa":
							bosilgan.erase(e.index)
							j.tepadan(true)
						_ when TURI.has(n): tur = "" if tur == TURI[n] else TURI[n]
						_ when tur != "" and n in AMR: j._buyruq(n, null, tur)
						_: j._buyruq(n)
					return
			if (size.x - p.x if H.s.chapaqay else p.x) < size.x * 0.45 and joy_b < 0:
				joy_b = e.index
				joy_m = p
			elif kam_b < 0:
				kam_b = e.index
				kam_p = {e.index: e.position}
			elif kam_b2 < 0:
				kam_b2 = e.index
				kam_p[e.index] = e.position
		else:
			if bosilgan.get(e.index) == "qalqon": j.qalqon = false
			bosilgan.erase(e.index)
			if e.index == joy_b:
				joy_b = -1
				joy = Vector2.ZERO
			if e.index == kam_b:
				kam_b = kam_b2
				kam_b2 = -1
			if e.index == kam_b2: kam_b2 = -1
	elif e is InputEventScreenDrag:
		if e.index == joy_b:
			var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
			joy = ((p - joy_m) / 64.0).limit_length()
			if p.distance_to(joy_m) > 90.0: joy_m = p.move_toward(joy_m, 90.0) # joystik barmoq ortidan ergashadi
		elif kam_b2 >= 0 and e.index in [kam_b, kam_b2]: # chimchilash: kamera yaqin yoki uzoq
			var bosh: Vector2 = kam_p[kam_b2 if e.index == kam_b else kam_b]
			j.kuz = clampf(j.kuz * maxf(40.0, bosh.distance_to(kam_p[e.index])) / maxf(40.0, bosh.distance_to(e.position)), 0.8, j.KUZ)
			kam_p[e.index] = e.position
		elif e.index == kam_b or bosilgan.get(e.index) == "qilich": 
			kam_p[e.index] = e.position
			j.ksurish += e.relative # zarba berayotib ham qarash mumkin

func _process(dt: float) -> void:
	if not qatlam.draw.is_connected(_tugmalar): qatlam.draw.connect(_tugmalar)
	_tugma = _moslash(_joylar())
	if bosilgan.values().any(func(n): return n in AMR) and j.get("qm") == null:
		_uzoq += dt
		if _uzoq > 0.55 and j.has_method("taktika_oyna"):
			toxtat()
			j.taktika_oyna()
	var k := _kalit() + [H.s.chapaqay, H.s.tugma_k, tur, H.s.tugma.hash()]
	if k != _eski:
		_eski = k
		qatlam.queue_redraw()
	if "qilich" in bosilgan.values(): j.zarba_ber() # bosib turilsa, ketma-ket uradi
	for x: Array in xab: x[1] -= dt
	xab = xab.filter(func(x): return x[1] > 0.0)
	queue_redraw()

func _kalit() -> Array: return [bosilgan.values(), j.toq, j.tkamon_kut > 0.0, size, j.avto, j.tpiy, _tugma.keys(), _amr()]

func toxtat() -> void:
	joy = Vector2.ZERO
	joy_b = -1
	kam_b = -1
	kam_b2 = -1
	bosilgan.clear()

func _yoz(c: CanvasItem, p: Vector2, m: String, o: int, r: Color, f: Font = Ui.MATN) -> void:
	o = int(o * Ui.k)
	var e := f.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, o).x
	p.x -= e / 2.0
	c.draw_string_outline(f, p, m, HORIZONTAL_ALIGNMENT_LEFT, -1, o, 6, Color(0, 0, 0, 0.7 * r.a))
	c.draw_string(f, p, m, HORIZONTAL_ALIGNMENT_LEFT, -1, o, r)

func _chiziq(c: CanvasItem, m: Vector2, s: float, n: Array, r := Ui.QOGOZ, q := 4.0) -> void:
	var a := PackedVector2Array()
	for x: Vector2 in n: a.append(m + x * s)
	c.draw_polyline(a, r, q, true)

func _tugmalar() -> void:
	var c: CanvasItem = qatlam
	for n: String in _tugma:
		if n == "xarita": continue # kichik xaritaning o'zi
		var m: Vector2 = _tugma[n][0]
		var r: float = _tugma[n][1]
		var bos: bool = n in bosilgan.values()
		c.draw_circle(m, r, Color(0.5, 0.36, 0.1, 0.8) if bos else Color(0.04, 0.08, 0.18, 0.62))
		c.draw_arc(m, r, 0, TAU, 40, Ui.OLTIN, 3.0, true)
		_belgi(c, n, m, r)

func _belgi(c: CanvasItem, n: String, m: Vector2, r: float) -> void:
	match n:
		"qilich":
			_chiziq(c, m, r, [Vector2(-0.42, 0.45), Vector2(-0.05, 0.12), Vector2(0.28, -0.22), Vector2(0.42, -0.55)], Ui.QOGOZ, 8.0)
			_chiziq(c, m, r, [Vector2(-0.4, 0.1), Vector2(-0.08, 0.42)], Ui.OLTIN, 6.0)
		"kamon":
			c.draw_arc(m - Vector2(r * 0.25, 0), r * 0.6, -1.25, 1.25, 20, Ui.QOGOZ, 5.0, true)
			_chiziq(c, m, r, [Vector2(-0.06, -0.57), Vector2(-0.4, 0), Vector2(-0.06, 0.57)], Ui.QOGOZ, 2.0)
			_chiziq(c, m, r, [Vector2(-0.4, 0), Vector2(0.62, 0)], Ui.OLTIN, 3.0)
			_yoz(c, m + Vector2(0, r + 20), str(j.toq), 20, Ui.QOGOZ)
		"qalqon":
			c.draw_arc(m, r * 0.52, 0, TAU, 24, Ui.QOGOZ, 5.0, true)
			c.draw_circle(m, r * 0.17, Ui.OLTIN)
		"nishon":
			c.draw_arc(m, r * 0.5, 0, TAU, 24, Ui.QOGOZ, 3.0, true)
			for v: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: c.draw_line(m + v * r * 0.25, m + v * r * 0.72, Ui.OLTIN, 3.0)
			_yoz(c, m + Vector2(0, r + 20), "Nishon", 18, Ui.QOGOZ)
		"tepa": # ustdan qaralgan maydon
			_chiziq(c, m, r, [Vector2(-0.5, -0.38), Vector2(0.5, -0.38), Vector2(0.5, 0.38), Vector2(-0.5, 0.38), Vector2(-0.5, -0.38)], Ui.QOGOZ, 3.0)
			_chiziq(c, m, r, [Vector2(-0.28, 0.2), Vector2(0.0, 0.05), Vector2(0.25, -0.18)], Ui.OLTIN, 3.0)
			_yoz(c, m + Vector2(0, r + 20), "Tepadan", 18, Ui.QOGOZ)
		"ot": # taqa
			c.draw_arc(m, r * 0.45, PI * 0.72, PI * 2.28, 20, Ui.QOGOZ, 6.0, true)
			_yoz(c, m + Vector2(0, r + 18), ("Pastga" if j.tdev else "Devorga") if j.has_method("_chiqish_joyi") and j._chiqish_joyi() != Vector2.INF else "Minish" if j.tpiy else "Tushish", 17, Ui.QOGOZ)
		"ogir": # ikki qo'llab zarba
			_chiziq(c, m, r, [Vector2(-0.45, 0.5), Vector2(0.45, -0.5)], Ui.OLTIN, 9.0)
			_yoz(c, m + Vector2(0, r + 18), "Og'ir zarba", 17, Ui.QOGOZ)
		"saf":
			for x: float in [-0.4, 0.0, 0.4]:
				for y: float in [-0.2, 0.25]: c.draw_circle(m + Vector2(x, y) * r, 4.5, Ui.QOGOZ if y > 0.0 else Ui.OLTIN)
			_yoz(c, m + Vector2(0, r + 20), "Taktika", 18, Ui.QOGOZ)
		"yarador": # yurak
			_chiziq(c, m, r, [Vector2(0, 0.45), Vector2(-0.45, -0.05), Vector2(-0.25, -0.4), Vector2(0, -0.15), Vector2(0.25, -0.4), Vector2(0.45, -0.05), Vector2(0, 0.45)], Color(1, 0.5, 0.4), 5.0)
			_yoz(c, m + Vector2(0, r + 18), "Yarador", 17, Ui.QOGOZ)
		"lochin": # qanot yozgan qush
			_chiziq(c, m, r, [Vector2(-0.55, -0.2), Vector2(-0.2, -0.3), Vector2(0, 0.1), Vector2(0.2, -0.3), Vector2(0.55, -0.2)], Ui.QOGOZ, 5.0)
			_yoz(c, m + Vector2(0, r + 18), "Lochin", 17, Ui.QOGOZ)
		"sakra": # to'siq ustidan yoy
			_sakra_belgi(c, m, r)
		"avto":
			if j.avto: c.draw_circle(m, r - 3.0, Color(0.5, 0.36, 0.1, 0.9))
			_yoz(c, m + Vector2(0, 8), "A", 26, Ui.OLTIN if not j.avto else Ui.QOGOZ, Ui.SARLAVHA)
			_yoz(c, m + Vector2(0, r + 20), "Avto", 18, Ui.QOGOZ)
		"t_otliq", "t_kamonchi", "t_piyoda":
			if tur == TURI[n]: c.draw_circle(m, r - 3.0, Color(0.5, 0.36, 0.1, 0.95))
			match n:
				"t_otliq": _chiziq(c, m, r, [Vector2(-0.42, 0.5), Vector2(-0.3, -0.05), Vector2(-0.02, -0.4), Vector2(0.06, -0.62), Vector2(0.16, -0.4), Vector2(0.52, 0.02), Vector2(0.4, 0.2), Vector2(0.08, 0.06), Vector2(0.2, 0.5)], Ui.QOGOZ, 2.5)
				"t_kamonchi":
					c.draw_arc(m - Vector2(r * 0.25, 0), r * 0.6, -1.25, 1.25, 14, Ui.QOGOZ, 3.0, true)
					_chiziq(c, m, r, [Vector2(-0.45, 0), Vector2(0.6, 0)], Ui.OLTIN, 2.5)
				_: _chiziq(c, m, r, [Vector2(-0.4, -0.45), Vector2(0.4, -0.45), Vector2(0.4, 0.1), Vector2(0, 0.55), Vector2(-0.4, 0.1), Vector2(-0.4, -0.45)], Ui.QOGOZ, 2.5)
		"pauza":
			for x: float in [-7.0, 7.0]: c.draw_line(m + Vector2(x, -10), m + Vector2(x, 10), Ui.QOGOZ, 5.0)
		_:
			if n == _amr(): c.draw_circle(m, r - 3.0, Color(0.5, 0.36, 0.1, 0.9))
			var t: Array = {"hujum": [Vector2(0, 0.45), Vector2(0, -0.45), Vector2(-0.32, -0.1), Vector2(0, -0.45), Vector2(0.32, -0.1)],
				"chekin": [Vector2(0, -0.45), Vector2(0, 0.45), Vector2(-0.32, 0.1), Vector2(0, 0.45), Vector2(0.32, 0.1)],
				"kut": [Vector2(-0.35, -0.35), Vector2(0.35, -0.35), Vector2(0.35, 0.1), Vector2(0.0, 0.5), Vector2(-0.35, 0.1), Vector2(-0.35, -0.35)], # qalqon
				"ergash": [Vector2(-0.35, 0.35), Vector2(0, -0.05), Vector2(0.35, 0.35), Vector2(0, -0.05), Vector2(0, -0.45)]}[n]
			_chiziq(c, m, r, t)
			_yoz(c, m + Vector2(0, r + 20), {"kut": "To'xta", "hujum": "Hujum", "chekin": "Chekin", "ergash": "Ergash"}[n], 18, Ui.QOGOZ)

func _sakra_belgi(c: CanvasItem, m: Vector2, r: float) -> void:
	c.draw_arc(m + Vector2(0, r * 0.28), r * 0.5, PI * 1.05, PI * 1.95, 18, Ui.QOGOZ, 4.0, true)
	_chiziq(c, m, r, [Vector2(0.2, 0.0), Vector2(0.5, 0.2), Vector2(0.56, -0.16)], Ui.QOGOZ, 4.0)
	_chiziq(c, m, r, [Vector2(0.0, 0.42), Vector2(0.0, 0.08)], Ui.OLTIN, 5.0)
	_yoz(c, m + Vector2(0, r + 18), "Chap berish" if j.get("tpiy") else "Sakrash", 17, Ui.QOGOZ)

func _joystik() -> void:
	var jm := joy_m if joy_b >= 0 else Vector2(size.x - 150 if H.s.chapaqay else 150.0, size.y - 140)
	draw_circle(jm, 78, Color(0.04, 0.08, 0.18, 0.35))
	draw_arc(jm, 78, 0, TAU, 48, Color(Ui.OLTIN, 0.6), 2.0, true)
	draw_circle(jm + joy * 60.0, 32, Color(Ui.OLTIN, 0.7))

func _draw() -> void:
	qatlam.visible = not j.tepa
	if j.tepa: return _xabarlar()
	var w := size.x
	_joystik()
	if j.tkamon_kut > 0.0: draw_arc(_tugma.kamon[0], 53.0, -PI / 2, -PI / 2 + TAU * j.tkamon_kut / 0.9, 24, Color(1, 1, 1, 0.5), 6.0)
	# jon
	_shkala(Rect2(88, 26, 250, 16), j.tjon / 100.0, Color(0.7, 0.13, 0.09))
	_yoz(self, Vector2(213, 66), "Temur", 20, Ui.QOGOZ)
	if j.has_method("_otsiz") and j._otsiz(): _yoz(self, Vector2(w / 2, 44), j.qoldi(), 26, Ui.OLTIN)
	else: _kuchlar(w)
	# kichik xarita
	var xm := Vector2(w - 92, 88)
	draw_circle(xm, 72, Color(0.12, 0.13, 0.08, 0.72))
	for b: Vector4 in j.yer.botqoqlar: draw_circle(xm + Vector2(b.x, b.y) * 0.62, minf(b.z, b.w) * 0.72, Color(0.3, 0.2, 0.1, 0.9))
	if j.qm: # devor: oq butun, ochiq joyi bo'sh
		for i in range(1, 16):
			var x: float = j.qm.x_ol(i) * 0.62
			if j.qm.hol[i] != 2 and absf(x) < 64: draw_line(xm + Vector2(x - 4, -26), xm + Vector2(x + 4, -26), Ui.OLTIN if i == 8 else Ui.QOGOZ, 4.0)
	for g in j.guruh:
		if g.tirik > 0: draw_circle(xm + (g.mar * 0.62).limit_length(68), 3.0 + sqrt(g.tirik) * 0.7, [Color(0.35, 0.6, 1.0), Color(0.95, 0.25, 0.18), Color(0.3, 0.8, 0.4)][g.rang] * (Color(1, 1, 1, 0.4) if g.hol == "qoch" else Color.WHITE))
	var f := Vector2(-sin(j.tyon), -cos(j.tyon))
	var t: Vector2 = xm + (j.tp * 0.62).limit_length(68)
	draw_colored_polygon(PackedVector2Array([t + f * 9, t - f * 5 + f.orthogonal() * 5, t - f * 5 - f.orthogonal() * 5]), Ui.OLTIN)
	draw_arc(xm, 72, 0, TAU, 48, Ui.OLTIN, 3.0, true)
	# kamon nishoni va dushman sarkardasi
	var k: Camera3D = j.kam
	for a in j.hamma:
		if a.olim >= 0.0 or not (a.sarkarda or a == j.mol): continue
		var p := Vector3(a.p.x, j.yer.bal(a.p.x, a.p.y) + a.h + (3.4 if a.sarkarda else 1.7), a.p.y)
		if k.is_position_behind(p): continue
		var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
		if a.sarkarda:
			draw_colored_polygon(PackedVector2Array([e, e + Vector2(-9, -16), e + Vector2(9, -16)]), Color(1, 0.3, 0.2) if a.kim < 0 else Color(0.35, 0.65, 1.0))
			_shkala(Rect2(e.x - 28, e.y - 26, 56, 6), a.jon / a.toliq, Color(0.9, 0.2, 0.15) if a.kim < 0 else Color(0.3, 0.6, 1.0))
			if a.kim >= 0 and a.p.distance_to(j.tp) < 60.0: _yoz(self, e - Vector2(0, 32), H.sarkarda_nomi(a.kim), 17, Ui.QOGOZ)
		else: # kamon nishoni: halqa uning joni qancha qolganini ko'rsatadi
			draw_arc(e, 15, 0, TAU, 28, Color(0, 0, 0, 0.55), 6.0, true)
			draw_arc(e, 15, -PI / 2, -PI / 2 + TAU * clampf(a.jon / a.toliq, 0.0, 1.0), 28, Color(1, 0.85, 0.4, 0.95), 3.5, true)
	if j.qm: # nishondagi devor va buzilayotgan darvoza holati
		for i: int in ({8: 1, j.qm.nishon: 1} if j.qm.mashina.size() else {8: 1}):
			if j.qm.hol[i] == 2 or (i == 8 and j.qm.jon[8] >= 260.0 and j.qm.nishon != 8): continue
			var p := Vector3(j.qm.x_ol(i), 10.5 if i != 8 else 13.0, j.qm.ZD)
			if k.is_position_behind(p): continue
			var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
			_shkala(Rect2(e.x - 40, e.y, 80, 7), j.qm.jon[i] / (260.0 if i == 8 else 100.0), Color(0.85, 0.7, 0.45))
			if i == j.qm.nishon and j.qm.mashina.size(): draw_arc(e - Vector2(0, 16), 9, 0, TAU, 20, Color(1, 0.35, 0.2), 3.0, true)
	if j.get("ish") and j.ish.ish != "otish": # topshiriq joyi: oltin belgi
		var p := Vector3(j.ish.joyi.x, j.yer.bal(j.ish.joyi.x, j.ish.joyi.y) + 6.0, j.ish.joyi.y)
		if not k.is_position_behind(p):
			var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
			draw_colored_polygon(PackedVector2Array([e, e + Vector2(-11, -15), e + Vector2(0, -30), e + Vector2(11, -15)]), Color(1.0, 0.82, 0.25))
			_yoz(self, e - Vector2(0, 38), "%d m" % int(j.ish.joyi.distance_to(j.tp)), 18, Ui.OLTIN)
	# ekrandan tashqaridagi eng yaqin dushman tomoni
	var yq = j._eng_yaqin(60.0)
	if yq:
		var m: Vector2 = (yq.p - j.tp).rotated(j.kyon)
		if absf(atan2(m.x, -m.y)) > 0.62:
			var o := m.normalized()
			var e := size / 2.0 + o * Vector2(size.x * 0.27, size.y * 0.3)
			draw_colored_polygon(PackedVector2Array([e + o * 22, e + o.orthogonal() * 13, e - o.orthogonal() * 13]), Color(1, 0.3, 0.2, 0.8))
	_xabarlar()
	if j.tjon < 30.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 0, 0, 0.16 * (1.0 - j.tjon / 30.0)))

func _kuchlar(w: float) -> void: # ikki tomon kuchi
	var ish = j.get("ish") if j.get("ish") else j.get("bin")
	if ish: # topshiriq: nima qilish kerak va qancha qoldi
		_yoz(self, Vector2(w / 2 - 96, 88), ish.matn(), 21, Ui.OLTIN)
		_shkala(Rect2(w / 2 - 196, 98, 200, 9), ish.ulushi(), Color(0.35, 0.7, 0.35))
	# bitta chiziq: chegara kimning kuchi ko'p bo'lsa, o'shandan qochadi
	var biz: float = j.kuch(0) * (j.safim.values().reduce(func(a, b): return a + b, 0) if j.get("safim") else H.jami())
	var ular: float = j.kuch(1) * j.dushman_jami
	var r := Rect2(w / 2 - 256, 24, 320, 16)
	var u := biz / maxf(1.0, biz + ular)
	draw_rect(r.grow(2), Color(0, 0, 0, 0.65))
	draw_rect(Rect2(r.position, Vector2(r.size.x * u, r.size.y)), Color(0.2, 0.42, 0.85))
	draw_rect(Rect2(r.position + Vector2(r.size.x * u, 0), Vector2(r.size.x * (1.0 - u), r.size.y)), Color(0.75, 0.16, 0.12))
	draw_rect(r.grow(2), Ui.OLTIN, false, 1.5)
	draw_line(r.position + Vector2(r.size.x * u, -5), r.position + Vector2(r.size.x * u, r.size.y + 5), Ui.QOGOZ, 3.0)
	if j.bir > 1.0: # butun qo'shin sonlari
		_yoz(self, Vector2(w / 2 - 181, 58), "Siz %d" % biz, 18, Ui.QOGOZ)
		_yoz(self, Vector2(w / 2 - 11, 58), "Yov %d" % ular, 18, Ui.QOGOZ)

func _shkala(r: Rect2, q: float, c: Color, teskari := false) -> void:
	draw_rect(r.grow(2), Color(0, 0, 0, 0.65))
	var e := r.size.x * clampf(q, 0, 1)
	draw_rect(Rect2(r.position + Vector2(r.size.x - e if teskari else 0.0, 0), Vector2(e, r.size.y)), c)
	draw_rect(r.grow(2), Ui.OLTIN, false, 1.5)

func _xabarlar() -> void:
	for i in xab.size():
		var en := Ui.MATN.get_string_size(xab[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 36.0
		draw_rect(Rect2(size.x / 2 - en / 2, 147 + i * 34, en, 33), Color(0.03, 0.06, 0.14, 0.55 * minf(1.0, xab[i][1])))
		_yoz(self, Vector2(size.x / 2, 172 + i * 34), xab[i][0], 26, Color(Ui.OLTIN if xab[i][2] else Color(1, 0.5, 0.4), minf(1.0, xab[i][1])))
