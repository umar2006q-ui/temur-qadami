extends Node3D
# Jang: tepadan reja -> Temurning orqasidan jang. Natija oldindan yozilmagan, hammasi hisoblanadi.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Hud = preload("res://kod/hud.gd")
const Dunyo = preload("res://kod/dunyo.gd")
const TEZ := {"otliq": 8.5, "kamonchi": 8.0}
const ZARBA := {"otliq": 24.0, "kamonchi": 11.0}
const KATAK := 8.0

class Askar:
	var p: Vector2
	var v := Vector2.ZERO
	var d := Vector2.ZERO # istalgan tezlik
	var yon := 0.0
	var faza := randf()
	var zarba := 0.0
	var olim := -1.0 # manfiy = tirik
	var jon := 60.0
	var toliq := 60.0
	var kut := randf()
	var g: Guruh
	var nish: Askar
	var rang := randf_range(0.72, 1.15)
	var olcham := randf_range(0.96, 1.05)
	var sarkarda := false

class Guruh:
	var tomon := 0 # 0 biz, 1 dushman
	var rang := 0
	var tur := "otliq"
	var nom := ""
	var a: Array[Askar] = []
	var yol := PackedVector2Array()
	var hol := "kut" # kut yol hujum chekin ergash qoch betaraf yoq
	var ruh := 80.0
	var bosh := 1
	var tirik := 0
	var mar := Vector2.ZERO
	var langar := Vector2.ZERO
	var qara := Vector2(0, -1)
	var tartib := 1.0 # saf jipsligi: himoyani oshiradi, quvganda buziladi
	var nish: Guruh
	var vaqt := 0.0
	var husayn := false
	var bayroq: Node3D
	var tasma: MeshInstance3D

var param := {}
var joy: Dictionary
var guruh: Array[Guruh] = []
var hamma: Array[Askar] = []
var yer: Node3D
var jch: Node3D
var kam: Camera3D
var hud: Control
var ui: Control
var bosqich := "reja" # reja, jang, tamom
var panjara := {}
var kadr := 0
var vaqt := 0.0
var oqlar: Array = [] # [bosh, oxir, t, davom, zarar, tomon, temurniki]
var oq_mm: MultiMesh
var chang: Array[CPUParticles3D] = []
var chang_i := 0
var dushman_jami := 0
var biz_jami := 0
# Temur
var tp := Vector2(0, 64)
var tv := Vector2.ZERO
var tyon := 0.0
var tfaza := 0.0
var tjon := 100.0
var tzarba := 0.0
var tzarba_kut := 0.0
var tkamon_kut := 0.0
var toq := 24
var tolim := -1.0
var nishon: Askar # qilich nishoni: Temur unga o'zi buriladi
var turgan := false # zarba berilganmi
var qalqon := false
var kyon := 0.0
var ksurish := Vector2.ZERO
var ktitra := 0.0
var kqiya := 0.0 # kamera yuqori-pastga
var kqol := 0.0 # qo'lda burilgandan keyin kutish
var mol: Askar # kamon nishoni
var tuyoq := 0.0
var joylash := false
var tanlangan: Guruh
var chizma := PackedVector2Array()
var momaq := 6.0

func _ready() -> void:
	H.Olam.yukla()
	joy = H.joy(param.joy)
	seed(hash([param.joy, H.s.kun, H.jami()]))
	yer = Yer.new()
	add_child(yer)
	var urug := absi(hash([param.joy, H.s.yengilgan.get(param.joy, 0)])) % 100000
	var g := RandomNumberGenerator.new()
	g.seed = urug
	if param.joy == "ilyos":
		yer.botqoqlar = [Vector4(-6, 2, 40, 17), Vector4(66, -8, 24, 13), Vector4(-78, 12, 18, 12)]
		yer.tepalar = [Vector4(-46, 40, 26, 8.0), Vector4(52, 42, 20, 5.0)]
	else:
		yer.botqoqlar = [Vector4(g.randf_range(-45, 45), g.randf_range(-8, 14), g.randf_range(16, 28), g.randf_range(9, 14))]
		yer.tepalar = [Vector4(g.randf_range(-60, 60), g.randf_range(25, 48), 24, 7.0), Vector4(g.randf_range(-60, 60), g.randf_range(-50, -20), 24, 6.0)]
	yer.qur(urug, joy.ob)
	var sh: String = "balx" if param.joy == "husayn" else param.joy
	if sh != "toda" and not sh in ["qaroqchi", "soliqchi", "ilyos"]: # qamal: maydon ortida shaharning o'zi
		var tur: String = H.Olam.J.joy[sh].tur
		var n := Dunyo.shahar_yasa(tur)
		n.position = Vector3(0, yer.bal(0, -128) - 0.4, -178 if tur != "qala" else -164)
		add_child(n)
	_qoshinlar()
	jch = Jangchilar.new()
	add_child(jch)
	for x: Array in [["otliq", 0], ["kamonchi", 0], ["otliq", 1], ["kamonchi", 1], ["otliq", 2]]:
		var n := 0
		for q in guruh:
			if q.tur == x[0] and q.rang == x[1]: n += q.a.size()
		if n: jch.qosh(x[0], x[1], n, yer.namlik)
	jch.qosh("temur", 0, 1, yer.namlik)
	kam = Camera3D.new()
	kam.far = 820.0
	kam.near = 0.2
	add_child(kam)
	_oq_tayyorla()
	_chang_tayyorla()
	ui = Ui.ildiz(self)
	_reja_ui()
	_reja_kamera()
	O.fonlar({"yomgir": 0.55 if joy.ob == "yomgir" else 0.0, "nogora": 0.35})

# ---------- Qo'shinlar ----------
func _guruh(tomon: int, tur: String, n: int, nom: String, x: float, z: float, rang := -1) -> Guruh:
	var q := Guruh.new()
	q.tomon = tomon
	q.tur = tur
	q.nom = nom
	q.rang = tomon if rang < 0 else rang
	q.bosh = n
	q.tirik = n
	q.langar = Vector2(x, z)
	q.mar = q.langar
	q.qara = Vector2(0, -1 if tomon == 0 else 1)
	for i in n:
		var a := Askar.new()
		a.g = q
		a.p = q.langar + _orin(q, i, n)
		a.yon = atan2(-q.qara.x, -q.qara.y)
		q.a.append(a)
		hamma.append(a)
	_bayroq(q)
	guruh.append(q)
	return q

