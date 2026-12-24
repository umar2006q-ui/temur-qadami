extends Node3D
# Saroy: Temur sarkardalarini yurishga yuboradi, elchilarga javob beradi. Zalda haqiqiy holat ko'rinadi: qaysi elchi kelgan bo'lsa, o'sha turadi, yurishdagi sarkarda yo'q
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const EN := 13.0 # zalning yarim eni
const ORQA := -13.0
const OLD := 13.0
const BAL := 11.0
var param := {}
var jch: Node3D
var kam: Camera3D
var ui: Control
var t := 0.0
var holat: Label
var odam: Array = [] # [tur, joy, burchak, balandlik, faza, gaplashadimi]
var elchi_b: Button
var shamchi: OmniLight3D

func _mat(tur: int, m := Vector2(4, 4)) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = preload("res://shader/saroy.gdshader")
	s.set_shader_parameter("tur", tur)
	s.set_shader_parameter("olcham", m)
	return s

func _qoy(m: Mesh, mt: Material, p: Vector3, b := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = mt
	i.position = p
	i.rotation = b
	add_child(i)
	return i

func _tekis(e: float, b: float, tur: int, p: Vector3, bu := Vector3.ZERO) -> MeshInstance3D: # tik turgan to'rtburchak, UV metrda
	var q := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-e / 2, 0, 0), Vector3(e / 2, 0, 0), Vector3(e / 2, b, 0), Vector3(-e / 2, b, 0)])
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return _qoy(q, _mat(tur, Vector2(e, b)), p, bu)

func _ustunli(p: Vector3, r: float, h: float, r2: float, tur: int) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r2
	c.height = h
	c.radial_segments = 24
	c.rings = 1
	_qoy(c, _mat(tur, Vector2(roundf(TAU * r), h)), p + Vector3(0, h / 2, 0))

func _quti(o: Vector3, p: Vector3, tur: int) -> void:
	var b := BoxMesh.new()
	b.size = o
	_qoy(b, _mat(tur, Vector2(o.x, maxf(o.y, o.z)) * Vector2(3, 2)), p + Vector3(0, o.y / 2, 0)) # quti UV si uchga bo'lingan

