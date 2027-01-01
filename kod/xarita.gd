extends Control
# Dunyo xaritasi: kim qayerda, unga boradigan yo'lda kimlar turibdi. Manzilni o'yinchi tanlaydi
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
const Qissa = preload("res://kod/qissa.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Bozor = preload("res://kod/bozor.gd")
const Karvon = preload("res://kod/karvon.gd")
const Dunyo = preload("res://kod/dunyo.gd")
var param := {}
var ui: Control
var x: TextureRect
var u: Control # belgilar qatlami
var k := 1.0 # ekran pikseli / dunyo metri
var m := Vector2.ZERO # ekran o'rtasidagi dunyo nuqtasi
var kamk := 1.0
var barmoq := {}
var surildi := 0.0
var tan := ""
var panel: Control
var tp := Vector2.ZERO
var yol := PackedVector2Array()
var korinish := 0 # 0 siyosat, 1 boj, 2 qo'shin
var davlat_joy := {} # davlat -> [markazi, shaharlari soni]: katta nomlar uchun
const CHET := 34 # oyna chetidan ekran chetigacha
const KORINISH := ["Siyosat", "Boj", "Qo'shin", "Karvonlar"]

func _sark_joyi(b: Dictionary) -> Vector2: # dunyo nuqtasi
	var g := Olam.joy(b.ga)
	return Olam.joy(Qissa.ozim(b.ga)).lerp(g, H.buyruq_ulush(b)) if b.hol in ["yol", "qayt"] else g

var kq: Control # karvonlar qatlami: o'zi jonlanadi, shahar nomlari qayta chizilmaydi
var sek := 0.0
var tan_kv := {}
var tan_s := {} # tanlangan sarkarda buyrug'i

func _ready() -> void:
	Olam.yukla()
	Karvon.boshla()
	O.fonlar({"kuy": 0.8})
	tp = Vector2(H.s.joyim[0], H.s.joyim[1]) if H.s.joyim.size() == 2 else Olam.joy("kesh")
	var il := Ui.ildiz(self)
	var fon := ColorRect.new() # ostidagi ekran xira ko'rinib turadi
	fon.color = Color(0.0, 0.0, 0.02, 0.45)
	fon.set_anchors_preset(PRESET_FULL_RECT)
	fon.mouse_filter = MOUSE_FILTER_IGNORE
	il.add_child(fon)
	var chet := Panel.new()
	chet.mouse_filter = MOUSE_FILTER_IGNORE
	chet.add_theme_stylebox_override("panel", Ui.quti(Color(0.03, 0.06, 0.14), Ui.OLTIN, 3, 0))
	chet.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, CHET - 3)
	il.add_child(chet)
	ui = Control.new()
	ui.clip_contents = true
	ui.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, CHET)
	ui.mouse_filter = MOUSE_FILTER_IGNORE
	il.add_child(ui)
	x = TextureRect.new()
	x.texture = Olam.Siqiq.rasm("dunyo_x.jpg")
	x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	x.mouse_filter = MOUSE_FILTER_IGNORE
	x.material = ShaderMaterial.new()
	x.material.shader = preload("res://shader/xarita.gdshader")
	x.material.set_shader_parameter("viloyat", preload("res://rasm/viloyat.png"))
	ui.add_child(x)
	kq = Control.new()
	kq.set_anchors_preset(PRESET_FULL_RECT)
	kq.mouse_filter = MOUSE_FILTER_IGNORE
	kq.draw.connect(_karvon_chiz)
	ui.add_child(kq)
	u = Control.new()
	u.set_anchors_preset(PRESET_FULL_RECT)
	u.mouse_filter = MOUSE_FILTER_IGNORE
	u.draw.connect(_chiz)
	ui.add_child(u)
	var tb := ColorRect.new()
	tb.color = Color(0.03, 0.06, 0.14, 0.85)
	tb.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	tb.offset_bottom = 52
	ui.add_child(tb)
	var s := Ui.yozuv("%d-kun     Askar: %d     Oltin: %d     Shaharlaringiz: %d" % [H.s.kun, H.jami(), H.s.oltin, H.shaharlar()], 22)
	s.position = Vector2(30, 14)
	ui.add_child(s)
	var q := Ui.qator()
	q.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE, 24)
	q.grow_vertical = GROW_DIRECTION_BEGIN
	q.add_child(Ui.tugma("Yopish", orqaga, 200))
	q.add_child(Ui.tugma("Sarkardalar (%d)" % H.s.buyruq.size(), _sark_royxat, 210))
	q.add_child(Ui.tugma("Solnoma", func(): Solnoma.och(ui, func(n):
		m = Olam.joy(n)
		_joyla()
		_tanla(n)), 170))
	q.add_child(Ui.tugma("Xabarlar", func():
		var o := Ui.oyna(ui, "Dunyo xabarlari")
		for x: Array in H.s.xabar.slice(0, 9): o[1].add_child(Ui.matn("%d-kun. %s" % [x[0], x[1]], 760, 20))
		if H.s.xabar.is_empty(): o[1].add_child(Ui.matn("Hozircha hamma joy tinch.", 760, 22))
		o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 760)), 150))
	ui.add_child(q)
	var w := Ui.ustun(8) # chap chekkada: ko'rinish turi, kattalashtirish va Temurning yoniga qaytish
	w.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	w.position = Vector2(24, 68)
	var kb := Ui.tugma("Siyosat", func(): pass, 128)
	kb.pressed.connect(func():
		korinish = (korinish + 1) % KORINISH.size()
		kb.text = KORINISH[korinish]
		_yop()
		_ranglar()
		kq.queue_redraw())
	w.add_child(kb)
	for t: Array in [["+", func(): _kat(1.5)], ["−", func(): _kat(1.0 / 1.5)], ["Temur", func():
		m = tp
		k = maxf(k, kamk * 4.2)
		_joyla()]]: w.add_child(Ui.tugma(t[0], t[1], 128))
	for t: Control in w.get_children():
		t.custom_minimum_size.y = 50
		t.add_theme_font_size_override("font_size", 21)
	ui.add_child(w)
	_ranglar()
	kamk = 0.1
	ui.resized.connect(_olcham)
	_olcham()
	k = kamk * 4.2
	m = tp
	if H.s.nishon != "": _yol(H.s.nishon)
	_joyla()
	if param.has("sark"): for b: Dictionary in H.s.buyruq: if int(b.kim) == param.sark: _sark_tanla(b)
	if param.has("joy"):
		m = Olam.joy(param.joy)
		_joyla()
		_tanla(param.joy)

