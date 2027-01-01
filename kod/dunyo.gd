extends Node3D
# Ochiq dunyo: Temur otda qayerga xohlasa boradi. Yer haqiqiy relyefdan, shaharlar tarixiy joyida.
const Siqiq = preload("res://kod/siqiq.gd")
const H = preload("res://kod/holat.gd")
const Shaxs = preload("res://kod/shaxs.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Qushlar = preload("res://kod/qushlar.gd")
const Yer = preload("res://kod/yer.gd")
const Qissa = preload("res://kod/qissa.gd")
const Solnoma = preload("res://kod/solnoma.gd")
const Sahnalar = preload("res://kod/sahnalar.gd")
const Oila = preload("res://kod/oila.gd")
const Bozor = preload("res://kod/bozor.gd")
const Olam = preload("res://kod/olam.gd")
const Din = preload("res://kod/din.gd")
const Karvon = preload("res://kod/karvon.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Hud = preload("res://kod/dunyo_hud.gd")
const Mahalla = preload("res://kod/mahalla.gd")
const Ostona = preload("res://kod/ostona.gd")
const Aholi = preload("res://kod/aholi.gd")
const Motor = preload("res://kod/motor.gd")
const Sorov = preload("res://kod/sorov.gd")
const Davlat = preload("res://kod/davlat.gd")
const DARAJA := 7 # bo'lak kattaligi 32 m dan 2048 m gacha
const XITOY := Olam.XITOY
const RUS := Olam.RUS
const SHIMOL := Olam.SHIMOL
const DEVOR := Olam.DEVOR
const SHAHAR := {
	"xitoy": [preload("res://model/xitoy.glb"), preload("res://model/xitoy_orta.glb"), preload("res://model/xitoy_uzoq.glb")],
	"shahar": [preload("res://model/shahar.glb"), preload("res://model/shahar_orta.glb"), preload("res://model/shahar_uzoq.glb")], "qala": [preload("res://model/qala.glb"), preload("res://model/qala_orta.glb"), preload("res://model/qala_uzoq.glb")],
	"orda": [preload("res://model/orda.glb"), preload("res://model/orda_orta.glb"), preload("res://model/orda_uzoq.glb")], "xaroba": [preload("res://model/qala.glb"), preload("res://model/qala_orta.glb"), preload("res://model/qala_uzoq.glb")],
	"qishloq0": [preload("res://model/qishloq0.glb"), preload("res://model/qishloq0_orta.glb"), preload("res://model/qishloq0_uzoq.glb")],
	"qishloq1": [preload("res://model/qishloq1.glb"), preload("res://model/qishloq1_orta.glb"), preload("res://model/qishloq1_uzoq.glb")],
	"qishloq2": [preload("res://model/qishloq2.glb"), preload("res://model/qishloq2_orta.glb"), preload("res://model/qishloq2_uzoq.glb")],
	"ovul0": [preload("res://model/ovul0.glb"), preload("res://model/ovul0_orta.glb"), preload("res://model/ovul0_uzoq.glb")],
	"ovul1": [preload("res://model/ovul1.glb"), preload("res://model/ovul1_orta.glb"), preload("res://model/ovul1_uzoq.glb")],
	"xqishloq0": [preload("res://model/xqishloq0.glb"), preload("res://model/xqishloq0_orta.glb"), preload("res://model/xqishloq0_uzoq.glb")],
	"xqishloq1": [preload("res://model/xqishloq1.glb"), preload("res://model/xqishloq1_orta.glb"), preload("res://model/xqishloq1_uzoq.glb")],
	"rus": [preload("res://model/rus.glb"), preload("res://model/rus_uzoq.glb")],
	"rqishloq0": [preload("res://model/rqishloq0.glb"), preload("res://model/rqishloq0_uzoq.glb")],
	"rqishloq1": [preload("res://model/rqishloq1.glb"), preload("res://model/rqishloq1_uzoq.glb")]}
const DARAXT := [[preload("res://model/daraxt0.glb"), preload("res://model/daraxt0_uzoq.glb")], [preload("res://model/daraxt1.glb"), preload("res://model/daraxt1_uzoq.glb")], [preload("res://model/daraxt2.glb"), preload("res://model/daraxt2_uzoq.glb")], [preload("res://model/daraxt3.glb"), preload("res://model/daraxt3_uzoq.glb")],
	[preload("res://model/tosh0.glb"), preload("res://model/tosh0_uzoq.glb")], [preload("res://model/tosh2.glb"), preload("res://model/tosh2_uzoq.glb")],
	[preload("res://model/daraxt1.glb"), preload("res://model/daraxt1_uzoq.glb")],
	[preload("res://model/daraxt7.glb"), preload("res://model/daraxt7_uzoq.glb")], [preload("res://model/daraxt8.glb"), preload("res://model/daraxt8_uzoq.glb")], [preload("res://model/daraxt9.glb"), preload("res://model/daraxt9_uzoq.glb")],
	[preload("res://model/qamish.glb"), preload("res://model/qamish_uzoq.glb")]] # 10 daryo qamishi; 3 xurmo, 4-5 tosh, 6 terak, 7 qoraqarag'ay, 8 qarag'ay, 9 qayin (asbob/orman.py)
const SOAT_YOL := 300.0 # xaritadan ko'chganda bir soatda shuncha metr
const KUZ := 2.6 # kamera eng uzoq
const TEZ := [2.6, 6.6, 12.5, 22.0] # ot: qadam, yo'rtish, chopish, yeldirish
var param := {}
var yer: Node3D
var jch: Node3D
var mah: Node3D # qishloq va shaharlar atrofi
var jasad: Array = [] # yo'ldagi jangda yiqilganlar: [joy, yon, kalit, rang, vaqt]
var jang_kut := 25.0 # keyingi begona jang shuncha soniyadan keyin uchraydi
var kun_bor := 0
var yolber := 0.0 # Temur ko'p otliq orasida tiqilib qolsa, ular chetlanib yo'l beradi
var yolber_t := 0.0
var yol_p := Vector2.INF
var qush: Node3D
var aho: Node3D # qishloq va shahar odamlari
var qishloqlar := {} # nom -> [markaz, burchak, modeli]
var xabar_bor: Array = []
var kam: Camera3D
var ui: Control
var hud: Control
var yer_mat: ShaderMaterial
var yer_mm: MultiMesh
var yer_kp := Vector3(1e9, 0, 0) # bo'laklar oxirgi marta qaysi joydan tanlangan
var yer_kq := Vector2.ZERO # yer tanlangandagi kamera joyi va yo'nalishi
var yer_kf := Vector2.ZERO
var yer_ky := 0.0
var bufer := PackedFloat32Array()
var soni := 0
var kadr := 0
# Temur
var tp := Vector2.ZERO
var tv := Vector2.ZERO
const TIK := 0.85 # shundan tik joyga ot chiqmaydi; yo'llar 0.7 dan yotiq
var tez := 0.0 # otning boshi tomon tezligi
var tb := 0.0 # tuyoq balandligi: do'ngdan sakraganda yerdan uziladi
var tvy := 0.0
var uchdi := false # sakrash tugmasi bilan havoga ko'tarildi
var sakr := 0.0 # havoda: 0..1
var yeydi := false # Temur otiga o't beryapti
var bosh_e := 0.0 # ot boshini qancha egdi
const MIN_T := 1.35 # otga chiqish yoki tushish, soniya
const EGAR := 0.82 # Temur otning chap yonida shuncha narida turib minadi
var minish := 0.0 # 0 yerda .. 1 egarda
var qin := 0.0 # qilich: 0 qo'lida .. 1 qinida; orasida qinga solyapti yoki sug'uryapti
var sandon := Vector2.INF # bozordagi temirchi bolg'asi eshitiladigan joy
var sandon_t := 0.0
var sandon_n := 0
var qin_m := 0.0 # qilich qayerda bo'lishi kerak
const HAMROH := 5
var min_y := 0 # 1 minyapti, -1 tushyapti
var oldiga := 0.0 # otning yoniga o'zi yurib boradi: qolgan vaqti
var ot_tez := 0.0 # egasiz otning tezligi va burilishi
var ot_bur := 0.0
var ot_man := Vector2.INF # qayerga ketyapti
var ot_kut := 4.0 # yangi qaroriga qadar
var otir_b := 0.0 # to'liq o'tirgan payti
var yaqin_aholi := {} # suhbatlashsa bo'ladigan eng yaqin aholi: {o, x, k}
var otir := 0.0 # gulxan yonida o'tirishi
var tur_t := 0.0 # shuncha vaqtdan beri qimirlamayapti
var yem: MeshInstance3D
var temur_o := [Vector3.ZERO, 0.0, 0.0] # chiziladigan joyi va qiyaligi
var havo := Vector2.ZERO
var kuz: float = H.KAM[H.s.kamera] # kamera uzoqligi: ikki barmoq bilan
var ogish := 0.0 # burilishda yonboshlash
var boyin := 0.0 # -1..1: ot burilishdan oldin bo'ynini o'sha tomonga buradi
var toxt := 0.0 # 0..1: keskin to'xtayapti
var burt := 0.0 # otning hozirgi burilish tezligi, rad/s
var amal_t := ["", 0.0, 0.0] # Temurning hozirgi harakati: biridan ikkinchisiga silliq o'tadi (Jangchilar.silliq)
var gavda := 0.0 # tezlansa old tomoni ko'tariladi, to'xtasa orqasiga o'tiradi
var charchadi := false
var piyoda := false
var tushyapti := false # ot to'xtashi bilan tushadi
var otp := Vector2.ZERO # egasiz ot
var otyon := 0.0
var otfaza := 0.0
var chaqirdi := false
var oyoq := 0.0 # 0 otda, 1 piyoda: kamera shunga qarab yaqinlashadi
var olov: Node3D # yoqilgan gulxan
var olov2: Node3D # tunda cho'pon gulxani
var parda: ColorRect
var tyon := 0.0
var tfaza := 0.0
var chop := false
var avto := false # ot yo'ldan o'zi yuradi
var kyon := 0.0
var kam_y := 0.0
var kqiya := 0.05
var kqol := 0.0
var ksurish := Vector2.ZERO
var toxta := 10.0 # sahna boshida (jangdan keyin ham) darrov to'qnashmaslik uchun
var saf_v := 0.0 # yo'lda o'tgan vaqt: hamrohlar safda siljiydi, turganda joyida turadi
var hamroh: Array = [] # [joy, tezlik, yon, faza, rang, tur, burilish tezligi, sezgan tezligi, sezgan yo'nalishi, keyingi qarashgacha, tik turgan vaqti, taqalib qolgan vaqti, sekin ergashadigan izi]
var faol_t: Array = [] # todalarning hisob masofasidagilari: har kadrda faqat shular yuradi
var toda_son := -1
var todalar: Array = [] # {id, davlat, n, yol, u (yo'l bo'yicha metr), t, p, v, yon, hol, faza}
var odamlar: Array = [] # yo'ldagi odamlar: {tur, p, v, yon, faza, hol, yol, u, t, uz, davlat, son, gap, gap_t, oy, urug, manzil}
var yaqin_odam := {}
var qissalar: Array = [] # shahar darvozasi oldida Temurni kutayotganlar: [voqea, joyi, yoni]
var yaqin_qissa := {}
var yaqin_uy: Array = [] # o'z shahrimizdagi yonimizdagi hovli: [joy yoki qishloq kaliti, raqami, modeli, oila, eshigi]
var kir := {} # uyga kirish: {e: eshik, uy: oila, q: Ostona, yol: eshikkacha yo'l, hol: bor | ochil | kir | chiq, t: qolgan vaqt}
var yaqin_rasta: Array = [] # yonimizdagi bozor rastasi: [shahar, Bozor.RASTA raqami]
var rastalar: Array = [] # atrofdagi rastalar: [joyi, burchagi, shahar, turi]
var yaqin := "" # yonidagi joy
var yaqin_toda := {}
var shaharlar := {} # joy -> Node3D
var qala: Array = [] # yonidagi qal'a: [markaz, darvoza tomoni, darvozagacha masofa]
var devorlar: Array = [] # [markaz, radius]: to'dalar shaharni uzoqdan aylanib o'tadi
var tos := Yer.Tosiq.new() # yaqin shaharlarning devor va uylari
var tos_sh: Array[String] = []
var kat_b := {} # katak -> [daraxtlari chegarasi, {tur: tayyor bufer}]
var daraxt_b := {} # uzoq surat qatlami -> oxirgi yuborilgan bufer
var daraxt_o := [] # ular qaysi joy va radius uchun
var kat_t := {} # katak -> daraxt tanasi va toshlar
static var TOS: Dictionary
var kqis := 1.0 # kamera devorga taqalsa yaqinlashadi
var sek := 0.0
var qotdi := 0.0
var iz_tp := Vector2.ZERO # bir soniya kechikib ergashadi: undan uzoqligi haqiqiy tezlik (to'siqda tebranib turgan ot tez ko'rinadi, lekin siljimaydi)
var qisil := 0.0 # tor joydan aylanma yo'lga burilyapti: shu payt gavdaning uzunligi emas, faqat o'rtasi to'siqqa urinadi
var aylanma: PackedVector2Array = [] # uylar orasidan chiqish yo'li
var aylanma_r := 2.6 # nuqtaga shuncha yaqinlashsa, keyingisiga o'tadi
var aylanma_t := 0.0 # shu vaqtda yetib bormasa qayta izlaydi
var chet_yon := 0.0 # to'siqni qaysi yonidan aylanyapti
var katta: Array = [] # Temur yonidagi ot va tuyalar: [joy, yon, uzun, en]
var daraxt_mm: Array[MultiMesh] = []
var dar_r := 3000.0 # batafsil daraxt chegarasi, metr kvadrat
var katak := {} # Vector2i -> [[tur, Transform3D]]
var katak_m := Vector2i(99999, 0)
var katak_nav: Array[Vector2i] = []
var ot_m := Vector2(1e9, 0)
var ot_i: Image
var ot_t: ImageTexture
var ot_nav := -1
var ot_yangi := Vector2.ZERO
var yol_ch := PackedVector2Array() # tanlangan manzilgacha yo'l
var nishon := Vector2.INF

var tayyor := false # yuklash tugadimi (kod/asosiy.gd _och_sekin)
var saqlov: Dictionary = H.s # qaysi o'yinning dunyosi

func _ready() -> void:
	await H.asosiy.qadam(0.08, "Tog', daryo va yo'llar")
	await H.asosiy.ipda(Olam.yer_yukla)
	await H.asosiy.ipda(Karvon.tayyorla)
	Karvon.jonli.clear()
	tp = Vector2(H.s.joyim[0], H.s.joyim[1]) if H.s.joyim.size() == 2 else eshik("kesh")
	if Olam.tur(tp.x, tp.y).x > 0.9: tp = eshik(Olam.yaqin_joy(tp)) # xarita yangilanganda eski joyi suvda qolsa
	tb = Olam.bal(tp.x, tp.y)
	_nishon_yol()
	var qara: Vector2 = (yol_ch[mini(2, yol_ch.size() - 1)] if yol_ch.size() else Olam.joy("samarqand")) - tp
	tyon = atan2(-qara.x, -qara.y)
	kyon = tyon
	await H.asosiy.qadam(0.25, "Yer va osmon")
	await _yer()
	await H.asosiy.qadam(0.42, "Askarlar va odamlar")
	jch = Jangchilar.new()
	add_child(jch)
	jch.qosh("temur", 0, 1, 0.0)
	jch.qosh("temurp", 0, 1, 0.0)
	jch.qosh("otliq", 0, 30, 0.0)
	jch.qosh("kamonchi", 0, 30, 0.0)
	for r in [1, 2]: jch.qosh("otliq", r, 170, 0.0)
	kun_bor = H.s.kun
	xabar_bor = H.s.xabar.duplicate()
	for x: Array in [["savdogar", 24], ["yolovchi", 60], ["ayol", 30], ["bola", 30], ["qiz", 12], ["ketmonchi", 12], ["bobo", 12], ["piyoda", 12], ["temirchi", 12], ["olim", 4], ["nogora", 4], ["tuya", 24], ["qoy", 80], ["echki", 30], ["sigir", 12], ["it", 6], ["tovuq", 20], ["xoroz", 6]]: jch.qosh(x[0], 0, x[1], 0.0)
	_hamrohlar()
	await H.asosiy.qadam(0.5, "Yo'ldagi karvonlar")
	qush = Qushlar.new()
	add_child(qush)
	aho = Aholi.new()
	aho.d = self
	add_child(aho)
	_todalar()
	_karvonlar()
	for i in 6: _odam_qosh(70.0, 380.0)
	await H.asosiy.qadam(0.56, "Daraxtlar")
	_daraxt_tayyorla()
	kam = Camera3D.new()
	kam.near = 0.25
	kam.far = 4200.0
	add_child(kam)
	ui = Ui.ildiz(self)
	hud = Hud.new()
	hud.j = self
	ui.add_child(hud)
	_kamera(10.0)
	_yer_tanla()
	await H.asosiy.qadam(0.62, "Qishloqlar")
	await H.asosiy.ipda(_qishloqlar) # faqat hisob: sahna tuguniga tegmaydi
	await H.asosiy.qadam(0.68, "Shaharlar")
	if TOS.is_empty(): TOS = Siqiq.json("tosiq.json")
	_shaharlar(true)
	await H.asosiy.qadam(0.74, "Mahallalar")
	mah.mintaqalar(tp)
	mah.yangila(tp)
	await H.asosiy.qadam(0.78, "O't-o'lanlar")
	_ot_boshla(tp)
	while ot_nav >= 0: _ot_davom(48)
	katak_m = Vector2i((tp / 64.0).floor())
	_katak_nav(katak_m)
	var nk := []
	mah.motor.kut()
	await H.asosiy.ipda(func(): for k in katak_nav: nk.append(_katak_yarat(k)))
	mah.tasdiq()
	katak_nav.clear()
	_katak_qoy(nk)
	_daraxt_qoy(_daraxt_tanla(tp, dar_r))
	O.fonlar({"kuy": 0.6, "dam": 38.0})
	parda = ColorRect.new()
	parda.color = Color(0, 0, 0, 0)
	parda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(parda)
	tayyor = true
	_qamal_davom.call_deferred()

# ---------- Yer ----------
func _yer() -> void:
	var bt := Olam.bal_rasm()
	yer = Yer.new()
	add_child(yer)
	yer.tus = Vector3(0.62, 0.64, 0.5)
	yer.quruqlik = 0.6
	ot_i = Image.create_empty(48, 48, false, Image.FORMAT_RGH)
	ot_t = ImageTexture.create_from_image(ot_i)
	yer.olam = {"rang_d": Siqiq.rasm("dunyo_r.jpg"), "olam_d": Siqiq.qavat(["dunyo_n.png", "dunyo_m.png"]), "bal": ot_t, "yarim": 72.0, "bsh": Yer.SHOVQIN, "bulut_k": 0.34, "dala": preload("res://rasm/dala.png")}
	await H.asosiy.qadam(0.28, "O'tloqlar")
	yer._ot(7)
	await H.asosiy.qadam(0.32, "Osmon")
	yer.tuman = 0.00055
	yer.atrof = 1.55
	yer._osmon("kunduz")
	yer.muhit.tonemap_agx_contrast = 1.32
	yer.muhit.fog_aerial_perspective = 0.55
	yer.muhit.fog_sun_scatter = 0.18
	yer.quyosh.directional_shadow_max_distance = Yer.soya(55.0)
	await H.asosiy.qadam(0.35, "Yer")
	yer_mat = ShaderMaterial.new()
	yer_mat.shader = Siqiq.shader(preload("res://shader/dunyo_yer.gdshader"))
	for k: Array in [["bal_x", bt], ["h0", float(Olam.J.h0)], ["olam_d", yer.olam.olam_d], ["rang_d", Siqiq.rasm("dunyo_r.jpg")],
			["yer_r", Siqiq.qavat(["yer_maysa.jpg", "yer_quruq.jpg", "yer_shagal.jpg", "yer_qoya.jpg"])], ["yer_n", Siqiq.qavat(["yer_maysa_n.jpg", "yer_shagal_n.jpg"])], ["sh", Yer.SHOVQIN], ["tus", yer.tus], ["quruqlik", 0.6], ["bsh", Yer.SHOVQIN], ["bulut_k", 0.34], ["dala", preload("res://rasm/dala.png")]]: yer_mat.set_shader_parameter(k[0], k[1])
	await H.asosiy.qadam(0.39, "Uylar")
	yer.fasl_mat.append_array([yer_mat, _shahar_mat()] + _sm.slice(1))
	mah = Mahalla.new()
	add_child(mah)
	mah.boshla(_shahar_mat(), _shahar_mat(1))
	mah.matlar = [yer_mat] + yer.ot_mat
	yer.qor = yer._yomgir(true)
	yer.fasl_qoy()
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in 17:
		for i in 17:
			v.append(Vector3(i, 0, j))
			var o := j * 17 + i
			if i < 16 and j < 16: ix.append_array([o, o + 1, o + 17, o + 1, o + 18, o + 17] if (i + j) % 2 else [o, o + 1, o + 18, o, o + 18, o + 17])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.optimize_indices_for_cache() # har nuqta kamroq marta hisoblanadi
	var m := st.commit()
	yer_mm = MultiMesh.new()
	yer_mm.transform_format = MultiMesh.TRANSFORM_3D
	yer_mm.use_custom_data = true
	yer_mm.mesh = m
	yer_mm.instance_count = 420
	bufer.resize(420 * 16)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = yer_mm
	mi.material_override = yer_mat
	mi.custom_aabb = Yer.CHEKSIZ
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

static func _chegara(d: int) -> float: return 84.0 * (1 << d) # shu masofagacha d-darajali bo'lak

func _yer_tanla() -> void: # yaqin joy mayda, uzoq joy yirik bo'laklar; kamera ko'rmaydigani olinmaydi
	var k := Vector2(kam.position.x, kam.position.z)
	yer_kp = kam.position
	yer_ky = kam.rotation.y
	yer_mat.set_shader_parameter("kam", kam.position)
	soni = 0
	var f := Vector2(-sin(kam.rotation.y), -cos(kam.rotation.y))
	for z in range(-5, 3): # CHEKKA ni to'liq qoplaydi
		for x in range(-7, 10): _bolak(Vector2(x, z) * 2048.0, DARAJA - 1, k, f)
	yer_kq = k
	yer_kf = f
	mah.tun = yer.tun
	mah.chiz(k, f)
	yer_mm.buffer = bufer
	yer_mm.visible_instance_count = soni

func _bolak(o: Vector2, d: int, k: Vector2, f: Vector2) -> void:
	var e := 32.0 * (1 << d)
	var m := o + Vector2(e, e) * 0.5 - k
	var uz := Vector2(maxf(absf(m.x) - e * 0.5, 0.0), maxf(absf(m.y) - e * 0.5, 0.0)).length()
	if uz > 4000.0: return
	if uz > 60.0 and f.dot(m) < m.length() * 0.42 - e * 0.75: return # ko'rish burchagidan tashqarida
	if d > 0 and uz < _chegara(d - 1):
		var y := e * 0.5
		_bolak(o, d - 1, k, f)
		_bolak(o + Vector2(y, 0), d - 1, k, f)
		_bolak(o + Vector2(0, y), d - 1, k, f)
		_bolak(o + Vector2(y, y), d - 1, k, f)
		return
	if soni >= 420: return
	var b := soni * 16
	soni += 1
	bufer[b] = e / 16.0
	bufer[b + 3] = o.x
	bufer[b + 5] = 1.0
	bufer[b + 10] = e / 16.0
	bufer[b + 11] = o.y
	bufer[b + 12] = _chegara(d)

# ---------- O't: balandlik oynasi Temur bilan yuradi, har kadrda bir necha qatori hisoblanadi ----------
func _ot_boshla(m: Vector2) -> void:
	ot_yangi = (m / 3.0).round() * 3.0
	ot_nav = 0

func _ot_davom(qator: int) -> void:
	for q in qator:
		if ot_nav < 0: return
		var z := ot_yangi.y + (ot_nav + 0.5) * 3.0 - 72.0
		for i in 48:
			var x := ot_yangi.x + (i + 0.5) * 3.0 - 72.0
			var t := Olam.tur(x, z)
			var y := Olam.bal(x, z)
			var tik := absf(Olam.bal(x + 2.0, z) - y) + absf(Olam.bal(x, z + 2.0) - y)
			ot_i.set_pixel(i, ot_nav, Color(y, clampf(maxf(t.x * 2.0, t.y * 1.4) + (0.6 - t.z) * 0.25 + smoothstep(0.9, 1.7, tik) + smoothstep(-19.0, -4.0, y - Olam.qor_y(x, z)), 0.0, 1.0), 0))
		ot_nav += 1
		if ot_nav >= 48:
			ot_nav = -1
			ot_m = ot_yangi
			ot_t.update(ot_i)
			for m in yer.ot_mat: m.set_shader_parameter("markaz", ot_m)

# ---------- Daraxtlar ----------
func _daraxt_tayyorla() -> void:
	var m := Yer.daraxt_mat()
	var mo: ShaderMaterial = m.duplicate()
	mo.set_shader_parameter("rasm", Siqiq.rasm("orman.png"))
	mo.set_shader_parameter("nina", 1.0)
	for q in [m, mo]:
		q.set_shader_parameter("bsh", Yer.SHOVQIN)
		q.set_shader_parameter("bulut_k", 0.34)
		yer.fasl_mat.append(q)
	for r in _sm.size(): _shahar_mat(r).set_shader_parameter("bulut_k", 0.34)
	for t in DARAXT.size():
		var tm: Material = mo if t > 6 and t < 10 else m
		if t in [4, 5]:
			tm = Yer.tosh_mat()
		for u in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = Yer.mesh_ol(DARAXT[t][u])
			mm.instance_count = int([[22, 4300], [22, 4300], [70, 900], [22, 900], [40, 160], [40, 160], [22, 900], [24, 4400], [21, 3200], [24, 3600], [70, 900]][t][u] * (maxf(1.0, Motor.korish() ** 2) if u else 1.0))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = tm
			mi.custom_aabb = Yer.CHEKSIZ if u else AABB()
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if u else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
			daraxt_mm.append(mm)

func _katak_yarat(k: Vector2i) -> Array: # 64 m katak: joyi doim bir xil chiqadi. Orqa ipda ishlaydi: faqat o'qiydi, natijasini _katak_qoy oladi
	var g := RandomNumberGenerator.new()
	g.seed = hash(k)
	var r := []
	var ts := Yer.Tosiq.new()
	var qy: Array = mah.katakda(k)
	mah.tosiq(k, ts, TOS, qy)
	for j: Dictionary in qy: for d: Array in j.kat.get(k, []): # bog', terak va hovli daraxtlari
		var t := Olam.tur(d[1].x, d[1].y)
		var y := Olam.bal(d[1].x, d[1].y)
		if t.x > 0.12 or absf(Olam.bal(d[1].x + 3.0, d[1].y) - y) > 1.8 or y > Olam.qor_y(d[1].x, d[1].y) - 12.0: continue
		var en: float = d[2] * (0.30 if d[0] == 6 else 1.05)
		r.append([d[0], Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(en, d[2], en)), Vector3(d[1].x, y - 0.1, d[1].y)), d[1]])
		ts.qosh(d[1], 0.16 + d[2] * 0.016, 0.0, 0.0, y + d[2])
	var om := Olam.orm(k.x * 64.0 + 32.0, k.y * 64.0 + 32.0)
	var shim := smoothstep(-900.0, -2300.0, k.y * 64.0) # shimolda igna bargli va qayin o'rmonlari
	var yaqin := [] # shu katakka tegishi mumkin bo'lgan shaharlar
	for q: Vector2 in Olam._joy.values(): if q.distance_squared_to(Vector2(k) * 64.0 + Vector2(32, 32)) < 21000.0: yaqin.append(q) # (97.5 + 45.3)^2
	for i in 16 + int(om * 34.0):
		var p := Vector2(k) * 64.0 + (Vector2(g.randf(), g.randf()) * 64.0).clamp(Vector2(2.5, 2.5), Vector2(61.5, 61.5)) # tanasi qo'shni katakka o'tmasin
		var t := Olam.tur(p.x, p.y)
		var s := g.randf()
		var tur := 2 if g.randf() < 0.62 - t.z * 0.3 else g.randi() % 2
		if tur < 2 and p.y > 1300.0 and p.x < 2600.0 and g.randf() < 0.75: tur = 3 # issiq janubda xurmozor
		if g.randf() < 0.16 - t.z * 0.08: tur = 4 + g.randi() % 2
		var orm := g.randf() < om
		if orm: tur = g.randi() % 2
		if (tur < 2 or tur == 2 and om > 0.3) and g.randf() < shim: tur = [7, 7, 7, 8, 8, 9][g.randi() % 6] if sin(p.x * 0.011) + sin(p.y * 0.013 + p.x * 0.004) > -0.3 else [9, 9, 9, 7, 8][g.randi() % 5]
		if t.x > 0.12 or t.y > 0.15 or not orm and s > (0.10 + t.z * 0.75 if tur < 2 or tur == 3 or tur > 6 else 0.35 + t.z * 0.3): continue
		var y := Olam.bal(p.x, p.y)
		if y > Olam.qor_y(p.x, p.y) - 16.0 or absf(Olam.bal(p.x + 3.0, p.y) - y) > 2.6: continue
		var ichida := qy.any(func(j): return j.c.distance_to(p) < j.q.R * (0.9 if j.q.dar.size() > 9 else 0.62))
		for q: Vector2 in yaqin: if q.distance_squared_to(p) < 9500.0: ichida = true
		if ichida: continue
		var b := g.randf_range(8.0, 15.0) if tur > 6 else g.randf_range(6.0, 10.5) if tur < 2 or tur == 3 else (g.randf_range(0.7, 1.9) if tur == 2 else pow(g.randf(), 3.0) * 2.6 + 0.35)
		r.append([tur, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(b, b * g.randf_range(0.9, 1.15), b)), Vector3(p.x, y - 0.12, p.y)), p])
		if tur in [0, 1, 3, 7, 8, 9]: ts.qosh(p, 0.1 + b * 0.035, 0.0, 0.0, y + b)
		elif tur > 3 and b > 0.7: ts.qosh(p, b * 0.42, 0.0, 0.0, y + b * 0.7)
	for i in 160: # daryo va ko'l bo'yida to'da-to'da qamish
		var p := Vector2(k) * 64.0 + Vector2(g.randf(), g.randf()) * 64.0
		var s := Olam.suv(p.x, p.y)
		if s < 0.13 or s > 0.27 or sin(p.x * 0.09) + sin(p.y * 0.075 + p.x * 0.03) < -0.35 or Olam.tur(p.x, p.y).y > 0.15: continue
		var y := Olam.bal(p.x, p.y)
		if y > Olam.qor_y(p.x, p.y) - 16.0 or absf(Olam.bal(p.x + 2.0, p.y) - y) > 1.6: continue
		if qy.any(func(j): return j.by.any(func(b): return b[1].distance_squared_to(p) < 20.0) or j.uy.any(func(u): return u[1].distance_squared_to(p) < 150.0)): continue
		var b := g.randf_range(1.5, 2.6)
		r.append([10, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(b, b, b)), Vector3(p.x, y - 0.05, p.y)), p])
	var ch := Rect2(r[0][2] if r else Vector2.INF, Vector2.ZERO)
	var bf := {}
	for d: Array in r:
		ch = ch.expand(d[2])
		if not bf.has(d[0]): bf[d[0]] = PackedFloat32Array()
		bf[d[0]].append_array(_bufer(d[1]))
	return [k, r, ts, [ch, bf]]