func _yorug(r: Color, k: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = r
	m.emission_enabled = true
	m.emission = r
	m.emission_energy_multiplier = k
	return m

func _ready() -> void:
	_zal()
	jch = Jangchilar.new()
	add_child(jch)
	for x: Array in [["temurp", 0], ["amir", 0], ["vazir", 0], ["olim", 0], ["piyoda", 0], ["usmonli", 0], ["xitoy", 0], ["mogul", 0], ["yolovchi", 0]]: jch.qosh(x[0], x[1], 12, 0.0)
	kam = Camera3D.new()
	kam.fov = 57.0
	kam.far = 80.0
	add_child(kam)
	ui = Ui.ildiz(self)
	O.fonlar({"kuy": 0.8})
	_odamlar()
	_bosh()

func _zal() -> void:
	var e := WorldEnvironment.new()
	var m := Environment.new()
	m.background_mode = Environment.BG_COLOR
	m.background_color = Color(0.05, 0.04, 0.04)
	m.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	m.ambient_light_color = Color(0.85, 0.78, 0.72)
	m.ambient_light_energy = 0.8
	m.tonemap_mode = Environment.TONE_MAPPER_AGX
	m.tonemap_exposure = 1.5
	m.fog_enabled = true # shamdon tutuni: chuqurlik beradi
	m.fog_light_color = Color(0.62, 0.5, 0.38)
	m.fog_density = 0.005
	e.environment = m
	add_child(e)
	var q := DirectionalLight3D.new() # chap derazalardan tushgan quyosh
	q.rotation = Vector3(-0.72, -1.05, 0)
	q.light_color = Color(1.0, 0.88, 0.7)
	q.light_energy = 1.35
	q.shadow_enabled = true
	q.directional_shadow_max_distance = 32.0
	q.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(q)
	_tekis(EN * 2, OLD - ORQA, 2, Vector3(0, 0, OLD), Vector3(-PI / 2, 0, 0))
	_tekis(9.0, 15.0, 1, Vector3(0, 0.02, 10.5), Vector3(-PI / 2, 0, 0))
	_tekis(EN * 2, OLD - ORQA, 5, Vector3(0, BAL, ORQA), Vector3(PI / 2, 0, 0)).cast_shadow = 0
	_tekis(EN * 2, BAL, 0, Vector3(0, 0, ORQA))
	for x: float in [-1.0, 1.0]:
		_tekis(OLD - ORQA, BAL, 0, Vector3(EN * x, 0, 0), Vector3(0, -PI / 2 * x, 0)).cast_shadow = 0 # quyosh derazadan kirgandek
		for z: float in [-8.5, -2.5, 3.5]:
			_quti(Vector3(1.5, 0.5, 1.5), Vector3(8.6 * x, 0, z), 2)
			_ustunli(Vector3(8.6 * x, 0.5, z), 0.62, 0.7, 0.42, 4)
			_ustunli(Vector3(8.6 * x, 1.2, z), 0.42, 8.0, 0.36, 3)
			_ustunli(Vector3(8.6 * x, 9.2, z), 0.38, 1.8, 1.25, 3)
		# bayroqlar
		for z: float in [3.9, 7.0]:
			var b := PlaneMesh.new()
			b.size = Vector2(4.2, 1.5)
			b.orientation = PlaneMesh.FACE_Z
			b.subdivide_width = 8
			var bm := ShaderMaterial.new()
			bm.shader = preload("res://shader/bayroq.gdshader")
			bm.set_shader_parameter("rang", Color(0.03, 0.09, 0.32))
			_qoy(b, bm, Vector3(z * x, 6.2, ORQA + 0.35), Vector3(0, 0, -PI / 2))
	# taxt ravog'i
	for i in 4: _quti(Vector3(8.0 - i * 1.1, 0.24, 5.0 - i * 0.8), Vector3(0, i * 0.24, ORQA + 2.5 - i * 0.4), 2)
	for x: float in [-1.0, 1.0]:
		_ustunli(Vector3(2.85 * x, 0, ORQA + 0.35), 0.3, 7.6, 0.24, 4)
		_quti(Vector3(0.22, 1.1, 1.3), Vector3(1.05 * x, 0.96, ORQA + 1.5), 4)
		_ustunli(Vector3(1.05 * x, 0.96, ORQA + 0.9), 0.12, 3.2, 0.09, 4)
		var s := SphereMesh.new()
		s.radius = 0.17
		s.height = 0.4
		_qoy(s, _mat(4), Vector3(1.05 * x, 4.3, ORQA + 0.9))
	_quti(Vector3(2.1, 0.5, 1.3), Vector3(0, 0.96, ORQA + 1.4), 4)
	var pr := PrismMesh.new() # taxt suyanchig'i
	pr.size = Vector3(2.1, 1.4, 0.14)
	_qoy(pr, _mat(4, Vector2(6, 4)), Vector3(0, 4.3, ORQA + 0.85))
	_quti(Vector3(2.0, 2.3, 0.14), Vector3(0, 1.4, ORQA + 0.85), 4)
	# xarita stoli
	_quti(Vector3(5.6, 0.16, 2.5), Vector3(0, 0.88, 1.6), 3)
	for x: float in [-2.3, 0.0, 2.3]: for z: float in [0.8, 2.4]: _quti(Vector3(0.28, 0.88, 0.28), Vector3(x, 0, z), 3)
	var xm := StandardMaterial3D.new()
	xm.albedo_texture = load("res://rasm/dunyo_x.jpg")
	xm.albedo_color = Color(0.62, 0.55, 0.43)
	xm.roughness = 0.95
	var xp := PlaneMesh.new()
	xp.size = Vector2(4.6, 2.05)
	_qoy(xp, xm, Vector3(0, 1.05, 1.6))
	for i in mini(14, 3 + H.shaharlar()): # xaritadagi qo'shin tamg'alari
		var a := fmod(i * 2.4, TAU)
		_ustunli(Vector3(-0.6 + cos(a) * (0.3 + i * 0.1), 1.05, 1.5 + sin(a) * (0.2 + i * 0.045)), 0.05, 0.13, 0.015, 4)
	# qandil
	for x: Array in [[1.5, 6.4], [0.95, 7.0], [0.45, 7.5]]:
		var h := TorusMesh.new()
		h.inner_radius = x[0] - 0.05
		h.outer_radius = x[0] + 0.05
		h.ring_segments = 8
		_qoy(h, _mat(4), Vector3(0, x[1], -3.0))
		for i in int(x[0] * 9.0):
			var a: float = i * TAU / int(x[0] * 9.0)
			var s := SphereMesh.new()
			s.radius = 0.055
			s.height = 0.2
			s.radial_segments = 8
			s.rings = 4
			_qoy(s, _yorug(Color(1.0, 0.72, 0.35), 3.0), Vector3(cos(a) * x[0], x[1] + 0.15, sin(a) * x[0] - 3.0)).cast_shadow = 0
	_ustunli(Vector3(0, 6.4, -3.0), 0.05, 4.6, 0.04, 4)
	shamchi = OmniLight3D.new()
	shamchi.position = Vector3(0, 5.6, -3.0)
	shamchi.light_color = Color(1.0, 0.75, 0.45)
	shamchi.omni_range = 17.0
	shamchi.light_energy = 3.2
	add_child(shamchi)
	var tx := OmniLight3D.new() # taxt yorug'i
	tx.position = Vector3(0, 4.6, ORQA + 4.2)
	tx.light_color = Color(1.0, 0.86, 0.62)
	tx.omni_range = 6.5
	tx.light_energy = 2.6
	add_child(tx)
	# derazalar va nur
	for z: float in [-5.5, 0.5, 6.5]:
		for x: float in [-1.0, 1.0]:
			var d := PlaneMesh.new()
			d.size = Vector2(1.7, 3.6)
			d.orientation = PlaneMesh.FACE_X
			_qoy(d, _yorug(Color(1.0, 0.93, 0.8), 1.6 if x < 0 else 0.7), Vector3((EN - 0.04) * x, 6.0, z)).cast_shadow = 0
			for k in 5: _quti(Vector3(0.06, 3.6, 0.05), Vector3((EN - 0.09) * x, 4.2, z - 0.7 + k * 0.35), 3)
			for k in 6: _quti(Vector3(0.06, 0.05, 1.8), Vector3((EN - 0.09) * x, 4.3 + k * 0.68, z), 3)
		var n := StandardMaterial3D.new()
		n.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		n.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		n.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		n.cull_mode = BaseMaterial3D.CULL_DISABLED
		n.albedo_color = Color(1.0, 0.85, 0.6, 0.10)
		var g := GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		n.albedo_texture = g
		for y: float in [-0.5, 0.5]: # og'ma nur tasmasi
			var p := PlaneMesh.new()
			p.size = Vector2(11.0, 1.7)
			p.orientation = PlaneMesh.FACE_Z
			_qoy(p, n, Vector3(-EN + 4.4, 3.2 + y * 0.8, z + 1.3 + y), Vector3(0.5, 0, -0.62)).cast_shadow = 0

func _odamlar() -> void:
	odam.clear()
	odam.append(["temurp0", Vector2(0, ORQA + 2.6), PI, 0.96, 0.0, false])
	for x: float in [-1.0, 1.0]:
		odam.append(["piyoda0", Vector2(2.3 * x, ORQA + 2.2), PI, 0.72, x, false])
		for z in 4: odam.append(["piyoda0", Vector2(11.4 * x, -9.0 + z * 4.6), PI / 2 * x, 0.0, z * 1.7 + x, false])
	var joy := [Vector2(-3.5, 2.4), Vector2(-3.7, 0.9), Vector2(-2.6, -0.4), Vector2(-4.9, 1.7), Vector2(-4.9, -0.2), Vector2(-3.7, -1.5)]
	var bosh: Array = H.sarkarda_lar().filter(func(x): return not H.bandmi(x)).slice(0, joy.size()) # shortcut: zalda olti kishilik joy bor, qolgani faqat ro'yxatda
	for i in bosh.size(): _qosh(["amir0"], joy[i], bosh[i])
	_qosh(["vazir0"], Vector2(1.5, -0.4), 1)
	_qosh(["olim0"], Vector2(3.4, -0.7), 2)
	for i in H.s.elchi.size():
		_qosh([_elchi_modeli(H.s.elchi[i].davlat)], [Vector2(3.6, 0.7), Vector2(3.7, 2.0), Vector2(5.0, 1.2), Vector2(5.0, -0.4)][i], i + 3)
	if elchi_b: elchi_b.text = "Elchilar (%d)" % H.s.elchi.size()

func _qosh(k: Array, p: Vector2, i: int) -> void: # xarita stoliga qarab turadi
	var f := Vector2(0, 1.4) - p
	odam.append([k[0], p, atan2(-f.x, -f.y), 0.0, i * 2.3, true])

func _elchi_modeli(d: String) -> String:
	if d in ["yuan", "min", "sya", "chjan", "shensi", "gansu", "kuku", "tibet", "sakya", "guge"]: return "xitoy0"
	if d in ["usmonli", "misr", "qaramon", "germiyon", "oydin", "jandar", "eretna", "vizantiya", "arab", "muzaffar", "jaloiriy", "kart", "dehli", "hurmuz", "sarbador", "mozandaron", "shirvon", "buxoro", "termiz"]: return "usmonli0"
	return "mogul0"

func _process(dt: float) -> void:
	t += dt
	shamchi.light_energy = 3.2 + sin(t * 9.0) * 0.12 + sin(t * 14.3) * 0.1
	var a := sin(t * 0.13) * 0.16
	kam.position = Vector3(sin(a) * 6.0 - 0.6, 2.5, 8.4)
	kam.look_at(Vector3(-2.3, 2.0, -3.0)) # chapda tugmalar: zal o'ngroqda ko'rinadi
	jch.boshla()
	for o: Array in odam:
		var kuch := smoothstep(0.2, 0.7, sin(t * 0.4 + o[4])) if o[5] else 0.0 # navbat bilan gapirishadi
		if kuch > 0.0: jch.odam_amal = ["gap", fposmod(t * 0.16 + o[4], 1.0), kuch]
		var uz: float = Vector2(kam.position.x, kam.position.z).distance_to(o[1])
		jch.chiz(o[0], 0 if uz < 11.0 else 1, o[1].x, o[3], o[1].y, o[2] + sin(t * 0.3 + o[4]) * 0.05, 1.0, 0.0, 0.0, 1.0, o[4], 0.0, 0.0, 0.0)
	jch.tugat()

func orqaga() -> void: H.asosiy.och("qarorgoh")

func _bosh() -> void:
	var v := Ui.ustun(12)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	v.offset_left = 44
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	ui.add_child(v)
	v.add_child(Ui.yozuv("SAROY", 40, Ui.OLTIN, true))
	holat = Ui.yozuv("", 22)
	v.add_child(holat)
	v.add_child(Ui.tugma("Sarkardalar", _sarkardalar, 290))
	elchi_b = Ui.tugma("", _elchilar, 290)
	v.add_child(elchi_b)
	v.add_child(Ui.tugma("Dunyo xabarlari", func():
		var o := Ui.oyna(ui, "Dunyo xabarlari")
		for x: Array in H.s.xabar.slice(0, 8): o[1].add_child(Ui.matn("%d-kun. %s" % [x[0], x[1]], 760, 20))
		if H.s.xabar.is_empty(): o[1].add_child(Ui.matn("Hozircha hamma joy tinch.", 760, 22))
		o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 760)), 290))
	v.add_child(Ui.tugma("Bir kun o'tkazish", func():
		H.kunlar(1)
		H.saqla()
		_yangila()
		O.chal("zarba", 0.3, 0.7), 290))
	v.add_child(Ui.tugma("Qarorgoh", orqaga, 290))
	_yangila()

