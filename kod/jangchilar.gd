extends Node3D
# Ko'p jangchini MultiMesh bilan chizadi: 0 yaqin, 1 o'rta, 2 uzoq, 3 juda uzoq model
const Siqiq = preload("res://kod/siqiq.gd")
const Mato = preload("res://kod/mato.gd")
const M := { # hayvonlar: eski shader (shader/jangchi.gdshader)
	"tuya": [preload("res://model/tuya.glb"), preload("res://model/tuya_orta.glb"), preload("res://model/tuya_uzoq.glb"), preload("res://model/tuya_olis.glb")],
	"qoy": [preload("res://model/qoy.glb"), preload("res://model/qoy_orta.glb"), preload("res://model/qoy_uzoq.glb"), preload("res://model/qoy_olis.glb")],
	"echki": [preload("res://model/echki.glb"), preload("res://model/echki_orta.glb"), preload("res://model/echki_uzoq.glb"), preload("res://model/echki_olis.glb")],
	"sigir": [preload("res://model/sigir.glb"), preload("res://model/sigir_orta.glb"), preload("res://model/sigir_uzoq.glb"), preload("res://model/sigir_olis.glb")],
	"it": [preload("res://model/it.glb"), preload("res://model/it_orta.glb"), preload("res://model/it_uzoq.glb"), preload("res://model/it_olis.glb")],
	"tovuq": [preload("res://model/tovuq.glb"), preload("res://model/tovuq_orta.glb"), preload("res://model/tovuq_uzoq.glb"), preload("res://model/tovuq_olis.glb")],
	"xoroz": [preload("res://model/xoroz.glb"), preload("res://model/xoroz_orta.glb"), preload("res://model/xoroz_uzoq.glb"), preload("res://model/xoroz_olis.glb")],
}
# Odamlar: tur -> [otdami, modellari, qurolsizmi, bo'y tuzatmasi]. Modellar: asbob/odam/, model/odam/*.res
const ODAM := {
	"otliq": [true, ["qilich", "bahodir", "nayza"], false, 1.0], "kamonchi": [true, ["chavandoz", "kamon"], false, 1.0],
	"piyoda": [false, ["nayza", "qilich", "bahodir"], false, 1.0], "piyodak": [false, ["kamon", "chavandoz"], false, 1.0],
	"savdogar": [true, ["savdogar"], true, 1.0], "yolovchi": [false, ["dehqon", "savdogar", "temirchi", "bobo", "chopon"], true, 1.0],
	"ketmonchi": [false, ["dehqon"], true, 1.0], "ayol": [false, ["ona", "qiz"], true, 1.0], "kanizak": [false, ["ona"], true, 1.0], "mahram": [false, ["savdogar"], true, 1.0], "qiz": [false, ["qiz"], true, 1.0], "bola": [false, ["bola"], true, 1.35],
	"temur": [true, ["temur"], false, 1.0], "temurp": [false, ["temur"], false, 1.0],
	"amir": [false, ["amir"], false, 1.0], "vazir": [false, ["vazir"], true, 1.0], "olim": [false, ["olim"], true, 1.0], "nogora": [false, ["nogora"], true, 1.0], "temirchi": [false, ["temirchi"], true, 1.0], "bobo": [false, ["bobo"], true, 1.0], "chopon": [false, ["chopon"], true, 1.0],
	"usmonli": [false, ["usmonli"], true, 1.0], "xitoy": [false, ["xitoy"], true, 1.0], "mogul": [false, ["mogul"], true, 1.0], "sarkarda": [true, ["amir"], false, 1.0], "elchi": [true, ["usmonli", "xitoy", "mogul"], true, 1.0],
}
const FUQARO := ["savdogar", "dehqon", "temirchi", "bobo", "chopon", "ona", "qiz", "bola"]
const RANG := {0: Color(0.07, 0.16, 0.42), 1: Color(0.46, 0.07, 0.05), 2: Color(0.08, 0.3, 0.16)}
const KLIP := ["tik", "yur", "yugur", "sakra", "yiqil", "zarba1", "zarba2", "qalqon", "ottik", "otyur", "otyort", "otchop", "otzarba", "otsakra", "min", "otyiqil", "ish", "gap", "otir", "qin", "chok", "otyel", "otzarba2", "otzarba3", "ottoxta"]
const KLIP_OT := ["tik", "qadam", "yort", "chop", "sakra", "yiqil", "otla", "sapchi", "yeldir", "toxta"]
const HAYVON := {"sigir": Vector3(0.60, 0.72, 0.3), "it": Vector3(0.33, 0.24, 0.3), "tovuq": Vector3(0.10, 0.0, 0.3), "xoroz": Vector3(0.12, 0.0, 0.0), "tuya": Vector3(1.22, 0.77, 0.12), "qoy": Vector3(0.36, 0.35, 0.12), "echki": Vector3(0.41, 0.38, 0.25)}
const DUM := {"sigir": Vector4(0.72, 1.28, 0.42, 0.92), "it": Vector4(0.29, 0.50, 0.0, 0.5), "tuya": Vector4(0.80, 1.65, 0.0, 0.45), "qoy": Vector4(0.40, 0.66, 0.35, 1.25), "echki": Vector4(0.41, 0.68, -0.5, 1.25)} # dum ildizi z va y, tabiiy osilishi, o't yeganda bo'yin egilishi
const CHEGARA := [[4.0, 15.0, 40.0], [5.5, 19.0, 52.0], [7.0, 24.0, 64.0]] # grafika sozlamasi bo'yicha model almashadigan masofalar
const Yer = preload("res://kod/yer.gd")
const H = preload("res://kod/holat.gd")
static var lod := 1.0 # telefon ulgurmasa batafsil modellar yaqinroqda almashadi (kod/asosiy.gd)
var asl := Vector2.ZERO: # ochiq dunyoda sanoq boshi Temur bilan yuradi: soya aniq, uzoqda titramaydi
	set(v):
		asl = v
		position = Vector3(v.x, 0, v.y)