func _katak_qoy(l: Array) -> void:
	for n: Array in l:
		katak[n[0]] = n[1]
		kat_t[n[0]] = n[2]
		kat_b[n[0]] = n[3]
	daraxt_o = []

func _daraxt() -> void: # har kadrda: yangi kataklar orqa ipda tayyorlanadi, eskilari chiqadi, chiziladiganlari yangilanadi
	var mt: RefCounted = mah.motor
	var m := Vector2i((tp / 64.0).floor())
	if m != katak_m and mt.bosh(): # kataklar ro'yxati faqat orqa ip bo'sh paytda o'zgaradi
		katak_m = m
		_katak_nav(m)
	if katak_nav and not mt.bor("katak"):
		var l := katak_nav.slice(-4) # eng yaqin to'rttasi
		katak_nav.resize(katak_nav.size() - l.size())
		mt.ber(4, "katak", func(): return l.map(_katak_yarat), _katak_qoy)
	if kadr % 24 != 3 or daraxt_o == [tp, dar_r] or mt.bor("daraxt"): return # joyimizda turibmiz: hech narsa o'zgarmagan
	daraxt_o = [tp, dar_r]
	mt.ber(2, "daraxt", _daraxt_tanla.bind(tp, dar_r), _daraxt_qoy)

func _katak_nav(m: Vector2i) -> void:
	katak_nav.clear()
	var R := roundi([5, 7, 9, 11][H.s.grafika] * Motor.korish())
	for z in range(-R, R + 1):
		for x in range(-R, R + 1):
			var k := m + Vector2i(x, z)
			if x * x + z * z <= R * R and not katak.has(k): katak_nav.append(k)
	katak_nav.sort_custom(func(a, b): return (a - m).length_squared() > (b - m).length_squared())
	for k: Vector2i in katak.keys(): if (k - m).length_squared() > (R + 3) * (R + 3):
		katak.erase(k)
		kat_t.erase(k)
		kat_b.erase(k)
		daraxt_o = []

func _daraxt_tanla(p: Vector2, r: float) -> Array: # qaysi daraxt batafsil, qaysi biri uzoq surat: faqat hisob
	var zich := false
	var b := []
	for i in daraxt_mm.size(): b.append(PackedFloat32Array() if i % 2 else []) # juft: batafsil, toq: uzoq surat
	var yaqin := maxf(900.0, r)
	var m := Vector2i((p / 64.0).floor())
	var kl := kat_b.keys()
	kl.sort_custom(func(a, c): return (a - m).length_squared() < (c - m).length_squared()) # sig'im to'lsa eng uzoqdagilari tushib qoladi, yo'l oldidagisi emas
	for k: Vector2i in kl:
		var c: Array = kat_b[k]
		if not is_inf(c[0].position.x) and p.distance_squared_to(p.clamp(c[0].position, c[0].end)) >= yaqin: # hammasi uzoqda: tayyor bo'lak
			for t: int in c[1]: b[t * 2 + 1].append_array(c[1][t])
			continue
		for d: Array in katak[k]:
			var o: int = d[0] * 2
			if d[2].distance_squared_to(p) < (900.0 if d[0] in [2, 4, 5, 10] else r):
				if b[o].size() < daraxt_mm[o].instance_count:
					b[o].append(d[1])
					continue
				zich = true # bog'da daraxt ko'p: batafsillari yaqinrog'idagina
			b[o + 1].append_array(_bufer(d[1]))
	return [b, zich]

func _daraxt_qoy(n: Array) -> void:
	var b: Array = n[0]
	for i in b.size():
		var m2 := daraxt_mm[i]
		if i % 2 == 0:
			m2.visible_instance_count = b[i].size()
			for q in b[i].size(): m2.set_instance_transform(q, b[i][q])
			continue
		m2.visible_instance_count = mini(m2.instance_count, b[i].size() / 12)
		b[i].resize(m2.instance_count * 12)
		if m2.visible_instance_count and daraxt_b.get(i) != b[i]:
			m2.buffer = b[i]
			daraxt_b[i] = b[i]
	dar_r = clampf(dar_r * (0.8 if n[1] else 1.08), 500.0, 2300.0) # uzoq surat tabiiy: 48 m dan almashadi

static func _bufer(t: Transform3D) -> PackedFloat32Array: # MultiMesh tartibida
	var x := t.basis.x
	var y := t.basis.y
	var z := t.basis.z
	return PackedFloat32Array([x.x, y.x, z.x, t.origin.x, x.y, y.y, z.y, t.origin.y, x.z, y.z, z.z, t.origin.z])

# ---------- Shaharlar ----------
static func qolip(k: String) -> String: return Olam.qolip(k)
static func bino(k: String) -> String: return "qala" if qolip(k) == "xaroba" else qolip(k) # tashlandiq shaharlar ham butun qal'a: joyi va xaritadagi belgisi o'zgarmaydi
static func darvoza(k: String) -> float: return Olam.darvoza(k)
static func eshik(k: String) -> Vector2: return Olam.eshik(k)

func _shaharlar(hammasi := false) -> void: # faqat 3 km ichidagilar yuklanadi, bir chaqiriqda bittadan: kadr qotmaydi
	var uzq := minf(3000.0 * Motor.korish(), 4100.0) # kamera 4200 m gacha ko'radi
	var uzq_q := 1600.0 * minf(Motor.korish(), 2.0)
	var yangi := [] # [masofa, nomi]
	devorlar.clear()
	qala.clear()
	var yq: Array[String] = []
	for k: String in shaharlar.keys():
		if (qishloqlar[k][0] if qishloqlar.has(k) else Olam.joy(k)).distance_to(tp) > (uzq_q + 300.0 if qishloqlar.has(k) else uzq + 400.0):
			shaharlar[k].queue_free()
			shaharlar.erase(k)
	var atrof: Array[String] = mah.motor.atrof(tp, uzq)
	for k in atrof:
		if not qishloqlar.has(k): continue
		var uz: float = tp.distance_to(qishloqlar[k][0])
		if uz < 400.0: yq.append(k)
		if uz < uzq_q and not shaharlar.has(k): yangi.append([uz, k])
	var olka := 0.0 # odamlarning kiyimi va yuzi shu o'lkanikicha
	var yj := Olam.yaqin_joy(tp)
	if Olam.J.joy[yj].davlat in XITOY: olka = 3.0
	elif Olam.J.joy[yj].davlat in RUS: olka = 1.2
	elif Olam.J.joy[yj].tur == "orda" or tp.y < -1500.0: olka = 1.0
	elif tp.y > 1500.0: olka = 2.0
	jch.olka(olka)
	var ochiq: Array[String] = [] # darvozasi ochiq shaharlar
	for k in atrof:
		if qishloqlar.has(k): continue
		var p := Olam.joy(k)
		var uz := p.distance_to(tp)
		var tur := bino(k)
		if uz < 400.0: yq.append(k)
		if uz < 400.0 and DEVOR[tur] > 0.0: devorlar.append([p, DEVOR[tur]])
		if DEVOR[tur] > 0.0 and uz < DEVOR[tur] + 60.0: qala = [p, Vector2(0, 1).rotated(-darvoza(k)), ESHIK[tur][0]]
		if k == "qohira" and uz < 1500.0: for e: Vector3 in EHROM: devorlar.append([Vector2(e.x, e.y), e.z * 0.66, true])
		if not shaharlar.has(k): yangi.append([uz, k])
		if shaharlar.has(k) and uz < 400.0 and shaharlar[k].has_meta("ochiq"):
			var och := ochiqmi(k)
			if och: ochiq.append(k)
			if shaharlar[k].get_meta("ochiq") != och:
				shaharlar[k].set_meta("ochiq", och)
				for e in 2: create_tween().tween_property(shaharlar[k].get_node("eshik%d" % e), "rotation:y", _tabaqa(e, och), 2.5).set_trans(Tween.TRANS_SINE)
		if shaharlar.has(k) and shaharlar[k].has_node("mashal"): shaharlar[k].get_node("mashal").visible = uz < 320.0 and yer.tun > 0.35
	yangi.sort()
	for x: Array in yangi if hammasi else yangi.slice(0, 1): _qur(x[1])
	if yq + ochiq == tos_sh: return
	tos_sh = yq + ochiq
	tos = Yer.Tosiq.new()
	for k in yq:
		var q: Array = qishloqlar.get(k, [])
		var p: Vector2 = q[0] if q else Olam.joy(k)
		var a: float = q[1] if q else darvoza(k)
		for t: Array in TOS[q[2] if q else bino(k)] + (TOS.get(bino(k) + "_eshik", []) if not q and not k in ochiq else []): tos.qosh(p + Vector2(t[0], t[1]).rotated(-a), t[2], t[3], a + t[4], Olam.bal(p.x, p.y) + t[5])

func _qur(k: String) -> void:
	if not qishloqlar.has(k):
		shaharlar[k] = _shahar(k, Olam.joy(k), bino(k))
		return
	var q: Array = qishloqlar[k]
	shaharlar[k] = shahar_yasa(q[2])
	shaharlar[k].position = Vector3(q[0].x, Olam.bal(q[0].x, q[0].y), q[0].y)
	shaharlar[k].rotation.y = q[1]
	add_child(shaharlar[k])

func _qishloqlar() -> void: # yo'l bo'ylab, tekis joylarda: har doim o'sha joyda chiqadi
	var g := RandomNumberGenerator.new()
	for k: String in Olam.J.joy: if not H.yoqolgan(k): mah.qosh(k, qolip(k), Olam.joy(k), darvoza(k))
	for i in Olam.J.yol.size():
		var y: Array = Olam.J.yol[i]
		g.seed = hash([y[0], y[1]])
		var kut := g.randf_range(380.0, 700.0)
		for q in range(3, y.size() - 1):
			var p := Vector2(y[q][0], y[q][1])
			kut -= p.distance_to(Vector2(y[q - 1][0], y[q - 1][1]))
			if kut > 0.0 or i < Olam.J.eski[1] and not "q%d_%d" % [i, q] in Olam.J.eski[2]: continue # eski yo'llarda faqat eski qishloqlar
			var o := Vector2(y[q + 1][0] - y[q - 1][0], y[q + 1][1] - y[q - 1][1]).normalized().orthogonal()
			for yn: float in [44.0, -44.0, 62.0, -62.0, 85.0, -85.0]:
				var c := p + o * yn
				var h := Olam.bal(c.x, c.y)
				var mos := true
				for b in 12:
					var e := c + Vector2.from_angle(b * TAU / 6.0) * (15.0 if b < 6 else 30.0)
					if absf(Olam.bal(e.x, e.y) - h) > 1.6 or Olam.tur(e.x, e.y).x > 0.1 or Olam.tur(e.x, e.y).y > 0.3: mos = false
				if not mos or qishloqlar.values().any(func(x): return x[0].distance_to(c) < 260.0): continue
				var yj := Olam.yaqin_joy(c, 9999 if i >= Olam.J.eski[1] else Olam.J.eski[0]) # 0.50 da qo'shilgan joylar eski qishloqlarni o'zgartirmaydi
				if Olam.joy(yj).distance_to(c) < (140.0 + Mahalla.J.get(qolip(yj), {"R": 120.0}).R): continue
				var tur := "xqishloq%d" % (g.randi() % 2) if Olam.J.joy[yj].davlat in XITOY else "rqishloq%d" % ((g.randi() % 2) * int(Olam.J.joy[yj].davlat in RUS)) if Olam.J.joy[yj].davlat in RUS + SHIMOL else ("ovul%d" % (g.randi() % 2) if Olam.J.joy[yj].tur == "orda" or g.randf() < (0.7 if c.y < -1500.0 else 0.15) else "qishloq%d" % (g.randi() % 3))
				qishloqlar["q%d_%d" % [i, q]] = [c, atan2(p.x - c.x, p.y - c.y), tur]
				mah.qosh("q%d_%d" % [i, q], tur, c, atan2(p.x - c.x, p.y - c.y))
				kut = g.randf_range(520.0, 1100.0)
				break

const ESHIK := {"shahar": [47.44, 3.95, 9.2, preload("res://model/qamal_eshik.glb")], "qala": [30.35, 3.24, 7.58, preload("res://model/qamal_eshik.glb")],
	"xitoy": [41.23, 4.4, 8.6, preload("res://model/qamalx_eshik.glb")], "rus": [45.58, 2.6, 6.8, preload("res://model/qamalr_eshik.glb")]} # z, yarim eni (asbob/ichkari.py D), ravoqni to'ldiradigan balandlik
func ochiqmi(k: String) -> bool: # dushman shahrining darvozasi yopiq; ichida qolib ketgan bo'lsa qamalib qolmaydi
	return not H.dushmanmi(H.egasi(k)) or Olam.joy(k).distance_to(tp) < ESHIK[bino(k)][0] - 1.5

static func _tabaqa(e: int, och: bool) -> float: return (PI if e else 0.0) + (0.0 if not och else -1.5 if e else 1.5) # ichkariga ochiladi

