extends SceneTree
# Uzoqdagi saflar surati: xvfb-run -a godot --rendering-driver opengl3 --script asbob/lashkar.gd  -> rasm/lashkar.png
# 8 ustun = kameraga nisbatan burilishi (45 daraja), qatorlar: biz turgan, chopishning 6 lahzasi; dushman shu yettitasi; oxirgi qator tepadan (2 jamoa x 3 holat)
const EN := 192
const BO := 96
func _initialize() -> void: _y.call_deferred()
func _y() -> void:
	var J = load("res://kod/jangchilar.gd")
	load("res://kod/holat.gd").s.grafika = 2
	var v := SubViewport.new()
	v.size = Vector2i(EN, BO) * 4
	v.transparent_bg = true
	v.own_world_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE
	e.environment.ambient_light_energy = 0.8
	v.add_child(e)
	var q := DirectionalLight3D.new()
	q.rotation = Vector3(-1.1, 0.5, 0)
	q.light_energy = 0.7
	v.add_child(q)
	var j = J.new()
	v.add_child(j)
	for t in 2: for tur in ["otliq", "kamonchi"]: j.qosh(tur, t, 12, 0.0)
	var k := Camera3D.new()
	k.projection = Camera3D.PROJECTION_ORTHOGONAL
	k.keep_aspect = Camera3D.KEEP_WIDTH
	k.size = 14.0
	v.add_child(k)
	k.make_current()
	var chiq := Image.create_empty(EN * 8, BO * 15, false, Image.FORMAT_RGBA8)
	for r in 15:
		for u in (8 if r < 14 else 6):
			var tepa := r == 14
			var jam := int(r / 7.0) if not tepa else int(u / 3.0)
			var hol := r % 7 if not tepa else (u % 3) * 3 - (2 if u % 3 else 0)
			var a := 0.0 if tepa else u * TAU / 8.0
			for kd in 3:
				j.boshla()
				for i in 10:
					var p := Vector2(((i % 5) - 2) * 2.35 + sin(i * 5.1) * 0.3, (int(i / 5.0) - 0.5) * 3.9 + cos(i * 3.7) * 0.2).rotated(-a)
					j.chiz(("otliq" if i % 4 else "kamonchi") + str(jam), 1, p.x, 0, p.y, a, 1.0, 0, 0, 0.72 + fmod(i * 0.0831 + 0.11, 0.43), 0.0 if hol == 0 else i * 0.37 + (hol - 1) / 6.0, 1.35 if hol else 0.0, 0.0, 0.0)
				j.tugat()
				if tepa: k.look_at_from_position(Vector3(0, 30, 0), Vector3.ZERO, Vector3(0, 0, -1))
				else: k.look_at_from_position(Vector3(0, 2.3 + 5.0, 30), Vector3(0, 2.3, 0)) # pastki cheti yerdan 1.2 m pastda
				await process_frame
			await RenderingServer.frame_post_draw
			var im := v.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.fix_alpha_edges()
			im.resize(EN, BO, Image.INTERPOLATE_LANCZOS)
			chiq.blit_rect(im, Rect2i(0, 0, EN, BO), Vector2i(u * EN, r * BO))
	chiq.fix_alpha_edges()
	chiq.save_png("res://rasm/lashkar.png")
	quit()
