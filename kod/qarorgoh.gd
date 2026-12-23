extends Node3D
# Qarorgoh: bosh menyu ham, jang oralig'idagi uy ham shu 3D sahna. Atrofda haqiqiy askarlaringiz turadi.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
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
	_gulxan()
	for i in 3 + mini(5, int(H.jami() / 12.0)): _otov(Vector2(-15 + i * 9.5, -17 - 5.0 * (i % 2)))
	kam = Camera3D.new()
	kam.fov = 48.0
	kam.far = 820.0
	add_child(kam)
	ui = Ui.ildiz(self)
	O.fonlar({"kuy": 1.0})
	if param.get("menyu", false): _menyu()
	else: _asosiy()

func _askarlar() -> void: # gulxan atrofida yarim doira
	var g := RandomNumberGenerator.new()
	g.seed = 5
	joylar.clear()
	for i in H.jami():
		var qat := int(i / 11.0)
		var a := -PI * 0.93 + (i % 11) / 10.0 * PI * 0.86 + g.randf_range(-0.05, 0.05)
		var r := 9.0 + qat * 4.0
		joylar.append([Vector2(cos(a) * r, sin(a) * r - 2.0), "otliq0" if i < H.s.otliq else "kamonchi0", g.randf_range(0.75, 1.15), g.randf()])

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

func _otov(p: Vector2) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = preload("res://rasm/otov.jpg")
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var i := MeshInstance3D.new()
	i.mesh = Yer.mesh_ol(preload("res://model/otov.glb"))
	i.material_override = m
	i.position = Vector3(p.x, yer.bal(p.x, p.y) - 0.15, p.y)
	i.rotation.y = 0.4 + p.x * 0.05
	add_child(i)

func _gulxan() -> void:
	var y: float = yer.bal(0, -2)
	for i in 5:
		var c := CylinderMesh.new()
		c.top_radius = 0.08
		c.bottom_radius = 0.11
		c.height = 1.3
		var m := _mesh(c, Vector3(cos(i * 1.26) * 0.28, y + 0.35, -2 + sin(i * 1.26) * 0.28), Color(0.1, 0.05, 0.03))
		m.rotation = Vector3(0.7 * sin(i * 1.26 + PI), 0, 0.7 * cos(i * 1.26))
	for q: Array in [[0.16, 0.9, 42, Color(1.0, 0.45, 0.1), 2.3], [0.025, 2.6, 24, Color(1.0, 0.6, 0.2), 3.2]]:
		var p := CPUParticles3D.new()
		var s := SphereMesh.new()
		s.radius = q[0]
		s.height = q[0] * 2.6
		s.radial_segments = 6
		s.rings = 3
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true
		s.material = m
		p.mesh = s
		p.amount = q[2]
		p.lifetime = q[1]
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.25
		p.direction = Vector3.UP
		p.spread = 12.0
		p.gravity = Vector3(0.3, 0.8, 0)
		p.initial_velocity_min = q[4] * 0.6
		p.initial_velocity_max = q[4]
		var e := Curve.new()
		e.add_point(Vector2(0, 0.7))
		e.add_point(Vector2(0.25, 1))
		e.add_point(Vector2(1, 0))
		p.scale_amount_curve = e
		p.color = q[3] * 0.8
		p.position = Vector3(0, y + 0.4, -2)
		add_child(p)
	olov = OmniLight3D.new()
	olov.light_color = Color(1.0, 0.52, 0.2)
	olov.omni_range = 17.0
	olov.position = Vector3(0, y + 1.7, -2)
	add_child(olov)

func _process(dt: float) -> void:
	t += dt
	olov.light_energy = 4.2 + sin(t * 11.0) * 0.5 + sin(t * 17.3) * 0.4
	jch.boshla()
	for j: Array in joylar:
		var p: Vector2 = j[0]
		var d := Vector2(0, -2) - p
		jch.chiz(j[1], Jangchilar.daraja(p.distance_to(Vector2(1.5, 11))), p.x, yer.bal(p.x, p.y), p.y, atan2(-d.x, -d.y), 1.0, 0.0, 0.0, j[2], j[3], 0.0, 0.0, 0.0)
	jch.chiz("temur0", 0, 3.6, yer.bal(3.6, 3.4), 3.4, 0.95, 1.0, 0.0, 0.0, 1.0, 0.2, 0.0, 0.0, 0.0)
	jch.tugat()
	var a := sin(t * 0.11) * 0.12
	kam.position = Vector3(1.5 + sin(a) * 13.0, yer.bal(0, 11) + 3.0, cos(a) * 11.5)
	kam.look_at(Vector3(-0.2, yer.bal(0, 0) + 1.9, -1.0))

func orqaga() -> void:
	if param.get("menyu", false): get_tree().quit()
	else: H.asosiy.och("qarorgoh", {"menyu": true})

func _yon() -> VBoxContainer: # chap tomondagi tugmalar ustuni
	for c in ui.get_children(): c.queue_free()
	var v := Ui.ustun(12)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	v.offset_left = 54
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	ui.add_child(v)
	return v

