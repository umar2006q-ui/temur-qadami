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
	"savdogar": [true, ["savdogar"], true, 1.0], "savdogarp": [false, ["savdogar"], true, 1.0], "yolovchi": [false, ["dehqon", "savdogar", "temirchi", "bobo", "chopon"], true, 1.0],
	"ketmonchi": [false, ["dehqon"], true, 1.0], "ayol": [false, ["ona", "qiz"], true, 1.0], "kanizak": [false, ["ona"], true, 1.0], "mahram": [false, ["savdogar"], true, 1.0], "qiz": [false, ["qiz"], true, 1.0], "bola": [false, ["bola"], true, 1.35],
	"temur": [true, ["temur"], false, 1.0], "temurp": [false, ["temur"], false, 1.0],
	"amir": [false, ["amir"], false, 1.0], "vazir": [false, ["vazir"], true, 1.0], "olim": [false, ["olim"], true, 1.0], "nogora": [false, ["nogora"], true, 1.0], "temirchi": [false, ["temirchi"], true, 1.0], "bobo": [false, ["bobo"], true, 1.0], "chopon": [false, ["chopon"], true, 1.0],
	"usmonli": [false, ["usmonli"], true, 1.0], "xitoy": [false, ["xitoy"], true, 1.0], "mogul": [false, ["mogul"], true, 1.0], "sarkarda": [true, ["amir"], false, 1.0], "elchi": [true, ["usmonli", "xitoy", "mogul"], true, 1.0],
}
const YUZLAR := ["amir", "vazir", "olim", "bobo", "usmonli", "mogul", "xitoy"] # saroy va qo'shin boshliqlari: har biri o'z yuzi bilan
const FUQARO := ["savdogar", "dehqon", "temirchi", "bobo", "chopon", "ona", "qiz", "bola"]
const RANG := {0: Color(0.07, 0.16, 0.42), 1: Color(0.46, 0.07, 0.05), 2: Color(0.08, 0.3, 0.16)}
const KLIP := ["tik", "yur", "yugur", "sakra", "yiqil", "zarba1", "zarba2", "qalqon", "ottik", "otyur", "otyort", "otchop", "otzarba", "otsakra", "min", "otyiqil", "ish", "gap", "otir", "qin", "chok", "otyel", "otzarba2", "otzarba3", "ottoxta"]
const KLIP_OT := ["tik", "qadam", "yort", "chop", "sakra", "yiqil", "otla", "sapchi", "yeldir", "toxta"]
const HAYVON := {"sigir": Vector3(0.60, 0.72, 0.3), "it": Vector3(0.33, 0.24, 0.3), "tovuq": Vector3(0.10, 0.0, 0.3), "xoroz": Vector3(0.12, 0.0, 0.0), "tuya": Vector3(1.22, 0.77, 0.12), "qoy": Vector3(0.36, 0.35, 0.12), "echki": Vector3(0.41, 0.38, 0.25)}
const DUM := {"sigir": Vector4(0.72, 1.28, 0.42, 0.92), "it": Vector4(0.29, 0.50, 0.0, 0.5), "tuya": Vector4(0.80, 1.65, 0.0, 0.45), "qoy": Vector4(0.40, 0.66, 0.35, 1.25), "echki": Vector4(0.41, 0.68, -0.5, 1.25)} # dum ildizi z va y, tabiiy osilishi, o't yeganda bo'yin egilishi
const CHEGARA := [[3.0, 12.0, 34.0], [4.0, 15.0, 42.0], [7.0, 24.0, 64.0], [10.0, 34.0, 90.0]] # grafika sozlamasi bo'yicha model almashadigan masofalar
const Yer = preload("res://kod/yer.gd")
const H = preload("res://kod/holat.gd")
static var lod := 1.0 # telefon ulgurmasa batafsil modellar yaqinroqda almashadi (kod/asosiy.gd)
var yozuv: Variant = null # massiv bo'lsa, chizilgani shunga ham yoziladi: [[qatlam, bufer raqami, 20 son], ...]; keyingi kadrda qayta() shuni qo'yadi
var tinch := true # kamera tez burilmayapti: chetdan kirgan odam kechikib ko'rinmasin (kod/motor.gd oraliq)
var asl := Vector2.ZERO: # ochiq dunyoda sanoq boshi Temur bilan yuradi: soya aniq, uzoqda titramaydi
	set(v):
		if asl.distance_squared_to(v) < 32.0 * 32.0: return
		asl = v
		position = Vector3(v.x, 0, v.y)