func _kat(n: float) -> void: # ekran o'rtasiga qarab kattalashadi
	k *= n
	_joyla()

func orqaga() -> void: H.asosiy.yop_xarita()

func _olcham() -> void:
	var e := ui.size
	kamk = maxf(e.x / Olam.CHEKKA.size.x, e.y / Olam.CHEKKA.size.y)
	k = maxf(k, kamk)
	_joyla()

func _ranglar() -> void:
	davlat_joy.clear()
	var r := Image.create_empty(Olam.J.joy.size() + 1, 1, false, Image.FORMAT_RGBA8)
	var i := 0
	for n: String in Olam.J.joy:
		i += 1
		var d := H.egasi(n)
		var c := Color(Olam.J.davlat[d].rang) if not H.meniki(n) else Color(0.12, 0.3, 0.85)
		if korinish == 1: c = Color(0.75, 0.68, 0.5).lerp(Color(0.85, 0.5, 0.0), clampf(log(1.0 + H.shahar_boji(n)) / 10.0, 0.0, 1.0)) # to'qroq oltin: ko'p boj
		elif korinish == 2 and not H.meniki(n): # yashil: kuchimiz yetadi, qizil: yetmaydi
			c = Color(0.2, 0.62, 0.25).lerp(Color(0.75, 0.14, 0.08), smoothstep(0.35, 1.3, H.garnizon(n) / maxf(1.0, H.jami())))
		if d != "qaroqchi" and int(Olam.J.joy[n].asos) > 0:
			var q: Array = davlat_joy.get_or_add(d, [Vector2.ZERO, 0])
			q[0] += Olam.joy(n)
			q[1] += 1
		r.set_pixel(i, 0, c)
	x.material.set_shader_parameter("rang", ImageTexture.create_from_image(r))

