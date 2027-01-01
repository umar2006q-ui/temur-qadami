extends Node3D
# Jang maydoni: balandlik, botqoq, o't, osmon va ob-havo
const Siqiq = preload("res://kod/siqiq.gd")
const N := 141
const K := 2.0 # katak, metr
const YARIM := 140.0
var bal_m := PackedFloat32Array()
var loy_m := PackedFloat32Array()
var botqoqlar: Array = [] # Vector4(x, z, rx, rz)
var tepalar: Array = [] # Vector4(x, z, radius, balandlik)
var namlik := 0.0
var hv := Vector2.ZERO # ob-havo: turi (1 yomg'ir, 2 qum bo'roni) va kuchi 0..1
var yomgir: MultiMeshInstance3D
var quyosh: DirectionalLight3D
var muhit: Environment
var chaqmoq := 0.0
var ot_mat: Array[ShaderMaterial] = [] # [uzoq tuplar, yaqin barglar]
var tus := Vector3.ONE
var ot_k: Array = [] # yaqin o't kataklari: [markazi, yaqin mesh, uzoq mesh]
var quruqlik := 0.5
var otsiz := 0.0 # sahnada odamlar turgan joy: shu radiusda o't toptalgan
var devor := INF # qamalda devor o'qi (z): atrofi tekis, orqasi shahar ko'chasi
var osmon_m: ShaderMaterial
static var tun := 0.0 # 0 kunduz, 1 tun
var tuman := 0.0021
var atrof := 1.0
static var zich := 1.0 # yaqin o't maydoni: telefon ulgurmasa torayadi
static var yengil := false # Ultra telefonga og'irlik qildi: kod/asosiy.gd _sifat()
var shamol := 0.4
var fasl_mat: Array[ShaderMaterial] = [] # faslga qarab o'zgaradigan boshqa materiallar
var qor: MultiMeshInstance3D
var iz_i: Image
var iz_t: ImageTexture
var iz_c := Vector2i(1 << 20, 0)
var iz_q := 0
var iz_v := 0.0
var _t := 0.0
var olam := {} # ochiq dunyoda o't shaderiga qo'shimcha parametrlar (kod/dunyo.gd)
const H = preload("res://kod/holat.gd")
const Tosiq = preload("res://kod/tosiq.gd")
var tos := Tosiq.new() # daraxt, tosh va qamal qismlari
static func yer_r() -> Dictionary: return {"maysa": Siqiq.rasm("yer_maysa.jpg"), "maysa_n": Siqiq.rasm("yer_maysa_n.jpg"), "quruq": Siqiq.rasm("yer_quruq.jpg"),
	"loy_r": Siqiq.rasm("yer_loy.jpg"), "loy_n": Siqiq.rasm("yer_loy_n.jpg")}
const CHEKSIZ := AABB(Vector3(-15000, -100, -12000), Vector3(38000, 500, 21000))
const SHOVQIN = preload("res://rasm/shovqin.png")