var mat := {} # tur -> material
var qat := {} # kalit -> [MultiMesh, bufer, soni, soya MultiMesh, kadrdan tashqaridagilar buferi: faqat soyasi chiziladi]
var chet: Array = [] # kameraning to'rt yon tekisligi: kadrga tushmagan nusxa videokartaga yuborilmaydi. Bo'sh: hammasi chiziladi

# Keyingi bitta chiz() uchun qo'shimcha harakat (nomi, fazasi 0..1, kuchi 0..1); chizilgach o'chadi
var odam_amal := ["", 0.0, 0.0]
var ot_amal := ["", 0.0, 0.0]
var yashir := false # qo'lidagi quroli ko'rinmaydi; Temurda qilich belidagi qinda
var yot := Vector2.ZERO # x burilishda ichkariga yotishi, y to'xtaganda orqasiga o'tirishi; oyoqlar joyida qoladi
var boyin := 0.0 # burilish -1..1 (+ chapga): ot bo'ynini, chavandoz gavdasini shu tomonga buradi
var lat := -1 # keyingi chiz(): gavdasi kod/latta.gd dagi shu o'rindan
var latta: RefCounted # kod/latta.gd: jangda yiqilganlar; boshqa sahnalarda yo'q
var mato: Mato # Temurning plashi
var zirh := false: # Temur jangovar zirhda: ustki qavat o'sha suyaklar bilan yuradi (asbob/odam/zirh.py)
	set(v):
		zirh = v
		if v and not mat.has("zirh"): _yasa("zirh", [model("zirh")] + model("zirh").get_meta("lod"), material("zirh", 0.0))
		for n in ["temur", "temurp"]: if mat.has(n): mat[n].set_shader_parameter("dubulga", float(v)) # dubulg'a ostida toj ko'rinmaydi
var shamol := Vector3(1.6, 0.0, 1.2)
var kal := {} # kalit -> [ODAM qatori, jamoa, modellarining qatlamlari, otining qatlamlari]

static func model(nom: String) -> ArrayMesh: return load("res://model/odam/%s.res" % nom)

static func material(nom: String, namlik: float) -> ShaderMaterial: # nom: model/odam dagi model; "temur_ot" - Temurning oti
	var asl_ := "ot" if nom == "temur_ot" else nom
	var m := model("temur" if nom == "zirh" else asl_)
	var mt := ShaderMaterial.new()
	mt.shader = Siqiq.shader(preload("res://shader/odam.gdshader"))
	var ultra: bool = H.s.grafika == 3
	var rasm := "o_%s%s" % [asl_, "_u" if ultra and nom == "temur" else ""] # Ultra: Temurning kiyimi 4096, yuzi 2048
	mt.set_shader_parameter("rasm", Siqiq.rasm(rasm + ".jpg"))
	mt.set_shader_parameter("qiya", Siqiq.rasm(rasm + "_n.jpg"))
	mt.set_shader_parameter("orm", Siqiq.rasm(rasm + "_o.jpg"))
	if nom == "temur":
		mt.set_shader_parameter("yuz_r", Siqiq.rasm("o_temur_y.webp", not ultra))
		mt.set_shader_parameter("yuz_n", Siqiq.rasm("o_temur_y_n.webp", not ultra))
	if m.has_meta("mim") and nom != "zirh":
		for k in ["mim", "mn", "mk", "kozy"]: mt.set_shader_parameter(k, m.get_meta(k))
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
	mt.set_shader_parameter("temur", 1.0 if nom.begins_with("temur") or nom == "zirh" else 0.0)
	if nom == "zirh": mt.set_shader_parameter("bosh_k", 1.0)
	mt.set_shader_parameter("fuqaro", 1.0 if nom in FUQARO else 0.0)
	mt.set_shader_parameter("yuzlar", 1.0 if nom in YUZLAR else 0.0)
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
	var qatlar := func(n: String) -> Array: return range(4).map(func(u: int) -> Array: return qat[n + str(u)])
	if not ODAM.has(tur):
		if not mat.has(tur): _yasa(tur, M[tur].map(func(x): return Yer.mesh_ol(x)), hayvon_mat(tur, namlik))
		kal["%s%d" % [tur, rang]] = [[], rang, [qatlar.call(tur)], []]
		return
	var l: Array = ODAM[tur][1].duplicate()
	if ODAM[tur][0]: l.append("temur_ot" if tur == "temur" else "ot")
	for n: String in l:
		if latta and not n in ["ot", "temur_ot", "temur"]: latta.qosh(n, model(n))
		if mat.has(n): continue
		var m := model("ot" if n == "temur_ot" else n)
		if n == "temur": mato = Mato.new(m)
		_yasa(n, [m] + m.get_meta("lod"), material(n, namlik))
	kal["%s%d" % [tur, rang]] = [ODAM[tur], rang, ODAM[tur][1].map(qatlar), qatlar.call(l[-1]) if ODAM[tur][0] else []]