func _qoshinlar() -> void:
	var n: int = H.s.otliq
	if n >= 9:
		var y := int(n / 3.0)
		_guruh(0, "otliq", y, "Chap qanot", -34, 58)
		_guruh(0, "otliq", n - 2 * y, "Markaz", 0, 54)
		_guruh(0, "otliq", y, "O'ng qanot", 34, 58)
	elif n >= 4:
		_guruh(0, "otliq", n - int(n / 2.0), "Chap qanot", -14, 56)
		_guruh(0, "otliq", int(n / 2.0), "O'ng qanot", 14, 56)
	elif n > 0: _guruh(0, "otliq", n, "Otliqlar", 0, 56)
	if H.s.kamonchi > 0: _guruh(0, "kamonchi", H.s.kamonchi, "Kamonchilar", 0, 72)
	for q in guruh: q.ruh = clampf(62.0 + H.s.obro * 0.4, 60.0, 100.0)
	biz_jami = H.jami()
	if H.s.ittifoq and H.husayn_tirik() and param.joy != "husayn":
		var h := _guruh(0, "otliq", clampi(int(H.jami() * 0.6), 6, 45), "Husayn", 74, 66, 2)
		h.husayn = true
		h.hol = "betaraf"
	var d: int = H.soni(param.joy)
	if param.get("kutdi", false): d = int(d * 1.2)
	dushman_jami = d
	var km := int(d * 0.22)
	var ot := d - km
	var b: Array[Guruh] = []
	if ot >= 12:
		var y := int(ot * 0.28)
		b = [_guruh(1, "otliq", ot - 2 * y, "Dushman markazi", 0, -58), _guruh(1, "otliq", y, "Dushman chap qanoti", 38, -62), _guruh(1, "otliq", y, "Dushman o'ng qanoti", -38, -62)]
	else: b = [_guruh(1, "otliq", ot, "Dushman", 0, -56)]
	if km: b.append(_guruh(1, "kamonchi", km, "Dushman kamonchilari", 0, -76))
	for q in b: q.ruh = 88.0 if joy.aql else 62.0
	var s := b[0].a[0]
	s.sarkarda = true
	s.jon = 260.0
	s.toliq = 260.0
	s.olcham = 1.14
	s.rang = 1.25

func _orin(q: Guruh, i: int, n: int) -> Vector2:
	var ust := maxi(3, ceili(sqrt(n * 3.2)))
	var qat := int(i / float(ust))
	var bu := mini(ust, n - qat * ust)
	var yon := Vector2(-q.qara.y, q.qara.x)
	return yon * ((i % ust) - (bu - 1) / 2.0) * 2.7 - q.qara * qat * 3.7

func _bayroq(q: Guruh) -> void:
	q.bayroq = Node3D.new()
	var t := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.035
	c.bottom_radius = 0.05
	c.height = 5.0
	c.radial_segments = 6
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.12, 0.06)
	c.material = m
	t.mesh = c
	t.position.y = 2.5
	q.bayroq.add_child(t)
	var b := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.orientation = PlaneMesh.FACE_Z
	pl.size = Vector2(1.7, 1.0)
	pl.center_offset = Vector3(0.87, 4.4, 0)
	pl.subdivide_width = 8
	b.mesh = pl
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://shader/bayroq.gdshader")
	sm.set_shader_parameter("rang", Jangchilar.RANG[q.rang] * 1.3)
	b.material_override = sm
	q.bayroq.add_child(b)
	add_child(q.bayroq)

# ---------- Reja bosqichi ----------
func _reja_kamera() -> void:
	kam.fov = 56.0
	yer.muhit.fog_enabled = false
	if yer.yomgir: yer.yomgir.hide()
	kam.position = Vector3(0, 138, 90)
	kam.look_at(Vector3(0, 0, 10))

func _reja_ui() -> void:
	var bl := Control.new()
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl.draw.connect(func(): _belgilar(bl))
	ui.add_child(bl)
	get_tree().process_frame.connect(bl.queue_redraw)
	var s := Ui.yozuv(joy.nom, 32, Ui.OLTIN, true)
	s.position = Vector2(28, 14)
	ui.add_child(s)
	var i := Ui.yozuv("Guruhdan barmoq bilan yo'l chizing. Yo'l chizilmagan guruh joyida turib himoyalanadi.", 21)
	i.position = Vector2(28, 58)
	i.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.add_child(i)
	i.size = Vector2(440, 60)
	var kuch := Ui.yozuv("Siz: %d     Dushman: %d" % [H.jami(), dushman_jami], 24)
	kuch.position = Vector2(28, 148)
	ui.add_child(kuch)
	var q := Ui.qator()
	q.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 20)
	q.grow_horizontal = Control.GROW_DIRECTION_BOTH
	q.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ui.add_child(q)
	var j := Ui.tugma("Joylash", func(): pass, 170)
	j.pressed.connect(func():
		joylash = not joylash
		j.text = "Yo'l chizish" if joylash else "Joylash"
		i.text = "Guruhni barmoq bilan ushlab, kerakli joyga suring." if joylash else "Guruhdan barmoq bilan yo'l chizing. Yo'l chizilmagan guruh joyida turib himoyalanadi.")
	q.add_child(j)
	q.add_child(Ui.tugma("Tozalash", func():
		for g in guruh:
			g.yol.clear()
			_tasma(g), 170))
	q.add_child(Ui.tugma("Ortga", orqaga, 130))
	var b := Ui.tugma("JANGNI BOSHLASH", boshla, 300)
	b.add_theme_stylebox_override("normal", Ui.quti(Color(0.48, 0.09, 0.06, 0.95)))
	q.add_child(b)

func orqaga() -> void:
	if bosqich == "reja": H.asosiy.och("xarita")
	elif bosqich == "jang": _chekinish_oynasi()

