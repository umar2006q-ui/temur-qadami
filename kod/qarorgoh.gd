extends Node3D
# Qarorgoh: bosh menyu ham, jang oralig'idagi uy ham shu 3D sahna. Atrofda haqiqiy askarlaringiz turadi.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Siqiq = preload("res://kod/siqiq.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Yollash = preload("res://kod/yollash.gd")
const Oyna = preload("res://kod/temur_oyna.gd")
const Boblar = preload("res://kod/boblar.gd")
const Tamga = preload("res://kod/tamga.gd")
const Yangilash = preload("res://kod/yangilash.gd")
var param := {}
var yer: Node3D
var jch: Node3D
var kam: Camera3D
var ui: Control
var olov: OmniLight3D
var t := 0.0
var holat: Label
var joylar: Array = []
var kirish := -1.0 # ochilish animatsiyasi vaqti, soniya; -1: yo'q
static var kirdi := false # ilova ochilgandan beri animatsiya ko'rsatildimi
const KIRISH := 6.0
const CHODIR := Vector2(13.5, -9.0) # sohibqiron chodiri: askarlar uning joyiga turmaydi

func _ready() -> void:
	yer = Yer.new()
	add_child(yer)
	yer.qur(77, "shom")
	jch = Jangchilar.new()
	add_child(jch)
	jch.qosh("temur", 0, 1, 0.0)
	jch.qosh("otliq", 0, 150, 0.0)
	jch.qosh("kamonchi", 0, 150, 0.0)
	_askarlar()
	olov = Yer.gulxan(self, Vector3(0, yer.bal(0, -2), -2))
	for i in 3 + mini(5, int(H.jami() / 12.0)): _otov(Vector2(-15 + i * 9.5, -17 - 5.0 * (i % 2)))
	_otov(CHODIR, preload("res://model/lager.glb"), -0.55)
	kam = Camera3D.new()
	kam.fov = 48.0
	kam.far = 820.0
	add_child(kam)
	ui = Ui.ildiz(self)
	O.fonlar({"kuy": 0.9})
	if param.get("menyu", false):
		if not kirdi and H.asosiy.yuk and H.asosiy.yiqildi == "": kirish = 0.0 # menyu animatsiya oxirida chiqadi
		else: _menyu()
	else: _asosiy()

func _askarlar() -> void: # gulxan atrofida yarim doira
	var g := RandomNumberGenerator.new()
	g.seed = 5
	joylar.clear()
	var kop := mini(140, H.jami())
	for i in kop:
		var qat := int(i / 11.0)
		var a := -PI * 0.93 + (i % 11) / 10.0 * PI * 0.86 + g.randf_range(-0.05, 0.05)
		var r := 9.0 + qat * 4.0
		var p := Vector2(cos(a) * r, sin(a) * r - 2.0)
		if p.distance_to(CHODIR) < 9.5: continue
		joylar.append([p, "otliq0" if i * H.jami() < H.s.otliq * kop else "kamonchi0", g.randf_range(0.75, 1.15), g.randf()])

func _mesh(m: Mesh, p: Vector3, rang: Color) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	var s := StandardMaterial3D.new()
	s.albedo_color = rang
	s.roughness = 0.95
	i.mesh = m
	i.material_override = s
	i.position = p
	add_child(i)
	return i

func _otov(p: Vector2, m: PackedScene = preload("res://model/otov.glb"), yon := 0.4 + p.x * 0.05) -> void:
	var i := MeshInstance3D.new()
	i.mesh = Yer.mesh_ol(m)
	i.material_override = Yer.bino_mat()
	i.position = Vector3(p.x, yer.bal(p.x, p.y) - 0.15, p.y)
	i.rotation.y = yon
	add_child(i)

func _process(dt: float) -> void:
	t += dt
	olov.light_energy = 4.2 + sin(t * 11.0) * 0.5 + sin(t * 17.3) * 0.4
	jch.boshla()
	for j: Array in joylar:
		var p: Vector2 = j[0]
		var d := Vector2(0, -2) - p
		jch.chiz(j[1], Jangchilar.daraja(p.distance_to(Vector2(1.5, 11))), p.x, yer.bal(p.x, p.y), p.y, atan2(-d.x, -d.y), 1.0, 0.0, 0.0, j[2], j[3], 0.0, 0.0, 0.0)
	jch.chiz("temur0", 0, 3.6, yer.bal(3.6, 3.4), 3.4, 2.35 if param.get("menyu", false) else 0.95, 1.0, 0.0, 0.0, 1.0, 0.2, 0.0, 0.0, 0.0)
	jch.tugat()
	_kamera(dt)

