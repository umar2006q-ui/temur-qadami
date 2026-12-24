extends Node3D
# Ko'p jangchini MultiMesh bilan chizadi: 0 yaqin, 1 o'rta, 2 uzoq, 3 juda uzoq model
const Siqiq = preload("res://kod/siqiq.gd")
const M := {
	"otliq": [preload("res://model/otliq.glb"), preload("res://model/otliq_orta.glb"), preload("res://model/otliq_uzoq.glb"), preload("res://model/otliq_olis.glb")],
	"kamonchi": [preload("res://model/kamonchi.glb"), preload("res://model/kamonchi_orta.glb"), preload("res://model/kamonchi_uzoq.glb"), preload("res://model/kamonchi_olis.glb")],
	"piyoda": [preload("res://model/piyoda.glb"), preload("res://model/piyoda_orta.glb"), preload("res://model/piyoda_uzoq.glb"), preload("res://model/piyoda_olis.glb")],
	"piyodak": [preload("res://model/piyodak.glb"), preload("res://model/piyodak_orta.glb"), preload("res://model/piyodak_uzoq.glb"), preload("res://model/piyodak_olis.glb")],
	"tuya": [preload("res://model/tuya.glb"), preload("res://model/tuya_orta.glb"), preload("res://model/tuya_uzoq.glb"), preload("res://model/tuya_olis.glb")],
	"qoy": [preload("res://model/qoy.glb"), preload("res://model/qoy_orta.glb"), preload("res://model/qoy_uzoq.glb"), preload("res://model/qoy_olis.glb")],
	"echki": [preload("res://model/echki.glb"), preload("res://model/echki_orta.glb"), preload("res://model/echki_uzoq.glb"), preload("res://model/echki_olis.glb")],
	"dehqon": [preload("res://model/dehqon.glb"), preload("res://model/dehqon_orta.glb"), preload("res://model/dehqon_uzoq.glb"), preload("res://model/dehqon_olis.glb")],
	"ayol": [preload("res://model/ayol.glb"), preload("res://model/ayol_orta.glb"), preload("res://model/ayol_uzoq.glb"), preload("res://model/ayol_olis.glb")],
	"sigir": [preload("res://model/sigir.glb"), preload("res://model/sigir_orta.glb"), preload("res://model/sigir_uzoq.glb"), preload("res://model/sigir_olis.glb")],
	"it": [preload("res://model/it.glb"), preload("res://model/it_orta.glb"), preload("res://model/it_uzoq.glb"), preload("res://model/it_olis.glb")],
	"tovuq": [preload("res://model/tovuq.glb"), preload("res://model/tovuq_orta.glb"), preload("res://model/tovuq_uzoq.glb"), preload("res://model/tovuq_olis.glb")],
	"xoroz": [preload("res://model/xoroz.glb"), preload("res://model/xoroz_orta.glb"), preload("res://model/xoroz_uzoq.glb"), preload("res://model/xoroz_olis.glb")],
	"temur": [preload("res://model/temur.glb")],
	"temurp": [preload("res://model/temurp.glb")], # otdan tushgan Temur
}
const FUQARO := {"savdogar": "otliq", "yolovchi": "dehqon", "ayol": "ayol", "bola": "dehqon", "qiz": "ayol", "ketmonchi": "dehqon"} # qurolsiz odamlar askar modelidan: shader chopon va salla kiygizadi
const KIM := {"ayol": 1.0, "bola": 2.0, "ketmonchi": 3.0, "qiz": 4.0}
const HAYVON := {"sigir": Vector3(0.60, 0.72, 0.3), "it": Vector3(0.33, 0.24, 0.3), "tovuq": Vector3(0.10, 0.0, 0.3), "xoroz": Vector3(0.12, 0.0, 0.0), "tuya": Vector3(1.22, 0.77, 0.12), "qoy": Vector3(0.36, 0.35, 0.12), "echki": Vector3(0.41, 0.38, 0.25)}
const DUM := {"sigir": Vector4(0.72, 1.28, 0.42, 0.92), "it": Vector4(0.29, 0.50, 0.0, 0.5), "tuya": Vector4(0.80, 1.65, 0.0, 0.45), "qoy": Vector4(0.40, 0.66, 0.35, 1.25), "echki": Vector4(0.41, 0.68, -0.5, 1.25)} # dum ildizi z va y, tabiiy osilishi, o't yeganda bo'yin egilishi
const RANG := {0: Color(0.07, 0.16, 0.42), 1: Color(0.46, 0.07, 0.05), 2: Color(0.08, 0.3, 0.16)}
const CHEGARA := [[6.0, 20.0, 50.0], [8.0, 26.0, 66.0], [8.5, 27.0, 72.0]] # grafika sozlamasi bo'yicha model almashadigan masofalar
const Yer = preload("res://kod/yer.gd")
const H = preload("res://kod/holat.gd")
static var lod := 1.0 # telefon ulgurmasa batafsil modellar yaqinroqda almashadi (kod/asosiy.gd)
var asl := Vector2.ZERO: # ochiq dunyoda sanoq boshi Temur bilan yuradi: soya aniq, uzoqda titramaydi
	set(v):
		asl = v
		position = Vector3(v.x, 0, v.y)