func _joyla() -> void:
	var e := ui.size
	k = clampf(k, kamk, kamk * 14.0)
	x.material.set_shader_parameter("yaqin", k / kamk)
	m = m.clamp(Olam.CHEKKA.position + e * 0.5 / k, Olam.CHEKKA.end - e * 0.5 / k)
	x.size = Olam.CHEKKA.size * k
	x.position = _e(Olam.CHEKKA.position)
	kq.queue_redraw()
	u.queue_redraw()

func _e(p: Vector2) -> Vector2: return (p - m) * k + ui.size * 0.5

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag: ev = ev.xformed_by(Transform2D(0.0, -ui.global_position)) # oyna ichidagi joyi
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if barmoq.is_empty(): surildi = 0.0
			barmoq[ev.index] = ev.position
		else:
			if barmoq.size() == 1 and surildi < 14.0: _bos(ev.position)
			barmoq.erase(ev.index)
	elif ev is InputEventScreenDrag and barmoq.has(ev.index):
		surildi += ev.relative.length()
		if barmoq.size() == 1: m -= ev.relative / k
		else: # ikki barmoq: orasi ochilsa kattalashadi
			var b: Vector2 = barmoq[ev.index]
			for i: int in barmoq:
				if i == ev.index: continue
				var o: Vector2 = barmoq[i]
				var w := (o - ui.size * 0.5) / k + m # qo'zg'almagan barmoq ostidagi nuqta joyida qoladi
				k = clampf(k * maxf(20.0, ev.position.distance_to(o)) / maxf(20.0, b.distance_to(o)), kamk, kamk * 14.0)
				m = w - (o - ui.size * 0.5) / k
				break
		barmoq[ev.index] = ev.position
		_joyla()

func _bos(p: Vector2) -> void:
	if korinish == 3: # avval karvon
		var yq := {}
		for kv: Dictionary in H.s.karvon: if _e(Karvon.joyi(kv)).distance_to(p) < minf(34.0, _e(Karvon.joyi(yq)).distance_to(p) if yq else INF): yq = kv
		if yq: return _karvon_tanla(yq)
	for b: Dictionary in H.s.buyruq: if Olam.J.joy.has(b.ga) and Rect2(_e(_sark_joyi(b)) + (Vector2(8, -52) if b.hol in ["himoya", "qamal"] else Vector2(-16, -24)), Vector2(44, 44)).has_point(p): return _sark_tanla(b)
	var eng := 52.0
	var r := ""
	for n: String in Olam.J.joy:
		if not _korinadi(n): continue
		var d := _e(Olam.joy(n)).distance_to(p)
		if d < eng:
			eng = d
			r = n
	if r != "": _tanla(r)
	else: _yop()

func _korinadi(n: String) -> bool: # uzoqdan faqat yirik joylar
	if H.yoqolgan(n): return false
	return n == tan or n == H.s.nishon or n == "kesh" or H.meniki(n) or k > kamk * 3.2 or (k > kamk * 1.7 and Olam.J.joy[n].asos >= 38) or not Qissa.joyda(n).is_empty()

func _rang(n: String) -> Color:
	if H.meniki(n): return Color(0.25, 0.5, 1.0)
	var q := H.munosabat(H.egasi(n))
	return Color(0.9, 0.25, 0.18) if q < -30 else (Color(0.35, 0.8, 0.4) if q >= 15 else Ui.QOGOZ)

