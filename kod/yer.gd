extends Node3D
# Jang maydoni: balandlik, botqoq, o't, osmon va ob-havo
const N := 141
const K := 2.0 # katak, metr
const YARIM := 140.0
var bal_m := PackedFloat32Array()
var loy_m := PackedFloat32Array()
var botqoqlar: Array = [] # Vector4(x, z, rx, rz)
var tepalar: Array = [] # Vector4(x, z, radius, balandlik)
var namlik := 0.0
var yomgir: MultiMeshInstance3D
var quyosh: DirectionalLight3D
var muhit: Environment
var chaqmoq := 0.0
var ot_mat: Array[ShaderMaterial] = [] # [uzoq tuplar, yaqin barglar]
var tus := Vector3.ONE
var quruqlik := 0.5
const H = preload("res://kod/holat.gd")
const OSMON := {"yomgir": preload("res://rasm/osmon_yomgir.exr"), "kunduz": preload("res://rasm/osmon_kunduz.exr"), "shom": preload("res://rasm/osmon_shom.exr")}
const YER_R := {"maysa": preload("res://rasm/yer_maysa.jpg"), "maysa_n": preload("res://rasm/yer_maysa_n.jpg"), "quruq": preload("res://rasm/yer_quruq.jpg"),
	"loy_r": preload("res://rasm/yer_loy.jpg"), "loy_n": preload("res://rasm/yer_loy_n.jpg")}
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

func bal(x: float, z: float) -> float: return _namuna(bal_m, x, z)
func loy(x: float, z: float) -> float: return _namuna(loy_m, x, z)
func loy_yol(a: Vector2, b: Vector2) -> float: # yo'lning qancha qismi botqoqda
	var s := 0.0
	for i in 12: s += loy(lerpf(a.x, b.x, i / 11.0), lerpf(a.y, b.y, i / 11.0))
	return s / 12.0

func qur(urug: int, ob: String) -> void:
	namlik = 1.0 if ob == "yomgir" else 0.0
	quruqlik = {"yomgir": 0.42, "kunduz": 0.62, "shom": 0.7}[ob]
	tus = {"yomgir": Vector3(0.5, 0.52, 0.42), "kunduz": Vector3(0.6, 0.63, 0.47), "shom": Vector3(0.62, 0.62, 0.52)}[ob]
	var f := FastNoiseLite.new()
	f.seed = urug
	f.frequency = 0.011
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
			h += pow(maxf(0.0, chet - 105.0) / 35.0, 2.0) * 7.0
			bal_m[j * N + i] = lerpf(h, minf(h, -0.5) * 0.35 - 0.5, l * 0.9)
			loy_m[j * N + i] = l
	_mesh()
	_tog(urug)
	_ot(urug)
	_osmon(ob)
	if ob == "yomgir": _yomgir()

func _mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/yer.gdshader")
	m.set_shader_parameter("sh", SHOVQIN)
	for k in YER_R: m.set_shader_parameter(k, YER_R[k])
	m.set_shader_parameter("tus", tus)
	m.set_shader_parameter("quruqlik", quruqlik)
	m.set_shader_parameter("namlik", namlik)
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
			c.append(Color(loy_m[o], 0, 0))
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
	for k: Array in [["sh", SHOVQIN], ["maysa", YER_R.maysa], ["quruq", YER_R.quruq], ["qoya", preload("res://rasm/yer_qoya.jpg")], ["tog_n", preload("res://rasm/tog_n.png")], ["tus", tus], ["quruqlik", quruqlik], ["namlik", namlik]]: m.set_shader_parameter(k[0], k[1])
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_ol(preload("res://model/tog.glb"))
	mi.material_override = m
	mi.rotation.y = (urug % 4) * PI / 2.0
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
	for j in N:
		for i in N: bl.set_pixel(i, j, Color(bal_m[j * N + i], loy_m[j * N + i], 0))
	var g := RandomNumberGenerator.new()
	g.seed = urug
	var bt := ImageTexture.create_from_image(bl)
	for tur in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i: int in ([3, 12][tur]):
			var a: float = i * PI / 3.0 if tur == 0 else g.randf() * TAU
			var yon := Vector3(cos(a), 0, sin(a))
			var q := Vector3(-sin(a), 0, cos(a))
			var n: Array # [nuqta, uv]
			if tur == 0: n = [[-yon * 0.62, Vector2(0, 1)], [yon * 0.62, Vector2(1, 1)], [yon * 0.62 + q * 0.16 + Vector3.UP * 0.62, Vector2(1, 0)], [-yon * 0.62 + q * 0.16 + Vector3.UP * 0.62, Vector2(0, 0)]]
			else: # bitta barg: pastda keng, uchi egilgan
				var t := q.rotated(Vector3.UP, g.randf() * TAU) * sqrt(g.randf()) * 0.34
				var h := g.randf_range(0.22, 0.52)
				var e := g.randf_range(0.05, 0.3)
				var x := g.randf()
				yon *= g.randf_range(0.007, 0.012)
				n = [[t - yon, Vector2(x, 0)], [t + yon, Vector2(x, 0)], [t + yon * 0.8 + q * e * 0.3 + Vector3.UP * h * 0.6, Vector2(x, 0.6)], [t - yon * 0.8 + q * e * 0.3 + Vector3.UP * h * 0.6, Vector2(x, 0.6)], [t + q * e + Vector3.UP * h, Vector2(x, 1)]]
			for k: int in ([0, 1, 2, 0, 2, 3] if tur == 0 else [0, 1, 2, 0, 2, 3, 3, 2, 4]):
				st.set_uv(n[k][1])
				st.set_normal(q)
				st.add_vertex(n[k][0])
		st.index()
		var om := ShaderMaterial.new()
		om.shader = [preload("res://shader/ot.gdshader"), preload("res://shader/ot_tig.gdshader")][tur]
		var may: float = [70.0, 30.0][tur]
		for k: Array in [["rasm", preload("res://rasm/ot.png")], ["bal", bt], ["sh", SHOVQIN], ["maysa", YER_R.maysa], ["quruq", YER_R.quruq], ["tus", tus], ["quruqlik", quruqlik], ["maydon", may]]: om.set_shader_parameter(k[0], k[1])
		ot_mat.append(om)
		var ts: Array[Transform3D] = []
		for k in [[2400, 5000, 8000], [1500, 3400, 8000]][tur][H.s.grafika]:
			ts.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * (g.randf_range(0.3, 0.75) if tur == 0 else g.randf_range(0.7, 1.3))), Vector3(g.randf() * may, 0, g.randf() * may)))
		_mm(st.commit(), om, ts, 0.0).custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000))
	for i in 3:
		var tt: Array[Transform3D] = []
		for k in 34:
			var x := g.randf_range(-125, 125)
			var z := g.randf_range(-125, 125)
			var b := Basis(Vector3(g.randf(), 1, g.randf()).normalized(), g.randf() * TAU).scaled(Vector3(1, 0.7, 1) * (g.randf_range(0.25, 0.7) if k % 6 else g.randf_range(1.0, 2.2)))
			tt.append(Transform3D(b, Vector3(x, bal(x, z) - 0.1, z)))
		var tm := StandardMaterial3D.new()
		tm.albedo_texture = [preload("res://rasm/tosh0.jpg"), preload("res://rasm/tosh1.jpg"), preload("res://rasm/tosh2.jpg")][i]
		tm.albedo_color = Color(0.62, 0.59, 0.54) * (0.7 if namlik > 0.5 else 1.0)
		tm.roughness = 0.9 - 0.45 * namlik
		_mm(mesh_ol([preload("res://model/tosh0.glb"), preload("res://model/tosh1.glb"), preload("res://model/tosh2.glb")][i]), tm, tt, 0.0)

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