func _shahar(k: String, p: Vector2, tur: String) -> Node3D:
	var mj: bool = Olam.J.joy[k].davlat in SHIMOL and tur == "rus"
	var us := uslub(k) if tur in ["shahar", "qala"] else ""
	var n := shahar_yasa(tur, mj, us)
	if us and tur == "shahar": obida(n, us, Vector3(-13, 0, -16))
	if mj: _masjid(n, Vector3(-15, 0, -14), 1.15)
	n.position = Vector3(p.x, Olam.bal(p.x, p.y), p.y)
	n.rotation.y = darvoza(k)
	add_child(n)
	if DEVOR[tur] > 0.0:
		n.set_meta("ochiq", ochiqmi(k))
		for e in 2: # darvoza tabaqalari
			var q: Array = ESHIK[tur]
			var mi := MeshInstance3D.new()
			mi.name = "eshik%d" % e
			mi.mesh = Yer.mesh_ol(q[3])
			mi.material_override = _shahar_mat(int(tur == "rus"))
			var o: Vector3 = mi.mesh.get_aabb().size
			mi.position = Vector3(q[1] * (1.0 if e else -1.0), 0.0, q[0])
			mi.scale = Vector3(q[1] / o.x, q[2] / o.y, 1.0)
			mi.rotation.y = _tabaqa(e, n.get_meta("ochiq"))
			mi.visibility_range_end = [260.0, 420.0, 620.0, 900.0][H.s.grafika] * Motor.korish()
			n.add_child(mi)
		var ms := Node3D.new()
		ms.name = "mashal"
		ms.visible = false
		n.add_child(ms)
		for q: float in [-1.0, 1.0]: Yer.gulxan(ms, Vector3(q * 6.5, 2.6, 47.5 if tur == "xitoy" else DEVOR[tur] - 1.0), 0.6)
	if k == "qohira":
		var e := Node3D.new()
		n.add_child(e)
		e.global_transform = Transform3D(Basis(), n.position)
		_ehromlar(e)
	return n

static func _masjid(n: Node3D, p: Vector3, b: float) -> void: # xodadan qurilgan, minorasi tomidan chiqqan
	for u in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = Yer.mesh_ol([preload("res://model/masjid.glb"), preload("res://model/masjid_uzoq.glb")][u])
		mi.material_override = _shahar_mat(1)
		mi.position = p
		mi.scale = Vector3.ONE * b
		if u: mi.visibility_range_begin = 300.0
		else: mi.visibility_range_end = 300.0
		n.add_child(mi)

static func shahar_yasa(tur: String, masjid := false, us := "") -> Node3D: # yaqin va uzoq modeli bilan; darvoza +z tomonda
	var n := Node3D.new()
	var ch: Array = [0.0, (105.0 if DEVOR.get(tur, 0.0) > 0.0 or tur == "orda" else 75.0) * [0.45, 0.7, 1.0, 1.6][H.s.grafika], [150.0, 300.0, 620.0, 900.0][H.s.grafika] * Motor.korish(), 0.0] # yaqin, o'rta va uzoq modelining chegaralari
	var m: Array = SHAHAR[tur]
	if m.size() < 3: ch.remove_at(1) # rus shaharlari: o'rta modeli yo'q
	for u in m.size():
		var mi := MeshInstance3D.new()
		mi.mesh = Yer.mesh_ol(m[u])
		mi.material_override = _shahar_mat(qator(us, tur == "shahar") if us else 2 if masjid else int(tur == "rus" or tur.begins_with("rq")))
		mi.visibility_range_begin = ch[u]
		mi.visibility_range_end = ch[u + 1]
		if m.size() == 3 and u: # o'rta model ham uzoqda ertaroq yengillashadi
			mi.set_meta("uzoq", ch[2])
			mi.add_to_group("shahar_uzoq")
		if m.size() == 3 and u < 2: # telefon ulgurmasa o'rta model yaqinroqdan boshlanadi: yaqin_masofa()
			mi.set_meta("yaqin", ch[1])
			mi.add_to_group("shahar_yaqin")
		if u == m.size() - 1 or m.size() == 3 and u == 0: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif u == 1 and m.size() == 3: # yaqinda soyani ham o'rta model tushiradi: ikki barobar yengil, yuzasi yaqin modelnikidan chiqmaydi (asbob/meros.py)
			var s := mi.duplicate()
			s.visibility_range_begin = 0.0
			s.visibility_range_end = ch[1]
			s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			n.add_child(s)
		n.add_child(mi)
	return n

static func yaqin_masofa(t: SceneTree) -> void: # kod/asosiy.gd har soniyada chaqiradi
	for m: MeshInstance3D in t.get_nodes_in_group("shahar_yaqin"):
		var r: float = m.get_meta("yaqin") * Jangchilar.lod
		if m.visibility_range_begin > 0.0: m.visibility_range_begin = r
		else: m.visibility_range_end = r
	for m: MeshInstance3D in t.get_nodes_in_group("shahar_uzoq"):
		var r: float = m.get_meta("uzoq") * Jangchilar.lod
		if m.visibility_range_end > 0.0: m.visibility_range_end = r
		else: m.visibility_range_begin = r

# O'lkalar me'morchiligi: [devor tusi, davlatlari]. Binolari: asbob/obida.py
const USLUB := {"eron": [Vector4(1.10, 1.02, 0.84, 0.0), ["kart", "sarbador", "vali", "mozandaron", "jaloiriy", "muzaffar", "seyiston", "hurmuz", "shirvon", "qoraqoyunli"]],
	"misr": [Vector4(1.30, 1.22, 1.06, 0.45), ["misr", "arab"]],
	"hind": [Vector4(1.22, 0.88, 0.74, 0.1), ["dehli", "kashmir"]],
	"rum": [Vector4(0.84, 0.86, 0.88, 0.7), ["eretna", "zulqadir", "qaramon", "usmonli", "germiyon", "oydin", "jandar", "oqqoyunli", "artuqiy"]],
	"gurji": [Vector4(1.20, 1.12, 0.98, 0.55), ["gurjiston", "trabzon", "kilikiya", "vizantiya", "ritsar", "genuya"]],
	"xorazm": [Vector4(0.96, 0.95, 0.92, 0.15), ["xorazm", "oltin", "oqorda"]],
	"saroy": [Vector4(1.04, 1.0, 0.92, 0.0), []]}
static func uslub(k: String) -> String: # shahar qaysi o'lka me'morchiligida; "": Turkiston
	if k in ["samarqand", "kesh"]: return "saroy"
	for u: String in USLUB: if Olam.J.joy.has(k) and Olam.J.joy[k].davlat in USLUB[u][1]: return u
	return ""

static func qator(u: String, bosh := false) -> int: return 4 + USLUB.keys().find(u) * 2 - int(bosh) # _sm dagi o'rni; bosh: jome masjid o'rni bo'sh

static func obida(n: Node3D, u: String, p: Vector3, b := 1.0) -> void: # yaqin va uzoq modeli
	for i in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = Yer.mesh_ol(load("res://model/obida_%s%s.glb" % [u, "_uzoq" if i else ""]))
		mi.material_override = _shahar_mat()
		mi.position = p
		mi.scale = Vector3.ONE * b
		if i:
			mi.visibility_range_begin = 170.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else: mi.visibility_range_end = 170.0
		n.add_child(mi)

static var _sm: Array[ShaderMaterial] = []
static func _shahar_mat(rus := 0) -> ShaderMaterial: # 0 sharq, 1 shimol yog'och me'morchiligi, 2 o'sha, cherkovsiz
	if _sm.is_empty(): for r in 3 + USLUB.size() * 2:
		var m := ShaderMaterial.new()
		m.shader = Siqiq.shader(preload("res://shader/bino.gdshader"))
		m.set_shader_parameter("rasm", [Siqiq.rasm("qala.jpg"), Siqiq.rasm("shimol.jpg")][int(r in [1, 2])])
		m.set_shader_parameter("nor", [Siqiq.rasm("qala_n.jpg"), Siqiq.rasm("shimol_n.jpg")][int(r in [1, 2])])
		m.set_shader_parameter("yogoch", r in [1, 2])
		if r == 2: m.set_shader_parameter("yashir", PackedVector3Array([Vector3(-15, -14, 12.5), Vector3(20, 8, 8), Vector3(-2, -22, 4)]))
		if r > 2: # o'lka uslubi: toq raqamlisida jome masjid o'rni bo'sh, u yerga o'sha o'lkaning bosh binosi qo'yiladi
			m.set_shader_parameter("tus", USLUB.values()[(r - 3) / 2][0])
			if r % 2: m.set_shader_parameter("yashir", PackedVector3Array([Vector3(-13, -16, 13.25), Vector3(1, -9, 2.75), Vector3.ZERO]))
		m.set_shader_parameter("mayda", Siqiq.rasm("mayda.png"))
		m.set_shader_parameter("qat", Siqiq.rasm("bino.jpg"))
		m.set_shader_parameter("qat_n", Siqiq.rasm("bino_n.jpg"))
		m.set_shader_parameter("bsh", Yer.SHOVQIN)
		_sm.append(m)
	return _sm[rus]

