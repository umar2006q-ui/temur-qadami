extends CanvasLayer
# "Yuklanmoqda" ekrani: chiziq haqiqiy bosqichlarga qarab to'ladi, ular orasida ham sekin siljib turadi
const Ui = preload("res://kod/ui.gd")
const Tamga = preload("res://kod/tamga.gd") # yengil: faqat chiziqlar
const MASLAHAT := ["Ot charchasa, tushib unga o't bering: kuchi tez qaytadi.", "Ho'l yerda ot sirpanadi, oldinroq to'xtating.", "Jangdan oldin tepalikni egallang: kamonchilar uzoqroqqa otadi.",
	"Botqoq otliqlarni sekinlashtiradi. Dushmanni o'sha yoqqa torting.", "Olingan har shahar sizga ming otliq beradi.", "Jang paytida ekranni surib, atrofga qarash mumkin.", "Yo'lda uchragan karvon bilan gaplashib ko'ring."]
var c: Control
var nom: Label
var qadam: Label
var foiz: Label
var maslahat: Label
var chiziq: ColorRect
var tamga := Tamga.new()
var hozir := 0.0
var maqsad := 0.0

func _init() -> void:
	layer = 100
	visible = false
	c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP # yuklanguncha tugmalar bosilmaydi
	add_child(c)
	var fon := TextureRect.new()
	var g := Gradient.new()
	g.colors = [Color(0.05, 0.09, 0.2), Color(0.015, 0.02, 0.05)]
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.42)
	gt.fill_to = Vector2(1.05, 0.9)
	fon.texture = gt
	fon.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(fon)
	tamga.set_anchors_preset(Control.PRESET_TOP_WIDE)
	tamga.anchor_top = 0.2
	tamga.anchor_bottom = 0.2
	c.add_child(tamga)
	_joy(_yoz("TEMUR QADAMI", 62, Ui.OLTIN, true), 0.32)
	nom = _joy(_yoz("", 30, Ui.QOGOZ), 0.50)
	var yo := ColorRect.new()
	yo.color = Color(1, 1, 1, 0.12)
	for x: Array in [[yo, 0.25, 0.75], [ColorRect.new(), 0.25, 0.25]]:
		x[0].anchor_left = x[1]
		x[0].anchor_right = x[2]
		x[0].anchor_top = 0.62
		x[0].anchor_bottom = 0.62
		x[0].offset_bottom = 10
		c.add_child(x[0])
		chiziq = x[0]
	chiziq.color = Ui.OLTIN
	foiz = _joy(_yoz("", 24, Ui.OLTIN), 0.66)
	qadam = _joy(_yoz("", 20, Color(Ui.QOGOZ, 0.75)), 0.71)
	maslahat = _joy(_yoz("", 22, Color(Ui.QOGOZ, 0.9)), 0.86)

func _yoz(m: String, olcham: int, rang: Color, sarlavha := false) -> Label: return Ui.yozuv(m, olcham, rang, sarlavha)

func _joy(l: Label, y: float) -> Label:
	if not l.has_theme_font_override("font"): l.add_theme_font_override("font", Ui.MATN)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_TOP_WIDE)
	l.anchor_top = y
	l.anchor_bottom = y
	c.add_child(l)
	return l

func ochil(m: String) -> void:
	nom.text = m
	maslahat.text = MASLAHAT.pick_random()
	hozir = 0.0
	maqsad = 0.0
	qadam.text = ""
	visible = true
	c.modulate.a = 1.0
	_process(0.0)

func yop() -> void: # keskin o'chmaydi: manzara ustidan erib ketadi
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.tween_property(c, "modulate:a", 0.0, 0.45)
	await t.finished
	visible = false
	c.mouse_filter = Control.MOUSE_FILTER_STOP

func qoy(f: float, m: String) -> void:
	maqsad = maxf(maqsad, f)
	qadam.text = m

func _process(dt: float) -> void:
	if not visible: return
	hozir = lerpf(hozir, maqsad, minf(0.35, 1.6 * dt)) if maqsad < 1.0 else 1.0
	chiziq.anchor_right = 0.25 + 0.5 * hozir
	tamga.q = hozir * 1.05
	foiz.text = "%d%%" % roundi(hozir * 100.0)
