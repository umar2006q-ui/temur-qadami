extends RefCounted
# Lojuvard va oltin uslubidagi umumiy UI bo'laklari
const OLTIN := Color(0.9, 0.74, 0.38)
const QOGOZ := Color(0.97, 0.92, 0.8)
const KOK := Color(0.045, 0.1, 0.24, 0.92)
const SARLAVHA = preload("res://shrift/sarlavha.ttf")
const MATN = preload("res://shrift/matn.ttf")

static var k := 1.0 # yozuv kattaligi (Sozlamalar)
static var ajrat := false # rang ajratish qiyin bo'lsa: yashil/qizil o'rniga ko'k/to'q sariq
static func yaxshi() -> Color: return Color(0.3, 0.72, 1.0) if ajrat else Color(0.35, 0.8, 0.4)
static func yomon() -> Color: return Color(1.0, 0.62, 0.05) if ajrat else Color(0.9, 0.25, 0.18)

static func quti(rang: Color, chet := OLTIN, qalin := 2, chekka := 14) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = rang
	b.border_color = chet
	b.set_border_width_all(qalin)
	b.set_corner_radius_all(6)
	b.set_content_margin_all(chekka)
	b.shadow_color = Color(0, 0, 0, 0.35)
	b.shadow_size = 6
	return b

static func mavzu() -> Theme:
	var t := Theme.new()
	t.default_font = MATN
	t.default_font_size = int(24 * k)
	for x: Array in [["normal", KOK], ["hover", Color(0.07, 0.16, 0.36, 0.95)], ["pressed", Color(0.5, 0.36, 0.1, 0.98)], ["disabled", Color(0.08, 0.09, 0.12, 0.8)]]:
		t.set_stylebox(x[0], "Button", quti(x[1], OLTIN if x[0] != "disabled" else Color(0.35, 0.33, 0.28)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", QOGOZ)
	t.set_color("font_disabled_color", "Button", Color(0.55, 0.53, 0.48))
	t.set_color("font_color", "Label", QOGOZ)
	t.set_stylebox("panel", "PanelContainer", quti(Color(0.03, 0.06, 0.14, 0.93), OLTIN, 3, 24))
	return t

static func ildiz(ota: Node) -> Control:
	var l := CanvasLayer.new()
	ota.add_child(l)
	var c := Control.new()
	c.theme = mavzu()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(c)
	return c

static func yozuv(m: String, olcham := 24, rang := QOGOZ, sarlavha := false) -> Label:
	var l := Label.new()
	l.text = m
	l.add_theme_font_size_override("font_size", int(olcham * k))
	l.add_theme_color_override("font_color", rang)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 5)
	if sarlavha: l.add_theme_font_override("font", SARLAVHA)
	return l

static func matn(m: String, eni: float, olcham := 22) -> Label:
	var l := yozuv(m, olcham)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = eni
	return l

static func tugma(m: String, ish: Callable, eni := 260.0) -> Button:
	var b := Button.new()
	b.text = m
	b.custom_minimum_size = Vector2(eni, 60)
	b.pressed.connect(func():
		load("res://kod/ovoz.gd").chal("bosish", 0.5)
		ish.call())
	return b

# Menyu lentasi: chapida oltin chiziq, o'ngga qarab erib ketadi. asosiy: oltin to'ldirilgan bosh tugma; izoh: ostidagi mayda yozuv
static func lenta(m: String, ish: Callable, eni := 380.0, izoh := "", asosiy := false) -> Button:
	var b := tugma(m, ish, eni)
	b.custom_minimum_size.y = 74.0 if izoh else 58.0
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", SARLAVHA)
	b.add_theme_font_size_override("font_size", 28 if asosiy else 25)
	b.add_theme_color_override("font_color", Color(1, 0.96, 0.84) if asosiy else QOGOZ)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	b.add_theme_constant_override("outline_size", 4)
	for x: Array in [["normal", Color(0.62, 0.44, 0.12, 0.95) if asosiy else KOK], ["hover", Color(0.62, 0.44, 0.12, 0.95) if asosiy else KOK], ["pressed", Color(0.85, 0.63, 0.22, 1.0)]]:
		var g := Gradient.new()
		g.offsets = [0.0, 0.016, 0.017, 0.6, 1.0]
		g.colors = [OLTIN, OLTIN, x[1], Color(x[1], x[1].a * 0.75), Color(x[1], 0.0)]
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 256
		t.height = 4
		var s := StyleBoxTexture.new()
		s.texture = t
		s.content_margin_left = 24
		s.content_margin_bottom = 24 if izoh else 4
		s.content_margin_top = 4
		b.add_theme_stylebox_override(x[0], s)
	if izoh:
		var l := yozuv(izoh, 17, Color(QOGOZ, 0.8))
		l.position = Vector2(25, 44)
		b.add_child(l)
	return b

static func ustun(oraliq := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", oraliq)
	return v

static func qator(oraliq := 14) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", oraliq)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	return v

# Ekran o'rtasida oyna; ichini to'ldirish uchun ustun qaytaradi. Yopish: oyna.queue_free()
static func chetga(o: Array) -> void: # suhbat oynasi: o'ng chetda turadi, orqasi ochiq
	o[0].color = Color(0, 0, 0, 0.12)
	var q: Control = o[1].get_parent()
	q.reparent(o[0], false)
	q.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	q.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	q.grow_vertical = Control.GROW_DIRECTION_BOTH

static func oyna(c: Control, sarlavha: String) -> Array:
	var p := ColorRect.new()
	p.color = Color(0, 0, 0, 0.55)
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_to_group("oyna") # boshqa ekranga o'tilganda yopiladi (kod/asosiy.gd och)
	c.add_child(p)
	var o := CenterContainer.new()
	o.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_child(o)
	var q := PanelContainer.new()
	o.add_child(q)
	var v := ustun(14)
	q.add_child(v)
	var s := yozuv(sarlavha, 34, OLTIN, true)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	return [p, v]

# Sarkarda kartasi: tug'li qalqonda ismining bosh harfi, yonida ismi, izohi va mahorat chizig'i
static func nishon(ism: String, izoh: String, ulush: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(400, 84)
	c.draw.connect(func():
		var m := Vector2(38, 42)
		var q := PackedVector2Array([m + Vector2(-32, -36), m + Vector2(32, -36), m + Vector2(32, 6), m + Vector2(0, 40), m + Vector2(-32, 6)])
		c.draw_colored_polygon(q, Color.from_hsv(fposmod(hash(ism) * 0.00137, 1.0), 0.55, 0.42))
		q.append(q[0])
		c.draw_polyline(q, OLTIN, 3.0, true)
		var h := ism.trim_prefix("Amir ").left(1)
		c.draw_string(SARLAVHA, m + Vector2(-32, 12), h, HORIZONTAL_ALIGNMENT_CENTER, 64, 38, QOGOZ)
		c.draw_string(SARLAVHA, Vector2(86, 28), ism, HORIZONTAL_ALIGNMENT_LEFT, 314, 25, OLTIN)
		c.draw_string(MATN, Vector2(86, 54), izoh, HORIZONTAL_ALIGNMENT_LEFT, 314, 19, QOGOZ)
		c.draw_rect(Rect2(86, 66, 300, 8), Color(0, 0, 0, 0.6))
		c.draw_rect(Rect2(86, 66, 300 * clampf(ulush, 0.0, 1.0), 8), OLTIN))
	return c