func _osmon(ob: String) -> void:
	# [quyosh rangi, quyosh kuchi, burchak, yon, tuman rangi, tuman zichligi, muhit kuchi, osmon burilishi, osmon yorug'ligi]
	var r: Array = {
		"yomgir": [Color(0.85, 0.9, 0.95), 0.75, -50.0, 145.0, Color(0.36, 0.385, 0.41), 0.0058, 0.95, 0.0, 0.8],
		"kunduz": [Color(1.0, 0.92, 0.78), 1.5, -38.0, 145.0, Color(0.5, 0.56, 0.63), 0.0021, 1.0, 2.2, 1.0],
		"shom": [Color(1.0, 0.66, 0.42), 1.25, -13.0, 150.0, Color(0.5, 0.37, 0.33), 0.0030, 1.0, 2.6, 1.7],
	}[ob]
	var sm := PanoramaSkyMaterial.new()
	sm.panorama = OSMON[ob]
	sm.energy_multiplier = r[8]
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	muhit = Environment.new()
	muhit.background_mode = Environment.BG_SKY
	muhit.sky = sky
	muhit.sky_rotation.y = r[7]
	muhit.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	muhit.ambient_light_energy = r[6]
	muhit.tonemap_mode = Environment.TONE_MAPPER_ACES
	muhit.tonemap_exposure = 1.0
	muhit.tonemap_white = 5.0
	muhit.fog_enabled = true
	muhit.fog_light_color = r[4]
	muhit.fog_density = r[5]
	muhit.fog_sky_affect = 0.12
	muhit.fog_aerial_perspective = 0.35
	muhit.glow_enabled = H.s.grafika > 0
	muhit.glow_intensity = 0.5
	muhit.glow_bloom = 0.04
	muhit.glow_hdr_threshold = 1.1
	muhit.adjustment_enabled = true
	muhit.adjustment_contrast = 1.06
	muhit.adjustment_saturation = 0.85
	var we := WorldEnvironment.new()
	we.environment = muhit
	add_child(we)
	quyosh = DirectionalLight3D.new()
	quyosh.light_color = r[0]
	quyosh.light_energy = r[1]
	quyosh.rotation_degrees = Vector3(r[2], r[3], 0)
	quyosh.shadow_enabled = true
	quyosh.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	quyosh.directional_shadow_max_distance = 42.0
	quyosh.shadow_opacity = 0.7 if ob == "yomgir" else 0.95
	quyosh.shadow_blur = 1.6 if ob == "yomgir" else 0.8
	add_child(quyosh)

func _yomgir() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.75)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 1100
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf()))
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/yomgir.gdshader")
	yomgir = MultiMeshInstance3D.new()
	yomgir.multimesh = mm
	yomgir.material_override = m
	yomgir.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000))
	yomgir.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(yomgir)

func _process(dt: float) -> void:
	var k := get_viewport().get_camera_3d()
	for i in (ot_mat.size() if k else 0): ot_mat[i].set_shader_parameter("kam", k.global_position - k.global_basis.z * Vector3(1, 0, 1) * [26.0, 12.5][i])
	if not yomgir: return
	if k: yomgir.material_override.set_shader_parameter("kam", k.global_position)
	chaqmoq = maxf(0.0, chaqmoq - dt * 2.5)
	muhit.background_energy_multiplier = 1.0 + chaqmoq * (1.5 + sin(chaqmoq * 40.0))
	quyosh.light_energy = 0.75 + chaqmoq * 2.2