func _yangila() -> void:
	_odamlar()
	holat.text = "%d-kun\nOtliq: %d     Oltin: %d\nShaharlaringiz: %d" % [H.s.kun, H.s.otliq, H.s.oltin, H.shaharlar()]
	for x: Array in H.s.xabar.slice(0, 2): if int(x[0]) == H.s.kun: holat.text += "\n• " + str(x[1]).left(44)

func _royxat(sarlavha: String) -> Array: # uzun ro'yxat uchun suriladigan oyna
	var o := Ui.oyna(ui, sarlavha)
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(840, 400)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	o[1].add_child(s)
	var v := Ui.ustun(12)
	s.add_child(v)
	o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 840))
	return [o[0], v]

func _sarkardalar() -> void:
	var o := _royxat("Sarkardalar")
	var v: VBoxContainer = o[1]
	var qayta := func():
		o[0].queue_free()
		_yangila()
		_sarkardalar()
	_yaratish(v, qayta)
	if H.sarkardalar() == 0: v.add_child(Ui.matn("Mashhur amirlar 100 askaringiz yoki bitta shahringiz bo'lganda o'zi keladi.", 800, 20))
	for i: int in H.sarkarda_lar():
		var q := Ui.qator()
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(q)
		var b: Array = H.s.buyruq.filter(func(x): return int(x.kim) == i)
		var m := "%s   mahorat %.1f\n" % [H.sarkarda_nomi(i), H.mahorat(i)]
		if b.is_empty():
			q.add_child(Ui.matn(m + "Saroyda, buyrug'ingizni kutyapti", 520, 21))
			q.add_child(Ui.tugma("Yurishga", func():
				o[0].queue_free()
				_nishon(i), 250))
			continue
		var y: Dictionary = b[0]
		var ga: String = H.Olam.J.joy[y.ga].nom
		match y.hol:
			"yol": m += "%s sari yo'lda, %d otliq" % [ga, y.n]
			"qayt": m += "Qaytyapti, %d otliq" % y.n
			"himoya": m += "%s himoyasida, %d otliq" % [ga, y.n]
			"qamal": m += "%s qamalida: %d otliq, qal'ada %d himoyachi" % [ga, y.n, H.garnizon(y.ga)]
		q.add_child(Ui.matn(m, 520 if y.hol != "qamal" else 380, 21))
		if y.hol == "qamal": q.add_child(Ui.tugma("Hamla" if y.usul != "hamla" else "Qurshov", func():
			y.usul = "hamla" if y.usul != "hamla" else "qurshov"
			H.saqla()
			qayta.call(), 170))
		if y.hol != "qayt": q.add_child(Ui.tugma("Qaytsin", func():
			H.qaytar(y)
			qayta.call(), 170))

