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
	_tog(f)
	_ot(urug)
	_osmon(ob)
	if ob == "yomgir": _yomgir()

func _mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/yer.gdshader")
	m.set_shader_parameter("sh", SHOVQIN)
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

func _tog(f: FastNoiseLite) -> void: # uzoq tog'lar halqasi
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	var S := 240
	for r in 9:
		for i in S + 1:
			var a := TAU * i / S
			var R := 126.0 + r * 25.0 # ichki halqa maydon tagiga kiradi
			var p := Vector2(cos(a), sin(a)) * R
			var h := 0.0 if r == 0 else (5.0 + r * 6.5) * (0.7 + 0.9 * f.get_noise_2d(p.x * 0.7, p.y * 0.7) + 0.55 * (0.5 - absf(f.get_noise_2d(p.x * 2.2, p.y * 2.2))) + 0.18 * f.get_noise_2d(p.x * 7.0, p.y * 7.0))
			v.append(Vector3(p.x, h, p.y))
			c.append(Color(0, 0, 0))
			if r < 8 and i < S:
				var o := r * (S + 1) + i
				ix.append_array([o, o + S + 1, o + 1, o + 1, o + S + 1, o + S + 2])
	n.resize(v.size())
	n.fill(Vector3.ZERO)
	for t in range(0, ix.size(), 3):
		var q := (v[ix[t + 2]] - v[ix[t]]).cross(v[ix[t + 1]] - v[ix[t]])
		if q.y < 0.0: q = -q
		for k in 3: n[ix[t + k]] += q
	for i in n.size(): n[i] = n[i].normalized()
	_qosh(v, n, c, ix)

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

func _ot(urug: int) -> void: # 4x4 bo'lakka bo'lingan: ko'rinmaydigani chizilmaydi
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.13 * (i % 4)
		var y := Vector3(cos(a * 1.7), 0, sin(a * 1.7)) * 0.014
		var u := o + Vector3(cos(a) * 0.1, 0.2 + 0.07 * (i % 3), sin(a) * 0.1)
		for p: Array in [[o - y, 0.0], [o + y, 0.0], [u, 1.0]]:
			st.set_uv(Vector2(0, p[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(p[0])
	var mesh := st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shader/ot.gdshader")
	var tosh := SphereMesh.new()
	tosh.radius = 0.5
	tosh.height = 0.7
	tosh.radial_segments = 7
	tosh.rings = 3
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.36, 0.34, 0.31)
	tm.roughness = 0.9 - 0.4 * namlik
	var g := RandomNumberGenerator.new()
	g.seed = urug
	for q in 16:
		var ox := (q % 4) * 60.0 - 120.0
		var oz := int(q / 4.0) * 60.0 - 120.0
		var ts: Array[Transform3D] = []
		var tt: Array[Transform3D] = []
		for k in 900:
			var x := ox + g.randf() * 60.0
			var z := oz + g.randf() * 60.0
			if loy(x, z) > 0.25: continue
			var t := Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * g.randf_range(0.7, 1.7)), Vector3(x, bal(x, z) - 0.02, z))
			if k % 150 == 0: tt.append(Transform3D(t.basis * Basis.from_scale(Vector3(g.randf_range(0.4, 1.3), 0.6, 1.0)), t.origin))
			else: ts.append(t)
		_mm(mesh, mat, ts, 45.0)
		_mm(tosh, tm, tt, 140.0)

func _mm(mesh: Mesh, mat: Material, ts: Array[Transform3D], uzoq: float) -> void:
	if ts.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
		var s := 0.75 + 0.5 * fposmod(ts[i].origin.x * 1.7, 1.0)
		mm.set_instance_color(i, Color(s, s, s))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.visibility_range_end = uzoq + 42.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _osmon(ob: String) -> void:
	# [tepa, ufq, quyosh rangi, quyosh kuchi, burchak, tuman zichligi, muhit kuchi]
	var r: Array = {
		"yomgir": [Color(0.17, 0.2, 0.25), Color(0.42, 0.46, 0.5), Color(0.75, 0.82, 0.95), 0.8, -48.0, 0.0062, 0.9],
		"kunduz": [Color(0.2, 0.4, 0.7), Color(0.76, 0.76, 0.68), Color(1.0, 0.93, 0.78), 1.35, -42.0, 0.0028, 0.75],
		"shom": [Color(0.07, 0.1, 0.24), Color(0.62, 0.36, 0.27), Color(1.0, 0.66, 0.42), 0.85, -17.0, 0.0032, 0.8],
	}[ob]
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = r[0]
	sm.sky_horizon_color = r[1]
	sm.ground_horizon_color = r[1]
	sm.ground_bottom_color = r[1].darkened(0.5)
	sm.sky_curve = 0.12
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	muhit = Environment.new()
	muhit.background_mode = Environment.BG_SKY
	muhit.sky = sky
	muhit.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	muhit.ambient_light_energy = r[6]
	muhit.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	muhit.tonemap_exposure = 1.15
	muhit.fog_enabled = true
	muhit.fog_light_color = r[1]
	muhit.fog_density = r[5]
	muhit.fog_sky_affect = 0.25
	var we := WorldEnvironment.new()
	we.environment = muhit
	add_child(we)
	quyosh = DirectionalLight3D.new()
	quyosh.light_color = r[2]
	quyosh.light_energy = r[3]
	quyosh.rotation_degrees = Vector3(r[4], 145, 0)
	quyosh.shadow_enabled = true
	quyosh.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	quyosh.directional_shadow_max_distance = 48.0
	quyosh.shadow_opacity = 0.65 if ob == "yomgir" else 0.9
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
	if not yomgir: return
	var k := get_viewport().get_camera_3d()
	if k: yomgir.material_override.set_shader_parameter("kam", k.global_position)
	chaqmoq = maxf(0.0, chaqmoq - dt * 2.5)
	muhit.background_energy_multiplier = 1.0 + chaqmoq * (1.5 + sin(chaqmoq * 40.0))
	quyosh.light_energy = 0.75 + chaqmoq * 2.2