func _yer_nuqta(e: Vector2) -> Vector2:
	var a := kam.project_ray_origin(e)
	var d := kam.project_ray_normal(e)
	var p := a + d * (-a.y / minf(d.y, -0.01))
	return Vector2(clampf(p.x, -108, 108), clampf(p.z, -100, 100))

func _unhandled_input(e: InputEvent) -> void:
	if bosqich != "reja": return
	if e is InputEventScreenTouch and e.index == 0:
		if e.pressed:
			var p := _yer_nuqta(e.position)
			tanlangan = null
			var eng := 16.0
			for g in guruh:
				if g.tomon == 0 and not g.husayn and g.langar.distance_to(p) < eng:
					eng = g.langar.distance_to(p)
					tanlangan = g
			if tanlangan and not joylash: tanlangan.yol = PackedVector2Array([tanlangan.langar])
		else: tanlangan = null
	elif e is InputEventScreenDrag and e.index == 0 and tanlangan:
		var p := _yer_nuqta(e.position)
		if joylash:
			tanlangan.langar = Vector2(p.x, clampf(p.y, 26, 90))
			tanlangan.yol.clear()
			for i in tanlangan.a.size(): tanlangan.a[i].p = tanlangan.langar + _orin(tanlangan, i, tanlangan.a.size())
			tanlangan.mar = tanlangan.langar
		elif tanlangan.yol[-1].distance_to(p) > 4.0 and tanlangan.yol.size() < 90: tanlangan.yol.append(p)
		_tasma(tanlangan)

func _tasma(g: Guruh) -> void: # yerda yonib turuvchi yo'l va o'q uchi
	if g.tasma: g.tasma.queue_free()
	g.tasma = null
	if g.yol.size() < 2: return
	var m := ImmediateMesh.new()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := g.yol.size()
	for i in n:
		var d := (g.yol[mini(i + 1, n - 1)] - g.yol[maxi(i - 1, 0)]).normalized()
		var y := Vector2(-d.y, d.x) * 1.1
		for q: Vector2 in [g.yol[i] - y, g.yol[i] + y]: m.surface_add_vertex(Vector3(q.x, yer.bal(q.x, q.y) + 0.6, q.y))
	m.surface_end()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var u := g.yol[-1]
	var d := (u - g.yol[maxi(0, n - 3)]).normalized()
	for q: Vector2 in [u + d * 5.0, u + Vector2(d.y, -d.x) * 3.2, u + Vector2(-d.y, d.x) * 3.2]: m.surface_add_vertex(Vector3(q.x, yer.bal(q.x, q.y) + 0.7, q.y))
	m.surface_end()
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.no_depth_test = true
	mt.disable_fog = true
	mt.albedo_color = Color(0.35, 0.72, 1.0, 0.85) if g.tur == "otliq" else Color(1.0, 0.8, 0.35, 0.85)
	g.tasma = MeshInstance3D.new()
	g.tasma.mesh = m
	g.tasma.material_override = mt
	add_child(g.tasma)

func boshla() -> void:
	bosqich = "jang"
	yer.muhit.fog_enabled = true
	if yer.yomgir: yer.yomgir.show()
	for c in ui.get_children(): c.queue_free()
	for g in guruh:
		if g.tasma: g.tasma.queue_free()
		g.tasma = null
		if g.tomon == 0 and g.yol.size() > 1: g.hol = "yol"
	_dushman_rejasi()
	var m: Guruh
	for g in guruh:
		if g.tomon == 0 and not g.husayn and (not m or g.tirik > m.tirik): m = g
	tp = m.langar + Vector2(0, -7)
	hud = Hud.new()
	hud.j = self
	ui.add_child(hud)
	O.chal("karnay", 0.9)
	O.fonlar({"yomgir": 0.5 if joy.ob == "yomgir" else 0.0, "nogora": 0.75, "olomon": 0.25})

func _belgilar(c: Control) -> void: # rejada guruhlar ustidagi nom va son
	for g in guruh:
		var e: Vector2 = c.get_global_transform_with_canvas().affine_inverse() * kam.unproject_position(Vector3(g.langar.x, 5, g.langar.y - 4))
		var m := "%s: %d" % [g.nom, g.a.size()] if g.tomon == 0 else ("Kamonchi %d" if g.tur == "kamonchi" else "%d") % g.a.size()
		var w := Ui.MATN.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 20
		var r := Rect2(e.x - w / 2, e.y - 34, w, 28)
		c.draw_rect(r, Color(Jangchilar.RANG[g.rang], 0.92))
		c.draw_rect(r, Color.WHITE if g == tanlangan else Ui.OLTIN, false, 2.0)
		c.draw_string(Ui.MATN, r.position + Vector2(10, 21), m, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Ui.QOGOZ)

# ---------- Dushman sarkardasining aqli ----------
func _yol_top(a: Vector2, b: Vector2) -> PackedVector2Array:
	var eng := PackedVector2Array([b])
	var narx: float = a.distance_to(b) * (1.0 + 4.0 * yer.loy_yol(a, b))
	var y := (b - a).orthogonal().normalized()
	for s: float in [-30.0, 30.0, -55.0, 55.0]:
		var o := (a + b) / 2.0 + y * s
		o = o.clamp(Vector2(-100, -95), Vector2(100, 95))
		var q: float = a.distance_to(o) * (1.0 + 4.0 * yer.loy_yol(a, o)) + o.distance_to(b) * (1.0 + 4.0 * yer.loy_yol(o, b))
		if q < narx:
			narx = q
			eng = PackedVector2Array([o, b])
	return eng

func _yubor(g: Guruh, b: Vector2) -> void:
	g.yol = _yol_top(g.mar, b) if joy.aql else PackedVector2Array([b])
	g.langar = g.mar
	g.vaqt = 0.0
	g.hol = "yol"