var mat := {} # tur -> material
var qat := {} # kalit -> [MultiMesh, bufer, soni, soya MultiMesh]

static var _yur: ImageTexture
static func _yurish() -> ImageTexture: # malumot/yurish.json (asbob/yurish.py): haqiqiy ot qadami, yo'rtishi va chopishi
	if not _yur:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://malumot/yurish.json"))
		var im := Image.create_empty(32, 15, false, Image.FORMAT_RGBAH)
		for i in 3:
			for q in 5:
				for f in 32:
					var b: Array = d[["qadam", "yort", "chop"][i]][q][f]
					im.set_pixel(f, i * 5 + q, Color(b[0], b[1], b[2], b[3]))
		_yur = ImageTexture.create_from_image(im)
	return _yur

static func material(tur: String, rang: int, namlik: float) -> ShaderMaterial:
	var asli: String = FUQARO.get(tur, tur)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shader/jangchi.gdshader")
	mat.set_shader_parameter("rasm", Siqiq.rasm("jangchi.png"))
	mat.set_shader_parameter("qiya", Siqiq.rasm("jangchi_n.png"))
	mat.set_shader_parameter("orm", Siqiq.rasm("jangchi_o.png"))
	mat.set_shader_parameter("yurish", _yurish())
	mat.set_shader_parameter("temur", 1.0 if tur.begins_with("temur") else 0.0)
	mat.set_shader_parameter("jamoa", RANG[rang])
	mat.set_shader_parameter("namlik", namlik)
	mat.set_shader_parameter("kamonchi", 1.0 if tur in ["kamonchi", "piyodak"] else 0.0)
	mat.set_shader_parameter("piyoda", 1.0 if asli.begins_with("piyoda") or asli in ["dehqon", "ayol"] or tur == "temurp" else 0.0)
	mat.set_shader_parameter("fuqaro", 1.0 if FUQARO.has(tur) else 0.0)
	mat.set_shader_parameter("kim", KIM.get(tur, 0.0))
	mat.set_shader_parameter("sovutli", 0.62 if tur in ["otliq", "piyoda"] else 0.35)
	mat.set_shader_parameter("hayvon", HAYVON.get(tur, Vector3.ZERO))
	mat.set_shader_parameter("dum", DUM.get(tur, Vector4.ZERO))
	return mat

func qosh(tur: String, rang: int, sigim: int, namlik: float) -> void:
	var asli: String = FUQARO.get(tur, tur)
	for u in M[asli].size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = Yer.mesh_ol(M[asli][u])
		mm.instance_count = sigim
		mm.visible_instance_count = 0
		var mt := material(tur, rang, namlik)
		mat[tur] = mt
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mt
		mi.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 260, 400))
		if FUQARO.has(tur): mi.name = tur + str(u)
		add_child(mi)
		var sy: MultiMesh = null # soyani bir pog'ona yengil model tashlaydi: ko'zga farqi yo'q, ish ancha kam
		if M[asli].size() > 1:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if u < 2 and not (u == 1 and H.s.grafika == 0):
				sy = mm.duplicate()
				sy.mesh = Yer.mesh_ol(M[asli][u + 1])
				var si := MultiMeshInstance3D.new()
				si.multimesh = sy
				si.material_override = mt
				si.custom_aabb = mi.custom_aabb
				si.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				add_child(si)
		var b := PackedFloat32Array()
		b.resize(sigim * 20)
		qat["%s%d%d" % [tur, rang, u]] = [mm, b, 0, sy]