func _yaratish(v: VBoxContainer, qayta: Callable) -> void: # o'yinchi o'z sarkardasini yaratadi
	if H.s.yangi_sarkarda.size() >= H.YANGI_SARKARDA: return
	v.add_child(Ui.matn("Yangi sarkarda: jangda guruh boshida turadi, siz yiqilsangiz qo'shinni ushlab qoladi. G'alabalar bilan mahorati o'sadi.", 800, 20))
	var q := Ui.qator()
	q.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_child(q)
	var bor: Array = H.sarkarda_lar().map(func(i): return H.sarkarda_nomi(i))
	var ism := LineEdit.new()
	ism.text = H.ISMLAR.filter(func(x): return not "Amir " + x in bor).map(func(x): return "Amir " + x).pick_random()
	ism.max_length = 24
	ism.custom_minimum_size = Vector2(400, 56)
	ism.add_theme_font_size_override("font_size", 24)
	q.add_child(ism)
	var b := Ui.tugma("Yaratish  (%d oltin)" % H.sarkarda_narxi(), func():
		var x: String = H.sarkarda_yarat(ism.text)
		if x != "":
			_xat(x)
			return
		O.chal("karnay", 0.6)
		qayta.call(), 370)
	b.disabled = H.s.oltin < H.sarkarda_narxi()
	q.add_child(b)