const EHROM := [Vector3(-11100, 3297, 92), Vector3(-11165, 3385, 86), Vector3(-11215, 3455, 44)] # x, z, asosi: Qohiraning g'arbida
func _ehromlar(o: Node3D) -> void: # qoplamasi ko'chgan zinapoyali toshlar
	var m := StandardMaterial3D.new()
	m.albedo_texture = Siqiq.rasm("yer_qoya.jpg")
	m.albedo_color = Color(2.7, 2.25, 1.6)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.11
	m.roughness = 0.95
	var ts: Array[Transform3D] = []
	for e: Vector3 in EHROM:
		var y := Olam.bal(e.x, e.y) - 4.0
		var b := e.z * 0.64 / 36.0
		for i in 36: ts.append(Transform3D(Basis.from_scale(Vector3(e.z * (1.0 - i / 36.0), b, e.z * (1.0 - i / 36.0))), Vector3(e.x, y + (i + 0.5) * b, e.y) - o.global_position))
	var mi: MultiMeshInstance3D = yer._mm(BoxMesh.new(), m, ts, 0.0)
	mi.reparent(o, false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# ---------- Yo'ldagi to'dalar ----------
func _todalar() -> void: # har yo'lda bittadan: uzoqroq oxiridagi davlatniki
	for i in Olam.J.yol.size():
		var y: Array = Olam.J.yol[i]
		var k: String = y[i % 2]
		var d := H.egasi(k)
		var asos: int = int(Olam.J.joy[k].asos)
		if i % 4 == 3: d = "qaroqchi"
		elif d == "temur": continue
		var id := "t%d" % i
		if H.s.todalar.has(id): continue
		var g := RandomNumberGenerator.new()
		g.seed = hash([i, int(H.s.kun / 2.0)])
		var l := PackedVector2Array()
		for q in range(2, y.size()): l.append(Vector2(y[q][0], y[q][1]))
		var u := 0.0
		for q in range(1, l.size()): u += l[q].distance_to(l[q - 1])
		if u < 160.0: continue
		var t := {"id": id, "davlat": d, "n": _toda_soni(k, g.randi_range(5, 12) + int(asos * g.randf_range(0.08, 0.3))) if d != "qaroqchi" else g.randi_range(5, 9) + int(H.jami() / 5.0), "yol": l, "uz": u, "u": g.randf_range(75.0, u - 75.0), "t": 1.0 if g.randf() < 0.5 else -1.0,
			"p": Vector2.ZERO, "v": Vector2.ZERO, "yon": 0.0, "hol": "yol", "faza": g.randf(), "sovuq": 0.0}
		t.p = _yol_nuqta(t)
		if t.p.distance_to(tp) > 200.0: todalar.append(t) # yonginangizda birdan paydo bo'lmaydi
	_yurishlar()

func _toda_soni(k: String, n: int) -> int: # siz kuchaygan sari yo'llarni kattaroq to'dalar qo'riqlaydi
	return mini(int(n * maxf(1.0, H.jami() / 60.0)), maxi(n, int(H.kishi(k) * 0.3)))

func _yurishlar() -> void: # davlatlarning shahar olishga ketayotgan qo'shinlari haqiqiy yo'lda yuradi
	for i in range(todalar.size() - 1, -1, -1):
		if todalar[i].has("ga") and not H.s.yurish.any(func(y): return "y" + y.dan == todalar[i].id): todalar.remove_at(i)
	for y: Dictionary in H.s.yurish:
		var id: String = "y" + y.dan
		if todalar.any(func(t): return t.id == id): continue
		for q: Array in Olam.graf[y.dan]:
			if q[0] != y.ga: continue
			var r: Array = Olam.J.yol[q[2]]
			var l := PackedVector2Array()
			for k in range(2, r.size()): l.append(Vector2(r[k][0], r[k][1]))
			if r[0] != y.dan: l.reverse()
			var t := _toda_yasa(id, y.davlat, int(y.n), l)
			t.u = clampf((H.s.kun + H.s.soat / 24.0 - y.kun) / H.YUR_KUN, 0.0, 1.0) * maxf(0.0, t.uz - 160.0) + 80.0
			t.t = 1.0
			t.ga = y.ga
			t.p = _yol_nuqta(t)
			todalar.append(t)
			break

func _toda_yasa(id: String, d: String, n: int, l: PackedVector2Array) -> Dictionary:
	var u := 0.0
	for q in range(1, l.size()): u += l[q].distance_to(l[q - 1])
	return {"id": id, "davlat": d, "n": n, "yol": l, "uz": u, "u": u * 0.5, "t": 1.0, "p": Vector2.ZERO, "v": Vector2.ZERO, "yon": 0.0, "hol": "yol", "faza": randf(), "sovuq": 0.0}

func _begona_jang() -> void: # oldinda, yo'l ustida ikki davlat qo'shini to'qnashadi: Temur aralashishi ham, chetlab o'tishi ham mumkin
	for urin in 40:
		var y: Array = Olam.J.yol[randi() % Olam.J.yol.size()]
		if y.size() < 8: continue
		var i := randi_range(4, y.size() - 3)
		var p := Vector2(y[i][0], y[i][1])
		var uz := p.distance_to(tp)
		if uz < 210.0 or uz > 420.0 or (p - tp).dot(Vector2(-sin(tyon), -cos(tyon))) < 0.0: continue
		if Olam.J.joy.keys().any(func(k): return Olam.joy(k).distance_to(p) < 130.0): continue
		var a := H.egasi(y[0])
		var b := H.egasi(y[1])
		if a == b or b == "temur":
			for q: Array in Olam.graf.get(y[1], []) + Olam.graf.get(y[0], []):
				var e := H.egasi(q[0])
				if e != a and e != "temur": b = e
		if a == b or b == "temur" or randf() < 0.25: b = "qaroqchi"
		if a == "temur" or a == b: continue
		var l := PackedVector2Array()
		for q in range(2, y.size()): l.append(Vector2(y[q][0], y[q][1]))
		var f := Vector2(y[i + 1][0], y[i + 1][1]) - p
		f = f.normalized() * 30.0
		var n := randi_range(16, 38)
		var x := _toda_yasa("j%d" % kadr, a, int(n * randf_range(0.8, 1.25)), l)
		var z := _toda_yasa("k%d" % kadr, b, n, l)
		for t: Array in [[x, z, -1.0], [z, x, 1.0]]:
			t[0].p = p + f * t[2]
			t[0].raqib = t[1]
			t[0].hol = "ur"
			t[0].bosh = t[0].n
			t[0].yon = atan2(f.x * t[2], f.y * t[2])
			for k in l.size(): if l[k] == p: t[0].u = t[0].uz * k / l.size()
			todalar.append(t[0])
		return

func _rangi(t: Dictionary) -> String: # begona jangda ikki tomon ikki xil rangda
	if t.id[0] in ["j", "k"]: return "otliq2" if t.id[0] == "j" else "otliq1"
	return "otliq1" if t.davlat == "qaroqchi" or H.dushmanmi(t.davlat) else "otliq2"

func _urish(t: Dictionary, dt: float) -> void: # to'da boshqa to'da bilan jang qilyapti
	var r: Dictionary = t.raqib
	var d: Vector2 = r.p - t.p
	var uz := d.length()
	t.v = t.v.move_toward(d.normalized() * (10.0 if uz > 9.0 else 0.0), 8.0 * dt)
	if uz > 13.0: return
	t.kut = t.get("kut", randf()) - dt
	while t.kut <= 0.0 and t.n > 0: # uzoqdagi jang yarim soniyalab hisoblanadi: qadamga sig'gan zarbalarning hammasi, ehtimoli yaqindagidek
		t.kut += randf_range(0.5, 1.3)
		if randf() >= 0.35 + 0.4 * r.n / float(r.n + t.n): continue # ko'pchilik tomon tezroq yo'qotish yetkazadi
		t.n -= 1
		if t.p.distance_to(tp) > 450.0: continue
		var o: Vector2 = t.p + Vector2(randf_range(-6, 6), randf_range(-6, 6))
		jasad.append([o, randf() * TAU, _rangi(t), randf_range(0.75, 1.15), 0.0])
		if jasad.size() > 40: jasad.pop_front()
	if t.n < t.bosh * 0.4 or t.n < 4: # qo'mondoni yutqazayotganini tushunadi: qolganini olib qochadi
		t.hol = "qoch"
		t.xavf = r.p
		t.erase("raqib")
		r.erase("raqib")
		r.hol = "yol"
		if t.p.distance_to(tp) < 300.0: hud.xabar("%s %sdan ustun keldi" % [Olam.J.davlat[r.davlat].nom, Olam.J.davlat[t.davlat].nom], true)

func _yol_nuqta(t: Dictionary) -> Vector2:
	var u: float = t.u
	var l: PackedVector2Array = t.yol
	for i in range(1, l.size()):
		var d := l[i].distance_to(l[i - 1])
		if u <= d: return l[i - 1].lerp(l[i], u / maxf(d, 0.01))
		u -= d
	return l[-1]

func _toda_yur(dt: float) -> void:
	yaqin_toda = {}
	jang_kut -= dt * minf(1.0, tez / 8.0) # yurgan sari uchraydi
	if jang_kut < 0.0:
		jang_kut = randf_range(70.0, 130.0)
		_begona_jang()
	if H.s.kun != kun_bor: _kun_yangiligi()
	var chek := maxf(700.0 * Motor.hisob(), 420.0 * Motor.korish() + 60.0) # ko'rinib turgani hamisha to'liq yashaydi
	if kadr % 30 == 7: for i in range(todalar.size() - 1, -1, -1): # begona jang qatnashchilari jangi tugab, uzoqda qolsa kerak emas
		if todalar[i].id[0] in ["j", "k"] and not todalar[i].has("raqib") and todalar[i].p.distance_to(tp) > chek: todalar.remove_at(i)
	for i in range(kadr % 30, todalar.size(), 30): # uzoqda: yarim soniyada bir marta, o'tgan vaqtiga yarasha. Yo'li, soni va jangining natijasi yo'qolmaydi
		var t: Dictionary = todalar[i]
		if t.p.distance_to(tp) <= chek: continue
		if not t.has("raqib"): _qadam(t, 5.0, dt * 30.0)
		else:
			_urish(t, dt * 30.0)
			if t.has("raqib"): t.p = t.p.move_toward(t.raqib.p, clampf((t.p.distance_to(t.raqib.p) - 9.0) * 0.5, 0.0, 300.0 * dt))
	if kadr % 15 == 0 or toda_son != todalar.size():
		toda_son = todalar.size()
		faol_t = todalar.filter(func(t): return t.p.distance_to(tp) <= chek)
	var eng := 45.0
	for t: Dictionary in faol_t:
		var uz: float = t.p.distance_to(tp)
		t.sovuq -= dt
		var yov: bool = H.dushmanmi(t.davlat)
		if t.has("raqib"): t.hol = "ur"
		if t.get("ov") and (uz < 60.0 or t.ov.hol == "ketdi"): t.ov = null
		if t.get("ov"): # karvon quvyapti
			t.v = t.v.move_toward((t.ov.p - t.p).normalized() * 11.0, 9.0 * dt)
			if t.p.distance_to(t.ov.p) < 7.0: _talandi(t)
		elif t.hol != "ur" and uz < 130.0 and toxta <= 0.0 and t.sovuq <= 0.0 and (yov or t.davlat == "qaroqchi"):
			t.hol = "quv" if t.n * 1.35 >= H.jami() else "qoch"
		elif not t.hol in ["yol", "ur"] and uz > 210.0:
			t.hol = "yol"
			t.erase("xavf")
		match t.hol if not t.get("ov") else "ov":
			"ov": pass
			"quv": t.v = t.v.move_toward((tp - t.p).normalized() * 14.5, 9.0 * dt)
			"ur": _urish(t, dt)
			"qoch": t.v = t.v.move_toward((t.p - t.get("xavf", tp)).normalized() * 12.5, 9.0 * dt)
			_:
				var o := _yol_nuqta(t)
				if t.p.distance_to(o) > 6.0: t.v = t.v.move_toward((o - t.p).normalized() * 8.0, 9.0 * dt)
				else:
					var oldin: Vector2 = t.p
					_qadam(t, 5.0, dt)
					t.v = (t.p - oldin) / maxf(dt, 0.001)
					t.p = oldin
		if Olam.tur(t.p.x + t.v.x * 0.5, t.p.y + t.v.y * 0.5).x > 0.9: t.v = -t.v * 0.5
		t.p = _tik(t.p, t.p + t.v * dt) if t.hol != "yol" else t.p + t.v * dt # quvgan ham, qochgan ham tik qoyani aylanib o'tadi: Temur chiqolmagan joyga ular ham chiqmaydi
		if t.v.length() > 0.5: t.yon = lerp_angle(t.yon, atan2(-t.v.x, -t.v.y), minf(1.0, 5.0 * dt))
		t.faza = fmod(t.faza + dt * Jangchilar.qadam(t.v.length()), 64.0)
		if uz < eng:
			eng = uz
			yaqin_toda = t
		if t.hol == "quv" and uz < 8.0 and toxta <= 0.0: return _toda_oyna(t, true)

func _qadam(t: Dictionary, tez: float, dt: float) -> void:
	t.u += t.t * tez * dt
	if t.has("ga"): t.u = minf(t.u, t.uz - 80.0) # shahar ostida qamalga turadi
	if t.u < 70.0 or t.u > t.uz - 70.0: t.t = 1.0 if t.u < 70.0 else -1.0
	t.p = _yol_nuqta(t)

func _qissalar() -> void: # ochiq voqealarning odami shahar oldida turadi
	qissalar.clear()
	for o: Dictionary in H.s.qissa.ochiq:
		var c := eshik(o.joy)
		var n := (c - Olam.joy(o.joy)).normalized()
		var p := c + n * 10.0 + n.orthogonal() * 9.0
		if p.distance_to(tp) > 700.0: continue
		for i in 24: # uy yoki daraxt ichida turmasin
			var q := p + Vector2.from_angle(i * 2.4) * i * 0.8
			if not _ichkari(q) and Olam.tur(q.x, q.y).x < 0.3 and Olam.qiya(q).length() < TIK:
				p = q
				break
		qissalar.append([o, p, Qissa.tarif(o)])

func _qissa_oyna(o: Dictionary) -> void:
	if Sahnalar.S.has(o.k) and not o.k in H.s.korilgan: return H.asosiy.och("sahna", {"k": o.k, "voqea": o, "keyin": ["dunyo", {}]})
	var w := _oyna(Qissa.tarif(o).nom, true)
	Solnoma.suhbat(w[1], o, func():
		_qissalar()
		yaqin_qissa = {}
		H.saqla()
		_yop(w))

func _kun_yangiligi() -> void: # yangi kun: dunyoda nima o'zgardi
	kun_bor = H.s.kun
	var yangi: Array = H.s.xabar.filter(func(x): return not xabar_bor.has(x))
	xabar_bor = H.s.xabar.duplicate()
	for x: Array in yangi.slice(0, 2): hud.xabar(x[1], H.xabar_turi(x[1]) < 2)
	_yurishlar()

# ---------- Yo'ldagi odamlar: har guruh atrofga qarab o'zi qaror qiladi ----------
const ODAM := { # yurish tezligi, qochish tezligi, nomi
	"karvon": [2.6, 5.5, "Karvon"], "yolovchi": [1.5, 4.6, "Yo'lovchilar"], "chopon": [0.5, 4.2, "Cho'pon"], "soqchi": [5.0, 13.0, "Soqchilar"]}

func _odam_qosh(a: float, b: float) -> void: # Temurdan a..b metr naridagi yo'l bo'yida paydo bo'ladi
	var y: Array = Olam.J.yol[randi() % Olam.J.yol.size()]
	for urin in 60: # yaqin o'tadigan yo'lni tasodifiy qidiramiz
		y = Olam.J.yol[randi() % Olam.J.yol.size()]
		var n: Array = y[randi_range(2, y.size() - 1)]
		if Vector2(n[0], n[1]).distance_to(tp) < b + 150.0: break
	var l := PackedVector2Array()
	for q in range(2, y.size()): l.append(Vector2(y[q][0], y[q][1]))
	var uz := 0.0
	for q in range(1, l.size()): uz += l[q].distance_to(l[q - 1])
	if uz < 200.0: return
	var o := {"yol": l, "uz": uz, "u": 0.0, "t": 1.0 if randf() < 0.5 else -1.0, "p": Vector2.ZERO, "v": Vector2.ZERO, "yon": 0.0, "faza": randf(), "hol": "yol", "gap": "", "gap_t": 0.0, "oy": randf(), "urug": randf(), "xavf": Vector2.ZERO}
	for urin in 25:
		o.u = randf_range(75.0, uz - 75.0)
		o.p = _yol_nuqta(o)
		var d: float = o.p.distance_to(tp)
		if d > a and d < b and not odamlar.any(func(q): return q.p.distance_to(o.p) < 60.0): break
		if urin == 24: return
	var chet: String = y[0] if o.u < uz / 2.0 else y[1]
	o.davlat = H.egasi(chet)
	o.shahar = chet
	o.manzil = y[1] if o.t > 0.0 else y[0]
	if o.manzil in ["qaroqchi", "soliqchi", "ilyos"]: # dushman qarorgohiga savdogar bormaydi
		o.t = -o.t
		o.manzil = y[1] if o.t > 0.0 else y[0]
	var r := randf()
	var yaqinmi := minf(o.u, uz - o.u) < 420.0
	o.tur = "karvon" if r < 0.12 else ("yolovchi" if r < 0.66 else ("soqchi" if r < 0.82 and yaqinmi and o.davlat != "qaroqchi" else "chopon"))
	o.son = {"karvon": randi_range(3, 5), "yolovchi": randi_range(1, 4), "chopon": randi_range(9, 15), "soqchi": randi_range(5, 9)}[o.tur]
	if o.tur == "chopon": # yo'ldan chetroqda, o'tloqda
		o.p += Vector2.from_angle(randf() * TAU) * 26.0
		if Olam.tur(o.p.x, o.p.y).x > 0.2 or Olam.J.joy.keys().any(func(k): return Olam.joy(k).distance_to(o.p) < 85.0): return
	o.uy = o.p
	odamlar.append(o)

func _karvonlar() -> void: # xaritadagi karvon yaqinga kelsa, shu yerda jonli ko'rinadi va yo'lini o'zi davom ettiradi
	for kv: Dictionary in H.s.karvon:
		if Karvon.jonli.has(int(kv.id)): continue
		var p := Karvon.joyi(kv)
		if p.distance_to(tp) > 560.0: continue
		Karvon.jonli[int(kv.id)] = true
		var o := {"kv": kv, "r": -1, "tur": "karvon", "son": int(kv.son), "p": p, "uy": p, "v": Vector2.ZERO, "yon": 0.0, "faza": randf(), "hol": "yol", "gap": "", "gap_t": 0.0, "oy": randf(), "urug": fposmod(int(kv.id) * 0.377, 1.0), "xavf": Vector2.ZERO, "dam": 0.0, "davlat": H.egasi(kv.dan)}
		_karvon_yoli(o)
		odamlar.append(o)

func _karvon_yoli(o: Dictionary) -> void:
	var c := Karvon.chiziq(o.kv)
	o.merge({"r": int(o.kv.r), "yol": c[1], "uz": c[2][-1], "t": 1.0, "u": float(o.kv.u), "manzil": o.kv.ga, "shahar": o.kv.ga if o.kv.u > c[2][-1] * 0.5 else o.kv.dan, "son": int(o.kv.son)}, true)

func _karvon_qadam(o: Dictionary, dt: float) -> Vector2: # xohlagan tezligi: yuradi, kechasi va shaharda dam oladi
	if o.r != int(o.kv.r): _karvon_yoli(o)
	var tur: bool = o.kv.hol == "tur" or Karvon.kechami()
	o.dam = move_toward(o.dam, 2.0 if tur and o.v.length() < 0.4 else 0.0, dt * 0.3)
	o.u = float(o.kv.u)
	var n := _yol_nuqta(o)
	if o.p.distance_to(n) > 5.0: return (n - o.p).normalized() * ODAM.karvon[0] * 1.6
	if tur or o.dam > 1.0: return Vector2.ZERO
	o.kv.u += ODAM.karvon[0] * dt
	o.u = o.kv.u
	if o.kv.u >= o.uz:
		Karvon.yetdi(o.kv)
		if int(o.kv.ozim): _karvon_ayir(o) # moli sotildi, tarqaldi
	return (_yol_nuqta(o) - n) / maxf(dt, 0.001)

func _karvon_ayir(o: Dictionary) -> void:
	Karvon.jonli.erase(int(o.kv.id))
	o.erase("kv")

func _gap(o: Dictionary, m: String) -> void:
	if o.gap_t > -6.0: return # tinmay gapirmaydi
	o.gap = m
	o.gap_t = 4.0
	O.gap(KIM[o.tur], [m], clampf(1.15 - o.p.distance_to(tp) / 55.0, 0.0, 1.0), _tovush(o))

const KIM := {"karvon": "savdogar", "yolovchi": "savdogar", "chopon": "chopon", "soqchi": "soqchi"}
func _tovush(o: Dictionary) -> float: return 0.93 + 0.14 * o.urug # har kimning ovozi biroz boshqacha

func _odam_oyla(o: Dictionary) -> void:
	# eng yaqin xavf: qaroqchilar yoki shu odamlarga yov bo'lgan to'da
	var xavf := {}
	var eng := 120.0
	for t: Dictionary in todalar:
		if t.davlat != "qaroqchi": continue
		var d: float = t.p.distance_to(o.p)
		if d < eng:
			eng = d
			xavf = t
	var uz: float = o.p.distance_to(tp)
	var keldi: float = tv.dot((o.p - tp).normalized()) # Temur shu tomonga qanday tez kelyapti
	if o.tur == "soqchi":
		if not xavf.is_empty():
			if o.son * 1.4 >= xavf.n: # kuchi yetadi: hujum
				o.hol = "hujum"
				o.xavf = xavf.p
				_gap(o, "Qaroqchilarni uring!")
				if eng < 9.0:
					xavf.n -= randi_range(1, 2)
					xavf.hol = "qoch"
					xavf.ov = null
					xavf.sovuq = 8.0
					if xavf.n < 4:
						H.s.todalar[xavf.id] = H.s.kun
						todalar.erase(xavf)
						hud.xabar("Soqchilar qaroqchilarni tarqatib yubordi", true)
				return
			o.hol = "qoch"
			o.xavf = xavf.p
			_gap(o, "Ular ko'p, chekinamiz!")
			return
		if H.dushmanmi(o.davlat) and uz < 110.0 and H.jami() > o.son: # Temur yov: kuchli bo'lsa chekinadi
			o.hol = "qoch"
			o.xavf = tp
			_gap(o, "Bu Temur! Shaharga xabar bering!")
			return
		o.hol = "salom" if uz < 18.0 else "yol"
		if uz < 18.0: _gap(o, "To'xtang, kimsiz?" if H.munosabat(o.davlat) < 15 else "Yo'lingiz ochiq bo'lsin, amir!")
		return
	if not xavf.is_empty() and eng < (110.0 if xavf.v.length() > 9.0 else 70.0):
		o.hol = "panoh" if uz < 130.0 and H.jami() >= xavf.n and not o.get("qorqdi", false) else "qoch" # kuchli qo'shin yaqin bo'lsa, unga panoh so'raydi
		o.xavf = xavf.p
		_gap(o, "Amir, qaroqchilardan qutqaring!" if o.hol == "panoh" else "Qaroqchilar! Qoching!")
		if o.tur == "karvon" and not xavf.get("ov") and xavf.p.distance_to(tp) > 90.0: xavf.ov = o
		return
	if o.get("qorqdi", false) and uz < 90.0: # talagan odamidan qochadi
		o.hol = "qoch"
		o.xavf = tp
		return
	if uz < 30.0 and keldi > 11.0: # ot ustiga bostirib kelyapti: yo'ldan chetga
		o.hol = "chet"
		o.xavf = tp
		_gap(o, "Ehtiyot bo'ling!")
	elif uz < 15.0:
		o.hol = "salom"
		_gap(o, ["Assalomu alaykum, amir!", "Yo'lingiz oq bo'lsin!", "Xudo yor bo'lsin!"][int(o.urug * 3.0)])
	else: o.hol = "yol"

func _odam_yur(dt: float) -> void:
	yaqin_odam = {}
	var eng := 22.0
	for i in range(odamlar.size() - 1, -1, -1):
		var o: Dictionary = odamlar[i]
		var uz: float = o.p.distance_to(tp)
		if uz > 620.0 or o.has("kv") and not Karvon.jonli.has(int(o.kv.id)):
			o.hol = "ketdi"
			if o.has("kv"): _karvon_ayir(o)
			odamlar.remove_at(i)
			continue
		o.oy -= dt
		o.gap_t -= dt
		if o.oy < 0.0:
			o.oy = randf_range(0.4, 0.7)
			_odam_oyla(o)
		var q: Array = ODAM[o.tur]
		var ist := Vector2.ZERO
		match o.hol:
			"salom": o.yon = lerp_angle(o.yon, atan2(o.p.x - tp.x, o.p.y - tp.y), 3.0 * dt)
			"hujum": ist = (o.xavf - o.p).normalized() * q[1]
			"panoh": ist = (tp - o.p).normalized() * q[1] * clampf((uz - 9.0) / 4.0, 0.0, 1.0)
			"qoch": # xavfdan nari, lekin iloji boricha shahar tomon
				var sh: Vector2 = (eshik(o.shahar) - o.p)
				var nari: Vector2 = (o.p - o.xavf).normalized()
				var yo := sh.normalized()
				ist = (nari + yo * (0.9 if yo.dot(nari) > -0.3 else 0.0)).normalized() * q[1]
				if sh.length() < 12.0: ist = Vector2.ZERO # darvozaga yetdi
			"chet":
				var yn: Vector2 = tv.orthogonal().normalized()
				ist = yn * q[1] * (1.0 if yn.dot(o.p - tp) > 0.0 else -1.0)
			_:
				if o.tur == "chopon": # uyur atrofida sekin o'tlab yuradi
					var m: Vector2 = o.uy + Vector2(cos(sek * 0.066 + o.urug * 9.0), sin(sek * 0.1 + o.urug * 5.0)) * 16.0 - o.p
					ist = m.normalized() * minf(q[0], m.length() * 0.2)
				elif o.has("kv"): ist = _karvon_qadam(o, dt)
				else:
					var n := _yol_nuqta(o)
					if o.p.distance_to(n) > 5.0: ist = (n - o.p).normalized() * q[0] * 1.6
					else:
						var oldin: Vector2 = o.p
						_qadam(o, q[0], dt)
						ist = (o.p - oldin) / maxf(dt, 0.001)
						o.p = oldin
		o.v = o.v.move_toward(ist, 7.0 * dt)
		var yangi: Vector2 = o.p + o.v * dt
		if Olam.tur(yangi.x, yangi.y).x > 0.9: o.v = Vector2.ZERO
		else: o.p = _devor(_tik(o.p, yangi) if o.hol in ["qoch", "hujum", "panoh", "chet"] else yangi)
		if o.v.length() > 0.3: o.yon = lerp_angle(o.yon, atan2(-o.v.x, -o.v.y), minf(1.0, 3.0 * dt))
		o.faza = fmod(o.faza + dt * (Jangchilar.qadam(o.v.length()) if o.tur == "soqchi" else Jangchilar.odam(o.v.length())), 64.0)
		if o.tur == "karvon":
			o.tuya = fmod(o.get("tuya", 0.0) + dt * Jangchilar.tort("tuya", o.v.length(), 3.0), 64.0)
			o.ot = fmod(o.get("ot", 0.0) + dt * Jangchilar.qadam(o.v.length()), 64.0)
		elif o.tur == "chopon": o.qoy = fmod(o.get("qoy", 0.0) + dt * Jangchilar.tort("qoy", maxf(0.12, o.v.length()), 3.0), 64.0)
		if uz < eng:
			eng = uz
			yaqin_odam = o
	if kadr % 50 == 31: _karvonlar()
	if kadr % 50 == 7 and odamlar.size() < 9: _odam_qosh(430.0, 560.0)

func _talandi(t: Dictionary) -> void: # qaroqchilar karvonni bosib oldi
	var o: Dictionary = t.ov
	t.ov = null
	t.sovuq = 12.0
	o.son = 1
	o.tur = "yolovchi"
	o.oy = 6.0
	o.hol = "qoch"
	o.xavf = t.p
	t.talon = true
	if o.has("kv"):
		Karvon.talandi(o.kv)
		_karvon_ayir(o)
	o.gap_t = -9.0
	_gap(o, "Molimizni olib ketishdi!")
	hud.xabar("Qaroqchilar karvonni taladi! Ularni yengsangiz, karvon egasi mukofot beradi", false)

func _odam_chiz(kp: Vector2, kf: Vector2) -> void:
	_sotuvchilar(kp, kf)
	for q: Array in qissalar: if q[1].distance_to(kp) < 300.0 and q[1].distance_to(tp) > 2.0:
		_ot_chiz(q[2].kal, q[1], atan2(q[1].x - tp.x, q[1].y - tp.y) if q[1].distance_to(tp) < 60.0 else 0.0, 0.72 + fmod(absf(hash(q[0].k) * 0.013), 0.43), sek * 0.1, 0.0, kp, kf)
	for o: Dictionary in odamlar:
		var uz: float = o.p.distance_to(kp)
		if uz > 420.0 * Motor.korish() or (uz > 40.0 and (o.p - kp).dot(kf) < 0.0): continue
		var f := Vector2(-sin(o.yon), -cos(o.yon))
		var yn := f.orthogonal()
		var tz: float = o.v.length()
		if uz < 35.0 and tz > 0.3: for i in int(o.son): yer.iz_bos(o.p - f * i * 1.5, o.v, 0.7, 1 if o.tur == "yolovchi" else 2)
		for i in int(o.son):
			var x := 0.72 + fmod(o.urug + i * 0.137, 0.43)
			var s := sin(i * 7.1 + o.urug * 20.0)
			match o.tur:
				"karvon": # tuyalar qator, yonida savdogarlar
					_ot_chiz("tuya0", o.p - f * (4.4 * i - 4.0) + yn * s * 0.3, o.yon + s * 0.06, x, o.get("tuya", 0.0) + i * 0.37, tz, kp, kf, 3.0)
					if i < 3 and o.has("dam"): _tuyakash(o, i, f, yn, tz, kp, kf)
					if i < 3: _ot_chiz("savdogar0", o.p - f * (5.5 * i - 7.0) + yn * (2.9 if i % 2 else -2.9), o.yon, x, o.get("ot", 0.0) + i * 0.21, tz, kp, kf)
				"yolovchi": _ot_chiz("yolovchi0", o.p - f * (1.3 * int(i / 2.0)) + yn * ((i % 2) * 1.3 - 0.6 + s * 0.2), o.yon + s * 0.1, x, o.faza + i * 0.3, tz, kp, kf, 4.4)
				"soqchi": _ot_chiz("otliq1" if H.dushmanmi(o.davlat) else "otliq2", o.p - f * (3.8 * int(i / 2.0)) + yn * ((i % 2) * 3.0 - 1.5), o.yon, x, o.faza + i * 0.31, tz, kp, kf)
				_:
					if i == 0: _ot_chiz("yolovchi0", o.p, o.yon, x, o.faza, tz, kp, kf, 4.4)
					var a: float = i * 2.4 + o.urug * 6.0 # uyur: har biri o'z joyida o'tlaydi
					var q: Vector2 = o.p - f * 3.0 + Vector2.from_angle(a) * (2.2 + 1.35 * sqrt(i)) + Vector2(sin(sek * 0.24 + i), cos(sek * 0.18 + i * 2.0)) * 0.5
					_ot_chiz("echki0" if i % 4 == 3 else "qoy0", q, o.yon + s * (1.4 if tz < 1.0 else 0.25), x, o.get("qoy", 0.0) + i * 0.4, maxf(tz, 0.12), kp, kf, 3.0, false, smoothstep(-0.3, 0.1, sin(sek * 0.21 + i * 2.4)) if tz < 1.0 else 0.0)

func _gulxani(o: Dictionary) -> Vector2: return o.p + Vector2(-cos(o.yon), sin(o.yon)) * 7.5 # karvon to'xtaganda gulxan joyi: chap yonda

func _tuyakash(o: Dictionary, i: int, f: Vector2, yn: Vector2, tz: float, kp: Vector2, kf: Vector2) -> void: # tuyalarni yetaklab boradi, to'xtaganda gulxan atrofida davra qurib o'tiradi
	var c := _gulxani(o)
	var a: float = i * 2.1 + o.urug * 6.0
	var j := c + Vector2.from_angle(a) * 1.7
	var y: Vector2 = o.p - f * (4.4 * i - 1.6) - yn * 1.9
	var d := clampf(o.dam, 0.0, 1.0)
	var otr := clampf(o.dam - 1.0, 0.0, 1.0)
	var yo: float = o.yon
	if d > 0.0 and d < 1.0: yo = atan2(y.x - j.x, y.y - j.y) + (0.0 if o.dam > o.get("dam0", 0.0) else PI)
	elif d >= 1.0: yo = atan2(j.x - c.x, j.y - c.y)
	if i == 2: o.dam0 = o.dam
	if otr >= 1.0: jch.odam_amal = ["otir", fposmod(sek * 0.11 + i * 0.3, 1.0), 1.0]
	elif otr > 0.0: jch.odam_amal = ["chok", otr, minf(1.0, otr * 6.0)]
	_ot_chiz("yolovchi0", y.lerp(j, d), yo, 0.72 + fmod(o.urug + i * 0.21, 0.43), o.faza + i * 0.31 + (y.distance_to(j) * d * 0.45 if d < 1.0 else 0.0), maxf(tz, 1.8 if d > 0.0 and d < 1.0 else 0.0), kp, kf, 4.4)

func _odam_oyna(o: Dictionary) -> void: # suhbat: javobni odamlar o'zi hal qiladi
	var ol := _oyna(ODAM[o.tur][2], true)
	var v: VBoxContainer = ol[1]
	var tr: String = o.tur
	var yop := func(m: String, yaxshi: bool):
		if m != "": hud.xabar(m, yaxshi)
		_saqla()
		_yop(ol)
	var t: String = {"karvon": "%s tomon ketyapmiz, %d tuya mol bor." % [Olam.J.joy[o.manzil].nom, o.son], "yolovchi": "%s tomon ketyapmiz." % Olam.J.joy[o.manzil].nom,
		"chopon": "Qo'y boqib yuribman, amir.", "soqchi": "%s soqchilarimiz. Bizda %d kishi." % [Olam.J.joy[o.shahar].nom, o.son]}[o.tur]
	if o.has("kv"):
		var kv: Dictionary = o.kv
		var ml: String = Bozor.MOL[kv.m][0].to_lower()
		t = "%sdan %sga %d tuyada %s olib ketyapmiz, %d kunlik yo'l qoldi. U yerda narxi %d oltin." % [Olam.J.joy[kv.dan].nom, Olam.J.joy[kv.ga].nom, o.son, ml, Karvon.kun_qoldi(kv), Bozor.narx(kv.ga, kv.m)] if kv.hol == "yol" else "%sga %s olib keldik. Yukni tushirib, yangi mol olamiz." % [Olam.J.joy[kv.ga].nom, ml]
		if int(kv.ozim): t = "Amirim, molingizni %sga olib ketyapmiz. %d kunda yetamiz." % [Olam.J.joy[kv.ga].nom, Karvon.kun_qoldi(kv)]
	var xb := _xabar_top()
	v.add_child(Ui.matn(t + " " + xb[0], 620, 24))
	var ayt := func(m: Array): O.gap(KIM[tr], m, 1.0, _tovush(o))
	ayt.call(["Qo'y boqib yuribman, amir." if tr == "chopon" else ("Biz shahar soqchilarimiz." if tr == "soqchi" else "%s tomon ketyapmiz." % Olam.J.joy[o.manzil].nom)] + xb[1])
	if o.tur in ["yolovchi", "chopon"] and not o.get("sorald", false):
		var narx: int = H.NARX.otliq
		var b := Ui.tugma("Safimga qo'shil (%d oltin)" % narx, func():
			o.sorald = true
			if H.jami() >= H.sigim(): return yop.call("Askar sig'imi to'lgan. Yangi shahar oling", false)
			# odam o'zi o'ylaydi: kuchli va yurtiga do'st sarkardaga ishonadi
			if o.urug * 60.0 > 12.0 + H.jami() * 0.5 + H.munosabat(o.davlat) * 0.3: 
				ayt.call(["Yo'q amir, bolalarim kutyapti."])
				return yop.call("«Yo'q amir, bolalarim kutyapti»", false)
			H.s.oltin -= narx
			H.s.otliq += 1
			o.son -= 1
			if o.son < 1 or o.tur == "chopon": odamlar.erase(o)
			ayt.call(["Siz bilanman, amir!"])
			yop.call("«Siz bilanman, amir!» +1 otliq", true), 620)
		b.disabled = H.s.oltin < narx
		v.add_child(b)
	if o.has("kv") and not int(o.kv.soq) and o.kv.hol == "yol" and not o.get("qorqdi", false):
		var b := Ui.tugma("%d soqchi berish (yetib borsa +%d oltin, soqchilar qaytadi)" % [Karvon.SOQCHI, o.son * 12], func():
			H.s.otliq -= Karvon.SOQCHI
			o.kv.soq = Karvon.SOQCHI
			_hamrohlar()
			ayt.call(["Xudo yor bo'lsin!"])
			yop.call("Soqchilar karvon bilan ketdi. Uni xaritadan kuzating", true), 620)
		b.disabled = H.s.otliq < Karvon.SOQCHI + 3
		v.add_child(b)
	if o.tur == "karvon" and not o.get("qorqdi", false) and not (o.has("kv") and int(o.kv.ozim)):
		if not o.get("boj", false): v.add_child(Ui.tugma("Yo'l boji olish (+%d oltin, munosabat -4)" % (o.son * 4), func():
			o.boj = true
			H.s.oltin += o.son * 4
			if o.has("kv"): Karvon.ombor(o.kv.dan, o.kv.m, -0.05)
			H.munosabat_ozgar(o.davlat, -4)
			ayt.call(["Mana, bojimizni oling."])
			yop.call("Karvon boj to'ladi", true), 620))
		v.add_child(Ui.tugma("Talash (+%d oltin, munosabat -25)" % (o.son * 16), func():
			H.s.oltin += o.son * 16
			H.munosabat_ozgar(o.davlat, -25)
			for q: Dictionary in odamlar: q.qorqdi = q.p.distance_to(o.p) < 200.0 # ko'rganlar ham qochadi
			if o.has("kv"):
				Karvon.talandi(o.kv)
				_karvon_ayir(o)
			o.tur = "yolovchi"
			o.son = 3
			ayt.call(["Xudodan qo'rqing, amir!"])
			yop.call("Karvon talandi. Ko'rganlar sizdan qochyapti", false), 620))
	v.add_child(Ui.tugma("Yaxshi boring", func():
		ayt.call(["Xayr, amir! Yo'lingiz bexatar bo'lsin!"])
		yop.call("", true), 620))

func _xabar_top() -> Array: # [matn, aytiladigan bo'laklar] # haqiqiy xabar: eng yaqin qaroqchi yoki yov to'dasi qayerda
	var eng := 1500.0
	var x := {}
	for t: Dictionary in todalar:
		if (t.davlat == "qaroqchi" or H.dushmanmi(t.davlat)) and t.p.distance_to(tp) < eng:
			eng = t.p.distance_to(tp)
			x = t
	if x.is_empty(): return ["Bu atrofda yo'llar tinch.", ["Bu atrofda yo'llar tinch."]]
	var m: Vector2 = x.p - tp
	var tm: String = ["sharq", "janubi-sharq", "janub", "janubi-g'arb", "g'arb", "shimoli-g'arb", "shimol", "shimoli-sharq"][posmod(roundi(m.angle() / (PI / 4.0)), 8)]
	return ["Ehtiyot bo'ling: %s tomonda, %d chaqirimcha narida %s yuribdi, %d otliq." % [tm, maxi(1, int(eng * 0.24)), "qaroqchilar" if x.davlat == "qaroqchi" else "%s to'dasi" % Olam.J.davlat[x.davlat].nom, x.n], ["Ehtiyot bo'ling: %s tomonda" % tm, "qaroqchilar yuribdi." if x.davlat == "qaroqchi" else "yov otliqlari yuribdi."]]

# ---------- Temur va hamrohlar ----------
static func xos(i: int, k: float) -> float: # i-hamrohning o'zgarmas shaxsiy soni, 0..1
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)

