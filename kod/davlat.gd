extends RefCounted
# "Davlatim" oynasi: qarorgoh ishlari yo'lda turib, yuklanishsiz. Ichki oynalar o[0] ustida ochiladi: o'yin to'xtab turganda ham ishlaydi
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Yollash = preload("res://kod/yollash.gd")
const Oyna = preload("res://kod/temur_oyna.gd")
const Boblar = preload("res://kod/boblar.gd")
const Sozlama = preload("res://kod/sozlama.gd")
const Shaxs = preload("res://kod/shaxs.gd")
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
	g.add_child(Ui.lenta("Shaharlar va hisob", func(): shaharlar(o[0], yoz), ENI))
	g.add_child(Ui.lenta("Xabarlar", func(): xabarlar(o[0], func(k): H.asosiy.och("xarita", {"joy": k})), ENI))
	g.add_child(Ui.lenta("Solnoma", func(): Solnoma.och(o[0], func(n): H.asosiy.och("xarita", {"joy": n})), ENI))
	g.add_child(Ui.lenta("Sozlamalar", func(): Sozlama.och(o[0]), ENI))
	g.add_child(Ui.lenta("Bosh menyu", func(): H.asosiy.och("qarorgoh"), ENI))
	if s.sorov.size(): g.add_child(Ui.lenta("Saroy so'rovlari (%d)" % s.sorov.size(), func(): sorovlar(o[0], yoz), ENI, "Ruxsatingizni kutishyapti"))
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

const Sorov = preload("res://kod/sorov.gd")
static func sorov(ui: Control, x: Dictionary, keyin: Callable, chetda := false) -> void: # bitta so'rov: ruxsat, rad yoki keyinroq
	var t := Sorov.matn(x)
	var o := Ui.oyna(ui, t[0])
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	if chetda: Ui.chetga(o)
	x.kor = true
	var v: VBoxContainer = o[1]
	var l := Ui.matn(t[1], 620, 22)
	v.add_child(l)
	var yop := func():
		o[0].queue_free()
		keyin.call()
	var tugat := func(m: String): # natijasi shu oynaning o'zida
		for c in v.get_children().slice(v.get_children().find(l) + 1): c.queue_free()
		l.text = m
		v.add_child(Ui.tugma("Davom etish", yop, 620))
	if x.tur == "himoya":
		for q: Array in Sorov.yordamchilar(x):
			v.add_child(Ui.tugma("%s, %d otliq bilan%s: himoya ehtimoli %d%%" % [H.sarkarda_nomi(q[0]), q[2], " (%d tasi sizdan)" % q[1] if q[1] else "", roundi(q[3] * 100.0)], func():
				var e := H.yubor(q[0], x.joy, q[1])
				if e:
					l.text = e
					return
				H.s.sorov.erase(x)
				H.saqla()
				tugat.call("%s yo'lga chiqdi, bir kunda yetadi." % H.sarkarda_nomi(q[0])), 620))
	else:
		v.add_child(Ui.tugma(t[2], func():
			var m := Sorov.javob(x, true)
			if x in H.s.sorov: l.text = m
			else: tugat.call(m), 620))
	v.add_child(Ui.tugma(t[3], func(): tugat.call(Sorov.javob(x, false)), 620))
	v.add_child(Ui.tugma("Keyinroq javob beraman", yop, 620))

static func sorovlar(ui: Control, yangila: Callable) -> void:
	var o := Ui.oyna(ui, "Saroy so'rovlari")
	for x: Dictionary in H.s.sorov:
		if not Sorov.bormi(x): continue
		var b := Ui.tugma("%s: %s" % [Sorov.matn(x)[0], Sorov.matn(x)[1].left(52) + "..."], func():
			o[0].queue_free()
			sorov(ui, x, func():
				yangila.call()
				if H.s.sorov: sorovlar(ui, yangila)), 760)
		b.add_theme_font_size_override("font_size", 19)
		o[1].add_child(b)
	o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 760))

static var tartib := 0 # shaharlar ro'yxati: 0 boji, 1 xavfi, 2 garnizoni bo'yicha
static func tartiblangan() -> Array:
	var l: Array = H.s.egalik.keys().filter(H.meniki)
	var q: Callable = [func(k): return -H.shahar_boji(k), func(k): return -H.xavf(k) * 100000 + H.posbon(k), func(k): return H.posbon(k)][tartib]
	l.sort_custom(func(a, b): return q.call(a) < q.call(b))
	return l