func _namuna(a: PackedFloat32Array, x: float, z: float) -> float:
	var u := clampf((x + YARIM) / K, 0.0, N - 1.001)
	var v := clampf((z + YARIM) / K, 0.0, N - 1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var o := j * N + i
	return lerpf(lerpf(a[o], a[o + 1], u), lerpf(a[o + N], a[o + N + 1], u), v)

func bal(x: float, z: float) -> float:
	if keng and maxf(absf(x), absf(z)) > YARIM - 0.1: return _chet_bal(x, z)
	return _namuna(bal_m, x, z)

# Katta jang: maydon atrofi yana 200 m tekislik, tog'lar uzoqroqda
const KM := 340.0
const KK := 10.0
var keng := false
var _shv := FastNoiseLite.new()
func _chet_bal(x: float, z: float) -> float:
	var h := _shv.get_noise_2d(x, z) * 3.2
	return lerpf(h, -3.0, smoothstep(250.0, KM, maxf(absf(x), absf(z)))) # tog' etagi ostiga kiradi

func _chet_mesh() -> void:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var n := PackedVector3Array()
	var ix := PackedInt32Array()
	var q := int(KM / KK) * 2 + 1
	for j in q:
		for i in q:
			var x := i * KK - KM
			var z := j * KK - KM
			var ichda := maxf(absf(x), absf(z)) < YARIM - 1.0
			v.append(Vector3(x, bal(x, z) - (0.6 if ichda else 0.0), z))
			c.append(Color(0, 0, 0))
			n.append(Vector3(_chet_bal(x - 5, z) - _chet_bal(x + 5, z), 10.0, _chet_bal(x, z - 5) - _chet_bal(x, z + 5)).normalized())
			if i == q - 1 or j == q - 1 or maxf(absf(x + 5.0), absf(z + 5.0)) < YARIM - 10.0: continue
			var o := j * q + i
			ix.append_array([o, o + 1, o + q, o + 1, o + q + 1, o + q])
	_qosh(v, n, c, ix)

func loy(x: float, z: float) -> float: return _namuna(loy_m, x, z)
func loy_yol(a: Vector2, b: Vector2) -> float: # yo'lning qancha qismi botqoqda
	var s := 0.0
	for i in 12: s += loy(lerpf(a.x, b.x, i / 11.0), lerpf(a.y, b.y, i / 11.0))
	return s / 12.0

func qur(urug: int, ob: String) -> void:
	namlik = 1.0 if ob == "yomgir" else 0.0
	quruqlik = {"yomgir": 0.42, "kunduz": 0.4, "shom": 0.68}[ob]
	tus = {"yomgir": Vector3(0.35, 0.40, 0.29), "kunduz": Vector3(0.48, 0.51, 0.37), "shom": Vector3(0.43, 0.43, 0.35)}[ob]
	var f := FastNoiseLite.new()
	f.seed = urug
	f.frequency = 0.011
	_shv = f
	bal_m.resize(N * N)
	loy_m.resize(N * N)
	for j in N:
		for i in N:
			var x := i * K - YARIM
			var z := j * K - YARIM
			var h := f.get_noise_2d(x, z) * 3.2 + f.get_noise_2d(x * 4.0, z * 4.0) * 0.35
			for t: Vector4 in tepalar:
				var d := Vector2(x - t.x, z - t.y).length() / t.z
				h += t.w * exp(-d * d * 2.0)
			var l := 0.0
			for b: Vector4 in botqoqlar:
				var d := Vector2((x - b.x) / b.z, (z - b.y) / b.w).length() + f.get_noise_2d(x * 5.0, z * 5.0) * 0.25
				l = maxf(l, 1.0 - smoothstep(0.75, 1.1, d))
			var chet := maxf(absf(x), absf(z)) # chetda qirlar
			if keng: h -= f.get_noise_2d(x * 4.0, z * 4.0) * 0.35 * smoothstep(125.0, 138.0, chet) # tashqi tekislikka ulanadi
			else: h += pow(maxf(0.0, chet - 105.0) / 35.0, 2.0) * 7.0
			if devor < INF: # shahar ichi tekis
				var k := smoothstep(devor + 34.0, devor + 12.0, z)
				h = lerpf(h, 0.0, k)
				l *= 1.0 - k
			bal_m[j * N + i] = lerpf(h, minf(h, -0.5) * 0.35 - 0.5, l * 0.9)
			loy_m[j * N + i] = l
	_mesh()
	if keng: _chet_mesh()
	_tog(urug)
	_ot(urug)
	_daraxt(urug)
	_osmon(ob)
	if ob == "yomgir": yomgir = _yomgir()

func _yalang(z: float) -> float: return smoothstep(devor + 9.0, devor + 2.0, z) if devor < INF else 0.0 # o't o'smaydigan ko'cha

func _mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Siqiq.shader(preload("res://shader/yer.gdshader"))
	m.set_shader_parameter("sh", SHOVQIN)
	var yr := yer_r()
	for k in yr: m.set_shader_parameter(k, yr[k])
	m.set_shader_parameter("tus", tus)
	m.set_shader_parameter("quruqlik", quruqlik)
	m.set_shader_parameter("namlik", namlik)
	m.set_shader_parameter("shagal", Siqiq.rasm("yer_shagal.jpg"))
	if devor < INF: m.set_shader_parameter("devor", devor)
	return m

func _mesh() -> void:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var n := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in N:
		for i in N:
			var o := j * N + i
			v.append(Vector3(i * K - YARIM, bal_m[o], j * K - YARIM))
			c.append(Color(loy_m[o], _yalang(j * K - YARIM), 0))
			var l := bal_m[o - 1 if i > 0 else o]
			var r := bal_m[o + 1 if i < N - 1 else o]
			var u := bal_m[o - N if j > 0 else o]
			var d := bal_m[o + N if j < N - 1 else o]
			n.append(Vector3(l - r, 2.0 * K, u - d).normalized())
			if i < N - 1 and j < N - 1: ix.append_array([o, o + 1, o + N, o + 1, o + N + 1, o + N])
	_qosh(v, n, c, ix)

func _tog(urug: int) -> void: # uzoq tog'lar: har jangda boshqa tomoni ko'rinadi
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/tog.gdshader")
	for k: Array in [["sh", SHOVQIN], ["maysa", Siqiq.rasm("yer_maysa.jpg")], ["quruq", Siqiq.rasm("yer_quruq.jpg")], ["qoya", Siqiq.rasm("yer_qoya.jpg")], ["tog_n", Siqiq.rasm("tog_n.png")], ["tus", tus], ["quruqlik", quruqlik], ["namlik", namlik]]: m.set_shader_parameter(k[0], k[1])
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_ol(preload("res://model/tog.glb"))
	mi.material_override = m
	mi.rotation.y = (urug % 4) * PI / 2.0
	if keng: mi.scale = Vector3(2.3, 1.5, 2.3)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _qosh(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, ix: PackedInt32Array) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _ot(urug: int) -> void:
	var bl := Image.create_empty(N, N, false, Image.FORMAT_RGH) # o't yerga aniq o'tirishi uchun balandlik xaritasi
	for j in (N if olam.is_empty() else 0):
		for i in N: bl.set_pixel(i, j, Color(bal_m[j * N + i], maxf(maxf(loy_m[j * N + i], _yalang(j * K - YARIM)), smoothstep(otsiz + 1.5, otsiz, Vector2(i * K - YARIM, j * K - YARIM + 1.0).length()) if otsiz else 0.0), 0))
	var g := RandomNumberGenerator.new()
	g.seed = urug
	var bt := ImageTexture.create_from_image(bl)
	for tur in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in (3 if tur == 0 else 0):
			var a := i * PI / 3.0
			var yon := Vector3(cos(a), 0, sin(a))
			var q := Vector3(-sin(a), 0, cos(a))
			var n := [[-yon * 0.62, Vector2(0, 1)], [yon * 0.62, Vector2(1, 1)], [yon * 0.62 + q * 0.16 + Vector3.UP * 0.62, Vector2(1, 0)], [-yon * 0.62 + q * 0.16 + Vector3.UP * 0.62, Vector2(0, 0)]]
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_uv(n[k][1])
				st.set_normal(q)
				st.add_vertex(n[k][0])
		st.index()
		var om := ShaderMaterial.new()
		om.shader = Siqiq.shader(([preload("res://shader/ot.gdshader"), preload("res://shader/ot_tig.gdshader")] if olam.is_empty() else [preload("res://shader/ot_d.gdshader"), preload("res://shader/ot_tig_d.gdshader")])[tur])
		var may: float = [70.0, 30.0][tur]
		for k: Array in [["rasm", Siqiq.rasm("ot.png")], ["bal", bt], ["sh", SHOVQIN], ["maysa", Siqiq.rasm("yer_maysa.jpg")], ["quruq", Siqiq.rasm("yer_quruq.jpg")], ["tus", tus], ["quruqlik", quruqlik], ["maydon", may], ["shsh", SHOVQIN]]: om.set_shader_parameter(k[0], k[1])
		for k: String in olam: om.set_shader_parameter(k, olam[k])
		ot_mat.append(om)
		var ts: Array[Transform3D] = []
		for k in [[1400, 2600, 6000, 9500], [900, 1700, 4600, 7600]][tur][H.s.grafika]:
			ts.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * (g.randf_range(0.3, 0.75) if tur == 0 else g.randf_range(0.85, 1.5))), Vector3(g.randf() * may, 0, g.randf() * may)))
		if tur == 0:
			_mm(st.commit(), om, ts, 0.0).custom_aabb = CHEKSIZ
			continue
		var kt := {} # 5 m li kataklar: ekrandan tashqaridagisi chizilmaydi, uzog'i yengil model
		for t in ts: kt.get_or_add(Vector2i(int(t.origin.x / 5.0), int(t.origin.z / 5.0)), [] as Array[Transform3D]).append(t)
		for k: Vector2i in kt:
			var q := [Vector2(k) * 5.0 + Vector2(2.5, 2.5)]
			for m: PackedScene in [preload("res://model/ot.glb"), preload("res://model/ot_uzoq.glb")]:
				var mi := _mm(mesh_ol(m), om, kt[k], 0.0)
				mi.custom_aabb = CHEKSIZ
				q.append(mi)
			ot_k.append(q)
	_iz_tayyorla()
	for i in (3 if olam.is_empty() else 0):
		var tt: Array[Transform3D] = []
		for k in 34:
			var x := g.randf_range(-125, 125)
			var z := g.randf_range(-125, 125)
			var b := Basis(Vector3(g.randf(), 1, g.randf()).normalized(), g.randf() * TAU).scaled(Vector3(1, 0.7, 1) * (g.randf_range(0.25, 0.7) if k % 6 else g.randf_range(1.0, 2.2)))
			if devor < INF and z < devor + 7.0: continue
			tt.append(Transform3D(b, Vector3(x, bal(x, z) - 0.1, z)))
			if b.y.length() > 0.5: tos.qosh(Vector2(x, z), b.x.length() * 0.42, 0.0, 0.0, bal(x, z) + b.y.length() * 0.7)
		var tm := tosh_mat(namlik)
		_mm(mesh_ol([preload("res://model/tosh0.glb"), preload("res://model/tosh1.glb"), preload("res://model/tosh2.glb")][i]), tm, tt, 0.0)

