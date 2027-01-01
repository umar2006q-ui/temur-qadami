extends MultiMeshInstance3D
# Otishdagi chang, olovli o'q tutuni va tushgan joydagi uchqun: hammasi bitta chizishda
var soni := 0
var _l: Array = [] # [joy, tezlik, yosh, umr, boshidagi kengligi, oxirgi kengligi, rang]

func _init(n := 96) -> void:
	soni = n
	if not _rasm: _rasm = _bulut()
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.billboard_keep_scale = true
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.vertex_color_use_as_albedo = true
	mt.albedo_texture = _rasm
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = mt
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = q
	multimesh.instance_count = n
	multimesh.visible_instance_count = 0
	custom_aabb = AABB(Vector3(-160, -20, -160), Vector3(320, 90, 320))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static var _rasm: Texture2D
static func _bulut() -> Texture2D: # yumaloq dog' emas, bulut parchasi: cheti notekis, ichi och-to'q
	var f := FastNoiseLite.new()
	f.seed = 7
	f.frequency = 0.045
	var r := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64: for x in 64:
		var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
		var n := f.get_noise_2d(x, y) * 0.5 + 0.5
		r.set_pixel(x, y, Color(Color.WHITE * (0.72 + n * 0.5), smoothstep(1.0, 0.25, d + (n - 0.5) * 1.1) * smoothstep(1.0, 0.8, d)))
	return ImageTexture.create_from_image(r)

func qosh(p: Vector3, v: Vector3, umr: float, k0: float, k1: float, c: Color) -> void:
	if _l.size() >= soni: _l.pop_front() # eng eskisi joy beradi
	_l.append([p, v, 0.0, umr, k0, k1, c])

func yur(dt: float, shamol := Vector3(0.5, 0.0, 0.2)) -> void:
	for i in range(_l.size() - 1, -1, -1):
		var x: Array = _l[i]
		x[2] += dt
		if x[2] >= x[3]:
			_l.remove_at(i)
			continue
		x[1] *= exp(-1.6 * dt)
		x[0] += (x[1] + shamol) * dt
	for i in _l.size():
		var x: Array = _l[i]
		var t: float = x[2] / x[3]
		multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * lerpf(x[4], x[5], sqrt(t))), x[0]))
		multimesh.set_instance_color(i, Color(x[6], x[6].a * (1.0 - t) * minf(1.0, x[2] * 14.0)))
	multimesh.visible_instance_count = _l.size()