func _chiz() -> void:
	var f: Font = Ui.MATN
	var e := ui.size
	if yol.size() > 1:
		var l := PackedVector2Array()
		for q in yol: l.append(_e(q))
		u.draw_polyline(l, Color(0, 0, 0, 0.6), 8.0, true)
		u.draw_polyline(l, Color(1.0, 0.82, 0.25), 4.0, true)
	var band: Array[Rect2] = [Rect2(0, 0, 170, 350), Rect2(0, e.y - 100, 760, 100)] # tugmalar ostida yozuv bo'lmasin
	if k < kamk * 5.0: # davlat nomlari: uzoqdan katta, yaqinda shahar nomlariga joy beradi
		var dl: Array = davlat_joy.keys()
		dl.sort_custom(func(a, b): return (999 if a == "temur" else davlat_joy[a][1]) > (999 if b == "temur" else davlat_joy[b][1]))
		for d: String in dl:
			var q: Array = davlat_joy[d]
			if q[1] < 2 and k < kamk * 1.8 and d != "temur": continue
			var mk: Vector2 = q[0] / q[1]
			var eng := "" # markazga eng yaqin o'z shahri: nom qo'shnining ustiga tushmasin
			for n: String in Olam.J.joy: if H.egasi(n) == d and int(Olam.J.joy[n].asos) > 0 and (eng == "" or Olam.joy(n).distance_to(mk) < Olam.joy(eng).distance_to(mk)): eng = n
			var o := clampi(17 + int(sqrt(q[1]) * 4.0), 19, 38)
			var nm: String = ("Temur davlati" if d == "temur" else Olam.J.davlat[d].nom).to_upper()
			var w := Ui.SARLAVHA.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, o).x
			var p := _e(Olam.joy(eng)) + Vector2(-w * 0.5, -20.0)
			var j := Rect2(p.x, p.y - o, w, o + 4)
			if band.any(func(b): return b.grow(9.0).intersects(j)): continue
			band.append(j)
			u.draw_string_outline(Ui.SARLAVHA, p, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, o, 4, Color(0.97, 0.9, 0.72, 0.85))
			u.draw_string(Ui.SARLAVHA, p, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, o, Color(0.07, 0.13, 0.4) if d == "temur" else Color(0.22, 0.09, 0.03))
	var nuqta: Array[Vector2] = []
	var nomlar: Array = Olam.J.joy.keys()
	nomlar.sort_custom(func(a, b): return (1000 if a == tan or H.meniki(a) else Olam.J.joy[a].asos) > (1000 if b == tan or H.meniki(b) else Olam.J.joy[b].asos))
	for n: String in nomlar:
		if not _korinadi(n): continue
		var p := _e(Olam.joy(n))
		if not Rect2(-60, -60, e.x + 120, e.y + 120).has_point(p): continue
		var c := _rang(n)
		var r := clampf(6.0 + sqrt(float(Olam.J.joy[n].asos)) * 0.42, 7.0, 13.0) + (4.0 if n == tan else 0.0) # katta shahar belgisi ham katta
		if n != tan and n != H.s.nishon and Qissa.joyda(n).is_empty() and nuqta.any(func(q): return q.distance_to(p) < 17.0): # tiqilinch: kichigi nuqta bo'ladi
			u.draw_circle(p, 3.5, Color(0.08, 0.05, 0.02))
			u.draw_circle(p, 2.4, c)
			continue
		nuqta.append(p)
		var s: PackedVector2Array
		match Olam.J.joy[n].tur:
			"shahar": s = [Vector2(-1, 1), Vector2(-1, -0.4), Vector2(-0.6, -0.4), Vector2(0, -1.3), Vector2(0.6, -0.4), Vector2(1, -0.4), Vector2(1, 1)]
			"orda": s = [Vector2(-1.1, 0.9), Vector2(-0.9, 0), Vector2(0, -0.9), Vector2(0.9, 0), Vector2(1.1, 0.9)]
			"xaroba": s = [Vector2(-1, 1), Vector2(-1, -0.7), Vector2(-0.3, 0.1), Vector2(0.2, -0.5), Vector2(1, 0.4), Vector2(1, 1)]
			_: s = [Vector2(-1, 1), Vector2(-1, -0.9), Vector2(-0.4, -0.9), Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, -0.9), Vector2(1, -0.9), Vector2(1, 1)]
		for i in s.size(): s[i] = p + s[i] * r
		u.draw_colored_polygon(s, c)
		s.append(s[0])
		u.draw_polyline(s, Color(0.08, 0.05, 0.02), 2.0, true)
		var nom: String = Olam.J.joy[n].nom + ("" if korinish in [0, 3] or Olam.J.joy[n].asos <= 0 else "  %d" % (H.shahar_boji(n) if korinish == 1 else (H.posbon(n) if H.meniki(n) else H.garnizon(n))))
		var o := 19 if Olam.J.joy[n].asos >= 60 or n == tan else 16
		var w := f.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, o).x
		var j := Rect2(p.x - w * 0.5 - 4, p.y + r + 2, w + 8, o + 6)
		var bosiq := false
		for q in band: if q.intersects(j): bosiq = true
		if bosiq and n != tan: continue
		band.append(j)
		u.draw_string_outline(f, Vector2(p.x - w * 0.5, j.position.y + o), nom, HORIZONTAL_ALIGNMENT_LEFT, -1, o, 7, Color(0.05, 0.03, 0.01, 0.85))
		u.draw_string(f, Vector2(p.x - w * 0.5, j.position.y + o), nom, HORIZONTAL_ALIGNMENT_LEFT, -1, o, Ui.QOGOZ)
	for y: Dictionary in H.s.yurish: # davlatlarning qo'shinlari
		var a := _e(Olam.joy(y.dan))
		var b := _e(Olam.joy(y.ga))
		var o := (b - a).normalized()
		var c := Color(1.0, 0.3, 0.2) if H.meniki(y.ga) else Color(Olam.J.davlat[y.davlat].rang).lightened(0.25)
		b -= o * 16.0
		a += o * 12.0
		if a.distance_to(b) < 8.0 or (b - a).dot(o) < 0.0: continue
		for q: Array in [[Color(0.05, 0.03, 0.01, 0.8), 9.0], [c, 5.0]]: u.draw_line(a, b - o * 10.0, q[0], q[1], true)
		u.draw_colored_polygon(PackedVector2Array([b, b - o * 16.0 + o.orthogonal() * 9.0, b - o * 16.0 - o.orthogonal() * 9.0]), c)
		if k > kamk * 3.0: u.draw_string_outline(f, (a + b) / 2.0, str(int(y.n)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Color(0.05, 0.03, 0.01))
		if k > kamk * 3.0: u.draw_string(f, (a + b) / 2.0, str(int(y.n)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Ui.QOGOZ)
	for b: Dictionary in H.s.buyruq: # o'z sarkardalarim: qayerda, nima qilyapti
		if not Olam.J.joy.has(b.ga): continue
		var g := _e(Olam.joy(b.ga))
		var qs := _e(Olam.joy(Qissa.ozim(b.ga))) if b.hol != "himoya" else g
		var yo := (g - qs).normalized()
		var hz := qs.lerp(g, H.buyruq_ulush(b)) if b.hol in ["yol", "qayt"] else g # hozir turgan joyi
		if qs.distance_to(g) > 40.0: u.draw_dashed_line(qs + yo * 12.0, g - yo * 18.0, Color(0.35, 0.65, 1.0), 4.0, 12.0)
		var bp := hz + Vector2(16, -16) if hz == g else hz + Vector2(-4, 12)
		if b == tan_s: u.draw_arc(hz, 24.0, 0.0, TAU, 32, Color(0.6, 0.85, 1.0), 3.0, true)
		u.draw_line(bp, bp - Vector2(0, 24), Color(0.05, 0.03, 0.01), 3.0)
		u.draw_colored_polygon(PackedVector2Array([bp - Vector2(0, 24), bp + Vector2(19, -19), bp - Vector2(0, 11)]), Color(0.25, 0.5, 1.0))
		if k > kamk * 2.0: _yoz(bp + Vector2(4, 4), "%s, %d" % [H.sarkarda_nomi(int(b.kim)), int(b.n)], 16, Color(0.75, 0.88, 1.0))
	for q: Dictionary in H.s.qissa.ochiq: # sizni kutayotganlar
		var p := _e(Olam.joy(q.joy)) - Vector2(0, 17)
		for x_: Array in [[17.0, Color(0.05, 0.03, 0.01)], [14.0, Color(1.0, 0.8, 0.2)]]: u.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-0.7, -1) * x_[0], p + Vector2(0, -2) * x_[0], p + Vector2(0.7, -1) * x_[0]]), x_[1])
		_yoz(p + Vector2(-3, -9), "!", 17, Color(0.2, 0.08, 0.0), 0)
	if H.s.nishon != "": # manzil bayrog'i
		var p := _e(Olam.joy(H.s.nishon))
		u.draw_arc(p, 21.0, 0.0, TAU, 32, Color(1.0, 0.82, 0.25), 3.0, true)
	_izohlar(e)
	var t := _e(tp)
	u.draw_circle(t, 11, Color(0.05, 0.03, 0.01))
	u.draw_circle(t, 8, Ui.OLTIN)
	u.draw_circle(t, 3.5, Color(0.12, 0.2, 0.6))