static func shaharlar(ui: Control, yangila: Callable) -> void:
	var o := Ui.oyna(ui, "Shaharlar va hisob")
	var v: VBoxContainer = o[1]
	var qayta := func():
		o[0].queue_free()
		yangila.call()
		shaharlar(ui, yangila)
	v.add_child(Ui.matn("Kuniga kirim: +%d oltin. Har jangdan keyin maosh: −%d oltin. Xazinada: %d." % [H.boj(), H.maosh(), H.s.oltin], 860, 21))
	var t := Ui.qator(8)
	v.add_child(t)
	for i in 3:
		var b := Ui.tugma(["Boji ko'pi", "Xavfdagilar", "Garnizoni kami"][i], func():
			tartib = i
			qayta.call(), 282)
		if tartib == i: b.add_theme_stylebox_override("normal", Ui.quti(Color(0.5, 0.36, 0.1, 0.98)))
		t.add_child(b)
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(860, 260)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(s)
	var r := Ui.ustun(6)
	s.add_child(r)
	var l := tartiblangan()
	if l.is_empty(): r.add_child(Ui.matn("Hali shahringiz yo'q.", 840, 21))
	for k: String in l:
		var q := Ui.qator(8)
		r.add_child(q)
		var x := H.xavf(k)
		var m := Ui.matn("%s: +%d oltin, garnizon %d%s" % [H.Olam.J.joy[k].nom, H.shahar_boji(k), H.posbon(k), ", ustiga %d kishi kelyapti!" % x if x else ""], 690, 20)
		if x: m.add_theme_color_override("font_color", Ui.yomon().lightened(0.3))
		q.add_child(m)
		var b := Ui.tugma("Xaritada", func(): H.asosiy.och("xarita", {"joy": k}), 140)
		b.custom_minimum_size.y = 46
		b.add_theme_font_size_override("font_size", 19)
		q.add_child(b)
	v.add_child(Ui.yozuv("Hamma shaharga bitta buyruq (oltin yetganicha, arzonidan):", 20, Ui.OLTIN))
	var h := Ui.qator(8)
	v.add_child(h)
	for tur: String in ["devor", "bozor", "ustaxona"]:
		var b := Ui.tugma("%s\n%s" % [Shaxs.BINO[tur][0], Shaxs.BINO[tur][1]], func():
			var n: Array = Shaxs.hammasiga(tur)
			qayta.call()
			var x := Ui.oyna(ui, "Buyruq bajarildi" if n[0] else "Oltin yetmadi")
			x[1].add_child(Ui.matn("%d shaharda qurildi, %d oltin sarflandi." % n if n[0] else "Birorta shaharga ham oltin yetmadi yoki hammasi eng yuqori darajada.", 520, 22))
			x[1].add_child(Ui.tugma("Yaxshi", func(): x[0].queue_free(), 520)), 282)
		b.add_theme_font_size_override("font_size", 18)
		b.disabled = l.is_empty()
		h.add_child(b)
	v.add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 860))

static func xabarlar(ui: Control, joyga: Callable) -> void: # uch tur: xavf, yutuq, yangilik. Shahar aytilgan xabar bosilsa, xarita o'sha yerni ko'rsatadi
	var o := Ui.oyna(ui, "Xabarlar")
	var v: VBoxContainer = o[1]
	if H.s.xabar.is_empty(): v.add_child(Ui.matn("Hozircha hamma joy tinch.", 800, 22))
	for x: Array in H.s.xabar.slice(0, 7):
		var i := H.xabar_turi(x[1])
		var k := H.xabar_joyi(x[1])
		var b := Ui.tugma("%s  %d-kun. %s" % [["Yangilik:", "Yutuq:", "Xavf:"][i], x[0], x[1]], func():
			if k:
				o[0].queue_free()
				joyga.call(k), 800)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y = 46
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", [Ui.QOGOZ, Ui.yaxshi().lightened(0.3), Ui.yomon().lightened(0.3)][i])
		v.add_child(b)
	v.add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 800))
