extends Node3D
# Haqiqiy qattiq jismlar (Jolt): devor bo'laklari, darvoza taxtalari, tushib qolgan qalqon va qurollar.
# Bir-biriga, yerga, devorga va Temurning otiga uriladi, uyilib qoladi. Hammasi MultiMesh bilan chiziladi.
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
var yer: Node3D
var tur := {} # nom -> [MultiMesh, shakllar, og'irlik, jismlar, navbat, sig'im]
var suruv := {} # Temur va yaqin jangchilar -> ularning ko'rinmas tanasi: yo'lidagi jismlarni suradi
var bosh_suruv: Array[AnimatableBody3D] = []
var devor: StaticBody3D

func _ready() -> void:
	var y := StaticBody3D.new() # yer: ko'rinadigan yuzaning aynan o'zi
	var u := PackedVector3Array()
	for j in Yer.N - 1:
		for i in Yer.N - 1:
			var p: Array[Vector3] = []
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				p.append(Vector3((i + d.x) * Yer.K - Yer.YARIM, yer.bal_m[(j + d.y) * Yer.N + i + d.x], (j + d.y) * Yer.K - Yer.YARIM))
			u.append_array([p[0], p[1], p[2], p[0], p[2], p[3]])
	var s := ConcavePolygonShape3D.new()
	s.set_faces(u)
	s.backface_collision = true
	_shakl(y, s, Transform3D())
	add_child(y)
	devor = StaticBody3D.new()
	add_child(devor)
	var bor := {}
	for l: Array in yer.tos.kat.values():
		for t: Array in l:
			if bor.has(t[0]): continue
			bor[t[0]] = true
			var h := minf(t[5] - yer.bal(t[0].x, t[0].y), 12.0) + 1.0
			quti("", Vector3(t[0].x, yer.bal(t[0].x, t[0].y) - 1.0 + h / 2.0, t[0].y), Vector3(t[1] * 2.0, h, (t[2] if t[2] > 0.0 else t[1]) * 2.0), atan2(t[4], t[3]), t[2] <= 0.0)
	for k in 14:
		var b := AnimatableBody3D.new()
		b.sync_to_physics = false
		b.collision_layer = 0
		b.collision_mask = 0
		_shakl(b, BoxShape3D.new(), Transform3D(Basis(), Vector3(0, 0.9, 0)))
		add_child(b)
		bosh_suruv.append(b)

# Har kadrda: kim -> [joyi, burilishi, piyodami]. Bo'shagan tana boshqasiga o'tganda jismlarni otib yubormasligi uchun bir qadam o'chiq turadi
func sur(kimlar: Dictionary) -> void:
	for kim in suruv.keys():
		if kimlar.has(kim): continue
		suruv[kim].collision_layer = 0
		bosh_suruv.append(suruv[kim])
		suruv.erase(kim)
	for kim in kimlar:
		var x: Array = kimlar[kim]
		var b: AnimatableBody3D = suruv.get(kim)
		if not b:
			if bosh_suruv.is_empty(): continue
			b = bosh_suruv.pop_front()
			suruv[kim] = b
			b.set_meta("q", Engine.get_physics_frames())
		elif b.collision_layer == 0 and Engine.get_physics_frames() > b.get_meta("q") + 1: b.collision_layer = 1
		b.get_child(0).shape.size = Vector3(0.5, 1.7, 0.5) if x[2] else Vector3(0.8, 1.7, 2.3)
		b.transform = Transform3D(Basis(Vector3.UP, x[1]), x[0])

static func _shakl(o: CollisionObject3D, s: Shape3D, t: Transform3D) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = s
	c.transform = t
	o.add_child(c)
	return c

func quti(nom: String, p: Vector3, o: Vector3, a := 0.0, dum := false) -> void: # qimirlamaydigan to'siq; nomi bilan keyin olinadi
	var s: Shape3D
	if dum:
		s = CylinderShape3D.new()
		s.radius = o.x / 2.0
		s.height = o.y
	else:
		s = BoxShape3D.new()
		s.size = o
	var c := _shakl(devor, s, Transform3D(Basis(Vector3.UP, a), p))
	if nom: c.set_meta("nom", nom)

func ol(nom: String) -> void:
	for c in devor.get_children(): if c.get_meta("nom", "") == nom: c.queue_free()
	for t: Array in tur.values(): for b: RigidBody3D in t[3]: b.sleeping = false # tayanchi ketgan bo'lishi mumkin