func _dushman_rejasi() -> void:
	var biz: Array[Guruh] = []
	for g in guruh:
		if g.tomon == 0: biz.append(g)
	var zaif := biz[0]
	for g in biz:
		if g.tirik * (0.6 if g.tur == "kamonchi" else 1.0) < zaif.tirik * (0.6 if zaif.tur == "kamonchi" else 1.0): zaif = g
	var kutadi: bool = joy.aql and dushman_jami < H.jami() # kuchsiz bo'lsa, himoyada kutadi
	var k := 0
	for g in guruh:
		if g.tomon == 0: continue
		if g.tur == "kamonchi": _yubor(g, Vector2(g.langar.x, -26 if not kutadi else -70))
		elif kutadi: g.hol = "kut"
		elif k == 0: _yubor(g, biz[0].langar if biz.size() < 2 else biz[1].langar)
		else: _yubor(g, zaif.langar + Vector2(14.0 * signf(g.langar.x), 6.0)) # qanotlar eng zaif guruhni qidiradi
		if g.tur == "otliq": k += 1

func _dushman_oyla() -> void:
	for g in guruh:
		if g.tomon == 0 or g.hol != "kut": continue
		var yaq := _yaqin_guruh(g)
		if g.tur == "kamonchi": # o'q yetmasa, otish masofasigacha yaqinlashadi
			if yaq and yaq.mar.distance_to(g.mar) > 32.0 and g.vaqt > 6.0: _yubor(g, yaq.mar.move_toward(g.mar, 25.0))
			continue
		# o'q yeyotgan yoki yaqinida himoyasiz guruh ko'rgan guruh hujumga o'tadi
		if yaq and (g.tirik < g.bosh * 0.9 or vaqt > 45.0 or yaq.mar.distance_to(g.mar) < 42.0): _yubor(g, yaq.mar)

# ---------- Simulyatsiya ----------
func _yaqin_guruh(g: Guruh) -> Guruh:
	var r: Guruh
	var eng := 1e9
	for q in guruh:
		if q.tomon == g.tomon or q.tirik == 0 or q.hol == "qoch" or q.hol == "betaraf": continue
		var d := q.mar.distance_squared_to(g.mar)
		if d < eng:
			eng = d
			r = q
	return r

func _buyruq(hol: String) -> void:
	O.chal("karnay", 0.6, 1.25 if hol == "hujum" else 0.9)
	for g in guruh:
		if g.tomon == 0 and not g.husayn and g.hol != "qoch" and g.tirik > 0:
			g.hol = hol
			g.vaqt = 0.0

func _guruhlar(dt: float) -> void:
	for g in guruh:
		if g.hol == "yoq": continue
		var c := Vector2.ZERO
		var n := 0
		for a in g.a:
			if a.olim < 0.0:
				c += a.p
				n += 1
		g.tirik = n
		if n == 0:
			g.hol = "yoq"
			g.bayroq.hide()
			continue
		g.mar = c / n
		g.vaqt += dt
		g.nish = _yaqin_guruh(g)
		var uz: float = g.nish.mar.distance_to(g.mar) if g.nish else 999.0
		g.tartib = clampf(g.tartib + dt * (-0.09 if g.hol == "hujum" else 0.12), 0.0, 1.0)
		# Temur yaqinda bo'lsa ruh ko'tariladi
		if g.tomon == 0 and tolim < 0.0 and g.mar.distance_to(tp) < 26.0: g.ruh = minf(100.0, g.ruh + 3.0 * dt)
		if g.ruh < 24.0 and g.hol != "qoch" and g.hol != "betaraf":
			g.hol = "qoch"
			hud.xabar(("%s qochyapti!" % g.nom), g.tomon == 1)
		match g.hol:
			"betaraf": # Husayn: sodiqligi yuqori bo'lsa darrov, past bo'lsa faqat siz yutayotganda keladi
				var bk := 0.0
				var dk := 0.0
				for q in guruh:
					if q.husayn: continue
					if q.tomon == 0: bk += q.tirik / float(maxi(1, biz_jami))
					elif q.hol != "qoch": dk += q.tirik / float(dushman_jami)
				if vaqt > 8.0 and (H.s.husayn >= 60 or (vaqt > 20.0 and bk > dk + 0.08)):
					g.hol = "hujum"
					hud.xabar("Husayn jangga kirdi!", true)
			"kut":
				g.langar = g.langar if g.vaqt > 0.0 else g.mar
				if g.nish: g.qara = g.qara.slerp((g.nish.mar - g.mar).normalized(), 0.06).normalized()
				if g.tur == "otliq" and uz < 24.0: g.hol = "hujum"
			"yol":
				if g.yol.is_empty(): g.hol = "kut"
				else:
					var m := g.yol[0] - g.langar
					if m.length() < 3.0: g.yol.remove_at(0)
					elif g.langar.distance_to(g.mar) < 9.0: # langar orqada qolganlarni kutadi
						g.qara = m.normalized()
						g.langar += g.qara * TEZ[g.tur] * 0.92 * dt * (1.0 - 0.6 * yer.loy(g.mar.x, g.mar.y))
				if g.tur == "otliq" and uz < 22.0: g.hol = "hujum"
			"hujum":
				if not g.nish: g.hol = "kut"
				g.langar = g.mar
			"chekin":
				var orqa := Vector2(clampf(g.mar.x, -70, 70), 78)
				g.langar = g.langar.move_toward(orqa, 9.5 * dt) if g.langar.distance_to(g.mar) < 14.0 else g.mar
				g.qara = Vector2(0, 1)
				if g.vaqt > 9.0:
					g.hol = "kut"
					g.qara = Vector2(0, -1)
			"ergash":
				var f := Vector2(-sin(tyon), -cos(tyon))
				g.qara = f
				var tr := guruh.find(g)
				g.langar = tp - f * (9.0 + 8.0 * int(tr / 2.0)) + f.orthogonal() * (11.0 if tr % 2 else -11.0)
				if tolim >= 0.0: g.hol = "hujum"

func _panjara() -> void:
	panjara.clear()
	for a in hamma:
		if a.olim >= 0.0: continue
		var k := Vector2i(floori(a.p.x / KATAK), floori(a.p.y / KATAK))
		if panjara.has(k): panjara[k].append(a)
		else: panjara[k] = [a]