func _yasa(nom: String, meshlar: Array, mt: ShaderMaterial) -> void:
	mat[nom] = mt
	if latta: mt.set_shader_parameter("latta", latta.tex)
	for u in 4:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = meshlar[u]
		mm.instance_count = 16
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 260, 400)) # har kadrda qayta hisoblanmasin
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mt
		mi.custom_aabb = mm.custom_aabb
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false # bo'sh turgani videokartaga baribir bormaydi, lekin har kadr saralanadi va statistikada uchburchak bo'lib sanaladi (kod/olchov.gd)
		add_child(mi)
		var si: MultiMeshInstance3D = null
		var sy: MultiMesh = null # soyani bir pog'ona yengil model tashlaydi: ko'zga farqi yo'q, ish ancha kam
		if u < 2 and not (u == 1 and H.s.grafika == 0):
			sy = mm.duplicate()
			sy.mesh = meshlar[u + 1]
			si = MultiMeshInstance3D.new()
			si.visible = false
			si.multimesh = sy
			si.material_override = mt
			si.custom_aabb = mi.custom_aabb
			si.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			add_child(si)
		qat[nom + str(u)] = [mm, PackedFloat32Array(), 0, sy, PackedFloat32Array(), true, mi, si, qat.size()]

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

static func daraja(uz: float) -> int: return daraja_c(CHEGARA[H.s.grafika], uz)
static func daraja_c(c: Array, uz: float) -> int: # orqa ip uchun: H.s ga tegmaydi
	uz /= lod
	return 0 if uz < c[0] else (1 if uz < c[1] else (2 if uz < c[2] else 3))

static func temur_d(uz: float) -> int: return 1 if H.s.grafika < 2 and uz > 2.6 else 0 # O'rtada Temur va oti ham yengil modelda: to'lig'i 50 ming nuqta, yuzi yaqinda baribir to'liq

func olka(o: float) -> void: # qurolsiz odamlar kiyimi bo'yog'i: 0 Turon, 1 dasht, 2 janub, 3 Xitoy
	for n: String in mat: if n in FUQARO: mat[n].set_shader_parameter("olka", o)

func boshla(kam: Camera3D = null) -> void: # kam: shu kameraga ko'rinmaydigani chizilmaydi, kadrning o'zida turgan bo'lsin
	chet = kam.get_frustum().slice(2) if kam else []
	for q: Array in qat.values():
		q[1].clear()
		q[4].clear()

func chetda(p: Vector3, r: float) -> bool: return chetdami(chet, p, r)
static func chetdami(tekislik: Array, p: Vector3, r: float) -> bool: # markazi p, radiusi r bo'lgan narsa kadrga umuman tushmaydi
	for t: Plane in tekislik: if t.distance_to(p) > r: return true
	return false

func kim(kalit: String, rang: float) -> String: # shu kalit va shaxsiy songa qaysi model to'g'ri keladi
	var l: Array = kal[kalit][0][1]
	return l[int(fposmod(rang * 97.31, 1.0) * l.size())]