var mat := {} # tur -> material
var qat := {} # kalit -> [MultiMesh, bufer, soni, soya MultiMesh]

# Keyingi bitta chiz() uchun qo'shimcha harakat (nomi, fazasi 0..1, kuchi 0..1); chizilgach o'chadi
var odam_amal := ["", 0.0, 0.0]
var ot_amal := ["", 0.0, 0.0]
var yashir := false # qo'lidagi quroli ko'rinmaydi; Temurda qilich belidagi qinda
var yot := Vector2.ZERO # x burilishda ichkariga yotishi, y to'xtaganda orqasiga o'tirishi; oyoqlar joyida qoladi
var boyin := 0.0 # burilish -1..1 (+ chapga): ot bo'ynini, chavandoz gavdasini shu tomonga buradi
var mato: Mato # Temurning plashi
var shamol := Vector3(1.6, 0.0, 1.2)
var kal := {} # kalit -> [ODAM qatori, jamoa]

static func model(nom: String) -> ArrayMesh: return load("res://model/odam/%s.res" % nom)

static func material(nom: String, namlik: float) -> ShaderMaterial: # nom: model/odam dagi model; "temur_ot" - Temurning oti
	var asl_ := "ot" if nom == "temur_ot" else nom
	var m := model(asl_)
	var mt := ShaderMaterial.new()
	mt.shader = preload("res://shader/odam.gdshader")
	mt.set_shader_parameter("rasm", Siqiq.rasm("o_%s.jpg" % asl_))
	mt.set_shader_parameter("qiya", Siqiq.rasm("o_%s_n.jpg" % asl_))
	mt.set_shader_parameter("orm", Siqiq.rasm("o_%s_o.jpg" % asl_))
	var t: Texture2D = m.get_meta("suyak")
	mt.set_shader_parameter("suyak", t)
	mt.set_shader_parameter("olch", Vector2(t.get_size()))
	mt.set_shader_parameter("asos", m.get_meta("asos"))
	var ot := asl_ == "ot"
	var bor: Array = m.get_meta("klip")
	var k := PackedInt32Array()
	k.resize(28)
	for i in 28:
		var hamma: Array = KLIP_OT if ot else KLIP
		if i < hamma.size(): k[i] = maxi(0, bor.find(hamma[i] if hamma[i] in bor or not hamma[i].begins_with("otzarba") else "otzarba")) # kamonchida zarba bitta
	mt.set_shader_parameter("klip", k)
	mt.set_shader_parameter("ot", 1.0 if ot else 0.0)
	mt.set_shader_parameter("temur", 1.0 if nom.begins_with("temur") else 0.0)
	mt.set_shader_parameter("fuqaro", 1.0 if nom in FUQARO else 0.0)
	mt.set_shader_parameter("namlik", namlik)
	return mt