func _yoz(p: Vector2, s: String, o: int, c: Color, chet := 6) -> void:
	if chet: u.draw_string_outline(Ui.MATN, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, o, chet, Color(0.05, 0.03, 0.01, 0.9))
	u.draw_string(Ui.MATN, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, o, c)

func _izohlar(e: Vector2) -> void: # pastda, o'ngda: belgilar nimani bildiradi
	if panel: return
	var l: Array = [[[Color(0.25, 0.5, 1.0), "sizniki"], [Color(0.35, 0.8, 0.4), "do'st"], [Ui.QOGOZ, "betaraf"], [Color(0.9, 0.25, 0.18), "dushman"], [Color(1.0, 0.8, 0.2), "voqea"]],
		[[Color(0.85, 0.5, 0.0), "boji ko'p"], [Color(0.75, 0.68, 0.5), "boji kam"]], [[Color(0.2, 0.62, 0.25), "kuchim yetadi"], [Color(0.75, 0.14, 0.08), "kuchi ustun"]], [[Color(1.0, 0.72, 0.2), "karvon"], [Color(0.45, 0.75, 1.0), "sizniki"]]][korinish]
	var w := 150.0
	var r := Rect2(e.x - w - 20, e.y - l.size() * 25 - 34, w, l.size() * 25 + 14)
	u.draw_rect(r, Color(0.03, 0.06, 0.14, 0.82))
	u.draw_rect(r, Color(Ui.OLTIN, 0.7), false, 2.0)
	for i in l.size():
		var p := r.position + Vector2(18, 20 + i * 25)
		u.draw_circle(p, 7.0, l[i][0])
		_yoz(p + Vector2(16, 6), l[i][1], 17, Ui.QOGOZ, 0)