func _menyu() -> void:
	var v := _yon()
	v.add_child(Ui.yozuv("TEMUR QADAMI", 54, Ui.OLTIN, true))
	if H.s.boshlangan: v.add_child(Ui.tugma("Davom etish", func(): H.asosiy.och("qarorgoh"), 340))
	v.add_child(Ui.tugma("Yangi o'yin", func():
		if H.s.boshlangan: _tasdiq()
		else: _hikoya(), 340))
	v.add_child(Ui.tugma("Sozlamalar", _sozlama, 340))
	v.add_child(Ui.tugma("Yangilanish", func(): Yangilash.och(ui), 340))
	v.add_child(Ui.tugma("Chiqish", func(): get_tree().quit(), 340))
	var n := Ui.yozuv("Versiya " + Yangilash.joriy().nomi, 18, Color(Ui.QOGOZ, 0.7))
	v.add_child(n)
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
	o[1].add_child(Ui.matn("Movarounnahr parchalangan. Har bir amir o'zi uchun jang qiladi, dashtdan esa mo'g'ullar bostirib kelyapti.\n\nSizda davlat yo'q. 8 sodiq askar, 60 oltin va o'z aqlingiz bor, xolos.\n\nKimga hujum qilish, kim bilan do'st bo'lish, qachon chekinish: hammasini o'zingiz hal qilasiz.", 720, 25))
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
			O.fonlar({"kuy": 1.0}))
		q.add_child(s)
		v.add_child(q)
	var q := Ui.qator()
	q.add_child(Ui.yozuv("Grafika"))
	var tg: Array[Button] = []
	for i in 3:
		var b := Ui.tugma(["Tejamkor", "O'rta", "Yuqori"][i], func():
			H.s.grafika = i
			for k in 3: tg[k].modulate = Color.WHITE if k == i else Color(0.6, 0.6, 0.6), 145)
		b.modulate = Color.WHITE if i == H.s.grafika else Color(0.6, 0.6, 0.6)
		tg.append(b)
		q.add_child(b)
	v.add_child(q)
	var c := CheckButton.new()
	c.text = "Zarbada tebranish"
	c.button_pressed = H.s.titra
	c.custom_minimum_size.y = 56
	c.toggled.connect(func(k): H.s.titra = k)
	v.add_child(c)
	v.add_child(Ui.tugma("Mualliflar", func():
		var m := Ui.oyna(ui, "Mualliflar")
		m[1].add_child(Ui.matn(FileAccess.get_file_as_string("res://litsenziya.txt"), 860, 15))
		m[1].add_child(Ui.tugma("Yopish", func(): m[0].queue_free(), 860)), 560))
	v.add_child(Ui.tugma("Saqlash", func():
		H.saqla()
		o[0].queue_free(), 560))

func _asosiy() -> void:
	var v := _yon()
	v.add_child(Ui.yozuv("QARORGOH", 40, Ui.OLTIN, true))
	holat = Ui.yozuv("", 24)
	v.add_child(holat)
	v.add_child(Ui.tugma("Yo'lga chiqish", func(): H.asosiy.och("dunyo"), 320))
	v.add_child(Ui.tugma("Xarita", func(): H.asosiy.och("xarita"), 320))
	v.add_child(Ui.tugma("Askar yollash", _yollash, 320))
	v.add_child(Ui.tugma("Bosh menyu", orqaga, 320))
	_holat()

func _holat() -> void:
	holat.text = "%d-kun\nOtliq: %d    Kamonchi: %d\nOltin: %d    Obro': %d\nErgashadigan odam: %d gacha" % [H.s.kun, H.s.otliq, H.s.kamonchi, H.s.oltin, H.s.obro, H.sigim()]
	if H.s.ittifoq: holat.text += "\nHusayn bilan ittifoqdasiz (ishonch: %d)" % H.s.husayn

func _yollash() -> void:
	var o := Ui.oyna(ui, "Askar yollash")
	var v: VBoxContainer = o[1]
	var l := Ui.yozuv("", 24)
	var yoz := func(): l.text = "Oltin: %d     Askar: %d / %d" % [H.s.oltin, H.jami(), H.sigim()]
	yoz.call()
	v.add_child(l)
	for x: Array in [["otliq", "Otliq", "Yaqin jangda kuchli. Tez kelib urganda zarbasi oshadi, botqoqda sekinlashadi."], ["kamonchi", "Otliq kamonchi", "Uzoqdan otadi, tepalikdan uzoqroqqa yetadi. Yomg'irda kuchsizroq, yaqin jangdan qochadi."]]:
		var q := Ui.qator()
		q.add_child(Ui.matn("%s\n%s" % [x[1], x[2]], 520, 21))
		for n: int in [1, 5]:
			q.add_child(Ui.tugma("+%d\n%d oltin" % [n, n * H.NARX[x[0]]], func():
				for i in n:
					if not H.yolla(x[0]):
						l.text = "Oltin yetmaydi" if H.s.oltin < H.NARX[x[0]] else "Ko'proq odam ergashishi uchun obro' kerak"
						_askarlar()
						_holat()
						return
				yoz.call()
				_askarlar()
				_holat(), 130))
		v.add_child(q)
	v.add_child(Ui.tugma("Tayyor", func(): o[0].queue_free(), 520))
