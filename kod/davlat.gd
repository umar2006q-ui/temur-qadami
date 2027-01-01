extends RefCounted
# "Davlatim" oynasi: qarorgoh ishlari yo'lda turib, yuklanishsiz. Ichki oynalar o[0] ustida ochiladi: o'yin to'xtab turganda ham ishlaydi
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Yollash = preload("res://kod/yollash.gd")
const Oyna = preload("res://kod/temur_oyna.gd")
const Boblar = preload("res://kod/boblar.gd")
const Sozlama = preload("res://kod/sozlama.gd")
const ENI := 400.0

static func qur(o: Array, yop: Callable, qoshin: Callable) -> void: # yop: dunyo davom etadi; qoshin: askar yollandi
	var v: VBoxContainer = o[1]
	var l := Ui.matn("", ENI * 2.0 + 14.0, 21)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var yoz := func(): l.text = holat()
	yoz.call()
	v.add_child(l)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	var s := H.s
	g.add_child(Ui.lenta("Yo'lda davom etish", yop, ENI, "", true))
	g.add_child(Ui.lenta("Xarita", func(): H.asosiy.och("xarita"), ENI))
	g.add_child(Ui.lenta("Temur", func(): Oyna.och(o[0]), ENI, Boblar.maslahat().left(44) + "..."))
	g.add_child(Ui.lenta("Saroy", func(): H.asosiy.och("saroy"), ENI, "Vazirlar, sarkardalar" + (", %d elchi kutyapti" % s.elchi.size() if s.elchi.size() else "")))
	g.add_child(Ui.lenta("Askar yollash", func(): Yollash.och(o[0], func():
		qoshin.call()
		yoz.call()), ENI))
	g.add_child(Ui.lenta("Solnoma", func(): Solnoma.och(o[0], func(n): H.asosiy.och("xarita", {"joy": n})), ENI))
	g.add_child(Ui.lenta("Sozlamalar", func(): Sozlama.och(o[0]), ENI))
	g.add_child(Ui.lenta("Bosh menyu", func(): H.asosiy.och("qarorgoh"), ENI))
	var c := CheckButton.new()
	c.text = "Katta soliq: har shahardan kuniga kamida %d oltin" % H.SOLIQ
	c.button_pressed = s.soliq
	c.add_theme_font_size_override("font_size", 20)
	c.toggled.connect(func(k):
		H.s.soliq = k
		H.saqla()
		yoz.call())
	v.add_child(c)

static func holat() -> String:
	return "%d-kun.  Qo'shin %d / %d.  Oltin %d, kuniga +%d.  %d shahar." % [H.s.kun, H.jami(), H.sigim(), H.s.oltin, H.boj(), H.shaharlar()] + ("\nHusayn bilan ittifoqdasiz, ishonchi %d." % H.s.husayn if H.s.ittifoq else "")
