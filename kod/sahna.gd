extends Node3D
# Tarixiy sahna: odamlar yuzma-yuz gaplashadi, kamera har gapda almashadi. param: {k: kod/sahnalar.gd kaliti, voqea: Qissa voqeasi (oxirida tanlov chiqadi), keyin: [ekran, param]}
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Yuz = preload("res://kod/yuz.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Siqiq = preload("res://kod/siqiq.gd")
const Sahnalar = preload("res://kod/sahnalar.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Qissa = preload("res://kod/qissa.gd")
var param := {}
var tayyor := false
var yer: Node3D
var jch: Node3D
var kam: Camera3D
var ui: Control
var yuz: RefCounted
var sh: Dictionary
var odam: Array = [] # {kal, p, yon, xos, nom, ovoz, am}
var lash: Array = [] # orqadagi askarlar
var n := -1 # hozirgi gap
var t := 0.0 # gap boshlanganidan beri
var uzun := 0.0
var yoz: Label
var nomi: Label
var tugadi := false
var olov: OmniLight3D
var yuz_nur: OmniLight3D
var qara := Vector3.ZERO
const TUTASH := {"baqir": "jahl", "jiddiy": "jiddiy"} # ovoz hissi -> yuz hissi

func _ready() -> void:
	H.Olam.yukla()
	sh = Sahnalar.S[param.k]
	yer = Yer.new()
	add_child(yer)
	yer.otsiz = 4.0
	yer.qur(absi(hash(param.k)) % 9999, sh.ob)
	yer.vaqt_qoy(sh.soat)
	yer.muhit.fog_density *= 0.6
	jch = Jangchilar.new()
	add_child(jch)
	for q: Array in sh.odam:
		jch.qosh(q[1].left(-1), int(q[1].right(1)), 2, 0.0)
		odam.append({"nom": q[0], "kal": q[1], "p": Vector2(q[2], q[3]), "yon": 0.0, "ovoz": q[4], "xos": q[5], "am": ["", 0.0, 0.0]})
	odam[0].p = Vector2(0, 0.0)
	yuz = Yuz.new(jch)
	yuz.qoy(odam.map(func(o): return [o.kal, o.xos]))
	_manzara()
	kam = Camera3D.new()
	kam.far = 820.0
	kam.near = 0.1
	add_child(kam)
	kam.make_current()
	yuz_nur = OmniLight3D.new() # kechqurun yuz qorayib ketmasin
	yuz_nur.light_color = Color(1.0, 0.8, 0.6)
	yuz_nur.omni_range = 4.5
	yuz_nur.light_specular = 0.2
	yuz_nur.light_energy = 0.25 + 1.3 * yer.tun
	add_child(yuz_nur)
	kam.position = Vector3(5, yer.bal(5, 7) + 2.4, 7)
	ui = Ui.ildiz(self)
	for i in 2: # kino chizig'i
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		if i == 0: r.offset_bottom = 58
		else: r.offset_top = -118
		ui.add_child(r)
	nomi = Ui.yozuv("", 22, Ui.OLTIN, true)
	yoz = Ui.yozuv("", 28)
	for l: Label in [nomi, yoz]:
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.offset_top = -110 if l == nomi else -80
		l.offset_bottom = -76 if l == nomi else -10
		ui.add_child(l)
	yoz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yoz.offset_left = 60
	yoz.offset_right = -60
	var s := Ui.yozuv(sh.nom, 30, Ui.OLTIN, true)
	s.position = Vector2(54, 74)
	ui.add_child(s)
	create_tween().tween_property(s, "modulate:a", 0.0, 1.2).set_delay(3.2)
	var o := Ui.tugma("O'tkazish", _tugat, 170)
	o.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	o.add_theme_font_size_override("font_size", 19)
	o.custom_minimum_size.y = 42
	o.name = "otkaz"
	ui.add_child(o)
	O.fonlar({"kuy": 0.35})
	tayyor = true
	_keyingi()

func _model(m: PackedScene, p: Vector2, yon: float, rasm := "", b := 1.0) -> void:
	var i := MeshInstance3D.new()
	i.mesh = Yer.mesh_ol(m)
	if rasm:
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = Siqiq.rasm(rasm)
		mt.roughness = 0.95
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		i.material_override = mt
	i.position = Vector3(p.x, yer.bal(p.x, p.y) - 0.15, p.y)
	i.rotation.y = yon
	i.scale = Vector3.ONE * b
	add_child(i)

func _manzara() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = hash(param.k)
	var otov := preload("res://model/otov.glb")
	jch.zirh = sh.joy in ["dasht", "qala"] # jang oldidan zirhda
	match sh.joy:
		"qarorgoh", "bog":
			for i in 6: _model(otov, Vector2(-17 + i * 7.5, -15 - 4.0 * (i % 2)), 0.4 + i, "otov.jpg")
			for i in 4: _model(otov, Vector2(-15 if i < 2 else 15, 3.0 - 9.0 * (i % 2)), 1.2 + i, "otov.jpg")
			if sh.joy == "qarorgoh" or sh.soat > 18.5: olov = Yer.gulxan(self, Vector3(-4.5, yer.bal(-4.5, -0.5), -0.5), 0.8) # suhbatdoshning boshi ortida ko'rinmasin
		"qala":
			var q := preload("res://kod/dunyo.gd").shahar_yasa("shahar")
			q.position = Vector3(0, yer.bal(0, -90) - 0.4, -120)
			add_child(q)
	if sh.joy == "bog": # shohona gilam
		var gl := MeshInstance3D.new()
		var b := PlaneMesh.new()
		b.size = Vector2(5.2, 7.0)
		b.subdivide_width = 12
		b.subdivide_depth = 16
		var qb := b.get_mesh_arrays() # yer notekis: gilam uning ustiga yotadi
		for i in qb[0].size(): qb[0][i].y = yer.bal(qb[0][i].x, qb[0][i].z - 1.0) + 0.05
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, qb)
		gl.mesh = am
		var m := StandardMaterial3D.new()
		m.albedo_texture = Siqiq.rasm("s_gilam.jpg")
		m.roughness = 1.0
		gl.material_override = m
		gl.position.z = -1.0
		add_child(gl)
	jch.qosh("piyoda", 0, 40, 0.0)
	jch.qosh("otliq", 0, 40, 0.0)
	var kop := {"dasht": 60, "qala": 36, "qarorgoh": 22, "bog": 14}
	for i: int in kop[sh.joy]:
		var tom := -1.0 if i % 2 else 1.0
		var p := Vector2(tom * g.randf_range(5.0, 9.0), g.randf_range(-13.0, 3.0)) if sh.joy in ["bog", "qarorgoh"] else Vector2(-22 + (i % 20) * 2.3 + g.randf_range(-0.4, 0.4), -11.0 - int(i / 20.0) * 3.2)
		lash.append([p, "otliq0" if sh.joy == "dasht" and i % 3 else "piyoda0", g.randf(), g.randf_range(0.96, 1.04)])

func _keyingi() -> void:
	n += 1
	t = 0.0
	if n >= sh.gap.size(): return _tugat()
	var g: Array = sh.gap[n]
	var o: Dictionary = odam[g[0]]
	nomi.text = o.nom
	yoz.text = Sahnalar.toza(g[1])
	var bor := ResourceLoader.exists(Sahnalar.ovoz(o.ovoz, g[1]))
	O.gap(o.ovoz, [g[1]])
	yuz.gapir(g[0], yoz.text, TUTASH.get(g[2], g[2]))
	for i in odam.size(): if i != g[0]: yuz.kishi[i].hiss = "jiddiy" if g[2] in ["jahl", "baqir", "gurur"] else ("gam" if g[2] in ["gam", "ogriq"] else "tinch")
	uzun = maxf(1.6, yoz.text.length() * 0.062)
	if bor and H.s.ovoz > 0.03: uzun = load(Sahnalar.ovoz(o.ovoz, g[1])).get_length() + 0.55
	_kadr(true)

func _kadr(birdan: bool) -> void: # kamera: har gapda boshqa burchak, ichida sekin suriladi
	var g: Array = sh.gap[clampi(n, 0, sh.gap.size() - 1)]
	var o: Dictionary = odam[g[0]]
	var b: Dictionary = odam[1 if g[0] == 0 else 0]
	var d: Vector2 = (b.p - o.p).normalized()
	var yon := d.orthogonal()
	var bosh := Vector3(o.p.x, yer.bal(o.p.x, o.p.y) + 1.6, o.p.y)
	var k: float = minf(t / maxf(uzun, 1.0), 1.0)
	var p: Vector2
	var y := 0.0
	var fov := 30.0
	var nish := bosh
	match g[3]:
		"keng":
			var m: Vector2 = (o.p + b.p) / 2.0
			p = m + yon * (6.2 - 1.6 * k) + d * 2.0
			y = 1.2 - 0.7 * k
			fov = 42.0
			nish = Vector3(m.x, bosh.y - 0.35, m.y)
		"yon":
			var m: Vector2 = (o.p + b.p) / 2.0
			p = m + yon * 3.4 + d * (0.6 - 0.5 * k)
			y = 0.1
			fov = 40.0
			nish = Vector3(m.x, bosh.y - 0.25, m.y)
		"past": # pastdan yuqoriga: ulug'vor
			p = o.p + d * (1.25 - 0.12 * k) + yon * 0.55
			y = -0.35
			fov = 36.0
		_:
			p = o.p + d * (1.35 - 0.2 * k) + yon * -0.6
			y = 0.05
			fov = 27.0
	kam.position = Vector3(p.x, maxf(bosh.y + y, yer.bal(p.x, p.y) + 0.35), p.y)
	kam.fov = fov
	kam.look_at(nish)
	yuz_nur.position = bosh + Vector3(d.x, 0.45, d.y) * 1.1 + Vector3(yon.x, 0, yon.y) * 0.9
	if birdan and nish == bosh: yuz.kishi[g[0]].tomon = Vector2.ZERO

func _process(dt: float) -> void:
	if not tayyor: return
	dt = minf(dt, 0.1)
	t += dt
	if olov: olov.light_energy = 3.2 + sin(Time.get_ticks_msec() * 0.011) * 0.4
	if not tugadi and t > uzun and not O.bu.gapir.playing: _keyingi()
	if not tugadi: _kadr(false)
	yuz.yur(dt)
	jch.boshla(kam)
	var kp := Vector2(kam.position.x, kam.position.z)
	var s := Time.get_ticks_msec() * 0.001
	var gapda: int = sh.gap[n][0] if n < sh.gap.size() and not tugadi else -1
	for i in odam.size():
		var o: Dictionary = odam[i]
		var b: Dictionary = odam[1 if i == 0 else 0] if gapda < 0 or gapda == i else odam[gapda]
		var d: Vector2 = b.p - o.p
		o.yon = lerp_angle(o.yon, atan2(-d.x, -d.y), 1.0 if n <= 0 and t < 0.2 else minf(1.0, 4.0 * dt))
		var gp: bool = gapda == i and t < uzun
		jch.odam_amal = Jangchilar.silliq(o.am, "gap" if gp else "", fposmod(s * (0.3 if n < sh.gap.size() and sh.gap[n][2] in ["baqir", "jahl"] else 0.2) + o.xos, 1.0), 1.0 if gp else 0.0, dt, 4.0)
		jch.yashir = i == 0 # suhbatda qilich qinda
		jch.chiz(o.kal, 0, o.p.x, yer.bal(o.p.x, o.p.y) + (0.05 if sh.joy == "bog" else 0.0), o.p.y, o.yon, 1.0, 0.0, 0.0, o.xos, s * 0.1 + o.xos, 0.0, 0.0, 0.0)
		jch.yashir = false
	for l: Array in lash:
		var p: Vector2 = l[0]
		var d := -p
		jch.chiz(l[1], Jangchilar.daraja(p.distance_to(kp)), p.x, yer.bal(p.x, p.y), p.y, atan2(-d.x, -d.y) if sh.joy in ["bog", "qarorgoh"] else PI, l[3], 0.0, 0.0, l[2], s * 0.08 + l[2], 0.0, 0.0, 0.0)
	jch.tugat()

func _unhandled_input(e: InputEvent) -> void: # ekranga tegilsa keyingi gap
	if not tugadi and t > 0.4 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
		O.gap("", [])
		_keyingi()

func _tugat() -> void:
	if tugadi: return
	tugadi = true
	O.gap("", [])
	n = mini(n, sh.gap.size() - 1)
	yuz.gapir(-1, "")
	if param.has("voqea"):
		nomi.text = ""
		yoz.text = ""
		ui.get_node("otkaz").hide()
		var w := Ui.oyna(ui, Qissa.tarif(param.voqea).nom)
		Solnoma.suhbat(w[1], param.voqea, _chiq)
	else: _chiq()

func _chiq() -> void:
	if not H.s.korilgan.has(param.k): H.s.korilgan.append(param.k)
	H.saqla()
	var q: Array = param.get("keyin", ["qarorgoh", {}])
	H.asosiy.och.call_deferred(q[0], q[1])

func orqaga() -> void: _tugat()

func qaytdi() -> bool: return true