func _nishon(i: int) -> void:
	var o := _royxat(H.sarkarda_nomi(i) + " qayerga borsin?")
	var v: VBoxContainer = o[1]
	var meni: Array = H.Olam.J.joy.keys().filter(func(k): return H.meniki(k) and k != "kesh")
	for k: String in H.nishonlar().slice(0, 14) + meni:
		var q := Ui.qator(8)
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		v.add_child(q)
		var himoya: bool = H.meniki(k)
		q.add_child(Ui.matn("%s\n%s" % [H.Olam.J.joy[k].nom, "Sizniki: himoya qilsin" if himoya else "%s, %d himoyachi" % [H.Olam.J.davlat[H.egasi(k)].nom, H.garnizon(k)]], 330, 20))
		for u: float in [0.25, 0.5, 0.75]:
			var n := int(H.s.otliq * u)
			var b := Ui.tugma("%d otliq" % n, func():
				var x: String = H.yubor(i, k, n)
				o[0].queue_free()
				_yangila()
				if x != "": _xat(x)
				else: O.chal("karnay", 0.6), 150)
			b.disabled = n < 20 or H.s.oltin < n * H.YUR_NARX
			q.add_child(b)
	v.add_child(Ui.matn("Yurish xarajati: har ikki otliqqa bir oltin. Manzilga ikki kunda yetadi, keyin qamal boshlanadi.", 800, 19))

func _xat(m: String) -> void:
	var o := Ui.oyna(ui, "Saroy")
	o[1].add_child(Ui.matn(m, 560))
	o[1].add_child(Ui.tugma("Tushunarli", func(): o[0].queue_free(), 560))

func _elchilar() -> void:
	if H.s.elchi.is_empty(): return _xat("Hozir elchi yo'q. Shahar olsangiz yoki qo'shnilar urush boshlasa, o'zlari kelishadi.")
	var e: Dictionary = H.s.elchi[0]
	var d: Dictionary = H.Olam.J.davlat[e.davlat]
	var o := Ui.oyna(ui, "%s elchisi" % d.nom)
	var g: Array = H.elchi_matn(e)
	o[1].add_child(Ui.matn("%s nomidan: %s\n\nQo'shini: %d     Munosabat: %d     Javobni yana %d kun kutadi" % [d.hukmdor, g[0], H.davlat_kuchi(e.davlat), H.munosabat(e.davlat), int(e.kun) + H.ELCHI_KUN - H.s.kun], 720))
	for r: bool in [true, false]: o[1].add_child(Ui.tugma(g[1] if r else g[2], func():
		var x: String = H.elchi_javob(e, r)
		o[0].queue_free()
		_yangila()
		_xat(x), 720))
	o[1].add_child(Ui.tugma("Keyinroq", func(): o[0].queue_free(), 720))