func _oyla(a: Askar, i: int) -> void:
	var g := a.g
	var tez: float = TEZ[g.tur] * (1.0 - 0.62 * yer.loy(a.p.x, a.p.y)) * (0.93 if yer.namlik > 0.5 else 1.0)
	var ist := Vector2.ZERO
	var turt := Vector2.ZERO
	a.nish = null
	var eng := 200.0
	var kx := floori(a.p.x / KATAK)
	var ky := floori(a.p.y / KATAK)
	for x in range(kx - 1, kx + 2):
		for y in range(ky - 1, ky + 2):
			var l = panjara.get(Vector2i(x, y))
			if l == null: continue
			for b: Askar in l:
				if b == a: continue
				var f := a.p - b.p
				var d := f.length_squared()
				if d < 5.5: turt += f / (d + 0.15) * 2.4
				if b.g.tomon != g.tomon and d < eng and b.g.hol != "betaraf":
					eng = d
					a.nish = b
	if g.hol == "qoch":
		ist = Vector2(a.p.x * 0.004, 1.0 if g.tomon == 0 else -1.0).normalized() * tez * 1.05
	elif g.hol == "betaraf": pass
	elif g.tur == "kamonchi" and g.hol != "chekin" and a.nish and eng < 60.0 and g.hol != "ergash":
		ist = (a.p - a.nish.p).normalized() * tez * 0.75 # kamonchi yaqin jangdan qochadi
	elif g.hol == "hujum" and g.tur == "otliq":
		if g.tomon == 1 and tolim < 0.0 and tp.distance_squared_to(a.p) < minf(eng, 90.0):
			var f := tp - a.p
			if f.length() > 2.3: ist = f.normalized() * tez
		elif a.nish:
			var f := a.nish.p - a.p
			if f.length() > 2.1: ist = f.normalized() * tez
		elif g.nish: ist = (g.nish.mar - a.p).normalized() * tez
	else:
		var m := g.langar + _orin(g, i, g.a.size()) - a.p
		if m.length() > 0.8: ist = m.normalized() * minf(tez * (1.25 if m.length() > 6.0 else 1.0), m.length() * 1.6)
	a.d = ist + turt

func _zarar(a: Askar, z: float, dan: Vector2) -> void:
	if a.olim >= 0.0: return
	# orqadan yoki yondan zarba kuchliroq; jips saf kam zarar oladi
	var old := Vector2(-sin(a.yon), -cos(a.yon))
	if old.dot((dan - a.p).normalized()) < -0.2: z *= 1.6
	z *= 1.25 - 0.45 * a.g.tartib
	a.jon -= z
	if a.jon > 0.0: return
	a.olim = 0.0
	a.g.ruh -= 62.0 / a.g.bosh
	if a.p.distance_to(tp) < 40.0: O.chal("zarba", 0.35)
	if a.sarkarda:
		hud.xabar("Dushman sarkardasi yiqildi!", true)
		for g in guruh:
			if g.tomon == 1: g.ruh -= 30.0

func _askarlar(dt: float) -> void:
	var kp := Vector2(kam.position.x, kam.position.z)
	var kf := -Vector2(kam.basis.z.x, kam.basis.z.z).normalized()
	jch.boshla()
	for g in guruh:
		var n := g.a.size()
		var kal := "%s%d" % [g.tur, g.rang]
		for i in n:
			var a := g.a[i]
			var tz := 0.0
			if a.olim >= 0.0:
				a.olim = minf(1.0, a.olim + dt * 1.6)
				a.v = a.v.move_toward(Vector2.ZERO, 14.0 * dt)
			elif bosqich != "reja":
				if (i + kadr) % 6 == 0: _oyla(a, i)
				a.v = a.v.move_toward(a.d, 13.0 * dt)
				a.kut -= dt
				_urush(a, dt)
			a.p += a.v * dt
			tz = a.v.length()
			if tz > 0.7: a.yon = lerp_angle(a.yon, atan2(-a.v.x, -a.v.y), minf(1.0, 6.0 * dt))
			elif a.olim < 0.0 and a.nish: a.yon = lerp_angle(a.yon, atan2(a.p.x - a.nish.p.x, a.p.y - a.nish.p.y), 4.0 * dt)
			a.faza = fmod(a.faza + dt * tz * 0.21, 64.0)
			if a.zarba > 0.0:
				a.zarba += dt * 1.7
				if a.zarba >= 1.0: a.zarba = 0.0
			var f := a.p - kp
			var uz := f.length()
			if bosqich != "reja" and (uz < 3.6 or (uz > 9.0 and f.dot(kf) < 0.0)): continue # kamera orqasida yoki uni to'sib turibdi
			var y: float = yer.bal(a.p.x, a.p.y)
			var qx := 0.0
			var qz := 0.0
			var dr := Jangchilar.daraja(uz)
			if dr < 2:
				qx = yer.bal(a.p.x + 1.0, a.p.y) - y
				qz = yer.bal(a.p.x, a.p.y + 1.0) - y
			jch.chiz(kal, dr, a.p.x, y - 0.12 * yer.loy(a.p.x, a.p.y), a.p.y, a.yon, a.olcham, qx, qz, a.rang, a.faza, minf(1.0, tz / 7.5), a.zarba, maxf(0.0, a.olim))
		g.bayroq.position = Vector3(g.mar.x, yer.bal(g.mar.x, g.mar.y), g.mar.y)
	var ty: float = yer.bal(tp.x, tp.y)
	jch.chiz("temur0", 0, tp.x, ty - 0.12 * yer.loy(tp.x, tp.y), tp.y, tyon, 1.03, yer.bal(tp.x + 1.0, tp.y) - ty, yer.bal(tp.x, tp.y + 1.0) - ty, 1.0, tfaza, minf(1.0, tv.length() / 8.0), tzarba, maxf(0.0, tolim))
	jch.tugat()