func _hamrohlar() -> void: # safarda yonida besh otliq yuradi, qolgan qo'shin qarorgohda: jangda hammasi chiqadi
	var hs := mini(HAMROH, H.jami())
	while hamroh.size() > hs: hamroh.pop_back()
	for i in range(hamroh.size(), hs):
		var q := _yotiq(tp + _saf(i), tp)
		hamroh.append([q, Vector2.ZERO, tyon, randf(), randf_range(0.72, 1.15), "otliq0" if i * H.jami() < H.s.otliq * hs else "kamonchi0", 0.0, Vector2.ZERO, tyon, 0.0, 0.0, 0.0, q])

func _saf(i: int, yn := INF) -> Vector2: # Temurning oldida, ikki yonida va ortida; har kim o'z joyida sekin siljib yuradi
	if yn == INF: yn = otyon if piyoda else tyon # Temur tushsa, hamrohlar otlar yonida kutadi
	var f := Vector2(-sin(yn), -cos(yn))
	var q := int(i / 2.0)
	var old: float = [4.5, -2.0, 11.0, -8.5, 17.5, -15.0][int(q / 3.0) % 6] - 1.9 * (q % 3) + (xos(i, 1.0) - 0.5) * 2.2 + sin(saf_v * lerpf(0.13, 0.31, xos(i, 2.0)) + i * 2.4) * 1.5
	return f * old + f.orthogonal() * (1.0 if i % 2 else -1.0) * (4.6 + 3.3 * (q % 3) + xos(i, 3.0) * 0.9 + sin(saf_v * lerpf(0.09, 0.22, xos(i, 4.0)) + i) * 0.5)

func _darvozadan(p: Vector2, m: Vector2) -> Vector2: # p va m devorning ikki tomonida bo'lsa, avval darvozaga; INF: to'g'ri borsa bo'ladi
	if qala.is_empty(): return Vector2.INF
	var ich: bool = p.distance_to(qala[0]) < qala[2]
	if ich == (m.distance_to(qala[0]) < qala[2]): return Vector2.INF
	var l := Vector2((p - qala[0]).dot(qala[1].orthogonal()), (p - qala[0]).dot(qala[1])) # darvoza o'qida: x yonga, y tashqariga
	var s := -1.0 if ich else 1.0
	if absf(l.x) < 1.6 and l.y > 0.0: return qala[0] + qala[1] * (qala[2] - s * 7.0) # ro'parasida: ichidan o'tadi
	return qala[0] + qala[1] * (qala[2] + s * (7.0 if absf(l.x) < 8.0 else 12.0))

func _tezlik(p: Vector2, v: Vector2) -> float: # tepaga sekin, daryoda juda sekin
	if v.length_squared() < 0.1: return 1.0
	var n := v.normalized()
	var q := (Olam.bal(p.x + n.x * 2.0, p.y + n.y * 2.0) - Olam.bal(p.x, p.y)) / 2.0
	return clampf(1.0 - maxf(0.0, q) * 1.05, 0.0, 1.0) * (1.0 - 0.6 * smoothstep(0.2, 0.5, Olam.tur(p.x, p.y).x))

func _temur(dt: float) -> void:
	var j: Vector2 = hud.joy
	var teski := tp
	if min_y: return _min_yur(dt)
	if piyoda:
		_piyoda_yur(dt, j)
		_ot_ozi(dt)
	else: _ot_yur(dt, j)
	var y := tp + tv * dt
	if Olam.tur(y.x + tv.x * 0.25, y.y + tv.y * 0.25).x > 0.92: # dengiz: qirg'oq bo'ylab sirg'aladi
		if Olam.tur(tp.x + signf(tv.x) * 3.0, tp.y).x < 0.92: y = Vector2(tp.x + tv.x * dt, tp.y)
		elif Olam.tur(tp.x, tp.y + signf(tv.y) * 3.0).x < 0.92: y = Vector2(tp.x, tp.y + tv.y * dt)
		else:
			y = tp
			tez = 0.0
			tv = Vector2.ZERO
	for d: Array in devorlar: if d.size() > 2 and y.distance_to(d[0]) < d[1]: y = d[0] + (y - d[0]).normalized() * d[1]
	if piyoda: y = Yer.Tosiq.ajrat(y, otp, otyon, 1.45, 0.76)
	for q: Array in katta: y = Yer.Tosiq.ajrat(y, q[0], q[1], q[2] - (0.8 if piyoda else 0.0), q[3] - (0.4 if piyoda else 0.0))
	for n: Node3D in [olov, olov2]: if n: y = Yer.Tosiq.ajrat(y, Vector2(n.position.x, n.position.z), 0.0, 1.0 if piyoda else 1.6, 1.0 if piyoda else 1.6)
	qisil = maxf(0.0, qisil - dt)
	y = _sig(y, tyon, not piyoda and qisil <= 0.0, tb + 0.15 if tb > Olam.bal(tp.x, tp.y) + 0.3 else -INF)
	y = _tik(teski, y)
	var yurdi := teski.distance_to(y) / maxf(dt, 0.001)
	if yurdi < tez * 0.6: # devorga taqaldi: joyida chopavermaydi
		tez = move_toward(tez, yurdi, 40.0 * dt)
		if piyoda: tv = tv.normalized() * tez
	tp = y.clamp(Olam.CHEKKA.position + Vector2(50, 50), Olam.CHEKKA.end - Vector2(50, 50))
	iz_tp = iz_tp.lerp(tp, minf(1.0, dt))
	H.s.yol = float(H.s.yol) + teski.distance_to(tp)
	_balandlik(dt)
	yer.iz_oyna(tp)
	if tv.length() > 0.3: yer.iz_bos(tp, tv, 0.75 if piyoda else 1.0, 1 if piyoda else 2)

# Ot jismoniy: boshi qaragan tomonga yuradi, tez chopganda keng buriladi, tepaga og'irlashadi, pastga tezlashadi, charchaydi
func _ot_yur(dt: float, j: Vector2) -> void:
	var kuch: float = H.s.kuch_ot
	var ist := 0.0
	var yn := tyon
	if tushyapti: pass
	elif j.length() > 0.12:
		yn = atan2(-j.x, -j.y) + kyon
		ist = TEZ[3] if chop else _boshqar(j.length(), [1.2, TEZ[0], TEZ[1], TEZ[2]]) # barmoq qancha surilsa, shuncha tez: pog'ona yo'q
	elif avto and yol_ch.size():
		yn = _berkdan_chiq(_chetla(atan2(tp.x - yol_ch[0].x, tp.y - yol_ch[0].y)))
		ist = TEZ[1] if aylanma.size() else TEZ[3 if chop else 2]
		qotdi = qotdi + dt if minf(tez, tp.distance_to(iz_tp)) < 3.0 else maxf(0.0, qotdi - dt * 0.5)
		if qotdi > 0.7 and aylanma.size(): qisil = maxf(qisil, 1.2)
		if qotdi > 1.5 and aylanma.is_empty(): # burchakka tiqilib qoldi: orqaga burilib chiqadi
			yn += 2.3 * (chet_yon if chet_yon != 0.0 else 1.0)
			if qotdi > 3.0 or minf(tez, tp.distance_to(iz_tp)) > 2.9: qotdi = 0.0
	else:
		chop = false
		aylanma.clear()
		qisil = minf(qisil, 1.2)
	if charchadi: ist = minf(ist, TEZ[1])
	var farq := wrapf(yn - tyon, -PI, PI)
	ist *= clampf(1.25 - absf(farq) * 0.42, 0.18, 1.0)
	if avto and j.length() < 0.12 and yol_ch.size(): ist = minf(ist, maxf(2.6, sqrt(6.0 * tp.distance_to(yol_ch[0]) / maxf(0.05, sin(minf(absf(farq), PI / 2)))))) # nuqta burilish doirasi ichida qolsa, atrofida aylanib qoladi: oldindan sekinlashadi
	if avto and j.length() < 0.12 and aylanma.size(): ist = minf(ist, maxf(0.9, 2.6 * tp.distance_to(aylanma[0]) / maxf(0.3, 2.0 * sin(minf(absf(farq), PI / 2))))) # tor joyda ham shunday: nuqta atrofida aylanmaydi
	var f := Vector2(-sin(tyon), -cos(tyon))
	var t := _tezlik(tp, f)
	ist *= maxf(0.25, t) if avto and j.length() < 0.12 else t
	var yer_ := Olam.tur(tp.x, tp.y)
	var suv := smoothstep(0.2, 0.5, yer_.x)
	var sirpan := clampf(0.65 * yer.namlik + (0.35 if yer.qor and yer.qor.visible and yer.hv.y <= 0.02 else 0.0), 0.0, 0.7) * (1.0 - 0.6 * smoothstep(0.3, 0.6, yer_.y)) # ho'l yoki qorli yerda tuyoq sirpanadi, yo'lda kamroq
	var qiya := (Olam.bal(tp.x + f.x * 2.0, tp.y + f.y * 2.0) - Olam.bal(tp.x, tp.y)) * 0.5
	var havoda := tb > Olam.bal(tp.x, tp.y) + 0.06
	if qiya < -0.2: ist *= maxf(0.45, 1.0 + (qiya + 0.2) * 1.1) # tik pastlikda ot o'zini tutib tushadi
	if yer.hv.x == 2.0: ist *= 1.0 - 0.2 * yer.hv.y # qum bo'ronida ot boshini egib yuradi
	var t0 := tez
	if not havoda: tez = move_toward(tez, ist, (lerpf(6.0, 2.6, tez / TEZ[3]) * (1.0 - 0.5 * sirpan) if ist > tez else (9.5 if j.length() < 0.12 else 7.0) * (1.0 - 0.45 * sirpan) + 5.0 * suv) * dt) # og'ir jism: sekin tezlashadi, birdan to'xtamaydi
	if ist > 0.5 and not havoda: tez = maxf(0.0, tez - clampf(qiya, -0.5, 0.6) * 3.4 * dt)
	var bur := clampf(15.0 / maxf(tez, 0.1), 0.6, 3.2) * minf(1.0, 0.6 + tez * 0.3) * (0.25 if havoda else 1.0) * (1.0 - 0.25 * sirpan) * (1.0 - 0.35 * suv) # tez chopganda yon tortish kuchi burilishni cheklaydi
	burt = Jangchilar.buril(burt, farq if ist > 0.05 else 0.0, bur, tez, dt)
	tyon = wrapf(tyon + burt * dt, -PI, PI)
	ogish = lerpf(ogish, clampf(atan(burt * tez / 9.8) * 0.42, -0.27, 0.27), minf(1.0, 5.0 * dt))
	gavda = lerpf(gavda, 0.0 if havoda else Jangchilar.chok((tez - t0) / maxf(dt, 0.001)), minf(1.0, 6.0 * dt))
	boyin = lerpf(boyin, clampf(farq * 1.2, -1.0, 1.0) if ist > 0.05 else 0.0, 1.0 - exp(-5.0 * dt))
	toxt = Jangchilar.toxta(toxt, 0.0 if havoda else (tez - t0) / maxf(dt, 0.001), tez, dt)
	var oldin := Vector2(-sin(tyon), -cos(tyon))
	tv = (oldin if tez < 1.0 or tv.length() < 0.5 else tv.normalized().slerp(oldin, 1.0 - exp(-lerpf(11.0, 4.5, sirpan) * dt))) * tez # og'ir gavda burilishda eski yo'nalishida bir oz suriladi
	if tez > 14.0: kuch -= dt * 3.6 * (1.0 + 2.0 * maxf(0.0, qiya)) / Shaxs.ot_chidam()
	else: kuch += dt * ((0.5 if tez > 8.0 else (2.6 if tez > 0.5 else 5.0)) - (2.0 * maxf(0.0, qiya) + 1.5 * suv) * minf(1.0, tez / 3.0) / Shaxs.ot_chidam()) # tepalik va suv ham charchatadi
	H.s.kuch_ot = clampf(kuch, 0.0, 100.0)
	if kuch <= 0.0 and not charchadi:
		charchadi = true
		chop = false
		O.chal("pishqiriq", 0.7)
		hud.xabar("Ot charchadi. Tushib, unga o't bering", false)
	elif charchadi and kuch > 35.0: charchadi = false
	var f0 := tfaza
	tfaza = fmod(tfaza + dt * Jangchilar.qadam(maxf(tez, absf(burt) * 0.7)) * (0.15 if havoda else 1.0), 64.0)
	var q := Olam.tur(tp.x, tp.y)
	if tb < Olam.bal(tp.x, tp.y) + 0.1: O.tuyoq(f0, tfaza, tez, q.y < 0.35 and q.z > 0.25, 0.7)
	if tushyapti and tez < 0.6: _tush()

func _boshqar(k: float, t: Array) -> float: # joystik 0.12..1 -> tezlik, silliq
	var x := clampf((k - 0.12) / 0.8, 0.0, 1.0) * (t.size() - 1)
	var i := mini(int(x), t.size() - 2)
	return lerpf(t[i], t[i + 1], x - i)

func _piyoda_yur(dt: float, j: Vector2) -> void:
	var ist := Vector2.ZERO
	if j.length() > 0.12:
		oldiga = 0.0
		ist = j.rotated(-kyon).normalized() * (5.6 if chop else _boshqar(j.length(), [0.9, 1.5, 2.1, 3.4]))
		ist *= _tezlik(tp, ist)
	else: chop = false
	if kir: ist = _ostonadan(dt, j, ist)
	if oldiga > 0.0: # otning chap yoniga borib, unga yuzlanadi
		oldiga -= dt
		var q := _egar_yoni()
		var m := q - tp
		if (tp - otp).dot(Vector2(-sin(otyon), -cos(otyon)).orthogonal()) < 0.3 and m.length() > 0.5: # narigi yonda: ot boshini aylanib o'tadi
			m = otp + Vector2(-sin(otyon), -cos(otyon)) * 2.0 + Vector2(-sin(otyon), -cos(otyon)).orthogonal() * 0.4 - tp
		ist = m.normalized() * minf(2.4, m.length() * 4.0 + 0.3)
		if m.length() < 0.22 or oldiga <= 0.0:
			ist = Vector2.ZERO
			tv = Vector2.ZERO
			tyon = lerp_angle(tyon, otyon - 1.36, minf(1.0, 12.0 * dt))
			if absf(wrapf(tyon - otyon + 1.36, -PI, PI)) < 0.15: return _min()
			oldiga = maxf(oldiga, dt)
	var yerda := tb < Olam.bal(tp.x, tp.y) + 0.06
	if yerda: tv = tv.lerp(ist, 1.0 - exp(-(7.0 if ist.length() > tez else 10.0) * dt)) # og'irligi bor: bir lahzada tezlashmaydi
	if ist == Vector2.ZERO and tv.length() < 0.08: tv = Vector2.ZERO
	var t0 := tez
	tez = tv.length()
	gavda = lerpf(gavda, clampf((tez - t0) / maxf(dt, 0.001) * 0.016, -0.09, 0.08) + 0.055 * smoothstep(2.4, 5.6, tez) + (clampf(Olam.qiya(tp).dot(tv) * 0.045, -0.10, 0.14) if yerda else 0.0), minf(1.0, 7.0 * dt)) # tezlanganda oldinga, to'xtaganda orqaga; tepaga chiqsa engashadi, pastga tushsa orqaga tashlanadi
	ogish = lerpf(ogish, clampf(burt * tez * 0.009, -0.11, 0.11), minf(1.0, 7.0 * dt)) # burilishda ichkariga
	if tez > 0.25 and yerda:
		var fr := wrapf(atan2(-tv.x, -tv.y) - tyon, -PI, PI)
		burt = lerpf(burt, clampf(fr * 9.0, -7.5, 7.5), 1.0 - exp(-18.0 * dt)) # yelka bilan silliq buriladi
		tyon = wrapf(tyon + burt * dt, -PI, PI)
	else: burt = 0.0
	var f0 := tfaza
	tfaza = fmod(tfaza + dt * Jangchilar.odam(tez, 1.12), 64.0)
	if floorf(f0 * 2.0) != floorf(tfaza * 2.0) and tez > 0.5 and sakr < 0.3: O.chal("qy" if Olam.tur(tp.x, tp.y).y < 0.35 else "qt", 0.3 + tez * 0.05)

func _egar_yoni() -> Vector2: return otp + Vector2(-sin(otyon), -cos(otyon)).orthogonal() * EGAR

func _min_yur(dt: float) -> void: # Temur ot yonidan egarga o'tadi yoki tushadi: bu payt ikkovi ham joyidan jilmaydi
	minish = clampf(minish + min_y * dt / MIN_T, 0.0, 1.0)
	tez = 0.0
	tv = Vector2.ZERO
	tp = _egar_yoni().lerp(otp, smoothstep(0.1, 0.9, minish))
	tb = Olam.bal(tp.x, tp.y)
	tvy = 0.0
	if min_y > 0 and minish >= 1.0:
		min_y = 0
		piyoda = false
		tp = otp
		tyon = otyon
		tfaza = otfaza
		burt = 0.0
		O.chal("pishqiriq", 0.45)
		O.gap("temur", ["Qani, ketdik!"], 0.8)
	elif min_y < 0 and minish <= 0.0:
		min_y = 0
		tp = _egar_yoni()
		tyon = otyon - 1.36
		tfaza = 0.0
		qin_m = 1.0 # yerga tushdi: qilichini qiniga soladi
		O.chal("qy", 0.8, 0.8)