static func hayvon_mat(tur: String, namlik: float) -> ShaderMaterial:
	var mt := ShaderMaterial.new()
	mt.shader = preload("res://shader/jangchi.gdshader")
	mt.set_shader_parameter("rasm", Siqiq.rasm("jangchi.png"))
	mt.set_shader_parameter("qiya", Siqiq.rasm("jangchi_n.png"))
	mt.set_shader_parameter("orm", Siqiq.rasm("jangchi_o.png"))
	mt.set_shader_parameter("namlik", namlik)
	mt.set_shader_parameter("hayvon", HAYVON[tur])
	mt.set_shader_parameter("dum", DUM.get(tur, Vector4.ZERO))
	return mt

func qosh(tur: String, rang: int, _sigim: int, namlik: float) -> void:
	kal["%s%d" % [tur, rang]] = [ODAM.get(tur, []), rang]
	if not ODAM.has(tur):
		if not mat.has(tur): _yasa(tur, M[tur].map(func(x): return Yer.mesh_ol(x)), hayvon_mat(tur, namlik))
		return
	var l: Array = ODAM[tur][1].duplicate()
	if ODAM[tur][0]: l.append("temur_ot" if tur == "temur" else "ot")
	for n: String in l:
		if mat.has(n): continue
		var m := model("ot" if n == "temur_ot" else n)
		if n == "temur": mato = Mato.new(m)
		_yasa(n, [m] + m.get_meta("lod"), material(n, namlik))

func _yasa(nom: String, meshlar: Array, mt: ShaderMaterial) -> void:
	mat[nom] = mt
	for u in 4:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = meshlar[u]
		mm.instance_count = 16
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mt
		mi.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 260, 400))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		var sy: MultiMesh = null # soyani bir pog'ona yengil model tashlaydi: ko'zga farqi yo'q, ish ancha kam
		if u < 2 and not (u == 1 and H.s.grafika == 0):
			sy = mm.duplicate()
			sy.mesh = meshlar[u + 1]
			var si := MultiMeshInstance3D.new()
			si.multimesh = sy
			si.material_override = mt
			si.custom_aabb = mi.custom_aabb
			si.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			add_child(si)
		var b := PackedFloat32Array()
		b.resize(16 * 20)
		qat[nom + str(u)] = [mm, b, 0, sy]

static func qadam(v: float) -> float: # ot: shu tezlikda soniyasiga necha to'liq qadam. Uzunliklar (m) kliplardan o'lchangan, tuyoq yerda sirpanmaydi (asbob/tuyoq.py, sinov: harakat); chegaralar shader/odam.gdshader bilan bir xil
	var y := v / 7.5
	if y < 0.38: return v / (1.59 * maxf(0.5, smoothstep(0.0, 0.05, y) * minf(0.71 + 1.86 * y, 1.0)))
	return v / (lerpf(1.59, 3.20, smoothstep(0.38, 0.47, y)) if y < 0.8 else (lerpf(3.20, 5.29, smoothstep(1.0, 1.1, y)) if y < 1.3 else lerpf(5.29, 6.95, smoothstep(1.3, 1.9, y))))

