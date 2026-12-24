extends Control
# Dunyo xaritasi: kim qayerda, unga boradigan yo'lda kimlar turibdi. Manzilni o'yinchi tanlaydi
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
const Dunyo = preload("res://kod/dunyo.gd")
const RASM = preload("res://rasm/dunyo_x.jpg")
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

func _ready() -> void:
	Olam.yukla()
	O.fonlar({"kuy": 0.8})
	tp = Vector2(H.s.joyim[0], H.s.joyim[1]) if H.s.joyim.size() == 2 else Olam.joy("kesh")
	ui = Ui.ildiz(self)
	x = TextureRect.new()
	x.texture = RASM
	x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	x.mouse_filter = MOUSE_FILTER_IGNORE
	x.material = ShaderMaterial.new()
	x.material.shader = preload("res://shader/xarita.gdshader")
	x.material.set_shader_parameter("viloyat", preload("res://rasm/viloyat.png"))
	ui.add_child(x)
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
	q.add_child(Ui.tugma("Ortga" if param.get("dunyo", false) else "Yo'lga chiqish", func(): H.asosiy.och("dunyo"), 230))
	q.add_child(Ui.tugma("Qarorgoh", func(): H.asosiy.och("qarorgoh"), 170))
	q.add_child(Ui.tugma("Dunyo xabarlari", func():
		var o := Ui.oyna(ui, "Dunyo xabarlari")
		for x: Array in H.s.xabar.slice(0, 9): o[1].add_child(Ui.matn("%d-kun. %s" % [x[0], x[1]], 760, 20))
		if H.s.xabar.is_empty(): o[1].add_child(Ui.matn("Hozircha hamma joy tinch.", 760, 22))
		o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 760)), 210))
	ui.add_child(q)
	_ranglar()
	kamk = maxf(size.x / Olam.CHEKKA.size.x, size.y / Olam.CHEKKA.size.y) if size.x > 0 else 0.1
	get_viewport().size_changed.connect(_olcham)
	_olcham()
	k = kamk * 4.2
	m = tp
	if H.s.nishon != "": _yol(H.s.nishon)
	_joyla()

func orqaga() -> void: H.asosiy.och("dunyo" if param.get("dunyo", false) else "qarorgoh")

func _olcham() -> void:
	var e := get_viewport_rect().size
	kamk = maxf(e.x / Olam.CHEKKA.size.x, e.y / Olam.CHEKKA.size.y)
	k = maxf(k, kamk)
	_joyla()

func _ranglar() -> void:
	var r := Image.create_empty(Olam.J.joy.size() + 1, 1, false, Image.FORMAT_RGBA8)
	var i := 0
	for n: String in Olam.J.joy:
		i += 1
		var c := Color(Olam.J.davlat[H.egasi(n)].rang) if not H.meniki(n) else Color(0.12, 0.3, 0.85)
		r.set_pixel(i, 0, c)
	x.material.set_shader_parameter("rang", ImageTexture.create_from_image(r))

func _joyla() -> void:
	var e := get_viewport_rect().size
	k = clampf(k, kamk, kamk * 14.0)
	m = m.clamp(Olam.CHEKKA.position + e * 0.5 / k, Olam.CHEKKA.end - e * 0.5 / k)
	x.size = Olam.CHEKKA.size * k
	x.position = _e(Olam.CHEKKA.position)
	u.queue_redraw()

func _e(p: Vector2) -> Vector2: return (p - m) * k + get_viewport_rect().size * 0.5

func _unhandled_input(ev: InputEvent) -> void:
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
				var w := (o - get_viewport_rect().size * 0.5) / k + m # qo'zg'almagan barmoq ostidagi nuqta joyida qoladi
				k = clampf(k * maxf(20.0, ev.position.distance_to(o)) / maxf(20.0, b.distance_to(o)), kamk, kamk * 14.0)
				m = w - (o - get_viewport_rect().size * 0.5) / k
				break
		barmoq[ev.index] = ev.position
		_joyla()

func _bos(p: Vector2) -> void:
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
	return n == tan or n == H.s.nishon or n == "kesh" or H.meniki(n) or k > kamk * 3.2 or Olam.J.joy[n].asos >= (70 if k < kamk * 1.7 else 38)

func _rang(n: String) -> Color:
	if H.meniki(n): return Color(0.25, 0.5, 1.0)
	var q := H.munosabat(H.egasi(n))
	return Color(0.9, 0.25, 0.18) if q < -30 else (Color(0.35, 0.8, 0.4) if q >= 15 else Ui.QOGOZ)

func _chiz() -> void:
	var f: Font = Ui.MATN
	var e := get_viewport_rect().size
	if yol.size() > 1:
		var l := PackedVector2Array()
		for q in yol: l.append(_e(q))
		u.draw_polyline(l, Color(0, 0, 0, 0.6), 8.0, true)
		u.draw_polyline(l, Color(1.0, 0.82, 0.25), 4.0, true)
	var band: Array[Rect2] = []
	var nomlar: Array = Olam.J.joy.keys()
	nomlar.sort_custom(func(a, b): return (1000 if a == tan or H.meniki(a) else Olam.J.joy[a].asos) > (1000 if b == tan or H.meniki(b) else Olam.J.joy[b].asos))
	for n: String in nomlar:
		if not _korinadi(n): continue
		var p := _e(Olam.joy(n))
		if not Rect2(-60, -60, e.x + 120, e.y + 120).has_point(p): continue
		var c := _rang(n)
		var r := 9.0 if n != tan else 13.0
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
		var nom: String = Olam.J.joy[n].nom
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
	var t := _e(tp)
	u.draw_circle(t, 11, Color(0.05, 0.03, 0.01))
	u.draw_circle(t, 8, Ui.OLTIN)
	u.draw_circle(t, 3.5, Color(0.12, 0.2, 0.6))

func _yol(n: String) -> void:
	var a := Olam.yaqin_joy(tp)
	yol = Olam.yol_chiziq(Olam.yol_top(a, n))

func _yop() -> void:
	tan = ""
	if panel: panel.queue_free()
	panel = null
	yol.clear()
	if H.s.nishon != "": _yol(H.s.nishon)
	u.queue_redraw()

func _tanla(n: String) -> void:
	if panel: panel.queue_free()
	tan = n
	_yol(n)
	var j: Dictionary = Olam.J.joy[n]
	var d := H.egasi(n)
	var dn: Dictionary = Olam.J.davlat[d]
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT, PRESET_MODE_MINSIZE, 16)
	panel.grow_horizontal = GROW_DIRECTION_BEGIN
	panel.grow_vertical = GROW_DIRECTION_BOTH
	ui.add_child(panel)
	var v := Ui.ustun(9)
	panel.add_child(v)
	v.add_child(Ui.yozuv(j.nom, 30, Ui.OLTIN, true))
	v.add_child(Ui.matn(j.izoh, 400, 19))
	if H.meniki(n): v.add_child(Ui.matn("Sizniki. Kuniga %d oltin." % H.shahar_boji(n), 400, 20))
	else: v.add_child(Ui.matn("%s (%s)\nMunosabat: %s\nHimoyachilar: %d    Siz: %d" % [dn.nom, dn.hukmdor, Dunyo.soz(d), H.garnizon(n), H.jami()], 400, 20))
	var ora: Array = Olam.yol_top(Olam.yaqin_joy(tp), n).slice(1, -1)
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