func _ot_ozi(dt: float) -> void: # egasiz otning o'z hayoti: o'tlaydi, joyini almashtiradi, egasi uzoqlashsa ortidan yuradi
	H.s.kuch_ot = minf(100.0, H.s.kuch_ot + dt * (18.0 if yeydi and bosh_e > 0.8 else 3.0)) # o'zi o'tlasa sekin, o't berilsa tez dam oladi
	if H.s.kuch_ot > 35.0: charchadi = false
	if yeydi and (H.s.kuch_ot >= 100.0 or chaqirdi):
		if not chaqirdi: hud.xabar("Ot to'ydi va dam oldi. Yo'lga chiqsa bo'ladi", true)
		_yem_ol()
	var uz := tp.distance_to(otp)
	var ist := 0.0
	ot_kut -= dt
	if uz > 400.0:
		otp = tp + Vector2(2.4, 0)
		chaqirdi = false
	if chaqirdi: # hushtakka ot chopib keladi
		ot_man = tp
		ist = clampf((uz - 2.2) * 1.3, 0.0, 12.0)
		if uz < 2.7: chaqirdi = false
	elif yeydi or oldiga > 0.0: ot_man = Vector2.INF
	elif uz > 22.0 and not (olov and olov.position.distance_to(Vector3(tp.x, olov.position.y, tp.y)) < 8.0):
		ot_man = tp + (otp - tp).normalized() * 6.0
		ist = 2.2 if uz < 45.0 else 6.0
	elif ot_kut < 0.0:
		ot_kut = randf_range(7.0, 18.0)
		var q := otp + Vector2.from_angle(randf() * TAU) * randf_range(1.8, 4.5)
		ot_man = q if q.distance_to(tp) > 2.5 and q.distance_to(tp) < 16.0 and Olam.tur(q.x, q.y).x < 0.2 else Vector2.INF
	if ot_man != Vector2.INF:
		var m := ot_man - otp
		if m.length() < 0.9 or (chaqirdi and uz < 2.8): ot_man = Vector2.INF
		else:
			if ist == 0.0 and not chaqirdi: ist = minf(1.3, m.length() * 0.8 + 0.3)
			var fr := wrapf(atan2(-m.x, -m.y) - otyon, -PI, PI)
			ist *= clampf(1.3 - absf(fr) * 0.55, 0.25, 1.0)
			ot_bur = Jangchilar.buril(ot_bur, fr, clampf(15.0 / maxf(ot_tez, 0.1), 0.6, 2.2) * minf(1.0, ot_tez), ot_tez, dt)
	else:
		ist = 0.0
		ot_bur = move_toward(ot_bur, 0.0, 4.0 * dt)
	ot_tez = move_toward(ot_tez, ist, (5.0 if ist > ot_tez else 8.0) * dt)
	if ot_tez < 0.02: return
	otyon = wrapf(otyon + ot_bur * dt, -PI, PI)
	var y := otp + Vector2(-sin(otyon), -cos(otyon)) * ot_tez * dt
	y = Yer.Tosiq.ajrat(y, tp, tyon, 1.0, 1.0) if uz < 3.0 else y
	otp = _tik(otp, _sig(y, otyon))
	var f1 := otfaza
	otfaza = fmod(otfaza + dt * Jangchilar.qadam(ot_tez), 64.0)
	O.tuyoq(f1, otfaza, ot_tez, true, clampf(1.0 - uz / 90.0, 0.0, 0.6))

func _balandlik(dt: float) -> void: # do'ng ustidan tez o'tganda ot havoga ko'tariladi, keyin qo'nadi
	var g := Olam.bal(tp.x, tp.y)
	var yerda := tb <= g + 0.02 and not (uchdi and tvy > 0.0) # qiyalikka qarab sakraganda yer oyoq ostida ko'tariladi: sakrash bekor bo'lmaydi
	var v := (g - tb) / maxf(dt, 0.001)
	if yerda and (tez < 9.0 or v > tvy - 12.0 * dt or g < -20.0):
		tb = g
		uchdi = false
		tvy = clampf(v, -14.0, 5.0)
		return
	tvy -= (12.0 if uchdi else 34.0) * dt # o'zi sakramagan bo'lsa, qiyalikda yerga yopishib chopadi
	tb += tvy * dt
	if tb <= g:
		if tvy < -3.0: O.chal("o", 0.8, 0.7)
		if sakr > 0.3 and tvy <= 0.0: yer.iz_bos(tp, tv, 1.4, 2)
		tb = g
		if tvy < 0.0 or not uchdi: tvy = 0.0

func _sakra() -> void:
	if tushyapti or min_y or oldiga > 0.0 or tb > Olam.bal(tp.x, tp.y) + 0.06: return
	if not piyoda and (charchadi or H.s.kuch_ot < 4.0): return hud.xabar("Ot charchagan, sakray olmaydi", false)
	tb = Olam.bal(tp.x, tp.y) + 0.07
	uchdi = true
	tvy = 3.9 if piyoda else 4.7 + tez * 0.07 # tez kelgan ot balandroq va uzoqroq sakraydi
	if not piyoda:
		H.s.kuch_ot -= 4.0 / Shaxs.ot_chidam()
		O.chal("pishqiriq", 0.3, 1.1)

func _yem_ber() -> void: # otning oldiga bir quchoq o't tashlaydi
	_yem_ol()
	yeydi = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 260:
		var a := randf() * TAU
		var r := sqrt(randf()) * 0.36
		var p := Vector3(cos(a) * r, 0.24 * (1.0 - r / 0.4) * randf(), sin(a) * r)
		var d := Vector3(randf_range(-1, 1), randf_range(-0.1, 0.55), randf_range(-1, 1)).normalized() * randf_range(0.12, 0.26)
		st.set_color(Color(0.20, 0.27, 0.07).lerp(Color(0.42, 0.36, 0.13), randf()))
		for v: Vector3 in [p, p + d.cross(Vector3.UP).normalized() * 0.014, p + d]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	yem = MeshInstance3D.new()
	yem.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	yem.material_override = m
	add_child(yem)
	var q := otp + Vector2(-sin(otyon), -cos(otyon)) * 1.05
	yem.position = Vector3(q.x, Olam.bal(q.x, q.y), q.y)
	O.chal("pishqiriq", 0.35, 0.9)
	hud.xabar("Ot o't yeyapti, kuchi tez qaytadi", true)

func _yem_ol() -> void:
	yeydi = false
	if yem: yem.queue_free()
	yem = null

func _holat(dt: float) -> void: # sakrash, o'tlash, o'tirish: harakatlar bir-biriga silliq o'tadi
	var g := Olam.bal(tp.x, tp.y)
	var havo := tb > g + (0.05 if uchdi else 0.3)
	sakr = move_toward(sakr, 1.0 if havo else 0.0, (9.0 if havo else 5.0) * dt)
	bosh_e = move_toward(bosh_e, 1.0 if piyoda and not chaqirdi and not min_y and oldiga <= 0.0 and ot_tez < 0.05 and (yeydi or sin(sek * 0.35) > -0.2) else 0.0, 1.1 * dt)
	tur_t = 0.0 if not piyoda or min_y or tez > 0.1 or oldiga > 0.0 or sakr > 0.1 else tur_t + dt
	if otir < 1.0: otir_b = sek
	var qe := qin
	if not min_y and tb <= g + 0.05: qin = move_toward(qin, qin_m, dt / 1.7)
	if (qe - 0.62) * (qin - 0.62) < 0.0: O.chal("qinol" if qin_m < 0.5 else "qinsol", 0.6)
	otir = move_toward(otir, 1.0 if tur_t > 1.5 and olov and tp.distance_to(Vector2(olov.position.x, olov.position.z)) < 4.0 else 0.0, 0.9 * dt)
	var h := Vector3(tp.x, tb - (0.5 if piyoda else 0.7) * smoothstep(0.3, 0.55, Olam.tur(tp.x, tp.y).x), tp.y)
	var qx := 0.0 if piyoda else (Olam.bal(tp.x + 1.0, tp.y) - g) * (1.0 - sakr)
	var qz := 0.0 if piyoda else (Olam.bal(tp.x, tp.y + 1.0) - g) * (1.0 - sakr)
	var tk := minf(1.0, TIK / maxf(0.01, Vector2(qx, qz).length()))
	qx *= tk
	qz *= tk
	temur_o = [h, qx, qz]

func _tush() -> void:
	tushyapti = false
	piyoda = true
	chop = false
	avto = false
	otp = tp
	otyon = tyon
	otfaza = tfaza
	burt = 0.0
	ogish = 0.0
	gavda = 0.0
	ot_tez = 0.0
	ot_kut = 6.0
	ot_man = Vector2.INF
	minish = 1.0
	min_y = -1

func _min() -> void:
	_yem_ol()
	oldiga = 0.0
	chop = false
	chaqirdi = false
	ot_tez = 0.0
	ot_man = Vector2.INF
	minish = 0.0
	min_y = 1
	O.chal("qy", 0.6, 0.9)

# ---------- Gulxan va dam olish ----------
func _gulxan_yoq() -> void:
	if olov: olov.queue_free()
	var p := tp + Vector2(-sin(tyon), -cos(tyon)) * 2.2
	olov = _gulxan(p)
	O.gap("temur", ["Shu yerda dam olamiz."], 0.8)

func _gulxan(p: Vector2) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(p.x, Olam.bal(p.x, p.y), p.y)
	n.set_meta("nur", Yer.gulxan(n, Vector3.ZERO))
	return n

func _dam_oyna() -> void:
	var ol := _oyna("Gulxan yonida")
	var v: VBoxContainer = ol[1]
	v.add_child(Ui.matn("Ot o'tlab kuch yig'adi, askarlar isinadi.", 560, 24))
	var tong := fposmod(6.5 - H.s.soat, 24.0)
	for x: Array in [["Tonggacha uxlash (%d soat)" % maxi(1, roundi(tong)), tong], ["3 soat dam olish", 3.0]]:
		v.add_child(Ui.tugma(x[0], func():
			_yop(ol)
			var t := create_tween()
			t.tween_property(parda, "color:a", 1.0, 0.7)
			t.tween_callback(func():
				var k := H.soat_ot(x[1])
				H.s.kuch_ot = 100.0
				charchadi = false
				if k and H.boj(): hud.xabar("%d-kun. Boj: +%d oltin" % [H.s.kun, H.boj() * k], true)
				yer.fasl_qoy()
				_saqla())
			t.tween_property(parda, "color:a", 0.0, 1.2), 560))
	v.add_child(Ui.tugma("Amir Temur kundaligi", func():
		_yop(ol)
		_saqla() # oynadan bob yoki mashqqa o'tilsa, joyimiz yo'qolmasin
		load("res://kod/temur_oyna.gd").och(ui), 560))
	v.add_child(Ui.tugma("Turish", func(): _yop(ol), 560))

func _vaqt(dt: float) -> void: # 24 soat = 10 daqiqa
	if H.soat_ot(dt * 24.0 / H.KUN) and H.boj(): hud.xabar("%d-kun. Boj: +%d oltin" % [H.s.kun, H.boj()], true)
	if kadr % 30 == 1: havo = H.havo(tp)
	var t0: float = yer.hv.y
	yer.havo_qoy(havo, dt * 0.07)
	if t0 < 0.3 and yer.hv.y >= 0.3: hud.xabar("Yomg'ir yog'yapti: yer sirpanchiq" if yer.hv.x == 1.0 else "Qum bo'roni! Uzoq ko'rinmaydi, ot sekinroq yuradi", yer.hv.x == 1.0)
	yer.vaqt_qoy(H.s.soat)
	if kadr % 90 == 45 and H.s.sorov: _chopar()
	if kadr % 30 == 0:
		yer.fasl_qoy()
		O.fon("yomgir", 0.3 * yer.hv.y if yer.hv.x == 1.0 else 0.0)
		O.fon("dasht", 0.95 * yer.hv.y if yer.hv.x == 2.0 else 0.0)
		O.fon("kunduz", 0.5 * (1.0 - yer.tun) * (1.0 - yer.hv.y))
		O.fon("tun", 0.55 * yer.tun)
		var sv := 0.0 # daryo shovqini: atrofdagi suvga qarab
		for i in 13: sv = maxf(sv, smoothstep(0.12, 0.3, Olam.suv(tp.x + cos(i * 1.05) * 9.0 * ceilf(i / 6.0), tp.y + sin(i * 1.05) * 9.0 * ceilf(i / 6.0))) * (1.0 - 0.36 * ceilf(i / 6.0)))
		O.fon("daryo", 0.6 * sv)
		var c := Vector2.INF # eng yaqin cho'pon tunda gulxan yoqadi
		for o: Dictionary in odamlar: if o.tur == "chopon" and o.p.distance_to(tp) < minf(240.0, c.distance_to(tp)): c = o.uy
		for o: Dictionary in odamlar: if o.get("dam", 0.0) > 0.6 and o.p.distance_to(tp) < minf(240.0, c.distance_to(tp)): c = _gulxani(o) - Vector2(2.5, 1.0)
		if yer.tun > 0.4 and c != Vector2.INF and not olov2: olov2 = _gulxan(c + Vector2(2.5, 1.0))
		elif olov2 and (yer.tun < 0.3 or tp.distance_to(Vector2(olov2.position.x, olov2.position.z)) > 260.0):
			olov2.queue_free()
			olov2 = null
	if sandon != Vector2.INF and sek > sandon_t: # temirchilar rastasi: to'rt zarbdan keyin tanaffus
		sandon_n = (sandon_n + 1) % 4
		sandon_t = sek + (randf_range(0.58, 0.66) if sandon_n else randf_range(3.0, 8.0))
		O.joyda("sandon", Vector3(sandon.x, tb + 1.0, sandon.y), 0.55)
	var eng := 40.0
	for n: Node3D in [olov, olov2]:
		if not n: continue
		n.get_meta("nur").light_energy = 4.0 + sin(sek * 10.8) * 0.5 + sin(sek * 17.4) * 0.4
		eng = minf(eng, tp.distance_to(Vector2(n.position.x, n.position.z)))
	O.fon("gulxan", 0.8 * clampf(1.0 - eng / 22.0, 0.0, 1.0))
	if olov and eng > 39.0 and tp.distance_to(Vector2(olov.position.x, olov.position.z)) > 150.0:
		olov.queue_free()
		olov = null

func _sig(p: Vector2, yon: float, otda := true, y := -INF) -> Vector2: # devor, uy, daraxt va tosh ichiga kirmaydi
	for i in 3: # burchakda bir devor ikkinchisiga itaradi: ikkalasidan chiqquncha qayta tekshiriladi
		var e := p
		for t in [tos, kat_t.get(Vector2i((p / 64.0).floor()))]: if t: p = t.tana(p, yon, 0.8, 0.7, 0.5, y) if otda else t.itar(p, 0.4, y)
		if e.distance_squared_to(p) < 0.0004: break
	return p

func _tik(e: Vector2, y: Vector2) -> Vector2: # tik qoyaga chiqmaydi: yonbag'ir bo'ylab va pastga sirg'aladi
	var q := Olam.qiya(y)
	if q.length() < TIK: return y
	var n := q.normalized()
	y -= n * maxf(0.0, (y - e).dot(n))
	var past := y - n * 4.0 * get_process_delta_time()
	return past if Olam.tur(past.x, past.y).x < 0.9 else y

func _yotiq(p: Vector2, q: Vector2) -> Vector2: # saf joyi tik qoyaga tushsa, q tomonga yaqinlashadi
	for i in 5:
		if Olam.qiya(p).length() < TIK: break
		p = p.lerp(q, 0.35)
	return p

func _ichkari(p: Vector2) -> bool:
	for t in [tos, kat_t.get(Vector2i((p / 64.0).floor()))]: if t and t.itar(p, 0.0) != p: return true
	return false

func _chetla(yn: float) -> float: # o'zi yurganda oldidagi daraxt, tosh yoki uyni chetlab o'tadi
	var f := Vector2(-sin(yn), -cos(yn))
	for m: float in [2.0, 4.0, 6.5, 9.0, 12.0]:
		var p := tp + f * m
		var e := Vector2.ZERO
		for t in [tos, kat_t.get(Vector2i((p / 64.0).floor()))]: if t: e += t.itar(p, 1.4) - p
		for q: Array in katta: e += Yer.Tosiq.ajrat(p, q[0], q[1], q[2] + 0.5, q[3] + 0.8) - p
		if e.length_squared() < 0.0001: continue
		var yon := f.cross(e)
		if absf(yon) > 0.25 * e.length() or chet_yon == 0.0: chet_yon = signf(yon + 0.001)
		return yn - chet_yon * clampf(1.5 - m * 0.09, 0.4, 1.4)
	chet_yon = 0.0
	return yn

func _berkdan_chiq(yn: float) -> float: # uylar orasida tiqilsa, atrofdagi 160 m ni katakka bo'lib aylanma yo'l topadi
	if aylanma.is_empty():
		if qotdi < 0.8 or qotdi > 1.5: return yn
		qotdi = 0.0
		for m: Array in [[2.0, 40], [1.0, 40], [0.6, 66]]: # keng yo'l topilmasa, mayda katak bilan ot sig'adigan tor oraliqdan
			var kt: float = m[0]
			var r: int = m[1]
			var g := AStarGrid2D.new()
			g.region = Rect2i(-r, -r, r * 2 + 1, r * 2 + 1)
			g.cell_size = Vector2(kt, kt)
			g.offset = tp
			g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
			g.update()
			for z in range(-r, r + 1):
				for x in range(-r, r + 1):
					var p := tp + Vector2(x, z) * kt
					for t in [tos, kat_t.get(Vector2i((p / 64.0).floor()))]: if t and t.itar(p, kt * 0.5) != p: g.set_point_solid(Vector2i(x, z))
			g.set_point_solid(Vector2i.ZERO, false)
			aylanma = g.get_point_path(Vector2i.ZERO, Vector2i(((yol_ch[0] - tp) / kt).limit_length(r - 1.0).round()), true)
			aylanma_r = 1.3 * kt
			if aylanma.size() > 4:
				if kt < 1.0: qisil = 1e9 # hovlining tor eshigi: gavdasini yig'ib o'tadi
				break
		while aylanma.size() and aylanma[0].distance_to(tp) < aylanma_r: aylanma.remove_at(0)
		if aylanma.size(): aylanma_t = 2.0 + aylanma.size() * 0.8
		else: # hovli burchagida atrofdagi kataklar band: gavdasini yig'ib, orqaga burilib chiqadi
			qotdi = 1.51
			qisil = 1.6
	aylanma_t -= get_process_delta_time()
	while aylanma.size() and aylanma[0].distance_to(tp) < aylanma_r: aylanma.remove_at(0)
	if aylanma_t < 0.0: aylanma.clear()
	if aylanma.is_empty(): qisil = minf(qisil, 1.6)
	return yn if aylanma.is_empty() else atan2(tp.x - aylanma[0].x, tp.y - aylanma[0].y)

func _devor(p: Vector2) -> Vector2:
	for d: Array in devorlar:
		var f: Vector2 = p - d[0]
		if f.length() < d[1]: p = d[0] + f.normalized() * d[1]
	return p