static func tosh_mat(nam := 0.0) -> StandardMaterial3D: # qoya rasmi dunyo o'qidan: tosh har kattalikda bir xil donador
	var m := StandardMaterial3D.new()
	m.albedo_texture = Siqiq.rasm("yer_qoya.jpg")
	m.albedo_color = Color(1.05, 0.98, 0.88) * (0.7 if nam > 0.5 else 1.0)
	m.vertex_color_use_as_albedo = true
	m.normal_enabled = true
	m.normal_texture = Siqiq.rasm("yer_shagal_n.jpg")
	m.normal_scale = 0.8
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.36
	m.roughness = 0.94 - 0.45 * nam
	return m

static func daraxt_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Siqiq.shader(preload("res://shader/daraxt.gdshader"))
	m.set_shader_parameter("rasm", Siqiq.rasm("daraxt.png"))
	m.set_shader_parameter("shsh", SHOVQIN)
	return m

func _daraxt(urug: int) -> void: # maydon chetidagi daraxtlar: yaqini to'liq, uzog'i yassi surat
	var g := RandomNumberGenerator.new()
	g.seed = urug + 3
	var dm := daraxt_mat()
	fasl_mat.append(dm)
	for u in 4:
		var ts: Array[Transform3D] = []
		for k in 40 if u > 1 else 7:
			var p := Vector2.from_angle(g.randf() * TAU) * (g.randf_range(84, 112) if u < 2 else g.randf_range(112, 138))
			if loy(p.x, p.y) > 0.05 or absf(p.x) < 22.0 or (devor < INF and p.y < devor + 8.0): continue # o'rtadan yo'l va shahar ko'rinib turadi
			var b := g.randf_range(5.5, 10.0)
			ts.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(b, b, b)), Vector3(p.x, bal(p.x, p.y) - 0.15, p.y)))
			tos.qosh(p, 0.1 + b * 0.035, 0.0, 0.0, 99.0)
		var mi := _mm(mesh_ol([preload("res://model/daraxt0.glb"), preload("res://model/daraxt1.glb"), preload("res://model/daraxt0_uzoq.glb"), preload("res://model/daraxt1_uzoq.glb")][u]), dm, ts, 0.0)
		if u < 2: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

