extends RefCounted
# Solnoma oynasi (ochiq voqealar, va'dalar, bo'lib o'tganlari) va voqea suhbati
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
const Qissa = preload("res://kod/qissa.gd")
const ENI := 760.0

static func ogoh() -> String: # qarorgoh tugmasi ostidagi qisqa yozuv
	var z: Dictionary = H.s.qissa
	return Qissa.bob() + (", sizni %d joyda kutishyapti" % z.ochiq.size() if z.ochiq.size() else "") + (", %d va'da" % z.ahd.size() if z.ahd.size() else "")

static func och(ui: Control, manzil := Callable()) -> void: # manzil(joy): xaritada ko'rsatish
	Olam.yukla()
	var z: Dictionary = H.s.qissa
	var o := Ui.oyna(ui, "Solnoma: " + Qissa.bob())
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(ENI + 24, minf(430.0, ui.get_viewport_rect().size.y - 240.0))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	o[1].add_child(sc)
	var v := Ui.ustun(8)
	sc.add_child(v)
	for x: Dictionary in z.ochiq:
		var q := Ui.qator()
		q.add_child(Ui.matn("%s\n%s, yana %d kun kutishadi" % [Qissa.tarif(x).nom, Olam.J.joy[x.joy].nom, maxi(1, Qissa.MUHLAT - H.s.kun + int(x.kun))], ENI - 230, 21))
		q.add_child(Ui.tugma("Manzil", func():
			H.s.nishon = x.joy
			H.saqla()
			o[0].queue_free()
			if manzil.is_valid(): manzil.call(x.joy), 200))
		v.add_child(q)
	for a: Dictionary in z.ahd: v.add_child(Ui.matn("Va'da: %s. Qoldi: %d kun." % [a.m, maxi(0, int(a.tugar) - H.s.kun)], ENI, 20))
	if z.ochiq.is_empty() and z.ahd.is_empty(): v.add_child(Ui.matn("Hozircha hech kim kutayotgani yo'q. Kunlar o'tib, dunyo o'zgargan sari yangi voqealar chiqadi.", ENI, 20))
	if z.solnoma.size(): v.add_child(Ui.yozuv("Bo'lib o'tgan ishlar", 24, Ui.OLTIN, true))
	for x: Array in z.solnoma: v.add_child(Ui.matn("%d-kun. %s" % [x[0], x[1]], ENI, 18))
	o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), ENI))

static func suhbat(v: VBoxContainer, x: Dictionary, yop: Callable) -> void: # v: ochilgan oynaning ustuni
	var t := Qissa.tarif(x)
	v.add_child(Ui.matn(t.m, ENI, 21))
	for i in t.t.size():
		var q: Array = t.t[i]
		var iz := Qissa.izoh({"oltin": mini(0, int(q[1].get("oltin", 0))), "foiz": q[1].foiz} if q[1].has("foiz") else {"oltin": mini(0, int(q[1].get("oltin", 0)))})
		if q.size() > 3: iz += ("; " if iz else "") + "omad %d%%" % roundi(q[3] * 100.0)
		var b := Ui.tugma(q[0] + ("  (%s)" % iz if iz else ""), func():
			var m := Qissa.tanla(x, i)
			for c in v.get_children().slice(1): c.queue_free()
			v.add_child(Ui.matn(m, ENI, 22))
			if t.has("asl"): v.add_child(_asl(t.asl))
			v.add_child(Ui.tugma("Davom etish", yop, ENI)), ENI)
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size.y = 52
		b.disabled = not Qissa.qurbmi(q[1])
		v.add_child(b)
	var k := Ui.tugma("Keyinroq javob beraman", yop, ENI)
	k.custom_minimum_size.y = 52
	v.add_child(k)

static func _asl(m: String) -> Label:
	var l := Ui.matn(m, ENI, 18)
	l.add_theme_color_override("font_color", Color(Ui.OLTIN, 0.85))
	return l