func _chiz(dt: float) -> void:
	jch.asl = tp
	jch.tinch = absf(wrapf(kam.rotation.y - kam_y, -PI, PI)) < 0.6 * dt
	kam_y = kam.rotation.y
	katta.clear()
	jch.boshla(kam)
	var kp := Vector2(kam.position.x, kam.position.z)
	var men := Jangchilar.temur_d(kam.position.distance_to(Vector3(tp.x, kam.position.y, tp.y)))
	var kf := Vector2(-sin(kam.rotation.y), -cos(kam.rotation.y))
	if piyoda:
		var oy := Olam.bal(otp.x, otp.y)
		var oqx := Olam.bal(otp.x + 1.0, otp.y) - oy
		var oqz := Olam.bal(otp.x, otp.y + 1.0) - oy
		jch.yashir = qin > 0.75
		if min_y:
			amal_t = ["", 0.0, 0.0]
			jch.odam_amal = ["min", minish, 1.0]
		else:
			var am := ["", 0.0, 0.0]
			if sakr > 0.0: am = ["sakra", clampf(0.5 - tvy / 7.8, 0.0, 1.0), sakr]
			elif qin > 0.0 and qin < 1.0: am = ["qin", qin, minf(1.0, minf(qin, 1.0 - qin) * 9.0)]
			elif otir >= 1.0: am = ["otir", fmod((sek - otir_b) * 0.12, 1.0), 1.0]
			elif otir > 0.0: am = ["chok", otir, minf(1.0, otir * 8.0)]
			jch.odam_amal = Jangchilar.silliq(amal_t, am[0], am[1], am[2], dt, 9.0)
			jch.yot = Vector2(ogish, gavda)
			jch.chiz("temurp0", men, tp.x, temur_o[0].y, tp.y, tyon, 1.03, 0.0, 0.0, 1.0, tfaza, minf(1.3, tez / 4.4), 0.0, 0.0)
		if bosh_e > 0.0: jch.ot_amal = ["otla", fmod(sek * 0.21, 1.0), smoothstep(0.0, 1.0, bosh_e)]
		jch.boyin = clampf(ot_bur * 0.7, -1.0, 1.0)
		jch.chiz("temur0", men, otp.x, oy, otp.y, otyon, 1.03, oqx, oqz, 1.0, otfaza, minf(2.4, maxf(ot_tez, absf(ot_bur) * 0.7) / 7.5), 0.0, 0.0 if min_y else -1.0)
	else:
		if sakr > 0.0:
			jch.ot_amal = ["sakra", clampf(0.5 - tvy / 11.0, 0.0, 1.0), sakr]
			jch.odam_amal = Jangchilar.silliq(amal_t, "otsakra", jch.ot_amal[1], sakr, dt, 9.0)
		elif qin > 0.0 and qin < 1.0: jch.odam_amal = Jangchilar.silliq(amal_t, "qin", qin, minf(1.0, minf(qin, 1.0 - qin) * 9.0), dt, 9.0)
		else: jch.odam_amal = Jangchilar.silliq(amal_t, "ottoxta" if toxt > 0.0 else "", fposmod(tfaza, 1.0), toxt, dt, 9.0)
		if toxt > 0.0 and sakr <= 0.0: jch.ot_amal = ["toxta", fposmod(tfaza, 1.0), toxt]
		jch.boyin = boyin
		jch.yashir = qin > 0.75
		jch.yot = Vector2(ogish, gavda)
		jch.chiz("temur0", men, tp.x, temur_o[0].y, tp.y, tyon, 1.03, temur_o[1], temur_o[2], 1.0, tfaza, minf(2.4, maxf(tez, absf(burt) * 0.7) / 7.5), 0.0, 0.0)
	if not piyoda: saf_v += dt * minf(1.0, tv.length() / 3.0)
	for i in hamroh.size():
		var h: Array = hamroh[i]
		h[9] -= dt
		if h[9] <= 0.0: # har otliq Temurga o'z vaqtida qaraydi: yurishi, to'xtashi va burilishini kechikib sezadi
			h[9] = lerpf(0.2, 2.6, xos(i, 5.0)) * randf_range(0.75, 1.25)
			h[7] = Vector2.ZERO if piyoda else tv
			h[8] = otyon if piyoda else tyon
		var m: Vector2 = _yotiq((otp if piyoda else tp) + _saf(i, h[8]), otp if piyoda else tp) - h[0]
		var ist := Vector2.ZERO
		if h[7].length() > 1.0: h[11] = 0.0
		if h[7].length() > 1.0 or h[11] < 1.2 and m.length() > (1.8 if h[1].length() > 0.5 else lerpf(2.6, 4.6, xos(i, 6.0))): ist = h[7] * lerpf(0.86, 1.0, xos(i, 7.0)) + m * lerpf(0.45, 0.8, xos(i, 8.0)) * clampf(m.length() / 12.0, 1.0, 2.5)
		var dv := _darvozadan(h[0], otp if piyoda else tp)
		if dv != Vector2.INF: # Temur qal'aga kirib yoki chiqib ketgan: darvozadan birin-ketin o'tadi
			m = dv - h[0]
			ist = m.normalized() * minf(maxf(tv.length() + 1.0, 7.0), 2.0 + m.length())
			h[11] = 0.0
		h[1] = h[1].move_toward(ist.limit_length(27.0), lerpf(6.0, 11.0, xos(i, 9.0)) * dt)
		var hp: Vector2 = Yer.Tosiq.ajrat(h[0] + h[1] * dt, tp, tyon, 1.7 if piyoda else 2.5, 0.9 if piyoda else 1.25)
		if piyoda: hp = Yer.Tosiq.ajrat(hp, otp, otyon, 2.5, 1.25)
		for j in i: if absf(hamroh[j][0].x - hp.x) < 2.4 and absf(hamroh[j][0].y - hp.y) < 2.4: hp += (Yer.Tosiq.ajrat(hp, hamroh[j][0], hamroh[j][2], 2.4, 1.15) - hp).limit_length(0.15)
		for q: Array in qissalar: hp += (Yer.Tosiq.ajrat(hp, q[1], 0.0, 4.5, 4.5) - hp).limit_length(0.2) # kutayotgan odamni to'sib qo'ymaydi
		var jarda: bool = Olam.qiya(h[0]).length() > TIK
		hp = _tik(h[0], hp if jarda and _ichkari(h[0]) else _sig(hp, h[2]))
		if _ichkari(hp): # tor burchakda qisilib qolsa: turgan joyida kutadi, ichida qolgan bo'lsa Temur tomon chiqadi
			hp = h[0].move_toward(otp if piyoda else tp, 9.0 * dt) if _ichkari(h[0]) or jarda and h[12].distance_to(h[0]) < 0.6 else h[0] # tik jarda toshlar orasida osilib qolsa ham chiqadi
			h[1] *= 0.5
		if hp.distance_squared_to(tp) < 1.7: hp = hp.move_toward(tp + Vector2(sin(tyon), cos(tyon)) * 5.0, 9.0 * dt) # devor bilan Temur orasida qolmasin: orqaga o'tadi
		var hq: float = hp.distance_to(h[0]) / maxf(dt, 0.001) # haqiqiy siljishi: devorga taqalsa, joyida chopmaydi, Temur to'xtagan bo'lsa shu yerda qoladi
		h[12] = h[12].lerp(hp, minf(1.0, 0.8 * dt))
		if ist != Vector2.ZERO and h[12].distance_to(hp) < 0.6: h[11] += dt # yura olmayapti (devor, tik yonbag'ir)
		h[1] = h[1].limit_length(hq + 12.0 * dt)
		h[0] = hp
		if m.length() > 90.0: h[0] += m
		var tz: float = h[1].length()
		if tz > 1.0: yer.iz_bos(h[0], h[1])
		h[6] = Jangchilar.buril(h[6], wrapf(atan2(-h[1].x, -h[1].y) - h[2], -PI, PI) if tz > 0.8 else 0.0, clampf(20.0 / maxf(tz, 0.1), 1.6, 4.5), tz * 0.6, dt)
		h[2] = wrapf(h[2] + h[6] * dt, -PI, PI)
		var f0: float = h[3]
		h[3] = fmod(h[3] + dt * Jangchilar.qadam(tz) * lerpf(0.94, 1.06, xos(i, 10.0)), 64.0)
		h[10] = h[10] + dt if tz < 0.3 else 0.0
		var otl := smoothstep(0.15, 0.45, sin(sek * 0.17 * lerpf(0.7, 1.3, xos(i, 11.0)) + i * 1.7)) * smoothstep(3.0, 5.0, h[10])
		if h.size() < 14: h.append(0.0)
		h[13] = move_toward(h[13], otl, 1.4 * dt) # yurib ketsa ham bosh asta ko'tariladi
		otl = h[13]
		if otl > 0.0: jch.ot_amal = ["otla", fmod(sek * 0.21 + xos(i, 12.0), 1.0), otl] # uzoq tursa, ba'zi otlar bosh egib o'tlaydi
		if i < 3: O.tuyoq(f0, h[3], tz, true, 0.22)
		jch.boyin = clampf(h[6] * 0.6, -1.0, 1.0)
		_ot_chiz(h[5], h[0], h[2], h[4], h[3], tz, kp, kf, 7.5 * lerpf(0.84, 1.18, xos(i, 13.0)), true, 0.0, 0.0, 1.0, clampf(h[6] * tz * 0.03, -0.18, 0.18))
	var korish := 420.0 * Motor.korish()
	var hm := Motor.hisob()
	for t: Dictionary in faol_t:
		var uz: float = t.p.distance_to(kp)
		if uz > korish or (uz > 40.0 and (t.p - kp).dot(kf) < 0.0): continue
		var bol := Motor.oraliq(uz, t.v.length(), dt, hm) if jch.tinch else 1
		if bol > 1 and kadr % bol != 0 and kadr - t.get("kv", -9) < bol and t.kesh: # yozuvi eskirgan yoki bo'sh bo'lsa qayta chiziladi
			t.ka = jch.qayta(t.kesh, t.ka)
			continue
		t["kesh"] = []
		t["ka"] = jch.asl
		t["kv"] = kadr
		if bol > 1: jch.yozuv = t.kesh
		var f := Vector2(-sin(t.yon), -cos(t.yon))
		var jang: bool = t.hol == "ur" and t.has("raqib") and t.p.distance_to(t.raqib.p) < 16.0
		var en := 3 if t.n < 30 else 5
		var kal := _rangi(t)
		var tz: float = t.v.length()
		for i in mini(50, t.n):
			var q: Vector2 = t.p - f * (4.0 * int(i / float(en))) + f.orthogonal() * (((i % en) - (en - 1) / 2.0) * 3.0 + sin(i * 7.1) * 0.6)
			if jang: # safi buzilib, aralash urishadi
				var a := i * 2.4 + sek * 0.12
				q = t.p + f * 6.0 + Vector2.from_angle(a) * (3.0 + sqrt(i) * 2.6)
				_ot_chiz(kal, q, t.yon + sin(sek * 0.5 + i * 1.9) * 1.1, 0.75 + fmod(i * 0.37, 0.4), sek * 0.5 + i * 0.31, 1.4, kp, kf, 7.5, false, fmod(sek * 0.8 + i * 0.37, 1.0) if i % 3 else 0.0)
				continue
			q += Vector2(sin(sek * 0.21 + i * 1.9), cos(sek * 0.17 + i * 2.3)) * 0.7 # saf qotib turmaydi
			if uz < 90.0: q = _yotiq(q, t.p)
			if uz < 40.0: yer.iz_bos(q, t.v)
			_ot_chiz(kal, q, t.yon + sin(sek * 0.31 + i * 2.7) * 0.07, 0.75 + fmod(i * 0.37, 0.4), t.faza + i * 0.31 + sin(sek * 0.23 + i * 1.3) * 0.8, tz, kp, kf, 7.5 * lerpf(0.84, 1.18, xos(i, 13.0)))
		jch.yozuv = null
	_odam_chiz(kp, kf)
	aho.chiz(dt, kp, kf)
	for i in range(jasad.size() - 1, -1, -1):
		var x: Array = jasad[i]
		x[4] += dt
		if x[4] > 120.0 or x[0].distance_to(tp) > 450.0: jasad.remove_at(i)
		else: _ot_chiz(x[2], x[0], x[1], x[3], 0.3, 0.0, kp, kf, 7.5, true, 0.0, minf(1.0, x[4] * 1.6))
	jch.tugat()

func _ot_chiz(kal: String, p: Vector2, yon: float, rang: float, faza: float, tz: float, kp: Vector2, kf: Vector2, tola := 7.5, ozi := false, zarba := 0.0, olim := 0.0, bo := 1.0, yot := 0.0) -> void: # tola: shu tezlikda qadam to'liq; yot: burilishda ichkariga yotishi
	var f := p - kp
	var uz := f.length()
	if uz > 20.0 and f.dot(kf) < uz * 0.45: return jch.amal_och() # kadrdan tashqarida: qolgan hisob ham kerak emas
	var y := INF
	var p0 := p
	if uz > 40.0: # soyasi ham ko'rinmaydigan masofa
		y = Olam.bal(p.x, p.y)
		if jch.chetda(Vector3(p.x, y + 1.2, p.y), 7.0): return jch.amal_och()
	if uz < 90.0 and not ozi:
		var ot_ := kal.begins_with("otliq") or kal.begins_with("savdogar")
		var tuya := kal.begins_with("tuya")
		p = _sig(p, yon, ot_ or tuya)
		if ot_ or tuya:
			if yolber > 0.0: p = Yer.Tosiq.ajrat(p, tp, tyon, 6.0 * yolber, 4.0 * yolber)
			if yolber < 0.9 and p.distance_squared_to(tp) < 200.0: katta.append([p, yon, 3.0 if tuya else 2.4, 1.4 if tuya else 1.2])
		else: p = Yer.Tosiq.ajrat(p, tp, tyon, 0.8 if piyoda else 1.7, 0.8 if piyoda else 0.9) # odam va qo'ylar otga yo'l beradi
		f = p - kp
		uz = f.length()
	if uz < 3.4 or (uz > 9.0 and f.dot(kf) < 0.0): return jch.amal_och() # ko'rinmagan odamning harakati keyingi chizilganga (Temurga) o'tib ketmasin
	if p != p0 or y == INF: y = Olam.bal(p.x, p.y)
	var dr := Jangchilar.daraja(uz)
	if uz < 130.0: dr = mini(dr, 2) # eng qo'pol model rasmga o'xshaydi: faqat juda uzoqda
	var qx := 0.0
	var qz := 0.0
	if dr < 2:
		qx = Olam.bal(p.x + 1.0, p.y) - y
		qz = Olam.bal(p.x, p.y + 1.0) - y
	var tk := minf(1.0, TIK / maxf(0.01, Vector2(qx, qz).length())) # tik joyda ot cho'zilib ketmaydi
	qx *= tk
	qz *= tk
	jch.yot.x = yot
	jch.chiz(kal, dr, p.x, y - 0.7 * smoothstep(0.3, 0.55, Olam.tur(p.x, p.y).x), p.y, yon, bo, qx, qz, rang, faza, minf(2.4 if tola > 6.0 else 1.0, tz / tola), zarba, olim)

func _kamera(dt: float) -> void:
	var sez: float = 0.004 * H.s.sezgir
	var bu := ksurish * (1.0 - exp(-28.0 * dt)) # barmoq hodisalari notekis keladi: qoldig'i keyingi kadrlarga bo'linadi
	kyon -= bu.x * sez
	kqiya = clampf(kqiya + bu.y * sez * 0.6, -0.22, 0.75)
	kqol = 1.6 if ksurish.length() > 0.5 or hud.kam_b >= 0 else kqol - dt
	if kqol < 0.0:
		kqiya = lerpf(kqiya, 0.05, minf(1.0, 0.8 * dt))
		var fr := wrapf(tyon - kyon, -PI, PI)
		if tv.length() > (0.8 if piyoda else 2.0) and absf(fr) < 2.2: kyon += fr * minf(1.0, (2.4 if kir and kir.hol != "chiq" else 0.7 if piyoda else 1.5) * dt)
	ksurish -= bu
	var f := Vector2(-sin(kyon), -cos(kyon))
	oyoq = move_toward(oyoq, 1.0 if piyoda else 0.0, 1.6 * dt)
	var k := tp - f * (lerpf(5.6, 3.5, oyoq) * kuz + tv.length() * 0.05) * cos(kqiya) + f.orthogonal() * lerpf(-0.9, -0.55, oyoq)
	var ty := lerpf(Olam.bal(tp.x, tp.y), tb, 0.5)
	var y := maxf(ty + lerpf(3.0, 2.05, oyoq) + lerpf(6.0, 3.6, oyoq) * kuz * sin(kqiya) + (kuz - 1.0) * 0.9, Olam.bal(k.x, k.y) + lerpf(1.1, 0.7, oyoq))
	var bosh := Vector3(tp.x, ty + lerpf(2.3, 1.5, oyoq), tp.y)
	var och := maxf(0.28, tos.nur(bosh, Vector3(k.x, y, k.y), 0.4)) # orqada devor bo'lsa kamera yaqinlashadi
	for kt in [kat_t.get(Vector2i((tp / 64.0).floor())), kat_t.get(Vector2i((k / 64.0).floor()))]: if kt: och = minf(och, maxf(0.28, kt.nur(bosh, Vector3(k.x, y, k.y), 0.4, true)))
	kqis = och if och < kqis else move_toward(kqis, och, 0.9 * dt)
	k = tos.itar(tp.lerp(k, kqis), 0.35)
	var kt = kat_t.get(Vector2i((k / 64.0).floor()))
	if kt: k = kt.itar(k, 0.45)
	y += (1.0 - kqis) * 0.35
	# qiyalikda keskin sakramaslik uchun balandlik yumshoq ergashadi
	kam.position = Vector3(k.x, lerpf(kam.position.y, y, minf(1.0, 9.0 * dt)), k.y)
	kam.position.y = maxf(kam.position.y, Olam.bal(k.x, k.y) + 0.8)
	kam.fov = lerpf(kam.fov, 58.0 + tv.length() * 0.6, minf(1.0, 2.5 * dt))
	var q := tp + f * lerpf(1.5, 9.0, kqis) + f.orthogonal() * -0.4 # kamera devorga taqalganda Temur kadrdan chiqib ketmaydi
	kam.look_at(Vector3(q.x, lerpf(ty, Olam.bal(q.x, q.y), 0.4) + lerpf(2.0, 1.45, oyoq) - 3.5 * kqiya, q.y))
	if H.s.kamera == 3 and not kir: # Temurning ko'zi bilan
		var fk := Vector2(-sin(tyon), -cos(tyon)) * lerpf(0.3, 0.2, oyoq)
		kam.position = Vector3(tp.x + fk.x, tb + lerpf(2.5, 1.72, oyoq), tp.y + fk.y)
		kam.basis = Basis.from_euler(Vector3(-kqiya * 0.8 - 0.2, kyon, 0))
	kam.v_offset = 0.0 if piyoda else (sin(tfaza * TAU) if tez > 8.2 else sin(tfaza * TAU * 2.0) * 0.6) * 0.025 * minf(1.0, tez / 8.0)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	kadr += 1
	sek += dt
	toxta -= dt
	_vaqt(dt)
	_temur(dt)
	yolber_t -= dt
	yolber = move_toward(yolber, 1.0 if yolber_t > 2.0 else 0.0, dt)
	if yolber_t < 0.0:
		if (avto or hud.joy.length() > 0.12) and not piyoda and tp.distance_to(yol_p) < 9.0: yolber_t = 8.0
		else: yolber_t = 2.0
		yol_p = tp
	qush.yur(dt, tp, tv, yer.tun)
	_holat(dt)
	_kamera(dt)
	_toda_yur(dt)
	_odam_yur(dt)
	_chiz(dt)
	if kam.position.distance_squared_to(yer_kp) > 25.0 or absf(wrapf(kam.rotation.y - yer_ky, -PI, PI)) > 0.13: _yer_tanla()
	var ol := tp + tv * 1.2 - Vector2(sin(kyon), cos(kyon)) * 22.0
	if ot_nav < 0 and ol.distance_to(ot_m) > 14.0: _ot_boshla(ol)
	_ot_davom(1 if Engine.max_fps > 90 else 2)
	mah.motor.yur()
	mah.tuta(dt, yer.shamol)
	_daraxt()
	if kadr % 20 == 0: _shaharlar() # og'ir ishlar turli kadrlarda
	elif kadr % 40 == 10: mah.yangila_ort(tp)
	elif kadr % 40 == 30: mah.mintaqalar(tp)
	elif kadr % 40 == 15: mah.chiz(yer_kq, yer_kf)
	if kadr % 60 == 1:
		_qissalar()
		_hamrohlar()
	if kadr % 10 == 0:
		if todalar.any(func(t): return t.p.distance_to(tp) < 70.0 and (t.hol == "quv" or t.davlat == "qaroqchi" or H.dushmanmi(t.davlat))): qin_m = 0.0 # yov yaqin: qilich qo'lda
		elif not piyoda and chop: qin_m = 0.0
		elif piyoda: qin_m = 1.0
		yaqin_qissa = {}
		for q: Array in qissalar: if q[1].distance_to(tp) < 13.0: yaqin_qissa = q[0]
		_yaqin_uylar()
		yaqin = ""
		var eng := 95.0
		for k: String in mah.motor.atrof(tp, 95.0):
			if qishloqlar.has(k) or H.yoqolgan(k): continue
			var d := Olam.joy(k).distance_to(tp)
			if d < eng:
				eng = d
				yaqin = k
		while yol_ch.size() and (yol_ch[0].distance_to(tp) < 16.0 or (yol_ch.size() > 1 and yol_ch[0].distance_to(tp) < 45.0 and (yol_ch[0] - tp).dot(tv) < 0.0)): yol_ch.remove_at(0) # o'tib ketgan nuqta atrofida aylanib qolmaydi
		if yol_ch.is_empty(): avto = false
	if kadr % 900 == 0: _saqla()

func _saqla() -> void:
	H.s.joyim = [tp.x, tp.y]
	H.saqla()

func _exit_tree() -> void:
	if mah: mah.motor.kut() # orqa ip hali shu sahnani o'qiyapti

func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_PAUSED and hud: _saqla()

func _nishon_yol() -> void:
	yol_ch.clear()
	aylanma.clear()
	nishon = Vector2.INF
	if H.s.nishon == "" or not Olam.J.joy.has(H.s.nishon): return
	nishon = Olam.joy(H.s.nishon)
	yol_ch = Olam.yol_chiziq(Olam.yol_top(Olam.yaqin_joy(tp), H.s.nishon))
	var i := 0 # yo'lning eng yaqin nuqtasidan boshlaymiz
	for q in yol_ch.size(): if yol_ch[q].distance_squared_to(tp) < yol_ch[i].distance_squared_to(tp): i = q
	yol_ch = yol_ch.slice(i)
	for n: String in Olam.J.joy: yol_ch = Olam.aylan(yol_ch, n, tp, n == H.s.nishon)

# ---------- Uchrashuvlar ----------
func _bozor_ochiq() -> bool: return H.s.soat > 6.5 and H.s.soat < 19.5

func _yaqin_uylar() -> void: # uylarga faqat o'zimiz olgan joyda kiriladi, bozor esa kunduzi hamma shaharda ochiq: savdogar hammaga sotadi
	yaqin_uy = []
	yaqin_rasta = []
	rastalar.clear()
	var yaqin_bozor := 1e9
	var eng := 10.0
	for k: String in mah.motor.atrof(tp, mah.R_KAT + 90.0):
		if not mah.joylar.has(k): continue
		var m: Dictionary = mah.joylar[k]
		if not m.tayyor or m.c.distance_to(tp) > m.q.R + 90.0: continue
		var sh: String = k if Olam.J.joy.has(k) else Olam.yaqin_joy(m.c)
		var n := 0
		for i in m.uy.size():
			var h: Array = m.uy[i]
			var uz: float = h[1].distance_to(tp)
			if h[4] == "bozor":
				yaqin_bozor = minf(yaqin_bozor, uz)
				if uz < 90.0: rastalar.append([h[1], h[2], sh, n % Bozor.RASTA.size()])
				if uz < 8.0 and _bozor_ochiq(): yaqin_rasta = [sh, n % Bozor.RASTA.size()]
				n += 1
			elif uz < eng and h[4].begins_with("hovli") and H.meniki(sh) and tez < 3.0:
				eng = uz
				yaqin_uy = [k, i, h[4], {}, Mahalla.eshik(h[4], h[1], h[2], h[3])]
		if H.meniki(sh) and tez < 3.0: for h: Array in m.ich: # qal'a ichidagi uylar
			var uz: float = h[1].p.distance_to(tp)
			if uz < minf(eng, 6.0):
				eng = uz
				yaqin_uy = [k, h[0], Mahalla.ICH_UY.get(m.tur, "hovli0"), {}, h[1]]
	if kir: yaqin_uy = []
	if yaqin_uy: yaqin_uy[3] = Oila.tuz(yaqin_uy[0], yaqin_uy[1], yaqin_uy[2])
	var bz := clampf(1.0 - yaqin_bozor / 60.0, 0.0, 1.0) if _bozor_ochiq() else 0.0
	O.fon("bozor", 0.5 * bz) # bozor g'ovuri
	sandon = rastalar[rastalar.size() - 1][0] if bz > 0.2 and rastalar else Vector2.INF

func _aholi_oldin() -> bool: # odam eshikdan yaqinroq bo'lsa, tugma suhbatni ochadi
	return not yaqin_aholi.is_empty() and (yaqin_uy.is_empty() or yaqin_aholi.o.p.distance_to(tp) < 2.4)