func chiz(kalit: String, daraja_: int, x: float, y: float, z: float, yon: float, olcham: float, qx: float, qz: float,
		rang: float, faza: float, tez: float, zarba: float, olim: float) -> void: # olim: 0..1 yiqilish, manfiy - egasiz ot, 2 dan katta - quroli tushib ketgan
	var k: Array = kal[kalit]
	var o: Array = k[0]
	var ot: bool = o.is_empty() or o[0]
	if o: olcham *= o[3]
	var bufer := 4 if chetda(Vector3(x, y + 1.2, z), 4.0 * maxf(1.0, olcham)) else 1
	var l: Array = k[2]
	var q: Array = l[int(fposmod(rang * 97.31, 1.0) * l.size()) if o else 0][daraja_] # kim() bilan bir xil
	var temur: bool = o and o[1][0] == "temur"
	if bufer == 4 and not q[3] and not temur: # na o'zi, na soyasi kerak
		if o: amal_och()
		return
	if not ot: # odam qiyalikda ham tik turadi
		qx = 0.0
		qz = 0.0
	var oldga := 0.0 if ot else yot.y # piyoda tezlansa oldinga, to'xtasa orqaga engashadi
	if not ot: yot.y = 0.0
	var c := cos(yon) * olcham
	var s := sin(yon) * olcham
	var tr := PackedFloat32Array([c, -yot.x * c - oldga * s, s, x - asl.x, c * qx - s * qz, olcham, s * qx + c * qz - yot.y * olcham, y - yot.y * 0.2, -s, yot.x * s - oldga * c, c, z - asl.y])
	var bl := float(k[1])
	var fz := fposmod(faza, 1.0) # videokartada yarim aniqlikdagi son: katta faza sakrab-sakrab yurardi
	if o.is_empty(): # hayvon
		tr.append_array(PackedFloat32Array([1.0, 1.0, 1.0, rang, fz, tez, zarba, olim]))
		q[bufer].append_array(tr)
		if yozuv != null: yozuv.append([q, bufer, tr])
		return
	var yiq := fmod(olim, 2.0) if lat < 0 else 2.0 + lat
	if ot:
		var a: Array = ot_amal
		var b: PackedFloat32Array = k[3][daraja_][bufer]
		b.append_array(tr)
		if a[0]: b.append_array(PackedFloat32Array([KLIP_OT.find(a[0]) + 1.0, a[1], bl + minf(a[2], 1.0) * 0.97, rang, fz, tez, boyin, maxf(0.0, yiq)]))
		else: b.append_array(PackedFloat32Array([0.0, 0.0, bl, rang, fz, tez, boyin, maxf(0.0, yiq)]))
		if yozuv != null: yozuv.append([k[3][daraja_], bufer, b.slice(-20)])
		bl += 8.0
	if olim >= 0.0:
		var a: Array = odam_amal
		if yashir or olim >= 2.0: bl += 4.0
		if temur: mato.qalin = 0.045 if zirh else 0.0
		if temur: mato.yur(get_process_delta_time(), Transform3D(Vector3(tr[0], tr[4], tr[8]), Vector3(tr[1], tr[5], tr[9]), Vector3(tr[2], tr[6], tr[10]), Vector3(x, tr[7], z)), ot, tez, faza, zarba, olim, a, boyin if zarba <= 0.0 else 0.0, mat.temur, shamol)
		if temur and zirh: mat.zirh.set_shader_parameter("tin_", mat.temur.get_shader_parameter("tin_")) # zirh to'n bilan bir xil nafas oladi, aks holda to'n sovutni teshadi
		if ot and zarba <= 0.0 and boyin != 0.0: zarba = boyin * 0.5 - 1.0
		var b: PackedFloat32Array = q[bufer]
		b.append_array(tr)
		if a[0]: b.append_array(PackedFloat32Array([KLIP.find(a[0]) + 1.0, a[1], bl + minf(a[2], 1.0) * 0.97, rang, fz, tez, zarba, yiq])) # rang: har kimga xos son
		else: b.append_array(PackedFloat32Array([0.0, 0.0, bl, rang, fz, tez, zarba, yiq]))
		if temur and zirh: qat["zirh%d" % daraja_][bufer].append_array(b.slice(-20))
		if yozuv != null: yozuv.append([q, bufer, b.slice(-20)])
	amal_och()

func qayta(l: Array, eski: Vector2) -> Vector2: # o'tgan safar chizilgani o'zgarishsiz; sanoq boshi eski dan ko'chgan bo'lsa siljitiladi
	if eski != asl: for e: Array in l:
		e[2][3] += eski.x - asl.x
		e[2][11] += eski.y - asl.y
	for e: Array in l: e[0][e[1]].append_array(e[2])
	return asl

