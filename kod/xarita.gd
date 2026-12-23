extends Control
# Movarounnahr xaritasi: qayerga yurishni o'yinchi tanlaydi
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const XARITA = preload("res://rasm/mintaqa.jpg")
const DUNYO = preload("res://rasm/dunyo.jpg")
# asbob/xarita.js dagi chegaralar bilan bir xil bo'lishi shart
const L0 := 60.2
const L1 := 74.2
const TEPA := 42.7
var param := {}
var ui: Control

func _ready() -> void:
	ui = Ui.ildiz(self)
	O.fonlar({"kuy": 0.8})
	var r := TextureRect.new()
	r.texture = XARITA
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_preset(PRESET_FULL_RECT)
	ui.add_child(r)
	_belgi([66.83, 39.06], "Kesh: qarorgohingiz", Color(0.1, 0.25, 0.6), func(): H.asosiy.och("qarorgoh"))
	for k: String in H.JOY:
		if k == "husayn" and not H.husayn_tirik(): continue
		_belgi(H.JOY[k].joy, H.JOY[k].nom, Color(0.12, 0.4, 0.2) if k == "husayn" and H.s.ittifoq else Color(0.6, 0.12, 0.08), func(): _joy(k))
	var s := Ui.yozuv("%d-kun     Askar: %d     Oltin: %d     Obro': %d" % [H.s.kun, H.jami(), H.s.oltin, H.s.obro], 24)
	s.position = Vector2(30, 16)
	ui.add_child(s)
	var q := Ui.qator()
	q.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE, 24)
	q.grow_vertical = GROW_DIRECTION_BEGIN
	q.add_child(Ui.tugma("Qarorgoh", orqaga, 200))
	q.add_child(Ui.tugma("Dunyo", _dunyo, 180))
	ui.add_child(q)

func orqaga() -> void: H.asosiy.och("qarorgoh")

func _my(a: float) -> float: return rad_to_deg(log(tan(PI / 4 + deg_to_rad(a) / 2.0)))

func _belgi(j: Array, nom: String, rang: Color, ish: Callable) -> void:
	# rasm 16:9 va ekranni to'ldiradi (COVERED): shu hisobni takrorlaymiz
	var e := get_viewport_rect().size
	var k := maxf(e.x / 16.0, e.y / 9.0)
	var o := Vector2(16, 9) * k
	var p := Vector2((j[0] - L0) / (L1 - L0), (_my(TEPA) - _my(j[1])) / (L1 - L0) * 16.0 / 9.0) * o + (e - o) / 2.0
	var b := Ui.tugma(nom, ish, 0)
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_stylebox_override("normal", Ui.quti(Color(rang, 0.94), Ui.OLTIN, 2, 10))
	b.custom_minimum_size = Vector2(0, 50)
	ui.add_child(b)
	b.reset_size()
	b.position = (p - b.get_combined_minimum_size() / 2.0).clamp(Vector2(10, 56), e - b.get_combined_minimum_size() - Vector2(10, 100))

func _joy(k: String) -> void:
	var j: Dictionary = H.JOY[k]
	var o := Ui.oyna(ui, j.nom)
	var v: VBoxContainer = o[1]
	var yop := func(): o[0].queue_free()
	var d := H.soni(k)
	v.add_child(Ui.matn("%s\n\nDushman: taxminan %d kishi. Siz: %d." % [j.izoh, d, H.jami()], 660, 24))
	if k == "husayn":
		if not H.s.ittifoq:
			v.add_child(Ui.tugma("Ittifoq taklif qilish (o'ljaning yarmi uniki)", func():
				H.s.ittifoq = true
				H.saqla()
				H.asosiy.och("xarita"), 660))
		else:
			v.add_child(Ui.matn("Ittifoqdasiz. Ishonchi: %d. 60 dan oshsa jangga darrov kiradi, past bo'lsa chetda turib, kim yutishini kutadi." % H.s.husayn, 660, 22))
			var s := Ui.tugma("Sovg'a yuborish (40 oltin, +15 ishonch)", func():
				H.s.oltin -= 40
				H.s.husayn = mini(100, H.s.husayn + 15)
				H.saqla()
				H.asosiy.och("xarita"), 660)
			s.disabled = H.s.oltin < 40 or H.s.husayn >= 100
			v.add_child(s)
			v.add_child(Ui.tugma("Ittifoqni buzish", func():
				H.s.ittifoq = false
				H.s.husayn = maxi(0, H.s.husayn - 25)
				H.saqla()
				H.asosiy.och("xarita"), 660))
		v.add_child(Ui.tugma("Unga hujum qilish", func(): H.asosiy.och("jang", {"joy": k}), 660))
	else: v.add_child(Ui.tugma("Jangga!", func(): H.asosiy.och("jang", {"joy": k}), 660))
	v.add_child(Ui.tugma("Ortga", yop, 660))

func _dunyo() -> void:
	var r := TextureRect.new()
	r.texture = DUNYO
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_preset(PRESET_FULL_RECT)
	r.mouse_filter = MOUSE_FILTER_STOP
	ui.add_child(r)
	var b := Ui.tugma("Ortga", func(): r.queue_free(), 200)
	b.position = Vector2(24, 24)
	r.add_child(b)
	var l := Ui.yozuv("Bu yerlarga yurish keyingi yangilanishlarda ochiladi", 24)
	l.position = Vector2(250, 40)
	r.add_child(l)