static func odam(v: float, bo := 1.0, tola := 4.4) -> float: # piyodaning qadami, davr/s: tovon sirpanmaydi (kliplardan o'lchangan: yur 1.59 m, yugur 3.20 m; ulushlar shader/odam.gdshader bilan bir xil)
	var t := v / tola
	return v / (bo * lerpf(1.59 * maxf(0.35, 1.85 * smoothstep(0.0, 0.16, t) * minf(0.8 + 0.9 * t, 1.0) - 0.85), 3.20, smoothstep(0.45, 0.70, t)))

static func tort(tur: String, v: float, tola: float, bo := 1.0) -> float: # to'rt oyoqli hayvon (va tovuq) qadami
	var s := smoothstep(0.3, 0.9, minf(1.0, v / tola))
	return v * lerpf(0.64, 0.36, s) / (2.0 * bo * HAYVON[tur].x * tan(lerpf(0.36, 0.62, s)))

static func buril(b: float, farq: float, bur: float, v: float, dt: float) -> float: # og'ir gavda birdan burilmaydi: tez chopganda burilish sekin boshlanadi va sekin tugaydi
	return move_toward(b, clampf(farq * 5.0, -bur, bur), lerpf(14.0, 5.0, minf(1.0, v / 18.0)) * dt)

static func chok(dv: float) -> float: # tezlanishdan (m/s2) gavda og'ishi: to'xtaganda orqa oyoqlariga o'tiradi, tezlanganda old tomoni ko'tariladi
	return minf(-dv * 0.011, 0.085) if dv < 0.0 else minf(dv * 0.006, 0.03)

static func toxta(h: float, dv: float, v: float, dt: float) -> float: # ot keskin to'xtaganda orqa oyoqlariga o'tirib sirpanadi: 0..1
	var t := clampf((-dv - 4.0) / 5.0, 0.0, 1.0) * smoothstep(1.0, 6.0, v)
	return move_toward(h, t, (5.0 if t > h else 3.0) * dt)

static func silliq(h: Array, nom: String, faza: float, kuch: float, dt: float, tez := 5.0) -> Array: # h: [nomi, fazasi, kuchi] odamning o'zida saqlanadi. Yangi harakat eskisi so'ngandan keyin boshlanadi: gavda sakrab qolmaydi
	if h[0] != nom and (h[2] <= 0.0 or h[0] in ["chok", "otir"] and nom in ["chok", "otir"]): h[0] = nom
	if h[0] == nom: h[1] = faza
	h[2] = move_toward(h[2], kuch if h[0] == nom else 0.0, tez * dt)
	return h.duplicate() # amal_och() nusxani o'chiradi, odamniki qoladi

static func daraja(uz: float) -> int:
	var c: Array = CHEGARA[H.s.grafika]
	uz /= lod
	return 0 if uz < c[0] else (1 if uz < c[1] else (2 if uz < c[2] else 3))

func olka(o: float) -> void: # qurolsiz odamlar kiyimi bo'yog'i: 0 Turon, 1 dasht, 2 janub, 3 Xitoy
	for n: String in mat: if n in FUQARO: mat[n].set_shader_parameter("olka", o)

func boshla() -> void:
	for q: Array in qat.values(): q[2] = 0

func _yoz(kalit: String, tr: PackedFloat32Array, r: float, g: float, bl: float, rang: float, faza: float, tez: float, zarba: float, olim: float) -> void:
	var q: Array = qat[kalit]
	var o: int = q[2] * 20
	if o >= q[1].size(): # joy yetmadi: ikki barobar kengayadi
		q[1].resize(q[1].size() * 2)
		for m: MultiMesh in [q[0], q[3]]: if m: m.instance_count = q[1].size() / 20
	q[2] += 1
	var b: PackedFloat32Array = q[1]
	for i in 12: b[o + i] = tr[i]
	b[o + 12] = r
	b[o + 13] = g
	b[o + 14] = bl
	b[o + 15] = rang # har kimga xos son
	b[o + 16] = fposmod(faza, 1.0) # videokartada yarim aniqlikdagi son: katta faza sakrab-sakrab yurardi
	b[o + 17] = tez
	b[o + 18] = zarba
	b[o + 19] = olim