# Oddiy askar uchun chiz() ning o'zi, lekin umumiy holatga tegmaydi: bir nechta ipda birdan ishlaydi. b: shu ipning buferlari, tekislik: kamera chetlari, [qat raqami * 2 + (1: faqat soyasi)]
func askar(b: Array, tekislik: Array, kalit: String, daraja_: int, x: float, y: float, z: float, yon: float, olcham: float, qx: float, qz: float,
		rang: float, faza: float, tez: float, zarba: float, olim: float, yotish: Vector2, buyin: float, latta_: int) -> void:
	var k: Array = kal[kalit]
	var o: Array = k[0]
	var hay := o.is_empty()
	var ot: bool = hay or o[0]
	if not hay: olcham *= o[3]
	var r := 1 if chetdami(tekislik, Vector3(x, y + 1.2, z), 5.0 * maxf(1.0, olcham) + (absf(x - asl.x) + absf(z - asl.y)) * 0.01) else 0 # kamera bir kadrda burilib qolishi mumkin
	var l: Array = k[2]
	var q: Array = l[0 if hay else int(fposmod(rang * 97.31, 1.0) * l.size())][daraja_]
	if r and not q[3]: return
	if not ot:
		qx = 0.0
		qz = 0.0
	var oldga := 0.0 if ot else yotish.y
	var oy := yotish.y if ot else 0.0
	var c := cos(yon) * olcham
	var s := sin(yon) * olcham
	var t0 := -yotish.x * c - oldga * s
	var t1 := c * qx - s * qz
	var t2 := s * qx + c * qz - oy * olcham
	var t3 := y - oy * 0.2
	var t4 := yotish.x * s - oldga * c
	var bl := float(k[1])
	var fz := fposmod(faza, 1.0)
	if hay:
		var h: PackedFloat32Array = b[q[8] * 2 + r]
		h.append_array(PackedFloat32Array([c, t0, s, x - asl.x, t1, olcham, t2, t3, -s, t4, c, z - asl.y, 1.0, 1.0, 1.0, rang, fz, tez, zarba, olim]))
		return
	var yiq := fmod(olim, 2.0) if latta_ < 0 else 2.0 + latta_
	if ot:
		var p: PackedFloat32Array = b[k[3][daraja_][8] * 2 + r]
		p.append_array(PackedFloat32Array([c, t0, s, x - asl.x, t1, olcham, t2, t3, -s, t4, c, z - asl.y, 0.0, 0.0, bl, rang, fz, tez, buyin, maxf(0.0, yiq)]))
		bl += 8.0
		if zarba <= 0.0 and buyin != 0.0: zarba = buyin * 0.5 - 1.0
	if olim >= 2.0: bl += 4.0
	var p: PackedFloat32Array = b[q[8] * 2 + r]
	p.append_array(PackedFloat32Array([c, t0, s, x - asl.x, t1, olcham, t2, t3, -s, t4, c, z - asl.y, 0.0, 0.0, bl, rang, fz, tez, zarba, yiq]))

func bufer() -> Array: # askar() uchun bo'sh buferlar
	var b := []
	for i in qat.size() * 2: b.append(PackedFloat32Array())
	return b

func quy(b: Array) -> void: # orqa ip yozganlarini umumiysiga qo'shadi va bo'shatadi
	var i := 0
	for q: Array in qat.values():
		for r: int in [1, 4]:
			var p: PackedFloat32Array = b[i]
			i += 1
			if p.is_empty(): continue
			p.append_array(q[r]) # kattasi ko'chirilmaydi: joyi almashadi
			b[i - 1] = q[r]
			q[r] = p
			b[i - 1].clear()

func amal_och() -> void:
	odam_amal[0] = ""
	ot_amal[0] = ""
	yashir = false
	lat = -1
	yot = Vector2.ZERO
	boyin = 0.0

func tugat() -> void:
	for q: Array in qat.values():
		var b: PackedFloat32Array = q[1]
		if b.is_empty() and q[4].is_empty() and not q[5]: continue # o'tgan kadrda ham bo'sh edi
		var n := b.size() / 20
		var j: int = n + q[4].size() / 20 # soyasi bilan
		if j > q[0].instance_count:
			for m: MultiMesh in [q[0], q[3]]: if m: m.instance_count = nearest_po2(j)
		var joy: int = q[0].instance_count * 20
		q[2] = n
		q[5] = j > 0
		q[0].visible_instance_count = n
		if q[3]: q[3].visible_instance_count = j
		q[6].visible = n > 0
		if q[7]: q[7].visible = j > 0
		if j == 0: continue # bo'sh turlar videokartaga yuborilmaydi
		if q[3]:
			var sb := b.duplicate()
			sb.append_array(q[4])
			sb.resize(joy)
			q[3].buffer = sb
		b.resize(joy)
		if n: q[0].buffer = b