static func bino_mat() -> ShaderMaterial: # o'tov, chodir va qarorgoh jihozi: bino materiallari (asbob/usta.py), eski atlassiz
	if _bm == null:
		_bm = ShaderMaterial.new()
		_bm.shader = Siqiq.shader(preload("res://shader/bino.gdshader"))
		_bm.set_shader_parameter("qat", Siqiq.rasm("bino.jpg"))
		_bm.set_shader_parameter("qat_n", Siqiq.rasm("bino_n.jpg"))
		_bm.set_shader_parameter("bsh", SHOVQIN)
	return _bm
static var _bm: ShaderMaterial

static func mesh_ol(s: PackedScene) -> Mesh:
	var n := s.instantiate()
	var m: Mesh = n.find_children("*", "MeshInstance3D", true, false)[0].mesh
	n.free()
	return m

func _mm(mesh: Mesh, mat: Material, ts: Array[Transform3D], uzoq: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = ts.size()
	for i in ts.size(): mm.set_instance_transform(i, ts[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.visibility_range_end = uzoq
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

static func soya(m: float) -> float: return m * [0.6, 1.0, 1.0, 1.35][H.s.grafika] # Tejamkorda soya xaritasi yarim, Ultrada ikki barobar katta (kod/asosiy.gd)

func sifat() -> void: # grafika darajasiga bog'liq qatlamlar: sozlama o'yin ichida o'zgarsa ham chaqiriladi
	muhit.glow_enabled = H.s.grafika > 1 # O'rtada bir necha to'liq ekranli qatlam kadrga og'irlik qiladi
	muhit.ssao_enabled = H.s.grafika == 3 and not yengil # burchak, ravoq va oyoq ostidagi yumshoq soya
	muhit.sky.sky_material.set_shader_parameter("siq", float(H.s.grafika < 2))

func _osmon(ob: String) -> void:
	var sky := Sky.new()
	muhit = Environment.new()
	if ob == "yomgir": # bulutli kun: quyosh ko'rinmaydi, vaqt sezilmaydi
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shader/osmon_y.gdshader")
		sm.set_shader_parameter("rasm", Siqiq.rasm("osmon_yomgir.webp"))
		sky.sky_material = sm
		sky.radiance_size = Sky.RADIANCE_SIZE_128
	else:
		osmon_m = ShaderMaterial.new()
		osmon_m.shader = preload("res://shader/osmon.gdshader")
		osmon_m.set_shader_parameter("kunduz", Siqiq.rasm("osmon_kunduz.webp"))
		osmon_m.set_shader_parameter("shomi", Siqiq.rasm("osmon_shom.webp"))
		sky.sky_material = osmon_m
		sky.radiance_size = Sky.RADIANCE_SIZE_64
		sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL # yorug'lik har kadrda bo'lakma-bo'lak yangilanadi
	muhit.background_mode = Environment.BG_SKY
	muhit.sky = sky
	muhit.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	muhit.ambient_light_energy = 0.95
	muhit.tonemap_mode = Environment.TONE_MAPPER_AGX # plyonkaga o'xshash: yorug' joy oqarib, soya qorayib ketmaydi
	muhit.tonemap_agx_contrast = 1.5
	muhit.tonemap_exposure = 1.5
	muhit.fog_enabled = true
	muhit.fog_light_color = Color(0.36, 0.385, 0.41)
	muhit.fog_density = 0.0058
	muhit.fog_sky_affect = 0.12
	muhit.fog_aerial_perspective = 0.35
	muhit.glow_intensity = 0.5
	muhit.ssao_radius = 1.4
	muhit.ssao_intensity = 2.2
	muhit.glow_bloom = 0.04
	muhit.glow_hdr_threshold = 1.1
	muhit.adjustment_enabled = true
	muhit.adjustment_contrast = 1.07
	muhit.adjustment_saturation = 0.98
	sifat()
	var we := WorldEnvironment.new()
	we.environment = muhit
	add_child(we)
	quyosh = DirectionalLight3D.new()
	quyosh.light_color = Color(0.85, 0.9, 0.95)
	quyosh.light_energy = 0.75
	quyosh.rotation_degrees = Vector3(-50.0, 145.0, 0)
	quyosh.shadow_enabled = true
	quyosh.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	quyosh.directional_shadow_max_distance = soya(42.0)
	quyosh.shadow_opacity = 0.7 if ob == "yomgir" else 0.82
	if ob == "yomgir": # og'ir bulut: yaqini aniq va to'q, uzog'i ko'kimtir pardada
		muhit.tonemap_exposure = 1.12
		muhit.tonemap_agx_contrast = 1.7
		muhit.fog_density = 0.0036
		muhit.fog_light_color = Color(0.30, 0.34, 0.39)
		muhit.adjustment_saturation = 1.0
	quyosh.shadow_blur = 1.6 if ob == "yomgir" else 0.8
	add_child(quyosh)
	vaqt_qoy(H.s.soat)
	fasl_qoy()

# ---------- Kun va tun, fasllar ----------
static func fasl() -> Vector4: # bahor, kuz, qish ulushi 0..1 va tun: har fasl H.FASL kun
	var x := fposmod((H.s.kun - 1.0 + H.s.soat / 24.0) / H.FASL + 0.2, 4.0)
	var u := func(m: float) -> float: return smoothstep(0.65, 0.40, absf(wrapf(x - m, -2.0, 2.0)))
	return Vector4(u.call(0.5), u.call(2.5), u.call(3.5), tun)

func vaqt_qoy(soat: float) -> void: # quyosh sharqdan chiqadi, tushda janubda, g'arbga botadi; tunda oy
	if not osmon_m: return
	var x := (soat - 6.0) / 12.0 * PI
	var b := 0.95 + 0.2 * cos((fposmod((H.s.kun - 1.0) / H.FASL + 0.2, 4.0) - 1.5) * PI / 2.0) # yozda quyosh baland
	var q := Vector3(cos(x), sin(x) * sin(b), sin(x) * cos(b))
	var oy := Vector3(-cos(x), -sin(x) * sin(1.0), sin(x) * -cos(1.0))
	var h := q.y
	var kun := smoothstep(-0.05, 0.30, h)
	var shafaq := smoothstep(-0.30, -0.04, h) * (1.0 - smoothstep(0.08, 0.36, h))
	tun = 1.0 - smoothstep(-0.22, -0.02, h)
	var az := atan2(q.x, -q.z) / TAU
	for k: Array in [["q", q], ["oy", oy], ["bur", 0.12], ["shom_bur", 0.655 - az], ["shom_k", shafaq], ["kun_k", smoothstep(-0.24, 0.12, h)]]: osmon_m.set_shader_parameter(k[0], k[1])
	var kunduzi := h > -0.04
	quyosh.look_at_from_position(Vector3.ZERO, -(q if kunduzi else oy), Vector3.UP if absf(q.y) < 0.98 else Vector3.RIGHT)
	if kunduzi:
		quyosh.light_energy = 1.85 * smoothstep(-0.04, 0.14, h) # soya to'qroq, yorug' joy tiniqroq
		quyosh.light_color = Color(1.0, 0.56, 0.30).lerp(Color(1.0, 0.92, 0.78), smoothstep(0.02, 0.42, h))
	else:
		quyosh.light_energy = 1.0 * smoothstep(-0.04, -0.24, h)
		quyosh.light_color = Color(0.55, 0.68, 1.0)
	muhit.fog_light_color = Color(0.040, 0.056, 0.092).lerp(Color(0.5, 0.37, 0.33), smoothstep(-0.24, 0.0, h)).lerp(Color(0.5, 0.56, 0.63), smoothstep(0.05, 0.34, h))
	muhit.fog_density = tuman * (1.0 + 0.5 * shafaq + 0.5 * tun)
	var kam_nur := 1.0 - smoothstep(0.0, 0.3, h) # shom va tunda osmon nuri yetmaydi: ko'kimtir yorug' qo'shiladi
	muhit.ambient_light_color = Color(0.56, 0.48, 0.47).lerp(Color(0.24, 0.32, 0.50), tun)
	muhit.ambient_light_sky_contribution = 1.0 - 0.75 * kam_nur
	muhit.ambient_light_energy = atrof * lerpf(0.84, 1.0, maxf(tun, kam_nur)) * (1.0 - 0.35 * kam_nur * tun + 0.25 * (1.0 - tun) + (0.45 if olam.size() else 0.0) * shafaq)
	muhit.tonemap_exposure = lerpf(lerpf(1.27, 1.5, shafaq) - 0.3 * fasl().z, 2.1, tun) * lerpf(1.0, 0.66, kun) # kunduzi och devor va qum oqarib ketmasin
	muhit.tonemap_agx_contrast = lerpf(1.5, 1.75, kun)
	muhit.adjustment_saturation = lerpf(0.98, 1.03, kun)
	osmon_m.set_shader_parameter("parda", Color(0, 0, 0, 0))
	if hv.y <= 0.0: return
	var qum := hv.x > 1.5
	muhit.fog_density = lerpf(muhit.fog_density, 0.02 if qum else 0.009, hv.y)
	muhit.fog_light_color = muhit.fog_light_color.lerp((Color(0.60, 0.45, 0.27) if qum else Color(0.40, 0.44, 0.49)) * lerpf(1.0, 0.16, tun), hv.y)
	osmon_m.set_shader_parameter("parda", Color(muhit.fog_light_color, hv.y))
	quyosh.light_energy *= 1.0 - (0.5 if qum else 0.45) * hv.y
	if not qum: muhit.tonemap_exposure += 0.75 * hv.y

func fasl_qoy() -> void:
	var f := fasl()
	for m: ShaderMaterial in fasl_mat + ot_mat: m.set_shader_parameter("fasl", f)
	if not qor: return
	var k := hv.y if hv.y > 0.02 else float(f.z > 0.5) # yog'in yoki qum bo'lmasa, qishda qor uchqunlari
	qor.visible = k > 0.0
	qor.material_override.set_shader_parameter("qor", 1.0 if hv.y <= 0.02 else 2.0 if hv.x > 1.5 else 0.0)
	qor.material_override.set_shader_parameter("kuch", k)

func havo_qoy(m: Vector2, qad: float) -> void: # m: H.havo(); qad: shu chaqiruvda ko'pi bilan qancha o'zgaradi
	if hv.x != m.x and hv.y > 0.0 or m.x == 0.0: hv.y = move_toward(hv.y, 0.0, qad)
	else: hv = Vector2(m.x, move_toward(hv.y, m.y, qad))
	if olam.size(): namlik = hv.y if hv.x == 1.0 else 0.0

func xira() -> bool: return namlik > 0.5 or (hv.x > 1.5 and hv.y > 0.4) # yomg'ir yoki qum bo'ronida kamon yaqinroqqa yetadi

# ---------- Bosilgan o't: 64 m li oyna Temur bilan yuradi, har piksel yarim metr ----------
func _iz_tayyorla() -> void:
	iz_i = Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	iz_t = ImageTexture.create_from_image(iz_i)
	for m in ot_mat:
		m.set_shader_parameter("iz", iz_t)

func iz_oyna(p: Vector2) -> void: # oynaga yangi kirgan qator va ustun tozalanadi, eski izlar o'chadi
	var c := Vector2i((p * 2.0).floor())
	var f := c - iz_c
	if maxi(absi(f.x), absi(f.y)) >= 64: iz_i.fill(Color(0, 0, 0, 0))
	else:
		for i in absi(f.x): iz_i.fill_rect(Rect2i(posmod(iz_c.x + (64 + i if f.x > 0 else -64 - i), 128), 0, 1, 128), Color(0, 0, 0, 0))
		for i in absi(f.y): iz_i.fill_rect(Rect2i(0, posmod(iz_c.y + (64 + i if f.y > 0 else -64 - i), 128), 128, 1), Color(0, 0, 0, 0))
	iz_c = c
	iz_q = (iz_q + 1) % 128
	for i in 128:
		var a := iz_i.get_pixel(i, iz_q)
		if a.a > 0.0 and fposmod(iz_v - a.b, 1.0) > 0.5: iz_i.set_pixel(i, iz_q, Color(0, 0, 0, 0))
	iz_t.update(iz_i)
	for m in ot_mat:
		m.set_shader_parameter("iz_m", p)
		m.set_shader_parameter("iz_v", iz_v)

func iz_bos(p: Vector2, v: Vector2, kuch := 1.0, en := 2) -> void: # en: yarim metrlik kataklar soni
	var f := p * 2.0 - Vector2(iz_c)
	if absf(f.x) > 60.0 or absf(f.y) > 60.0: return
	var y := v.normalized() * 0.5
	var c := Vector2i((p * 2.0 - Vector2.ONE * (en * 0.5 - 0.5)).floor())
	iz_i.fill_rect(Rect2i(posmod(c.x, 128), posmod(c.y, 128), en, en), Color(0.5 + y.x, 0.5 + y.y, iz_v, kuch))

func _yomgir(qormi := false) -> MultiMeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2.ONE # o'lchamini shader beradi
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = [550, 1100, 1100, 1800][H.s.grafika]
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf()))
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/yomgir.gdshader")
	m.set_shader_parameter("qor", 1.0 if qormi else 0.0)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = CHEKSIZ
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _process(dt: float) -> void:
	var k := get_viewport().get_camera_3d()
	_t += dt
	iz_v = fposmod(_t / 32.0, 1.0)
	shamol = clampf(0.38 + 0.34 * sin(_t * 0.071) + 0.26 * sin(_t * 0.19 + 1.3) + 0.4 * namlik, 0.06, 1.0) # goh bo'ron, goh deyarli sokin
	for m in ot_mat + fasl_mat: m.set_shader_parameter("shamol", shamol)
	if qor and qor.visible and k: qor.material_override.set_shader_parameter("kam", k.global_position)
	for i in (ot_mat.size() if k else 0): ot_mat[i].set_shader_parameter("kam", k.global_position - k.global_basis.z * Vector3(1, 0, 1) * [26.0, 12.5][i])
	if k:
		var f := Vector2(-k.global_basis.z.x, -k.global_basis.z.z).normalized()
		var kp := Vector2(k.global_position.x, k.global_position.z)
		var mk := kp + Vector2(-k.global_basis.z.x, -k.global_basis.z.z) * 12.5 # shaderdagi maydon markazi
		var yq: float = [4.5, 5.0, 5.5, 8.0][H.s.grafika]
		for q: Array in ot_k:
			var c: Vector2 = q[0] - mk
			c = Vector2(fposmod(c.x + 15.0, 30.0) - 15.0, fposmod(c.y + 15.0, 30.0) - 15.0)
			var d := c + mk - kp
			var uz := d.length()
			var bor := c.length() < 18.6 * zich and d.dot(f) > uz * 0.42 - 3.8
			q[1].visible = bor and uz < yq
			q[2].visible = bor and uz >= yq
	if not yomgir: return
	if k: yomgir.material_override.set_shader_parameter("kam", k.global_position)
	chaqmoq = maxf(0.0, chaqmoq - dt * 2.5)
	muhit.background_energy_multiplier = 1.0 + chaqmoq * (1.5 + sin(chaqmoq * 40.0))
	quyosh.light_energy = 0.75 + chaqmoq * 2.2

static var _olov: QuadMesh
static func alanga(ota: Node3D, o: Vector3, b := 1.0) -> MeshInstance3D: # Blenderda chizilgan olov: bitta kvadrat, balandligi 2.7*b m (shader/olov.gdshader)
	if not _olov:
		_olov = QuadMesh.new()
		_olov.size = Vector2(2.7, 2.7)
		_olov.center_offset = Vector3(0, 1.3, 0)
		var mt := ShaderMaterial.new()
		mt.shader = preload("res://shader/olov.gdshader")
		mt.set_shader_parameter("rasm", load("res://rasm/olov.png"))
		_olov.material = mt
	var m := MeshInstance3D.new()
	m.mesh = _olov
	m.position = o
	m.scale = Vector3(b, b, b)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 2.0
	ota.add_child(m)
	return m

static func gulxan(ota: Node3D, o: Vector3, b := 1.0) -> OmniLight3D: # o'tin, alanga, uchqun va nur
	for i in (5 if b > 0.7 else 0):
		var c := CylinderMesh.new()
		c.top_radius = 0.08
		c.bottom_radius = 0.11
		c.height = 1.3
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.1, 0.05, 0.03)
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.material_override = m
		mi.position = o + Vector3(cos(i * 1.26) * 0.28, 0.35, sin(i * 1.26) * 0.28)
		mi.rotation = Vector3(0.7 * sin(i * 1.26 + PI), 0, 0.7 * cos(i * 1.26))
		ota.add_child(mi)
	alanga(ota, o, b * 1.2)
	for q: Array in [[0.025, 2.6, 24, Color(1.0, 0.6, 0.2), 3.2]]:
		var p := CPUParticles3D.new()
		var s := SphereMesh.new()
		s.radius = q[0] * b
		s.height = q[0] * 2.6 * b
		s.radial_segments = 6
		s.rings = 3
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true
		s.material = m
		p.mesh = s
		p.amount = roundi(q[2] * (1.6 if H.s.grafika == 3 else 1.0))
		p.lifetime = q[1]
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.25 * b
		p.direction = Vector3.UP
		p.spread = 12.0
		p.gravity = Vector3(0.3, 0.8, 0)
		p.initial_velocity_min = q[4] * 0.6 * b
		p.initial_velocity_max = q[4] * b
		var e := Curve.new()
		e.add_point(Vector2(0, 0.7))
		e.add_point(Vector2(0.25, 1))
		e.add_point(Vector2(1, 0))
		p.scale_amount_curve = e
		p.color = q[3] * 0.8
		p.position = o + Vector3(0, 0.4 * b, 0)
		ota.add_child(p)
	var olov := OmniLight3D.new()
	olov.light_color = Color(1.0, 0.52, 0.2)
	olov.omni_range = 17.0
	olov.position = o + Vector3(0, 1.7, 0)
	olov.light_energy = 4.2
	ota.add_child(olov)
	return olov