func _yol(n: String) -> void:
	var a := Olam.yaqin_joy(tp)
	yol = Olam.yol_chiziq(Olam.yol_top(a, n))

const TUYA := [Vector2(-1.0, 0.9), Vector2(-0.95, -0.1), Vector2(-0.6, -0.35), Vector2(-0.35, -0.95), Vector2(-0.1, -0.35), Vector2(0.2, -0.95), Vector2(0.45, -0.3), Vector2(0.75, -0.25), Vector2(0.9, -1.0), Vector2(1.35, -1.05), Vector2(1.35, -0.75), Vector2(1.1, -0.7), Vector2(1.0, 0.1), Vector2(0.7, 0.25), Vector2(0.65, 0.9), Vector2(0.4, 0.9), Vector2(0.35, 0.3), Vector2(-0.55, 0.3), Vector2(-0.7, 0.9)]
func _process(dt: float) -> void:
	sek += dt
	if korinish == 3 and Engine.get_process_frames() % 3 == 0: kq.queue_redraw()

func _karvon_chiz() -> void: # Ipak yo'li: har karvonning yo'li bo'ylab mol oqadi, tuya belgisi hozirgi joyida
	var oyna := Rect2(Vector2.ZERO, ui.size).grow(30.0)
	for kv: Dictionary in H.s.karvon:
		var c := Color(0.45, 0.75, 1.0) if int(kv.ozim) or int(kv.soq) else Color(1.0, 0.72, 0.2)
		var p := _e(Karvon.joyi(kv))
		if korinish == 3:
			var ch := Karvon.chiziq(kv)
			var l := PackedVector2Array()
			for q: Vector2 in ch[1]: l.append(_e(q))
			var men: bool = tan_kv == kv
			kq.draw_polyline(l, Color(0.2, 0.08, 0.02, 0.75 if men else 0.4), 6.0 if men else 4.0)
			kq.draw_polyline(l, Color(c, 0.95 if men else 0.5), 3.0 if men else 2.0)
			if kv.hol == "yol": # oldinda oqayotgan nuqtalar
				var qd := 26.0 / k
				var s: float = kv.u + fposmod(sek * 16.0 / k, qd)
				var i := 1
				for _n in 40:
					while i < ch[2].size() - 1 and ch[2][i] < s: i += 1
					if s >= ch[2][-1]: break
					var q: Vector2 = _e(ch[1][i - 1].lerp(ch[1][i], clampf((s - ch[2][i - 1]) / maxf(0.01, ch[2][i] - ch[2][i - 1]), 0.0, 1.0)))
					if oyna.has_point(q): kq.draw_circle(q, 2.6, Color(1.0, 0.95, 0.75))
					s += qd
		elif k < kamk * 2.0 and not (int(kv.ozim) or int(kv.soq)): continue
		if not oyna.has_point(p): continue
		var r := 11.0 if korinish == 3 else 7.0
		var t := PackedVector2Array()
		var chap: float = -1.0 if Karvon.chiziq(kv)[1][-1].x < Karvon.joyi(kv).x else 1.0
		for q: Vector2 in TUYA: t.append(p + q * Vector2(chap, 1.0) * r)
		kq.draw_circle(p, r * 1.75, Color(0.12, 0.05, 0.02, 0.6))
		kq.draw_colored_polygon(t, c)

