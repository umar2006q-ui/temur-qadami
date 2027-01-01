extends SceneTree
# godot --headless --script asbob/latta_sinov.gd [-- <rasm.jpg>] : yiqilgan gavda fizikasi. Papka berilsa (xvfb-run bilan) ketma-ket kadrlarni chizadi
const Latta = preload("res://kod/latta.gd")
const J = preload("res://kod/jangchilar.gd")
var xato := 0
func _t(b: bool, m: String) -> void:
	if not b:
		xato += 1
		print("XATO: ", m)
func _initialize() -> void: _yur.call_deferred()
func _yur() -> void:
	var H = load("res://kod/holat.gd")
	H.s = H.YANGI.duplicate(true)
	var a := OS.get_cmdline_user_args()
	var nom := ["qilich", "nayza", "bahodir", "kamon"]
	var l := Latta.new()
	l.faol = 24
	for n: String in nom: l.qosh(n, J.model(n))
	var qiya := [0.0, 0.35, 0.0, 0.0]
	var pol := func(x: float, _y: float, _z: float) -> float: return 0.35 * (x - 4.5) if x > 4.5 and x < 9.0 else 0.0
	l.pol = pol
	var s := []
	seed(7)
	for k in 8:
		var n: String = nom[k % 4]
		var otda := k >= 6
		var yo := Vector3(1, 0, 0).rotated(Vector3.UP, k * 0.8) # zarba tomoni
		var x := k * 2.0
		var am := ["zarba1", 0.5, 1.0] if k == 2 else ["", 0.0, 0.0]
		s.append([l.boshla(self, n, Vector3(x, pol.call(x, 0, 0), 0), k * 1.3, 1.0, otda, 1.0 if otda else 0.3, 0.3, am, yo * (6.0 if otda else 1.5) + Vector3(0, 2.0, 0), yo * 2.5, Vector3.ZERO), yo])
	_t(s.all(func(q): return q[0] >= 0), "o'rin berilmadi")
	var mi: Array = []
	var V: SubViewport
	if a:
		V = SubViewport.new()
		V.size = Vector2i(1500, 330)
		V.own_world_3d = true
		V.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(V)
		var c := Camera3D.new()
		c.fov = 17.0
		V.add_child(c)
		c.look_at_from_position(Vector3(7, 4.5, 14), Vector3(7, 0.6, 0))
		c.keep_aspect = Camera3D.KEEP_WIDTH
		c.fov = 62.0
		var su := DirectionalLight3D.new()
		su.rotation = Vector3(-0.9, 0.5, 0)
		su.shadow_enabled = true
		V.add_child(su)
		var e := WorldEnvironment.new()
		e.environment = Environment.new()
		e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.environment.ambient_light_color = Color(0.6, 0.65, 0.7)
		e.environment.background_mode = Environment.BG_COLOR
		e.environment.background_color = Color(0.5, 0.6, 0.7)
		V.add_child(e)
		for q in [[Vector3(-3, 0, 0), 15.0, 0.0], [Vector3(6.75, 0.7875, 0), 4.77, atan(0.35)], [Vector3(16.5, 0, 0), 15.0, 0.0]]:
			var g := MeshInstance3D.new()
			g.mesh = PlaneMesh.new()
			g.mesh.size = Vector2(q[1], 8)
			g.position = q[0]
			g.rotation.z = q[2]
			g.material_override = StandardMaterial3D.new()
			g.material_override.albedo_color = Color(0.35, 0.4, 0.22)
			V.add_child(g)
		for k in 8:
			var m := MultiMesh.new()
			m.transform_format = MultiMesh.TRANSFORM_3D
			m.use_colors = true
			m.use_custom_data = true
			m.mesh = J.model(nom[k % 4])
			m.instance_count = 1
			var j: Latta.Jism = l.jism[s[k][0]]
			m.set_instance_transform(0, Transform3D(Basis(Vector3.UP, j.yon), j.t))
			m.set_instance_color(0, Color(0, 0, 4 + k % 2, 0.8 + k * 0.05))
			m.set_instance_custom_data(0, Color(0, 0, 0, 2 + s[k][0]))
			var i := MultiMeshInstance3D.new()
			i.multimesh = m
			i.material_override = J.material(nom[k % 4], 0.0)
			i.material_override.set_shader_parameter("latta", l.tex)
			V.add_child(i)
	var kadr: Array[Image] = []
	var us := 0
	for n in 480:
		if a and n in [0, 12, 24, 40, 60, 100, 200, 470]:
			for i in 2: await RenderingServer.frame_post_draw
			kadr.append(V.get_texture().get_image())
		var u := Time.get_ticks_usec()
		l.yur(1.0 / 60.0)
		if n < 60: us += Time.get_ticks_usec() - u
	for q in s:
		var j: Latta.Jism = l.jism[q[0]]
		var n := "%d: " % q[0]
		for k in 16: _t(j.p[k].is_finite(), n + "son buzildi")
		_t(j.tinch >= 15 and j.sek < 7.0, n + "tinchimadi %.1f s" % j.sek)
		for k in 16:
			var w := j.t + j.p[k]
			_t(w.y > pol.call(w.x, 0, 0) - 0.02, n + "yerga kirdi %d" % k)
		var w := j.t + j.p[0]
		_t(w.y - pol.call(w.x, 0, 0) < 0.5, n + "yiqilmadi %.2f" % (w.y - pol.call(w.x, 0, 0)))
		_t(j.p[1].y - j.p[0].y < 0.35, n + "o'tirib qoldi %.2f" % (j.p[1].y - j.p[0].y))
		if q[0] != 3: _t(j.p[1].dot(q[1]) > 0.1, n + "zarba tomonga yiqilmadi %.2f" % j.p[1].dot(q[1]))
		for x in Latta.TAYOQ.size() - 1:
			var d: float = j.p[Latta.TAYOQ[x][0]].distance_to(j.p[Latta.TAYOQ[x][1]]) / j.uz[x]
			_t(absf(d - 1.0) < 0.08, n + "cho'zildi %s %.2f" % [Latta.TAYOQ[x], d])
	print("latta: bitta gavda %.0f mks/qadam, xato %d" % [us / 480.0, xato])
	if a:
		var r := Image.create_empty(1500, 330 * kadr.size(), false, kadr[0].get_format())
		for k in kadr.size(): r.blit_rect(kadr[k], Rect2i(0, 0, 1500, 330), Vector2i(0, 330 * k))
		r.save_jpg(a[0], 0.9)
	quit(mini(xato, 1))