func _urush(a: Askar, _dt: float) -> void:
	if a.kut > 0.0: return
	var g := a.g
	if g.hol == "betaraf" or g.hol == "qoch": return
	if g.tur == "kamonchi" and g.nish and g.hol != "chekin":
		var ustun: float = yer.bal(a.p.x, a.p.y) - yer.bal(g.nish.mar.x, g.nish.mar.y)
		var masofa := (48.0 + clampf(ustun, 0.0, 8.0) * 3.5) * (0.72 if yer.namlik > 0.5 else 1.0)
		if g.nish.mar.distance_to(a.p) < masofa and not (a.nish and a.nish.p.distance_to(a.p) < 6.0):
			var b := g.nish.a[randi() % g.nish.a.size()]
			if b.olim >= 0.0: return
			a.kut = randf_range(2.6, 3.6)
			a.zarba = 0.01
			var t := a.p.distance_to(b.p) / 32.0
			_oq(a.p, b.p + b.v * t * 0.8 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (0.6 + t), t, 30.0, g.tomon, false)
			if a.p.distance_to(tp) < 30.0 and randf() < 0.3: O.chal("kamon", 0.25)
			return
	if g.tomon == 1 and tolim < 0.0 and a.p.distance_squared_to(tp) < 7.3:
		a.kut = randf_range(1.1, 1.6)
		a.zarba = 0.01
		_temur_zarar(7.0 if g.tur == "otliq" else 4.0, a.p)
	elif a.nish and a.nish.olim < 0.0 and a.p.distance_squared_to(a.nish.p) < 7.0:
		a.kut = randf_range(1.1, 1.6)
		a.zarba = 0.01
		_zarar(a.nish, ZARBA[g.tur] * (0.75 + a.v.length() * 0.11), a.p) # tez kelgan otliq kuchliroq uradi
		if a.p.distance_to(tp) < 22.0 and randf() < 0.4: O.chal("qilich", 0.22, randf_range(0.8, 1.2))

# ---------- O'qlar ----------
func _oq_tayyorla() -> void:
	var b := BoxMesh.new()
	b.size = Vector3(0.035, 0.035, 0.95)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.28, 0.2, 0.11)
	b.material = m
	oq_mm = MultiMesh.new()
	oq_mm.transform_format = MultiMesh.TRANSFORM_3D
	oq_mm.mesh = b
	oq_mm.instance_count = 160
	oq_mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = oq_mm
	mi.custom_aabb = AABB(Vector3(-160, -20, -160), Vector3(320, 90, 320))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _oq(a: Vector2, b: Vector2, t: float, z: float, tomon: int, temur: bool) -> void:
	if oqlar.size() < 160: oqlar.append([a, b, 0.0, maxf(0.12, t), z, tomon, temur])

func _oqlar(dt: float) -> void:
	var i := oqlar.size() - 1
	while i >= 0:
		var o: Array = oqlar[i]
		o[2] += dt
		if o[2] >= o[3]:
			oqlar.remove_at(i)
			_tegdi(o)
		i -= 1
	for k in oqlar.size():
		var o: Array = oqlar[k]
		var p := _oq_joy(o, o[2] / o[3])
		var q := _oq_joy(o, minf(1.0, o[2] / o[3] + 0.03))
		oq_mm.set_instance_transform(k, Transform3D(Basis.looking_at((q - p).normalized() if q.distance_to(p) > 0.001 else Vector3.FORWARD, Vector3.RIGHT), p))
	oq_mm.visible_instance_count = oqlar.size()

func _oq_joy(o: Array, t: float) -> Vector3:
	var p: Vector2 = o[0].lerp(o[1], t)
	return Vector3(p.x, lerpf(yer.bal(o[0].x, o[0].y) + 2.1, yer.bal(o[1].x, o[1].y) + 1.4, t) + 4.0 * t * (1.0 - t) * o[3] * (1.2 if o[6] else 3.4), p.y)

func _tegdi(o: Array) -> void:
	var b: Vector2 = o[1]
	if o[5] == 1 and tolim < 0.0 and tp.distance_to(b) < 1.4: return _temur_zarar(9.0, o[0])
	var eng: Askar
	var d := 1.9 if o[6] else 1.5
	for x in range(floori(b.x / KATAK) - 1, floori(b.x / KATAK) + 2):
		for y in range(floori(b.y / KATAK) - 1, floori(b.y / KATAK) + 2):
			for a: Askar in panjara.get(Vector2i(x, y), []):
				if a.g.tomon != o[5] and a.olim < 0.0 and a.p.distance_to(b) < d:
					d = a.p.distance_to(b)
					eng = a
	if eng: _zarar(eng, o[4], o[0])

# ---------- Temur ----------
func _temur_zarar(z: float, dan: Vector2) -> void:
	if tolim >= 0.0 or bosqich != "jang": return
	var old := Vector2(-sin(tyon), -cos(tyon))
	if qalqon and old.dot((dan - tp).normalized()) > -0.3:
		O.chal("qilich", 0.5, 0.7)
		z *= 0.2
	else: O.chal("zarba", 0.8)
	tjon -= z
	ktitra = minf(1.0, ktitra + z * 0.05)
	if H.s.titra and OS.has_feature("mobile"): Input.vibrate_handheld(40)
	if tjon <= 0.0:
		tjon = 0.0
		tolim = 0.0
		hud.xabar("Yaralanib otdan yiqildingiz! Qo'shin sarosimada", false)
		for g in guruh:
			if g.tomon == 0: g.ruh -= 32.0

func zarba_ber() -> void:
	if tzarba_kut > 0.0 or tolim >= 0.0: return
	tzarba = 0.01
	tzarba_kut = 0.55
	nishon = _eng_yaqin(9.0)
	turgan = false
	O.chal("siltash", 0.6)

func kamon_ot() -> void:
	if tkamon_kut > 0.0 or tolim >= 0.0 or toq <= 0: return
	toq -= 1
	tkamon_kut = 0.9
	O.chal("kamon", 0.8)
	var f := Vector2(-sin(tyon), -cos(tyon))
	if mol:
		var t := tp.distance_to(mol.p) / 48.0
		_oq(tp, mol.p + mol.v * t, t, 55.0, 0, true)
	else: _oq(tp, tp + f * 38.0, 0.8, 55.0, 0, true)

func _eng_yaqin(masofa: float) -> Askar:
	var r: Askar
	for a in hamma:
		if a.g.tomon == 1 and a.olim < 0.0 and a.p.distance_to(tp) < masofa:
			masofa = a.p.distance_to(tp)
			r = a
	return r