func _sark_tanla(b: Dictionary) -> void:
	_yop()
	tan_s = b
	m = _sark_joyi(b)
	_joyla()
	var v := _panel()
	v.add_child(Ui.yozuv(H.sarkarda_nomi(int(b.kim)), 28, Ui.OLTIN, true))
	v.add_child(Ui.matn(H.buyruq_matni(b), 400, 21))
	v.add_child(Ui.matn("Mahorati %.1f" % H.mahorat(int(b.kim)), 400, 19))
	if b.hol != "qayt": v.add_child(Ui.tugma("Qaytsin", func():
		H.qaytar(b)
		_sark_tanla(b), 400))

func _sark_royxat() -> void: # yurishdagi hamma sarkardalar: bosilsa, xarita o'shaning ustiga boradi
	_yop()
	var v := _panel()
	v.add_child(Ui.yozuv("Yurishdagi sarkardalar", 26, Ui.OLTIN, true))
	if H.s.buyruq.is_empty(): v.add_child(Ui.matn("Hozir hech kim yurishda emas. Saroydagi sarkardalar ro'yxatidan yuboring.", 400, 20))
	for b: Dictionary in H.s.buyruq.slice(0, 7): # shortcut: oynaga yettitasi sig'adi; qolganlari xaritada bayrog'i bilan
		var t := Ui.tugma("%s: %s" % [H.sarkarda_nomi(int(b.kim)), {"yol": "yo'lda", "qayt": "qaytyapti", "himoya": "himoyada", "qamal": "qamalda"}[b.hol]], _sark_tanla.bind(b), 400)
		t.custom_minimum_size.y = 50
		t.add_theme_font_size_override("font_size", 20)
		v.add_child(t)