func _kamera(dt: float) -> void:
	var a := sin(t * 0.11) * 0.12
	var p := Vector3(1.5 + sin(a) * 13.0, yer.bal(0, 11) + 3.0, cos(a) * 11.5)
	var q := Vector3(-0.2, yer.bal(0, 0) + 1.9, -1.0)
	if param.get("menyu", false): # menyuda Temur o'ng tomonda, yaqinroq turadi
		p = Vector3(5.2 + a * 6.0, yer.bal(5, 9) + 1.75, 9.0)
		q = Vector3(1.7, yer.bal(3.6, 3.4) + 1.62, 3.4)
	if kirish >= 0.0: # osmondan qarorgohga tushib keladi
		if kirish == 0.0: _kirish_yozuv()
		kirish += minf(dt, 0.05)
		var k := clampf(kirish / KIRISH, 0.0, 1.0)
		k = k * k * k * (k * (k * 6.0 - 15.0) + 10.0)
		p = Vector3(-26.0, yer.bal(0, 0) + 24.0, 46.0).lerp(p, k)
		q = Vector3(10.0, yer.bal(0, 0) + 15.0, -40.0).lerp(q, k)
		if kirish > KIRISH: _kirish_tugat()
	kam.position = p
	kam.look_at(q)

func _kirish_yozuv() -> void: # avval tamg'a chiziladi, keyin nom
	kirdi = true
	O.chal("karnay", 0.35, 0.8)
	var tm := Tamga.new()
	tm.r = 44.0
	tm.q = 0.0
	tm.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	tm.position.y -= 90.0
	ui.add_child(tm)
	var l := Ui.yozuv("TEMUR QADAMI", 84, Ui.OLTIN, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	l.offset_top = 20.0
	l.modulate.a = 0.0
	ui.add_child(l)
	var w := create_tween()
	w.tween_property(tm, "q", 1.0, 1.7)
	w.parallel().tween_property(l, "modulate:a", 1.0, 1.4).set_delay(0.9)
	w.tween_interval(1.5)
	w.tween_property(l, "modulate:a", 0.0, 0.7)
	w.parallel().tween_property(tm, "modulate:a", 0.0, 0.7)

func _kirish_tugat() -> void:
	kirish = -1.0
	_menyu(true)

func _unhandled_input(e: InputEvent) -> void: # ekranga tegilsa animatsiya o'tkazib yuboriladi
	if kirish > 0.3 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: _kirish_tugat()

func orqaga() -> void:
	if param.get("menyu", false): get_tree().quit()
	else: H.asosiy.och("qarorgoh", {"menyu": true})

func _soya(chap := true) -> void: # yozuvlar ostida manzara biroz qoraytiriladi
	var g := Gradient.new()
	g.colors = [Color(0.01, 0.02, 0.06, 0.82), Color(0.01, 0.02, 0.06, 0.0)]
	var gt := GradientTexture2D.new()
	gt.gradient = g
	if not chap: gt.fill_to = Vector2(0, 1)
	var f := TextureRect.new()
	f.texture = gt
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	if chap: f.anchor_right = 0.55
	else: f.anchor_bottom = 0.2
	ui.add_child(f)

func _yon() -> VBoxContainer: # chap tomondagi tugmalar ustuni
	for c in ui.get_children(): c.queue_free()
	_soya()
	var v := Ui.ustun(10)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	v.offset_left = 54
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	ui.add_child(v)
	return v

func _menyu(sekin := false) -> void:
	var v := _yon()
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	v.offset_left = 54
	v.offset_bottom = -40
	v.offset_top = -40
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var tm := Tamga.new()
	tm.r = 21.0
	tm.position = Vector2(102, 106)
	ui.add_child(tm)
	var nom := Ui.yozuv("TEMUR QADAMI", 60, Ui.OLTIN, true)
	nom.position = Vector2(168, 58)
	ui.add_child(nom)
	var chiz := ColorRect.new()
	chiz.color = Color(Ui.OLTIN, 0.7)
	chiz.position = Vector2(54, 164)
	chiz.size = Vector2(560, 2)
	ui.add_child(chiz)
	if H.s.boshlangan: v.add_child(Ui.lenta("Davom etish", func(): H.asosiy.och("qarorgoh"), 470, "%d-kun, qo'shin %d, %d shahar" % [H.s.kun, H.jami(), H.shaharlar()], true))
	v.add_child(Ui.lenta("Yangi o'yin", func():
		if H.s.boshlangan: _tasdiq()
		else: _hikoya(), 430, "" if H.s.boshlangan else "8 askar bilan boshlaysiz", not H.s.boshlangan))
	v.add_child(Ui.lenta("Sozlamalar", _sozlama, 430))
	v.add_child(Ui.lenta("Yangilanish", func(): Yangilash.och(ui), 430))
	v.add_child(Ui.lenta("Chiqish", func(): get_tree().quit(), 430))
	var n := Ui.yozuv("Versiya " + Yangilash.joriy().nomi, 20)
	n.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	n.position -= Vector2(28, 22)
	ui.add_child(n)
	if sekin: # tugmalar birin-ketin chiqadi
		tm.q = 0.0
		nom.modulate.a = 0.0
		chiz.scale.x = 0.0
		var w := create_tween().set_parallel()
		w.tween_property(tm, "q", 1.0, 0.9)
		w.tween_property(nom, "modulate:a", 1.0, 0.8)
		w.tween_property(chiz, "scale:x", 1.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		for i in v.get_child_count():
			v.get_child(i).modulate.a = 0.0
			w.tween_property(v.get_child(i), "modulate:a", 1.0, 0.35).set_delay(0.25 + i * 0.12)
	if H.asosiy.yiqildi != "": # bir marta ko'rsatiladi: sababini bilib tuzatish uchun
		var sb: String = H.asosiy.sabab()
		var o := Ui.oyna(ui, "O'yin yopilib qolgan edi")
		o[1].add_child(Ui.matn("O'tgan safar \"%s\" ochilayotganda o'yin to'xtagan. Endi yengil grafika yoqildi, uni Sozlamalardan qaytarish mumkin.\n\nSabab: %s\n\nYana takrorlansa, shu oynani rasmga olib yuboring." % [H.asosiy.yiqildi, sb if sb != "" else "telefon aytmadi"], 620))
		o[1].add_child(Ui.tugma("Tushunarli", func(): o[0].queue_free(), 620))
		H.asosiy.yiqildi = ""
	Yangilash.jim_tekshir(ui)

func _tasdiq() -> void:
	var o := Ui.oyna(ui, "Yangi o'yin")
	o[1].add_child(Ui.matn("Hozirgi askarlaringiz va yutuqlaringiz o'chadi. Boshidan boshlaysizmi?", 520))
	o[1].add_child(Ui.tugma("Ha, boshidan boshlayman", _hikoya, 520))
	o[1].add_child(Ui.tugma("Yo'q", func(): o[0].queue_free(), 520))

func _hikoya() -> void:
	H.yangi_oyin()
	_askarlar()
	for c in ui.get_children(): c.queue_free()
	var o := Ui.oyna(ui, "Kesh, 1360-yillar")
	o[1].add_child(Ui.matn("Movarounnahr parchalangan. Har bir amir o'zi uchun jang qiladi, dashtdan esa mo'g'ullar bostirib kelyapti.\n\nHozircha davlatingiz yo'q. Bor-yo'g'i 8 sodiq askar, 60 oltin va o'z aqlingiz.\n\nKimga hujum qilish, kim bilan do'st bo'lish, qachon chekinish: hammasini o'zingiz hal qilasiz.", 720, 25))
	o[1].add_child(Ui.tugma("Yo'lga chiqdik", func(): H.asosiy.och("qarorgoh"), 720))

func _sozlama() -> void:
	var o := Ui.oyna(ui, "Sozlamalar")
	var v: VBoxContainer = o[1]
	for x: Array in [["Musiqa", "musiqa"], ["Tovush", "ovoz"], ["Qarash tezligi", "sezgir"]]:
		var q := Ui.qator()
		var l := Ui.yozuv(x[0])
		l.custom_minimum_size.x = 170
		q.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.3 if x[1] == "sezgir" else 0.0
		s.max_value = 2.0 if x[1] == "sezgir" else 1.0
		s.step = 0.05
		s.value = H.s[x[1]]
		s.custom_minimum_size = Vector2(380, 56)
		s.value_changed.connect(func(k):
			H.s[x[1]] = k
			O.fonlar({"kuy": 0.9}))
		q.add_child(s)
		v.add_child(q)
	var masofa: Array[Callable] = [] # ko'rish va hisob masofasi bir-biridan mustaqil
	var q := Ui.qator()
	q.add_child(Ui.yozuv("Grafika"))
	var tg: Array[Button] = []
	var rang := func() -> void: # Avto yoqiq bo'lsa u ham, tanlagan darajasi ham yonadi
		for k in 5: tg[k].modulate = Color.WHITE if k == H.s.grafika or k == 4 and H.s.avto else Color(0.6, 0.6, 0.6)
	for i in 5:
		tg.append(Ui.tugma(["Tejamkor", "O'rta", "Yuqori", "Ultra", "Avto"][i], func():
			H.s.avto = false
			H.s.grafika = mini(i, 3)
			if i == 4: H.asosiy.avto_sozla()
			for f: Callable in masofa: f.call()
			rang.call(), [125, 95, 105, 95, 95][i]))
		q.add_child(tg[i])
	rang.call()
	v.add_child(q)
	for x: Array in [["Ko'rish masofasi", "korish", ["Yaqin", "O'rta", "Uzoq", "Juda uzoq"]], ["Hisob masofasi", "hisob", ["Yaqin", "O'rta", "Uzoq"]]]:
		var qm := Ui.qator()
		var lm := Ui.yozuv(x[0])
		lm.custom_minimum_size.x = 230
		qm.add_child(lm)
		var tm: Array[Button] = []
		masofa.append(func() -> void: for i in tm.size(): tm[i].modulate = Color.WHITE if i == H.s[x[1]] else Color(0.6, 0.6, 0.6))
		var yangila: Callable = masofa[-1]
		for i in x[2].size():
			tm.append(Ui.tugma(x[2][i], func():
				H.s[x[1]] = i
				yangila.call(), 125 if i == 3 else 100))
			qm.add_child(tm[i])
		yangila.call()
		v.add_child(qm)
	var qk := Ui.qator()
	v.add_child(qk)
	for x: Array in [["Tejash (30 FPS)", "tejash", 250], ["Tebranish", "titra", 200], ["FPS ko'rsat", "fps", 220]]:
		var c := CheckButton.new()
		c.text = x[0]
		c.button_pressed = H.s[x[1]]
		c.custom_minimum_size = Vector2(x[2], 56)
		c.toggled.connect(func(k): H.s[x[1]] = k)
		qk.add_child(c)
	var oxir := Ui.qator()
	v.add_child(oxir)
	oxir.add_child(Ui.tugma("Mualliflar", func():
		var m := Ui.oyna(ui, "Mualliflar")
		m[1].add_child(Ui.matn(FileAccess.get_file_as_string("res://litsenziya.txt"), 860, 15))
		m[1].add_child(Ui.tugma("Yopish", func(): m[0].queue_free(), 860)), 270))
	oxir.add_child(Ui.tugma("Sinov (1 daqiqa)", func():
		o[0].queue_free()
		load("res://kod/olchov.gd").new().boshla(H.asosiy), 270))
	oxir.add_child(Ui.tugma("Saqlash", func():
		H.saqla()
		o[0].queue_free(), 270))

func _asosiy() -> void:
	var v := _yon()
	_soya(false)
	v.add_child(Ui.yozuv("QARORGOH", 40, Ui.OLTIN, true))
	v.add_child(Ui.yozuv(Solnoma.ogoh(), 20))
	v.add_child(Ui.lenta("Yo'lga chiqish", func(): H.asosiy.och("dunyo"), 440, "Shaharlar, karvonlar va janglar", true))
	v.add_child(Ui.lenta("Xarita", func(): H.asosiy.och("xarita"), 420))
	v.add_child(Ui.lenta("Temur", func(): Oyna.och(ui), 420, Boblar.maslahat().left(46) + "..."))
	v.add_child(Ui.lenta("Solnoma", func(): Solnoma.och(ui, func(_j): H.asosiy.och("xarita")), 420))
	v.add_child(Ui.lenta("Saroy", func(): H.asosiy.och("saroy"), 420, "Vazirlar, sarkardalar" + (", %d elchi kutyapti" % H.s.elchi.size() if H.s.elchi.size() else "") + (", %d nomzod" % H.nomzodlar().size() if H.nomzodlar() else "")))
	v.add_child(Ui.lenta("Askar yollash", func(): Yollash.och(ui, func():
		_askarlar()
		_holat()), 420))
	v.add_child(Ui.lenta("Bosh menyu", orqaga, 420))
	var c := CheckButton.new() # tugmalar ustunidan alohida: bu buyruq emas, sozlama
	c.text = "Katta soliq: har shahardan kuniga kamida %d oltin" % H.SOLIQ
	c.button_pressed = H.s.soliq
	c.add_theme_font_size_override("font_size", 20)
	c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN
	c.toggled.connect(func(k):
		H.s.soliq = k
		H.saqla()
		_holat())
	ui.add_child(c)
	holat = Ui.yozuv("", 22) # tepadagi yo'lak: hisob bir qarashda
	holat.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	holat.offset_top = 18
	holat.offset_right = -30
	holat.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.add_child(holat)
	_holat()

func _holat() -> void:
	holat.text = "%d-kun      Qo'shin %d / %d  (otliq %d, kamonchi %d)      Oltin %d  (kuniga +%d)" % [H.s.kun, H.jami(), H.sigim(), H.s.otliq, H.s.kamonchi, H.s.oltin, H.boj()]
	if H.s.ittifoq: holat.text += "\nHusayn bilan ittifoqdasiz (ishonch: %d)" % H.s.husayn