static func qadam(v: float) -> float: # shu tezlikda soniyasiga necha to'liq qadam: sekin yurganda qadam qisqa
	return v / (0.95 + 0.33 * minf(v, 12.5) + 0.14 * maxf(0.0, v - 12.5))

static func odam(v: float, bo := 1.0, tola := 4.4) -> float: # piyodaning qadami: tovon sirpanmaydi (shader/jangchi.gdshader odam_oyoq)
	var t := v / tola
	return v / (2.0 * bo * lerpf(1.14 * clampf(0.5 + t * 1.56, 0.5, 1.0), 2.9, smoothstep(0.5, 0.75, t)))

static func tort(tur: String, v: float, tola: float, bo := 1.0) -> float: # to'rt oyoqli hayvon (va tovuq) qadami
	var s := smoothstep(0.3, 0.9, minf(1.0, v / tola))
	return v * lerpf(0.64, 0.36, s) / (2.0 * bo * HAYVON[tur].x * tan(lerpf(0.36, 0.62, s)))

static func buril(b: float, farq: float, bur: float, v: float, dt: float) -> float: # og'ir gavda birdan burilmaydi: tez chopganda burilish sekin boshlanadi va sekin tugaydi
	return move_toward(b, clampf(farq * 5.0, -bur, bur), lerpf(14.0, 5.0, minf(1.0, v / 18.0)) * dt)

static func chok(dv: float) -> float: # tezlanishdan (m/s2) gavda og'ishi: to'xtaganda orqa oyoqlariga o'tiradi, tezlanganda old tomoni ko'tariladi
	return minf(-dv * 0.011, 0.085) if dv < 0.0 else minf(dv * 0.006, 0.03)

static func daraja(uz: float) -> int:
	var c: Array = CHEGARA[H.s.grafika]
	uz /= lod
	return 0 if uz < c[0] else (1 if uz < c[1] else (2 if uz < c[2] else 3))

func olka(o: float) -> void: # qurolsiz odamlar kiyimi: 0 Turon, 1 dasht, 2 janub, 3 Xitoy
	for t: String in FUQARO: for u in 4: if has_node(NodePath(t + str(u))): get_node(NodePath(t + str(u))).material_override.set_shader_parameter("olka", o)

func boshla() -> void:
	for q: Array in qat.values(): q[2] = 0

func chiz(kalit: String, daraja_: int, x: float, y: float, z: float, yon: float, olcham: float, qx: float, qz: float,
		rang: float, faza: float, tez: float, zarba: float, olim: float) -> void:
	var q: Array = qat[kalit + str(daraja_)]
	var o: int = q[2] * 20
	var b: PackedFloat32Array = q[1]
	if o >= b.size(): return
	q[2] += 1
	var c := cos(yon) * olcham
	var s := sin(yon) * olcham
	b[o] = c
	b[o + 2] = s
	b[o + 3] = x - asl.x
	b[o + 4] = c * qx - s * qz # yer qiyaligi
	b[o + 5] = olcham
	b[o + 6] = s * qx + c * qz
	b[o + 7] = y
	b[o + 8] = -s
	b[o + 10] = c
	b[o + 11] = z - asl.y
	b[o + 12] = 1.0
	b[o + 13] = 1.0
	b[o + 14] = 1.0
	b[o + 15] = rang # har askarga xos son: ot tusi shundan
	b[o + 16] = faza
	b[o + 17] = tez
	b[o + 18] = zarba
	b[o + 19] = olim

func tugat() -> void:
	for q: Array in qat.values():
		if q[2]: q[0].buffer = q[1] # bo'sh turlar videokartaga yuborilmaydi
		q[0].visible_instance_count = q[2]
		if not q[3]: continue
		if q[2]: q[3].buffer = q[1]
		q[3].visible_instance_count = q[2]