func _aholi_oyna() -> void: # qishloq odami bilan suhbat: ismi, uyi, dini, dalasi haqiqiy, gapi hozirgi ahvoldan
	var o: Dictionary = yaqin_aholi.o
	var x: Dictionary = yaqin_aholi.x
	var u: Dictionary = x.oila[o.uy_i]
	var sh: String = yaqin_aholi.k if Olam.J.joy.has(yaqin_aholi.k) else Olam.yaqin_joy(o.p)
	o.yon = atan2(o.p.x - tp.x, o.p.y - tp.y)
	var bola: bool = o.bo < 0.85
	var ism: String = o.get("lavozim", o.azo.nom) if o.ish != "imom" else "Imom"
	var ol := _oyna(ism if bola or o.ish == "imom" or o.has("lavozim") else "%s, %s" % [ism, Oila.KASB[u.kasb] if o.azo.rol == "ota" else {"ona": "uy bekasi", "bobo": "oqsoqol"}.get(o.azo.rol, u.ota + "ning o'g'li")], true)
	var v: VBoxContainer = ol[1]
	var j := Ui.matn("«%s»" % aho.nima(x, o), 640, 24)
	v.add_child(j)
	v.add_child(Ui.matn("%s. Dini: %s." % [u.nom if o.ish != "imom" else Olam.J.joy[sh].nom, Din.NOM[x.din]], 640, 19))
	var ovz := "savdogar" if o.tur in ["yolovchi0", "ketmonchi0", "olim0"] else ""
	if ovz: O.gap(ovz, ["Assalomu alaykum, amir!"] if x.din == "islom" else [], 0.9, 0.92 + fposmod(o.r * 31.0, 1.0) * 0.16)
	v.add_child(Ui.tugma("Qanday yashayapsiz?" if not bola else "Kim bo'lmoqchisan?", func(): j.text = "«%s»" % (Oila.hayot(u, o.azo) if H.meniki(sh) or bola else ["Tinchlik bo'lsa bas, amirim. Karvon kelsa bozor to'ladi, bizga ham rizq.", "Hukmdorimiz %s. Soliqni o'z vaqtida to'laymiz." % Olam.J.davlat[H.egasi(sh)].hukmdor, "Sizning nomingizni eshitganmiz. Xalqqa ozor bermas emishsiz."].pick_random()), 640))
	v.add_child(Ui.tugma("Atrofda nima gap?", func(): j.text = "«%s»" % _xabar_top()[0], 640))
	if x.toy and o.get("nima", "") == "to'y" and not x.toy.ber:
		var b := Ui.tugma("To'yona berish (20 oltin)", func():
			H.s.oltin -= 20
			x.toy.ber = true
			H.s.uylar.get_or_add(x.toy.uy.id, {}).sovga = H.s.kun
			H.munosabat_ozgar(H.egasi(sh), 3)
			O.chal("olqish", 0.6)
			_saqla()
			hud.xabar("%s xonadoni sizni duo qildi. Bu yurtda siz haqingizda yaxshi gapirishadi" % u.ota if u.id == x.toy.uy.id else "Kelin-kuyov sizni duo qildi. Bu yurtda siz haqingizda yaxshi gapirishadi", true)
			_yop(ol), 640)
		b.disabled = H.s.oltin < 20
		v.add_child(b)
	v.add_child(Ui.tugma("Omon bo'ling", func(): _yop(ol), 640))

func _uyga() -> void:
	if piyoda:
		var e: Dictionary = yaqin_uy[4]
		var yol := _yoya(tp, e.p + e.t * 0.95)
		if yol.is_empty():
			hud.xabar("Eshik oldi to'silgan: yaqinroq boring", true)
			return
		var q := Ostona.new(e.en, e.b, 1.0 - yer.tun)
		add_child(q)
		q.position = Vector3(e.p.x, e.y, e.p.y)
		q.rotation.y = e.a
		kir = {"e": e, "uy": yaqin_uy[3], "q": q, "yol": yol, "hol": "bor", "t": 4.0 + yol.size() * 0.5}
		yaqin_uy = []
		oldiga = 0.0
		chaqirdi = false
	elif not min_y:
		tushyapti = true
		hud.xabar("Otdan tushyapsiz. Keyin yana bosing: uyga kirasiz", true)

func _ostonadan(dt: float, j: Vector2, ist: Vector2) -> Vector2: # Temur eshikkacha o'zi yuradi, eshik ochiladi, ostonadan ichkariga (yoki tashqariga) o'tadi
	var e: Dictionary = kir.e
	kir.t -= dt
	match kir.hol:
		"bor":
			if j.length() > 0.12 or kir.t < 0.0: # o'yinchi boshqa yoqqa ketdi
				_ostona_yop(false)
				return ist
			while kir.yol.size() and kir.yol[0].distance_to(tp) < (0.45 if kir.yol.size() > 1 else 0.18): kir.yol.remove_at(0)
			if kir.yol.size(): return (kir.yol[0] - tp).normalized() * minf(2.6, 0.5 + 2.5 * tp.distance_to(kir.yol[-1]))
			kir.hol = "ochil"
			kir.t = 0.6
			kir.q.bur(true)
		"ochil":
			tyon = lerp_angle(tyon, e.a, minf(1.0, 9.0 * dt))
			if kir.t < 0.0:
				kir.hol = "kir"
				create_tween().tween_property(parda, "color:a", 1.0, 0.42).set_delay(0.12)
				kir.t = 0.62
		"kir":
			if kir.t < 0.0:
				kir.hol = "ichkarida"
				och.call_deferred("uy", {"uy": kir.uy})
			return -e.t * 1.2
		"chiq":
			if kir.t < 0.0 or kir.t < 0.9 and j.length() > 0.12:
				_ostona_yop(true)
				return ist
			return e.t * 1.4
	return Vector2.ZERO

func _ostona_yop(ochiq: bool) -> void:
	var q: Node3D = kir.q
	kir = {}
	if ochiq: q.bur(false).tween_callback(q.queue_free)
	else: q.queue_free()

func _yoya(a: Vector2, b: Vector2) -> PackedVector2Array: # yaqin joyga to'siqlarni aylanib piyoda yo'l
	const KT := 0.5
	var o := Rect2(a, Vector2.ZERO).expand(b).grow(9.0)
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, ceili(o.size.x / KT), ceili(o.size.y / KT))
	g.cell_size = Vector2(KT, KT)
	g.offset = o.position
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for x in g.region.size.x:
		for z in g.region.size.y:
			var p := o.position + Vector2(x, z) * KT
			for t in [tos, kat_t.get(Vector2i((p / 64.0).floor()))]: if t and t.itar(p, 0.42) != p: g.set_point_solid(Vector2i(x, z))
			if Yer.Tosiq.ajrat(p, otp, otyon, 1.7, 0.95) != p: g.set_point_solid(Vector2i(x, z))
	var i := Vector2i(((a - o.position) / KT).round())
	var k := Vector2i(((b - o.position) / KT).round())
	g.set_point_solid(i, false)
	g.set_point_solid(k, false)
	var r := g.get_point_path(i, k)
	if r.size(): r[-1] = b
	return r

func _sotuvchilar(kp: Vector2, kf: Vector2) -> void: # har rastada uch sotuvchi va xaridorlar, kechasi bozor yopiq
	if not _bozor_ochiq(): return
	for r: Array in rastalar:
		for i in 5:
			var x := fposmod(absf(hash([r[0], i])) * 0.0137, 1.0)
			var sot := i < 3
			var q := Vector2(-6.0 + 6.0 * i, -0.15) if sot else Vector2(-3.4 + 6.4 * (i - 3) + x, 2.1 + x * 0.6)
			var g := fposmod(sek * 0.14 + x * 7.0, 4.0) # navbat bilan gapiradi
			if g < 2.0: jch.odam_amal = ["gap", fposmod(g, 1.0), sin(g * PI / 2.0)]
			_ot_chiz(["ketmonchi0", "bobo0", "temirchi0"][(i + r[3]) % 3] if sot else ["yolovchi0", "ayol0"][i - 3], r[0] + q.rotated(-r[1]), r[1] + (PI if sot else 0.0) + (x - 0.5) * 0.5, 0.72 + x * 0.43, sek * 0.1 + x, 0.0, kp, kf, 4.4, true)

func orqaga() -> void: _davlat()

func _davlat() -> void: # Davlatim oynasi: dunyo ustida, hech narsa yuklanmaydi
	_saqla()
	var o := _oyna("Davlatim")
	preload("res://kod/davlat.gd").qur(o, _yop.bind(o), _hamrohlar)

func mosmi() -> bool: # kutib turgan dunyo hali ham shu o'yinniki va Temur joyidan ko'chmagan
	return is_same(saqlov, H.s) and (H.s.joyim.size() != 2 or Vector2(H.s.joyim[0], H.s.joyim[1]).distance_to(tp) <= 60.0)

func yangila() -> void: # jang, saroy yoki menyudan qaytildi: dunyo shu orada o'zgargan bo'lishi mumkin
	for i in range(todalar.size() - 1, -1, -1):
		var x: Dictionary = todalar[i]
		if H.s.todalar.has(x.id): todalar.remove_at(i)
		elif x.id == H.toda.get("id", ""):
			x.hol = "yol"
			x.sovuq = 60.0
	_yurishlar()
	_hamrohlar()
	yaqin_toda = {}
	qaytdi()
	toxta = 10.0
	parda.color.a = 1.0
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(parda, "color:a", 0.0, 0.4) # qamal oynasi pauza qo'yadi
	_qamal_davom()

func _qamal_davom() -> void: # qamal topshirig'idan qaytildi: natija va keyingi kun rejasi
	if H.qamal_q.is_empty(): return
	var q := H.qamal_q
	H.qamal_q = []
	_qamal_oyna(q[0], q[1])

func qaytdi() -> bool: # xaritadan qaytish; boshqa shaharga ko'chilgan bo'lsa false: u yer yangidan yuklanadi
	if H.s.joyim and Vector2(H.s.joyim[0], H.s.joyim[1]).distance_to(tp) > 60.0: return false
	hud.toxtat()
	ksurish = Vector2.ZERO
	O.fonlar({"kuy": 0.6, "dam": 38.0})
	_nishon_yol()
	_qissalar()
	yaqin_qissa = {}
	toxta = maxf(toxta, 2.0)
	if kir: # uydan chiqib kelyapti: eshik hali ochiq
		var e: Dictionary = kir.e
		tp = e.p + e.t * 0.45
		tyon = e.a + PI
		tv = e.t * 1.4
		kyon = tyon + 2.0 # kamera eshikdan chiqayotgan Temurni yondan ko'radi
		kqis = 1.0
		kqol = 1.5
		kam.position.y = tb + 2.0
		kir.hol = "chiq"
		kir.t = 1.6
		parda.color.a = 1.0
		create_tween().tween_property(parda, "color:a", 0.0, 0.45)
	return true

func och(nom: String, p := {}) -> void:
	_saqla()
	p.dunyo = true
	H.asosiy.och(nom, p)

func ot_tugma() -> void: _buyruq("ot") # kod/hud.gd tugmasi

func _buyruq(n: String) -> void:
	match n:
		"xarita": och("xarita")
		"uy": _davlat()
		"sakra": _sakra()
		"yem": _yem_ber()
		"chop" when not min_y: chop = not chop and not (charchadi and not piyoda)
		"ot":
			if min_y: return
			if not piyoda: tushyapti = true
			elif tp.distance_to(otp) < 4.5:
				oldiga = 5.0
				ot_man = Vector2.INF
			else: chaqirdi = true
		"olov" when not min_y:
			if olov and tp.distance_to(Vector2(olov.position.x, olov.position.z)) < 6.0: _dam_oyna()
			else: _gulxan_yoq()
		"avto": avto = not avto and yol_ch.size() > 0 and not piyoda
		"ish":
			if not yaqin_toda.is_empty(): _toda_oyna(yaqin_toda, false)
			elif not yaqin_qissa.is_empty(): _qissa_oyna(yaqin_qissa)
			elif not yaqin_odam.is_empty(): _odam_oyna(yaqin_odam)
			elif yaqin_rasta: Bozor.oyna(self, yaqin_rasta[0], yaqin_rasta[1])
			elif _aholi_oldin(): _aholi_oyna()
			elif yaqin_uy: _uyga()
			elif yaqin != "": _joy_oyna(yaqin)
			elif piyoda and tp.distance_to(otp) < 4.5: _buyruq("ot")

func _oyna(sarlavha: String, suhbat := false) -> Array: # suhbat: o'ng chetda turadi, gaplashayotganlarning yuzi ochiq qoladi
	hud.toxtat()
	get_tree().paused = true
	var o := Ui.oyna(ui, sarlavha)
	if suhbat: Ui.chetga(o)
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	return o

func _chopar() -> void: # saroydan ruxsat so'rab chopar keldi: tinch payt, bir vaqtda bitta oyna
	if toxta > 0.0 or hud.joy.length() > 0.12 and tez > 9.0 or get_tree().paused or kir or not hud.visible or todalar.any(func(t): return t.hol == "quv" or t.p.distance_to(tp) < 60.0): return
	for x: Dictionary in H.s.sorov:
		if x.kor or not Sorov.bormi(x): continue
		hud.toxtat()
		get_tree().paused = true
		O.chal("karnay", 0.3)
		return Davlat.sorov(ui, x, func():
			get_tree().paused = false
			toxta = maxf(toxta, 1.0), true)

func _yop(o: Array) -> void:
	get_tree().paused = false
	toxta = maxf(toxta, 1.0)
	o[0].queue_free()

func _toda_oyna(t: Dictionary, bostirdi: bool) -> void:
	var d: Dictionary = Olam.J.davlat[t.davlat]
	var o := _oyna("%s: %d otliq" % [d.nom, t.n], true)
	var v: VBoxContainer = o[1]
	v.add_child(Ui.matn(("Yo'lingizni to'sishdi! " if bostirdi else "") + "Ular %d kishi, siz %d. Munosabat: %s." % [t.n, H.jami(), soz(t.davlat)], 620, 24))
	if t.has("raqib"): v.add_child(Ui.matn("%s bilan urishyapti. Ularga qarshi jang qilsangiz, %s sizdan minnatdor bo'ladi." % [Olam.J.davlat[t.raqib.davlat].nom, Olam.J.davlat[t.raqib.davlat].nom], 620, 22))
	if t.has("ga"): v.add_child(Ui.matn("Bu qo'shin %s ustiga ketyapti (egasi: %s). To'xtatsangiz, shahar qutuladi." % [Olam.J.joy[t.ga].nom, "siz" if H.meniki(t.ga) else Olam.J.davlat[H.egasi(t.ga)].nom], 620, 22))
	v.add_child(Ui.matn("G'alaba ehtimoli taxminan %d%%" % roundi(H.yutish(H.jami(), t.n) * 100.0), 620, 20))
	v.add_child(Ui.tugma("Jang qilish", func():
		_yop(o)
		H.toda = {"id": t.id, "nom": d.nom + " to'dasi", "davlat": t.davlat, "n": t.n, "karvon": t.get("talon", false), "yordam": t.raqib.davlat if t.has("raqib") else ""}
		och("jang", {"joy": "toda"}), 620))
	if bostirdi:
		var n := 6 + int(t.n * 1.5)
		var b := Ui.tugma("To'lov berib o'tish (%d oltin)" % n, func():
			H.s.oltin -= n
			t.hol = "yol"
			t.sovuq = 40.0
			toxta = 3.0
			_yop(o), 620)
		b.disabled = H.s.oltin < n
		v.add_child(b)
		v.add_child(Ui.tugma("Otni qo'yib qochish (bir-ikki askar qolib ketadi)", func():
			var q := mini(maxi(1, int(H.jami() * 0.12)), maxi(0, H.jami() - 3))
			var k := mini(q, H.s.kamonchi)
			H.s.kamonchi -= k
			H.s.otliq -= q - k
			_hamrohlar()
			t.hol = "yol"
			t.sovuq = 25.0
			tp = _devor(tp + (tp - t.p).normalized() * 70.0) if Olam.tur((tp + (tp - t.p).normalized() * 70.0).x, (tp + (tp - t.p).normalized() * 70.0).y).x < 0.5 else tp
			toxta = 4.0
			hud.xabar("%d askar yo'qotdingiz" % q, false)
			_yop(o), 620))
	else: v.add_child(Ui.tugma("Tegmaslik", func(): _yop(o), 620))

static func soz(d: String) -> String:
	var m := H.munosabat(d)
	return "do'st" if m >= 50 else ("yaxshi" if m >= 15 else ("betaraf" if m >= -30 else "dushman"))

func _qamal_oyna(k: String, natija: String) -> void: # har tugma: qal'a ostida bir kun
	var o := _oyna(Olam.J.joy[k].nom + " qamali")
	var v: VBoxContainer = o[1]
	if natija: v.add_child(Ui.matn(natija, 700, 23))
	if not H.meniki(k):
		v.add_child(Ui.matn("Himoyachilar: %d. Siz: %d. Oltin: %d. Vaqt o'tgan sari qal'ada ochlik kuchayadi, lekin tunda sizga hujum qilishlari mumkin." % [H.garnizon(k), H.jami(), H.s.oltin], 700, 21))
		var us: Dictionary = H.s.qamal.get("usul", {}) if H.qamal_kuni(k) else {}
		if H.qamal_taslim(k) > 0.0: v.add_child(Ui.yozuv("Ertaga taslim bo'lish ehtimoli: %d%%" % int(H.qamal_taslim(k) * 100.0), 21, Ui.OLTIN))
		for u: String in H.QAMAL: # usul, foydasi; kunni o'zingiz jang qilib yoki sarkardalarga topshirib o'tkazasiz
			var nx: int = H.qamal_narxi(u)
			var q := Ui.qator(8)
			v.add_child(q)
			var t := Ui.ustun(0)
			t.add_child(Ui.yozuv("%s%s%s" % [H.QAMAL[u][3], ", %d oltin" % nx if nx else "", "   (%d kun)" % us[u] if us.get(u, 0) else ""], 20, Ui.OLTIN))
			t.add_child(Ui.matn(H.QAMAL_FOYDA[u], 520, 17))
			q.add_child(t)
			var x: String = H.qamal_xato(k, u)
			for w: Array in [["O'zim boraman", func(): och("jang", {"joy": k, "ish": u})], ["Topshiraman", func():
				var m: String = H.qamal_qil(k, u)
				_hamrohlar()
				_qamal_oyna(k, m)]]:
				var b := Ui.tugma(w[0], func():
					_yop(o)
					w[1].call(), 168)
				b.add_theme_font_size_override("font_size", 20)
				b.disabled = x != ""
				q.add_child(b)
		v.add_child(Ui.tugma("Hujum qilish", func():
			_yop(o)
			och("jang", {"joy": k}), 700))
	v.add_child(Ui.tugma("Yo'lda davom etish", func(): _yop(o), 700))

func _joy_oyna(k: String) -> void:
	var maxsus := {"balx": "husayn"}
	var j: Dictionary = Olam.J.joy[k]
	var x: String = maxsus.get(k, k) if not H.yoqolgan(maxsus.get(k, k)) else k
	var o := _oyna(j.nom)
	var v: VBoxContainer = o[1]
	var yop := func(): _yop(o)
	if H.meniki(k):
		v.add_child(Ui.matn(("Bu shahar sizniki. Soqchilari %d kishi, kuniga %d oltin boj beradi." % [H.posbon(k), H.shahar_boji(k)]) if k != "kesh" else "Uyingiz: barloslar yurti. Kuniga %d oltin." % H.shahar_boji(k), 640, 24))
		v.add_child(Ui.tugma("Askar yollash", func(): preload("res://kod/yollash.gd").och(o[0], _hamrohlar), 640))
	elif H.JOY.has(x):
		v.add_child(Ui.matn("%s\n\nDushman: taxminan %d kishi. Siz: %d." % [H.JOY[x].izoh, H.soni(x), H.jami()], 660, 24))
		if x == "husayn":
			var ish := func(xabar: String):
				_saqla()
				hud.xabar(xabar, true)
				yop.call()
			if not H.s.ittifoq:
				v.add_child(Ui.tugma("Ittifoq taklif qilish (o'ljaning yarmi uniki)", func():
					H.s.ittifoq = true
					ish.call("Husayn bilan ittifoqdasiz"), 660))
			else:
				v.add_child(Ui.matn("Ittifoqdasiz. Ishonchi: %d. 60 dan oshsa jangga darrov kiradi, past bo'lsa chetda turib, kim yutishini kutadi." % H.s.husayn, 660, 22))
				var sg := Ui.tugma("Sovg'a berish (40 oltin, +15 ishonch)", func():
					H.s.oltin -= 40
					H.s.husayn = mini(100, H.s.husayn + 15)
					ish.call("Husaynning ishonchi: %d" % H.s.husayn), 660)
				sg.disabled = H.s.oltin < 40 or H.s.husayn >= 100
				v.add_child(sg)
				v.add_child(Ui.tugma("Ittifoqni buzish", func():
					H.s.ittifoq = false
					H.s.husayn = maxi(0, H.s.husayn - 25)
					ish.call("Ittifoq buzildi"), 660))
		v.add_child(Ui.tugma("Unga hujum qilish" if x == "husayn" else "Jangga!", func():
			yop.call()
			och("jang", {"joy": x}), 660))
	else:
		var d := H.egasi(k)
		var dn: Dictionary = Olam.J.davlat[d]
		var g := H.garnizon(k)
		v.add_child(Ui.matn("%s\n\nEgasi: %s (%s), munosabat: %s.\nHimoyachilar: %d. Siz: %d.\nOlsangiz: kuniga %d oltin boj va safingizga %d otliq." % [j.izoh, dn.nom, dn.hukmdor, soz(d), g, H.jami(), H.shahar_boji(k), H.SAFGA], 700, 23))
		if H.taslim(k):
			v.add_child(Ui.tugma("Taslim bo'lishni talab qilish (jangsiz)", func():
				H.munosabat_ozgar(d, -30)
				H.egalla(k)
				_saqla()
				O.chal("karnay", 0.9, 1.2)
				hud.xabar("%s darvozasini ochdi! Shahar sizniki, safingizga %d otliq qo'shildi" % [j.nom, H.SAFGA], true)
				yop.call(), 700))
		v.add_child(Ui.tugma("Hujum qilish", func():
			yop.call()
			och("jang", {"joy": k}), 700))
		var qn := H.qamal_kuni(k)
		v.add_child(Ui.tugma("Qamal qilish (%s)" % ("%d kundan beri qamalda" % qn if qn else "kunlab holdan toydirish"), func():
			yop.call()
			_qamal_oyna(k, ""), 700))
		var s := Ui.tugma("Hukmdorga sovg'a (50 oltin, munosabat +20)", func():
			H.s.oltin -= 50
			H.munosabat_ozgar(d, 20)
			_saqla()
			hud.xabar("%s bilan munosabat: %s" % [dn.nom, soz(d)], true)
			yop.call(), 700)
		s.disabled = H.s.oltin < 50 or H.munosabat(d) >= 100
		v.add_child(s)
	v.add_child(Ui.tugma("Yo'lda davom etish", yop, 640))