func _karvon_tanla(kv: Dictionary) -> void:
	_yop()
	tan_kv = kv
	var v := _panel()
	v.add_child(Ui.yozuv("Karvon: %d tuya" % kv.son, 30, Ui.OLTIN, true))
	v.add_child(Ui.matn("%s: %sdan %sga" % [Bozor.MOL[kv.m][0], Olam.J.joy[kv.dan].nom, Olam.J.joy[kv.ga].nom], 400, 22))
	v.add_child(Ui.matn("Yetib keldi, yuk tushiryapti va yangi mol yig'yapti." if kv.hol == "tur" else "Yo'lda, taxminan %d kunda yetadi.%s" % [Karvon.kun_qoldi(kv), " Hozir tunash uchun to'xtagan." if Karvon.kechami() else ""], 400, 20))
	v.add_child(Ui.matn("Narxi: %sda %d, %sda %d oltin." % [Olam.J.joy[kv.dan].nom, Bozor.narx(kv.dan, kv.m), Olam.J.joy[kv.ga].nom, Bozor.narx(kv.ga, kv.m)], 400, 20))
	if int(kv.ozim): v.add_child(Ui.matn("Bu sizning molingiz: %d dona, %d soqchi bilan." % [kv.ozim, kv.soq], 400, 20))
	elif int(kv.soq): v.add_child(Ui.matn("Siz bergan %d soqchi qo'riqlayapti." % kv.soq, 400, 20))
	v.add_child(Ui.matn("Talanish xavfi: %s" % ("past" if Karvon.xavf(kv) < 0.008 else "o'rtacha" if Karvon.xavf(kv) < 0.02 else "yuqori"), 400, 20))
	u.queue_redraw()

func _yop() -> void:
	tan = ""
	tan_kv = {}
	tan_s = {}
	if panel: panel.queue_free()
	panel = null
	yol.clear()
	if H.s.nishon != "": _yol(H.s.nishon)
	u.queue_redraw()

func _panel() -> VBoxContainer:
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT, PRESET_MODE_MINSIZE, 16)
	panel.grow_horizontal = GROW_DIRECTION_BEGIN
	panel.grow_vertical = GROW_DIRECTION_BOTH
	ui.add_child(panel)
	var v := Ui.ustun(9)
	panel.add_child(v)
	return v

func _tanla(n: String) -> void:
	_yop()
	tan = n
	_yol(n)
	var j: Dictionary = Olam.J.joy[n]
	var d := H.egasi(n)
	var dn: Dictionary = Olam.J.davlat[d]
	var v := _panel()
	v.add_child(Ui.yozuv(j.nom, 30, Ui.OLTIN, true))
	v.add_child(Ui.matn(j.izoh, 400, 19))
	var vq := Qissa.joyda(n)
	if vq: v.add_child(Ui.matn("Sizni kutishyapti: %s. Darvoza oldida." % Qissa.tarif(vq).nom, 400, 20))
	if H.meniki(n): v.add_child(Ui.matn("Sizniki. Kuniga %d oltin." % H.shahar_boji(n), 400, 20))
	else: v.add_child(Ui.matn("%s (%s)\nMunosabat: %s\nHimoyachilar: %d    Siz: %d" % [dn.nom, dn.hukmdor, Dunyo.soz(d), H.garnizon(n), H.jami()], 400, 20))
	var ora: Array = Olam.yol_top(Olam.yaqin_joy(tp), n).slice(1, -1).filter(func(q): return not H.yoqolgan(q))
	if ora.size():
		var s := "Yo'lda: "
		for i in mini(6, ora.size()):
			var q: String = ora[i]
			s += ("" if i == 0 else ", ") + "%s (%s)" % [Olam.J.joy[q].nom, "sizniki" if H.meniki(q) else "%s, %d kishi" % [Dunyo.soz(H.egasi(q)), H.garnizon(q)]]
		if ora.size() > 6: s += " va yana %d joy" % (ora.size() - 6)
		v.add_child(Ui.matn(s, 400, 18))
	if H.s.nishon != n:
		v.add_child(Ui.tugma("Manzil qilib belgilash", func():
			H.s.nishon = n
			H.saqla()
			_tanla(n), 400))
	else:
		v.add_child(Ui.tugma("Belgini olib tashlash", func():
			H.s.nishon = ""
			H.saqla()
			_yop(), 400))
	if H.meniki(n) and tp.distance_to(Olam.joy(n)) > 150.0:
		var soat := maxi(1, int(tp.distance_to(Olam.joy(n)) / Dunyo.SOAT_YOL))
		v.add_child(Ui.tugma("U yerga ko'chish (%s)" % ("%d soat" % soat if soat < 36 else "%d kun" % roundi(soat / 24.0)), func():
			H.soat_ot(soat)
			var p := Dunyo.eshik(n)
			H.s.joyim = [p.x, p.y]
			H.saqla()
			H.asosiy.och("dunyo"), 400))
	u.queue_redraw()