func kim(kalit: String, rang: float) -> String: # shu kalit va shaxsiy songa qaysi model to'g'ri keladi
	var l: Array = kal[kalit][0][1]
	return l[int(fposmod(rang * 97.31, 1.0) * l.size())]

func chiz(kalit: String, daraja_: int, x: float, y: float, z: float, yon: float, olcham: float, qx: float, qz: float,
		rang: float, faza: float, tez: float, zarba: float, olim: float) -> void: # olim: 0..1 yiqilish, manfiy - egasiz ot, 2 dan katta - quroli tushib ketgan
	var k: Array = kal[kalit]
	var o: Array = k[0]
	var ot: bool = o.is_empty() or o[0]
	if o: olcham *= o[3]
	if not ot: # odam qiyalikda ham tik turadi
		qx = 0.0
		qz = 0.0
	var oldga := 0.0 if ot else yot.y # piyoda tezlansa oldinga, to'xtasa orqaga engashadi
	if not ot: yot.y = 0.0
	var c := cos(yon) * olcham
	var s := sin(yon) * olcham
	var tr := PackedFloat32Array([c, -yot.x * c - oldga * s, s, x - asl.x, c * qx - s * qz, olcham, s * qx + c * qz - yot.y * olcham, y - yot.y * 0.2, -s, yot.x * s - oldga * c, c, z - asl.y])
	if o.is_empty(): return _yoz(kalit.left(-1) + str(daraja_), tr, 1.0, 1.0, 1.0, rang, faza, tez, zarba, olim)
	var m := kim(kalit, rang)
	var bl := float(k[1])
	if ot:
		var a: Array = ot_amal
		var nom := "temur_ot" if m == "temur" else "ot"
		if a[0]: _yoz(nom + str(daraja_), tr, KLIP_OT.find(a[0]) + 1.0, a[1], bl + minf(a[2], 1.0) * 0.97, rang, faza, tez, boyin, maxf(0.0, fmod(olim, 2.0)))
		else: _yoz(nom + str(daraja_), tr, 0.0, 0.0, bl, rang, faza, tez, boyin, maxf(0.0, fmod(olim, 2.0)))
		bl += 8.0
	if olim >= 0.0:
		var a: Array = odam_amal
		if yashir or olim >= 2.0: bl += 4.0
		if m == "temur": mato.yur(get_process_delta_time(), Transform3D(Vector3(tr[0], tr[4], tr[8]), Vector3(tr[1], tr[5], tr[9]), Vector3(tr[2], tr[6], tr[10]), Vector3(x, tr[7], z)), ot, tez, faza, zarba, olim, a, boyin if zarba <= 0.0 else 0.0, mat.temur, shamol)
		if ot and zarba <= 0.0 and boyin != 0.0: zarba = boyin * 0.5 - 1.0
		if a[0]: _yoz(m + str(daraja_), tr, KLIP.find(a[0]) + 1.0, a[1], bl + minf(a[2], 1.0) * 0.97, rang, faza, tez, zarba, fmod(olim, 2.0))
		else: _yoz(m + str(daraja_), tr, 0.0, 0.0, bl, rang, faza, tez, zarba, fmod(olim, 2.0))
	amal_och()

func amal_och() -> void:
	odam_amal[0] = ""
	ot_amal[0] = ""
	yashir = false
	yot = Vector2.ZERO
	boyin = 0.0

func tugat() -> void:
	for q: Array in qat.values():
		if q[2]: q[0].buffer = q[1] # bo'sh turlar videokartaga yuborilmaydi
		q[0].visible_instance_count = q[2]
		if not q[3]: continue
		if q[2]: q[3].buffer = q[1]
		q[3].visible_instance_count = q[2]