func yangi(nom: String, mesh: Mesh, mat: Material, og: float, sigim: int, olchamlar := [1.0]) -> void:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.use_custom_data = true
	m.mesh = mesh
	m.instance_count = sigim
	m.visible_instance_count = 0
	var i := MultiMeshInstance3D.new()
	i.multimesh = m
	i.material_override = mat
	i.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 120, 400))
	add_child(i)
	var asl := mesh.create_convex_shape(true, true)
	var sh := []
	for o: float in olchamlar:
		var s := ConvexPolygonShape3D.new()
		var p: PackedVector3Array = asl.points
		for k in p.size(): p[k] *= o
		s.points = p
		sh.append([o, s])
	tur[nom] = [m, sh, og, [], 0, sigim]

func tashla(nom: String, t: Transform3D, v: Vector3, w: Vector3, o := 0) -> void:
	var q: Array = tur[nom]
	var b: RigidBody3D
	if q[3].size() < q[5]:
		b = RigidBody3D.new()
		b.collision_layer = 2
		b.collision_mask = 3
		_shakl(b, q[1][0][1], Transform3D())
		b.physics_material_override = PhysicsMaterial.new()
		b.physics_material_override.friction = 0.8
		b.physics_material_override.bounce = 0.12
		b.angular_damp = 0.6
		b.set_meta("k", q[3].size())
		add_child(b)
		q[3].append(b)
	else:
		b = q[3][q[4]] # eng eskisi o'rniga
		q[4] = (q[4] + 1) % q[5]
	var e: float = q[1][o][0]
	b.get_child(0).shape = q[1][o][1]
	b.mass = maxf(0.5, q[2] * e * e * e)
	b.continuous_cd = v.length() > 12.0
	b.sleeping = false
	b.global_transform = t
	b.linear_velocity = v
	b.angular_velocity = w
	b.set_meta("e", e)
	b.set_meta("a", t)
	b.set_meta("b", t)
	b.set_meta("tur", 0)
	q[0].visible_instance_count = q[3].size()
	q[0].set_instance_color(b.get_meta("k"), Color(1, 1, 1, randf()))
	q[0].set_instance_custom_data(b.get_meta("k"), Color(0, 0, 0, 0))
	_yoz(q[0], b, t)

func _yoz(m: MultiMesh, b: RigidBody3D, t: Transform3D) -> void:
	m.set_instance_transform(b.get_meta("k"), Transform3D(t.basis.orthonormalized().scaled(Vector3.ONE * b.get_meta("e")), t.origin))

func _physics_process(_dt: float) -> void:
	for q: Array in tur.values():
		for b: RigidBody3D in q[3]:
			if b.sleeping and b.get_meta("tur") > 1: continue
			b.set_meta("tur", b.get_meta("tur") + 1 if b.sleeping else 0)
			b.set_meta("a", b.get_meta("b"))
			b.set_meta("b", b.global_transform)
			if b.position.y < -30.0: b.freeze = true

func _process(_dt: float) -> void: # 120 kadrda ham silliq: ikki fizika qadami orasi
	var f := Engine.get_physics_interpolation_fraction()
	for q: Array in tur.values():
		for b: RigidBody3D in q[3]:
			if b.get_meta("tur") < 2: _yoz(q[0], b, (b.get_meta("a") as Transform3D).interpolate_with(b.get_meta("b"), f))

# Askar modelidan bitta buyumni (qalqon, qilich) ajratib oladi: markazi o'rtasida
static func buyum(m: Mesh, guruh: int) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var u2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var yangi_ix := PackedInt32Array()
	for k in range(0, ix.size(), 3):
		if int(u2[ix[k]].x + 0.5) / 32 == guruh: yangi_ix.append_array([ix[k], ix[k + 1], ix[k + 2]])
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var o := AABB(v[yangi_ix[0]], Vector3.ZERO)
	for k in yangi_ix: o = o.expand(v[k])
	for k in yangi_ix:
		s.set_normal(a[Mesh.ARRAY_NORMAL][k])
		s.set_uv(a[Mesh.ARRAY_TEX_UV][k])
		s.set_uv2(Vector2.ZERO) # shader uni qimirlatmaydi
		s.set_color(Color(0, 0, 0))
		s.add_vertex(v[k] - o.get_center())
	s.index()
	s.generate_tangents()
	return s.commit()