func _temur(dt: float) -> void:
	tzarba_kut -= dt
	tkamon_kut -= dt
	if tzarba > 0.0:
		tzarba += dt * 1.75
		if tzarba >= 0.5 and not turgan:
			turgan = true
			var f := Vector2(-sin(tyon), -cos(tyon))
			var n := 0
			for a in hamma:
				if a.g.tomon == 1 and a.olim < 0.0 and n < 3:
					var m := a.p - tp
					if m.length() < 4.5 and f.dot(m.normalized()) > -0.25:
						n += 1
						_zarar(a, 42.0 + tv.length() * 3.0, tp)
						_sochil(a.p)
			if n:
				O.chal("qilich", 0.8)
				ktitra = 0.25
		if tzarba >= 1.0: tzarba = 0.0
	if tolim >= 0.0:
		tolim = minf(1.0, tolim + dt * 1.4)
		tv = tv.move_toward(Vector2.ZERO, 12.0 * dt)
	else:
		var j: Vector2 = hud.joy
		var ist := Vector2.ZERO
		if j.length() > 0.12:
			ist = j.rotated(-kyon) * 11.5 * (1.0 - 0.6 * yer.loy(tp.x, tp.y)) * (0.6 if qalqon else 1.0)
		tv = tv.move_toward(ist, (15.0 if ist.length() > tv.length() else 24.0) * dt)
		if nishon and (tzarba <= 0.0 or nishon.olim >= 0.0): nishon = null
		if nishon:
			var m := nishon.p - tp
			tyon = lerp_angle(tyon, atan2(-m.x, -m.y), minf(1.0, 9.0 * dt))
			if m.length() > 3.0: tv = tv.move_toward(m.normalized() * 9.0, 34.0 * dt) # nishonga otiladi
		elif tv.length() > 0.5: tyon = lerp_angle(tyon, atan2(-tv.x, -tv.y), minf(1.0, 7.5 * dt))
		for a in hamma: # otlar bir-birining ichidan o'tmasin
			if a.olim < 0.0 and absf(a.p.x - tp.x) < 1.7 and absf(a.p.y - tp.y) < 1.7:
				var m := tp - a.p
				tp += m.normalized() * (1.7 - minf(1.7, m.length())) * minf(1.0, 5.0 * dt)
	tp = (tp + tv * dt).clamp(Vector2(-110, -100), Vector2(110, 100))
	tfaza = fmod(tfaza + dt * tv.length() * 0.21, 64.0)
	tuyoq += dt * tv.length() * 0.21 * 2.0
	if tuyoq > 1.0:
		tuyoq -= 1.0
		O.chal("tuyoq", 0.45)
		if tv.length() > 4.0: _sochil(tp - tv.normalized() * 0.8, true)
	# kamon nishoni: oldindagi eng yaqin dushman
	if kadr % 8 == 0:
		mol = null
		var eng := 46.0
		var f := Vector2(-sin(kyon), -cos(kyon))
		for a in hamma:
			if a.g.tomon == 1 and a.olim < 0.0:
				var m := a.p - tp
				var d := m.length() * (0.8 if a.sarkarda else 1.0)
				if d < eng and f.dot(m.normalized()) > 0.6:
					eng = d
					mol = a

func _chang_tayyorla() -> void:
	var rm := Gradient.new() # paydo bo'lib, erib ketadi
	rm.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
	var dog := GradientTexture2D.new()
	dog.fill = GradientTexture2D.FILL_RADIAL
	dog.fill_from = Vector2(0.5, 0.5)
	dog.fill_to = Vector2(1.0, 0.5)
	dog.width = 64
	dog.height = 64
	dog.gradient = Gradient.new()
	dog.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	for i in 8:
		var c := CPUParticles3D.new()
		c.one_shot = true
		c.emitting = false
		c.explosiveness = 0.95
		c.amount = 8
		c.lifetime = 0.8
		c.direction = Vector3.UP
		c.spread = 60.0
		c.initial_velocity_min = 0.6
		c.initial_velocity_max = 2.6
		c.gravity = Vector3(0, -1.2, 0)
		c.scale_amount_min = 0.6
		c.scale_amount_max = 1.5
		c.color_ramp = rm
		var s := QuadMesh.new()
		s.size = Vector2.ONE * (0.32 if yer.namlik > 0.5 else 0.7)
		var m := StandardMaterial3D.new()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = dog
		m.albedo_color = Color(0.24, 0.2, 0.15, 0.4) if yer.namlik > 0.5 else Color(0.62, 0.54, 0.41, 0.28)
		s.material = m
		c.mesh = s
		add_child(c)
		chang.append(c)

func _sochil(p: Vector2, past := false) -> void:
	var c := chang[chang_i]
	chang_i = (chang_i + 1) % chang.size()
	c.position = Vector3(p.x, yer.bal(p.x, p.y) + (0.15 if past else 1.5), p.y)
	c.restart()

func _kamera(dt: float) -> void:
	var sez: float = 0.004 * H.s.sezgir
	kyon -= ksurish.x * sez
	kqiya = clampf(kqiya + ksurish.y * sez * 0.6, -0.25, 0.55)
	kqol = 1.2 if ksurish.length() > 0.5 else kqol - dt
	if kqol < 0.0:
		kqiya = lerpf(kqiya, 0.0, minf(1.0, 1.5 * dt))
		var eng := _eng_yaqin(14.0)
		if eng and tolim < 0.0: # jang ichida kamera dushmanni ko'rsatib turadi
			kyon = lerp_angle(kyon, atan2(tp.x - eng.p.x, tp.y - eng.p.y), minf(1.0, 1.6 * dt))
		elif tv.length() > 2.0:
			var fr := wrapf(tyon - kyon, -PI, PI)
			# joystik orqaga tortilganda kamera aylanib ketmasin
			if absf(fr) < 2.2: kyon += fr * minf(1.0, 1.8 * dt)
	ksurish = Vector2.ZERO
	var f := Vector2(-sin(kyon), -cos(kyon))
	var k := tp - f * 4.9 * cos(kqiya) + f.orthogonal() * -0.85
	var y: float = maxf(yer.bal(tp.x, tp.y) + 2.95 + 4.5 * sin(kqiya), yer.bal(k.x, k.y) + 0.9)
	var ay := minf(1.0, dt * (2.2 if vaqt < 2.2 else 15.0))
	kam.position = kam.position.lerp(Vector3(k.x, y, k.y), ay)
	kam.fov = lerpf(kam.fov, 58.0 + tv.length() * 0.9, minf(1.0, 3.0 * dt))
	var q := tp + f * 8.0 + f.orthogonal() * -0.5
	var t := Transform3D(Basis(), kam.position).looking_at(Vector3(q.x, yer.bal(tp.x, tp.y) + 1.75 - 3.0 * kqiya, q.y))
	kam.basis = Basis(kam.basis.get_rotation_quaternion().slerp(t.basis.get_rotation_quaternion(), ay))
	ktitra = maxf(0.0, ktitra - dt * 2.5)
	kam.h_offset = randf_range(-1, 1) * ktitra * 0.12
	kam.v_offset = randf_range(-1, 1) * ktitra * 0.12 + sin(tfaza * TAU) * 0.02 * minf(1.0, tv.length() / 8.0)

# ---------- Asosiy sikl ----------
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	kadr += 1
	if bosqich == "reja": return _askarlar(dt)
	vaqt += dt
	if kadr % 5 == 0: _panjara()
	_guruhlar(dt)
	if kadr % 60 == 0: _dushman_oyla()
	_temur(dt)
	_kamera(dt)
	_askarlar(dt)
	_oqlar(dt)
	if joy.ob == "yomgir":
		momaq -= dt
		if momaq < 0.0:
			momaq = randf_range(9.0, 18.0)
			yer.chaqmoq = 1.0
			O.chal("momaqaldiroq", 0.8)
	if bosqich == "jang" and kadr % 20 == 0: _tekshir()

func kuch(tomon: int) -> float:
	var n := 0.0
	var b := 0.0
	for g in guruh:
		if g.tomon == tomon and not g.husayn:
			b += g.bosh
			if g.hol != "qoch": n += g.tirik
	return n / maxf(1.0, b)

func _tekshir() -> void:
	if kuch(1) <= 0.0: tamom(true)
	elif kuch(0) <= 0.0 and (tolim >= 0.0 or vaqt > 3.0): tamom(false)

func _chekinish_oynasi() -> void:
	get_tree().paused = true
	var o := Ui.oyna(ui, "To'xtab turish")
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	var yop := func():
		get_tree().paused = false
		o[0].queue_free()
	o[1].add_child(Ui.matn("Hozir chekinsangiz, bu mag'lubiyat hisoblanadi, lekin tirik askarlaringiz saqlanib qoladi.", 520))
	o[1].add_child(Ui.tugma("Jangni davom ettirish", yop, 520))
	o[1].add_child(Ui.tugma("Chekinish", func():
		yop.call()
		tamom(false), 520))

func tamom(galaba: bool) -> void:
	if bosqich != "jang": return
	bosqich = "tamom"
	qalqon = false
	hud.joy = Vector2.ZERO
	hud.hide()
	O.chal("karnay", 0.9, 1.2 if galaba else 0.7)
	O.fonlar({"yomgir": 0.4 if joy.ob == "yomgir" else 0.0, "kuy": 0.8})
	var n := {"galaba": galaba, "otliq": 0, "kamonchi": 0, "yaralandi": tolim >= 0.0, "dushman": 0}
	for g in guruh:
		if g.tomon == 1: n.dushman += g.tirik
		if g.tomon == 0 and not g.husayn: n[g.tur] += g.tirik if g.hol != "qoch" else int(g.tirik * 0.6)
		if galaba and g.tomon == 1 and g.hol != "yoq": g.hol = "qoch"
	var r: Dictionary = H.yakunla(param.joy, n)
	await get_tree().create_timer(2.2).timeout
	_natija(galaba, n, r)

func _natija(galaba: bool, n: Dictionary, r: Dictionary) -> void:
	var o := Ui.oyna(ui, "G'ALABA" if galaba else "MAG'LUBIYAT")
	var v: VBoxContainer = o[1]
	var t := "Yo'qotish: %d askar\n" % r.yoqotish
	if galaba: t += "O'lja: %d oltin%s\nObro': +%d" % [r.oltin, " (yarmi Husaynga ketdi)" if H.s.ittifoq else "", r.obro] if r.obro >= 0 else "O'lja: %d oltin\nObro': %d (ittifoqchini urish yaxshi ko'rinmadi)" % [r.oltin, r.obro]
	else: t += "Obro': %d\nLekin bu oxiri emas. Kuch yig'ib, qaytib kelasiz." % r.obro
	if r.olindi: t += "\n%s endi sizniki! Har kuni %d oltin boj keladi." % [joy.nom, int(H.Olam.J.joy[param.joy].boj)]
	elif r.qoldi: t += "\nQal'ada yana %d himoyachi qoldi. Yana hujum qilish kerak." % r.qoldi
	if n.yaralandi: t += "\nYaralandingiz: tuzalishga 3 kun ketdi."
	if r.ketdi: t += "\nMaosh yetmadi: %d askar tashlab ketdi." % r.ketdi
	v.add_child(Ui.matn(t, 640, 25))
	var dn: bool = param.get("dunyo", false)
	var ket := func(): H.asosiy.och("dunyo" if dn else "qarorgoh")
	if r.asir > 0:
		v.add_child(Ui.yozuv("%d asir tushdi. Nima qilasiz?" % r.asir, 26, Ui.OLTIN))
		var q := Ui.qator()
		v.add_child(q)
		for x: Array in [["Safimga qo'shaman", "qosh"], ["Qo'yib yuboraman\n(+8 obro')", "qoyib"], ["To'lov olaman\n(+%d oltin)" % (r.asir * 9), "tolov"]]:
			q.add_child(Ui.tugma(x[0], func():
				H.asirlar(x[1], r.asir)
				ket.call(), 215))
	else: v.add_child(Ui.tugma("Yo'lda davom etish" if dn else "Qarorgohga", ket, 640))
