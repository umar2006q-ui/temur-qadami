extends Node3D
# Jang: tepadan reja -> Temurning orqasidan jang. Natija oldindan yozilmagan, hammasi hisoblanadi.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Yer = preload("res://kod/yer.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Jism = preload("res://kod/jism.gd")
const Latta = preload("res://kod/latta.gd") # yiqilgan gavda fizikasi
const Hud = preload("res://kod/hud.gd")
const Dunyo = preload("res://kod/dunyo.gd")
const Qamal = preload("res://kod/qamal.gd")
const Lashkar = preload("res://kod/lashkar.gd")
const Shaxs = preload("res://kod/shaxs.gd")
const Boblar = preload("res://kod/boblar.gd")
const Taktika = preload("res://kod/taktika.gd")
const Binolar = preload("res://kod/binolar.gd")
const Topshiriq = preload("res://kod/topshiriq.gd")
const KUZ := 5.0 # kamera eng uzoq: butun qo'shin ko'rinadi
const TEZ := {"otliq": 8.5, "kamonchi": 8.0}
const ZARBA := {"otliq": 4.2, "kamonchi": 3.0}
const QAYTAR := 0.42 # yuzma-yuz zarbani qilich yoki qalqon bilan qaytarish ehtimoli
const PIYODA_TEZ := 4.6
const KATAK := 8.0
const KOP := 150 # maydonda bir tomondan eng ko'pi bilan shuncha askar to'liq jang qiladi
const CHET := Vector2(110, 100) # maydon chegarasi: askarga ham, Temurga ham bir xil

class Askar:
	var p: Vector2
	var v := Vector2.ZERO
	var d := Vector2.ZERO # istalgan tezlik
	var su := Vector2.ZERO # boshqa jismlar ichidan surib chiqaradigan tezlik
	var yon := 0.0
	var burt := 0.0 # ot burilish tezligi
	var faza := randf()
	var zarba := 0.0
	var usl := randi() % 3 # zarba turi: har gal boshqasi
	var olim := -1.0 # manfiy = tirik
	var ketdi := false # maydondan chiqib ketgan
	var jon := 60.0
	var toliq := 60.0
	var kut := randf()
	var g: Guruh
	var nish: Askar
	var rang := randf_range(0.72, 1.15)
	var olcham := randf_range(0.96, 1.05)
	var sarkarda := false
	var kim := -1 # bizning sarkardaning raqami (kod/holat.gd)
	var jas := {} # kuzatuvdagi jasur askar yozuvi (H.s.jasur)
	var hissa := 0.0 # shu jangdagi hissasi: jang oxirida eng ko'pi ajralib chiqadi
	var yiqitgan := 0
	var ish: Array[String] = [] # nima qilgani
	var kal := "" # chiziladigan model
	var piyoda := false
	var tom := 1 # 1 maydonda, -1 shahar ichida, 2 devor ustida, 3 narvonda
	var q := 0 # hujumchining devordagi bosqichi: 0 yerda, 2 narvonda, 3 devorda, 4 zinada
	var h := 0.0 # yerdan balandligi
	var vh := 0.0
	var havo := false
	var g_ust := false # guruhidan nusxalar: orqa ip shularni o'qiydi (_orqaga)
	var g_saf := Vector2.INF
	var nish_p := Vector2.INF
	var tash := 0.0 # 2: quroli va qalqoni yerga tushgan
	var yiq := 0.0 # yiqilib yotgan vaqti
	var lat := -1 # gavdasi kod/latta.gd da; -2: shu kadrda berilsin
	var lat_ot := false # otda o'lgan
	var lat_it := Vector2.ZERO # oxirgi zarba
	var turt := Vector2.ZERO # zarbadan gavda silkinishi
	var orin := Vector2.ZERO # devor ustidagi posboni

class Guruh:
	var tomon := 0 # 0 biz, 1 dushman
	var rang := 0
	var tur := "otliq"
	var nom := ""
	var a: Array[Askar] = []
	var yol := PackedVector2Array()
	var hol := "kut" # kut yol hujum chekin ergash qoch betaraf yoq
	var ruh := 80.0
	var bosh := 1
	var tirik := 0
	var mar := Vector2.ZERO
	var langar := Vector2.ZERO
	var qara := Vector2(0, -1)
	var tartib := 1.0 # saf jipsligi: himoyani oshiradi, quvganda buziladi
	var nish: Guruh
	var amr := "" # o'yinchining buyrug'i: yangisi berilmaguncha kuchda, sarkarda uni o'zgartirmaydi
	var joyi := Vector2.ZERO # "kut" buyrug'i berilgan joy
	var buyurt: Guruh # o'yinchi ko'rsatgan raqib
	var nishon: Guruh # aql yoki o'yinchi tanlagan raqib
	var panoh := Vector2.ZERO # chekinish joyi
	var qol := -1.0 # shu vaqtgacha o'yinchi buyrug'ida: avto tegmaydi
	var ketgan := 0
	var qaytdi := false # qochib, yana safga turgan
	var chekindi := 0
	var charch := 0.0 # yaqin jangda to'ladi: 1 dan oshsa, nafas rostlashga chekinib, yana hamla qiladi
	var zaxira := false
	var bino := false # qamalda bino qo'riqchilari: o'rnidan jilmaydi
	var orqa := 0 # katta jang: maydon ortidan keladigan to'ldiruvchilar
	var hajm := 1 # maydondagi va orqadagi jami
	var vaqt := 0.0
	var husayn := false
	var piyoda := false
	var xil := "" # yollangan piyoda: "nayzachi" yoki "qalqonchi"
	var saf := 0 # 0 oddiy, 1 halqa, 2 qalqon devor, 3 pona
	var ust := false # devor ustidagi himoyachilar
	var narvon: Array[int] = []
	var bayroq: Node3D
	var tasma: MeshInstance3D

var param := {}
var tkr: Node # jangni qayta ko'rish (kod/takror.gd)
var joy: Dictionary
var guruh: Array[Guruh] = []
var hamma: Array[Askar] = []
var yer: Node3D
var jch: Node3D
var kam: Camera3D
var hud: Control
var ui: Control
var bosqich := "reja" # reja, jang, tamom
var panjara := {}
var pan: Array[Dictionary] = [{}, {}] # tomonlar bo'yicha alohida kataklar
var kadr := 0
var oy := 6 # har askar shuncha kadrda bir o'ylaydi: soniyasiga 10 marta
var vaqt := 0.0
var oqlar: Array = [] # [bosh, oxir, t, davom, zarar, tomon, temurniki]
var oq_mm: MultiMesh
var tut: MultiMeshInstance3D # otish tutuni va olovli o'q izi (kod/tutun.gd)
var chang: Array[CPUParticles3D] = []
var chang_i := 0
var tutun_i := 0
var dushman_jami := 0
var biz_jami := 0
var bir := 1.0 # katta jangda maydondagi har askar ortida shuncha kishi turadi (kod/lashkar.gd)
var lsh: Node3D # maydon atrofidagi katta saflar
# Temur
var tp := Vector2(0, 64)
var tv := Vector2.ZERO
var tyon := 0.0
var burt := 0.0 # ot burilish tezligi, yonboshlashi va gavda og'ishi (kod/dunyo.gd dagidek)
var ogish := 0.0
var gavda := 0.0
var tez0 := 0.0
var tfaza := 0.0
var th := 0.0 # sakraganda yerdan balandligi
var thv := 0.0
var sakr := 0.0
var kuz: float = H.KAM[H.s.kamera] # kamera uzoqligi: ikki barmoq bilan
var tkal := "temur0" # otda va piyoda ko'rinishi
var tkalp := "temurp0"
var oddiy := false # mashqda safdagi yigit bo'lib o'ynash: Temurning qobiliyatlari ishlamaydi
var tdev := false # qamalda devor ustida, piyoda
var tdevh := 0.0 # oyog'i ostidagi balandlik
var yarador: Askar # egarga olingan yarador
var qutqar := 0 # orqaga eltib qo'yilganlar
var istehkom := {"chapar": 0, "handaq": 0}
var chiziq := 0.0 # chapar qatori turgan z; handaq undan 7 m oldinda
var tjon := 100.0
var tzarba := 0.0
var tzarba_kut := 0.0
var tusl := 0 # zarba turi: 0 tepadan, 1 o'ngga yalab, 2 chapga
var tnavbat := false # zarba tugamasdan yana bosildi
var tushla := 0.0 # tig' tekkanda bir lahza ushlanib qoladi
var boyin := 0.0
var toxt := 0.0
var tkamon_kut := 0.0
var tpiy := false # Temur otdan tushgan
var oyoq := 0.0 # 0 otda, 1 piyoda: kamera shunga qarab yaqinlashadi
var tog_ir := false # hozirgi zarba og'ir
var tchap := 0.0 # chap berish: shu vaqt ichida zarba tegmaydi
var tturt := 0.0 # ot turtgandan keyingi tanaffus
var tushadi := false # tushish bosildi: ot avval to'xtaydi
var tmin := 0.0 # 1 egarda, 0 yerda; tmin_y: +1 minyapti, -1 tushyapti
var tmin_y := 0
var ot := [Vector2.ZERO, 0.0, 0.0, 0.0] # egasiz oti: joyi, yo'nalishi, fazasi, tezligi
var ot_kel := false
var toq: int = 24 + H.s.oq
var men_yiq := 0 # Temur o'zi yiqitganlar
var tolim := -1.0
var kuzat := Vector2.ZERO # kamera kuzatayotgan joy
var nishon: Askar # qilich nishoni: Temur unga o'zi buriladi
var turgan := false # zarba berilganmi
var qalqon := false
var kyon := 0.0
var ksurish := Vector2.ZERO
var ktitra := 0.0
var kbur := Vector2.ZERO # barmoq harakati silliqlangan
var kqiya := 0.0 # kamera yuqori-pastga
var kqol := 0.0 # qo'lda burilgandan keyin kutish
var mol: Askar # kamon nishoni
var tuyoq := 0.0
var joylash := false
var tanlangan: Guruh
var chizyapti := false
var chizma := PackedVector2Array()
var momaq := 6.0
var jsm: Node3D # qattiq jismlar
var lt: RefCounted # yiqilganlar gavdasi
var qm: Node3D # qamal (devorli shahar bo'lsa)
var jihoz := {"manjaniq": 0, "narvon": 0, "taran": 0}
var ozod: Array = [] # egasiz otlar: [joy, tezlik, faza, kalit, yon, qolgan vaqt, rang]
var ichkarida := 0 # shahar ichidagi askarlarimiz
var ich_dushman := 0
var odat := "" # o'yinchining odatdagi usuli (H.odat): dushman shunga qarshi tayyorlanadi
var hujum_v := -1.0 # birinchi hujum buyrug'i vaqti
var hiyla := false # soxta chekinish ishlatildimi
var avto := false # qo'shinni va Temurni kompyuter boshqaradi
var bin: Node3D # qamalda alohida olinadigan binolar (kod/binolar.gd); bo'lmasa null
var ish: Node3D # uzoq qamal kunidagi topshiriq (kod/topshiriq.gd); bo'lmasa null
var safim := {} # maydonga chiqqan o'z qo'shinimiz: odatda hammasi, topshiriqda kichik bo'lak
var tak := "" # yurgizilayotgan taktika (kod/taktika.gd)
var tak_q := 0 # bosqichi
var tak_t := 0.0 # shu bosqichdagi vaqt
var tak_k := 0.0 # hamma joyiga yetgandan beri
var tak_r := {} # bosqichning rejasi
var tak_o := [] # boshlangandagi [markaz, yo'nalish, dushman markazi]
var tepa := false # tepadan 2D ko'rinish
var sur := 0.25 # tepadan qaragandagi vaqt tezligi
var tepa_ui: Control
var tep_b := 0.0 # tepadan: xaritaning burilishi
var yaq := 0.0 # tepadan: 0 xarita, 1 askarlar yonida; oraliqda kamera egilib boradi
var tep_m := Vector2.ZERO
var barmoq := {}
var chet_vaqt := 0.0

var tayyor := false # yuklash tugadimi (kod/asosiy.gd _och_sekin)

func _ready() -> void:
	await H.asosiy.qadam(0.1, "Jang maydoni")
	H.Olam.yukla()
	joy = H.joy(param.joy)
	if joy.aql: odat = H.odat()
	seed(hash([param.joy, H.s.kun, H.jami()]))
	yer = Yer.new()
	add_child(yer)
	var urug := absi(hash([param.joy, H.s.yengilgan.get(param.joy, 0)])) % 100000
	var g := RandomNumberGenerator.new()
	g.seed = urug
	if param.joy == "ilyos":
		yer.botqoqlar = [Vector4(-6, 2, 40, 17), Vector4(66, -8, 24, 13), Vector4(-78, 12, 18, 12)]
		yer.tepalar = [Vector4(-46, 40, 26, 8.0), Vector4(52, 42, 20, 5.0)]
	else:
		yer.botqoqlar = [Vector4(g.randf_range(-45, 45), g.randf_range(-8, 14), g.randf_range(16, 28), g.randf_range(9, 14))]
		yer.tepalar = [Vector4(g.randf_range(-60, 60), g.randf_range(25, 48), 24, 7.0), Vector4(g.randf_range(-60, 60), g.randf_range(-50, -20), 24, 6.0)]
	var sh: String = "balx" if param.joy == "husayn" else param.joy
	var qamal: bool = H.Olam.J.joy.has(sh) and H.Olam.J.joy[sh].tur in ["shahar", "qala"] and not param.has("ish")
	if qamal:
		yer.devor = Qamal.ZD
		yer.tepalar.resize(1)
	yer.keng = param.has("ish") or maxi(H.jami(), H.soni(param.joy)) > KOP # katta jang keng tekislikda bo'ladi
	if not H.JOY.has(param.joy) and not param.has("ish") and H.s.boshlangan: yer.hv = H.havo(Vector2(H.s.joyim[0], H.s.joyim[1]) if param.joy == "toda" and H.s.get("joyim") else H.Olam.joy(sh) if sh != "toda" else Vector2.ZERO)
	if yer.hv.x < 2.0: yer.hv = Vector2.ZERO # yomg'irni joy.ob o'zi yog'diradi
	yer.qur(urug, joy.ob)
	yer.qor = yer._yomgir(true)
	yer.fasl_qoy()
	await H.asosiy.qadam(0.4, "Qal'a va atrof")
	if qamal:
		qm = Qamal.new()
		qm.j = self
		qm.yer = yer
		add_child(qm)
		qm.qur()
		if Binolar.nechta(H.soni(param.joy)):
			bin = Binolar.new()
			bin.j = self
			add_child(bin)
			bin.qur(H.soni(param.joy), qm.mat())
	elif sh != "toda" and not sh in ["qaroqchi", "soliqchi", "ilyos"]: # o'rda yoki xaroba maydon ortida ko'rinadi
		var tur: String = H.Olam.J.joy[sh].tur
		var n := Dunyo.shahar_yasa(tur)
		n.position = Vector3(0, yer.bal(0, -128) - 0.4, -178)
		add_child(n)
	await H.asosiy.qadam(0.55, "Qo'shinlar")
	_qoshinlar()
	jch = Jangchilar.new()
	add_child(jch)
	lt = Latta.new()
	lt.pol = _lat_pol
	lt.tosiq = _lat_tosiq
	lt.faol = [2, 3, 4, 6][H.s.grafika]
	jch.latta = lt
	var soni := {"piyoda0": 9} # manjaniqchilar
	for a in hamma:
		_kal(a)
		soni[a.kal] = soni.get(a.kal, 0) + 1
		var y: String = "piyoda%d" % a.g.rang # otdan yiqilsa yoki tushsa
		if a.kal != y: soni[y] = soni.get(y, 0) + 1
	for k: String in soni: jch.qosh(k.left(-1), int(k.right(1)), soni[k], yer.namlik)
	jch.qosh("temur", 0, 1, yer.namlik)
	jch.qosh("temurp", 0, 1, yer.namlik)
	jch.zirh = int(H.s.sovut) > 0 or param.get("bob", "") != "" # o'z zirhi yo'q yosh amir jangga choponda kiradi
	if qm: for k: String in ["yolovchi", "ayol"]: jch.qosh(k, 0, 8, yer.namlik)
	await H.asosiy.qadam(0.7, "Qurol-yarog'")
	if param.has("ish"):
		ish = Topshiriq.new()
		ish.j = self
		ish.ish = param.ish
		add_child(ish)
		ish.qur()
	jsm = Jism.new()
	jsm.yer = yer
	add_child(jsm)
	if qm: qm.jismlar()
	if bir > 1.0:
		lsh = Lashkar.new()
		lsh.j = self
		add_child(lsh)
	for x: Array in [["qilich", 15, 1.5], ["bahodir", 15, 1.5], ["nayza", 15, 2.0], ["kamon", 16, 1.0], ["chavandoz", 16, 1.0]]: # tushib qoladigan qurollar
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = Jangchilar.Siqiq.rasm("o_%s.jpg" % x[0])
		mt.roughness = 0.5
		mt.metallic = 0.3
		jsm.yangi(x[0], Jism.buyum(Jangchilar.model(x[0]).get_meta("lod")[0], x[1]), mt, x[2], 40)
	kam = Camera3D.new()
	kam.far = 1500.0 if yer.keng else 820.0
	kam.near = 0.2
	add_child(kam)
	_oq_tayyorla()
	_chang_tayyorla()
	tut = preload("res://kod/tutun.gd").new([60, 140, 200, 260][H.s.grafika])
	add_child(tut)
	await H.asosiy.qadam(0.76, "Reja")
	ui = Ui.ildiz(self)
	_reja_ui()
	_reja_kamera()
	O.fonlar({"yomgir": 0.3 if joy.ob == "yomgir" else 0.0, "yurish": 0.6})
	tayyor = true

# ---------- Qo'shinlar ----------
func _guruh(tomon: int, tur: String, n: int, nom: String, x: float, z: float, rang := -1, piyoda := false, xil := "") -> Guruh:
	var q := Guruh.new()
	q.xil = xil
	q.tomon = tomon
	q.tur = tur
	q.nom = nom
	q.piyoda = piyoda
	q.rang = tomon if rang < 0 else rang
	q.bosh = n
	q.tirik = n
	q.langar = Vector2(x, z)
	q.mar = q.langar
	q.qara = Vector2(0, -1 if tomon == 0 else 1)
	for i in n:
		var a := Askar.new()
		a.g = q
		a.piyoda = piyoda
		if xil:
			while int(fposmod(a.rang * 97.31, 1.0) * 3.0) != (0 if xil == "nayzachi" else 1): a.rang = randf_range(0.72, 1.15) # quroli turiga mos model (Jangchilar.kim)
			if xil == "qalqonchi": a.toliq = 85.0
			a.jon = a.toliq
		if qm: a.tom = qm.tomon(q.langar)
		a.p = q.langar + _orin(q, i, n)
		a.yon = atan2(-q.qara.x, -q.qara.y)
		q.a.append(a)
		hamma.append(a)
	_bayroq(q)
	guruh.append(q)
	return q

func _kal(a: Askar) -> void:
	if a.sarkarda and not a.piyoda:
		a.kal = "sarkarda%d" % a.g.rang
		return
	a.kal = "%s%d" % [a.g.tur if not a.piyoda else ("piyodak" if a.g.tur == "kamonchi" and a.g.piyoda else "piyoda"), a.g.rang]

func _himoyachilar(d: int) -> Array[Guruh]: # qamal: kamonchi va qo'riqchilar devorda, qolgani darvoza ortida
	var b: Array[Guruh] = []
	var sq := mini(maxi(2, int(d * 0.08)), int(d * 0.5 / bin.b.size())) if bin else 0
	if bin: d -= sq * bin.b.size()
	var ka := int(d * 0.3)
	var qi := int(d * 0.12)
	var ot := int(d * 0.3)
	b.append(_guruh(1, "otliq", d - ka - qi - ot, "Qal'a piyodalari", 0, Qamal.ZD - 14.0, -1, true))
	if ot: b.append(_guruh(1, "otliq", ot, "Qal'a otliqlari", 24, Qamal.ZD - 25.0))
	for x: Array in [[ka - int(ka / 2.0), "kamonchi", "Chap devor kamonchilari", -1.0], [int(ka / 2.0), "kamonchi", "O'ng devor kamonchilari", 1.0], [qi, "otliq", "Devor qo'riqchilari", 0.0]]:
		var n: int = x[0]
		if n == 0: continue
		var g := _guruh(1, x[1], n, x[2], 0, Qamal.ZD, -1, true)
		g.ust = true
		var ora := clampf((62.0 if x[3] else 120.0) / n, 1.6, 6.0)
		for i in n:
			var a := g.a[i]
			var tm: float = x[3] if x[3] else (1.0 if i % 2 else -1.0)
			a.orin = Vector2(tm * (11.0 + (i if x[3] else int(i / 2.0)) * ora), Qamal.ZD + (0.55 if x[3] else -0.8))
			a.p = a.orin
			a.h = Qamal.HD
			a.tom = 2
		g.langar = Vector2(x[3] * (11.0 + n * ora / 2.0) if x[3] else 88.0, Qamal.ZD)
		b.append(g)
	if sq: for g: Guruh in bin.soqchilar(sq): b.append(g)
	return b

func _maydonga(n: int) -> int: return 0 if n == 0 else maxi(mini(n, 4), roundi(n / bir))

func _qoshinlar() -> void:
	var d: int = H.soni(param.joy)
	if param.get("kutdi", false): d = int(d * 1.2)
	for k: String in H.TURLAR: safim[k] = int(H.s[k])
	if param.has("ish"): # topshiriqqa ikki tomondan ham bir bo'lak chiqadi
		d = clampi(int(d * 0.15), 8, 90)
		var nb := clampi(int(d * 1.15), 10, maxi(10, H.jami())) / float(maxi(1, H.jami()))
		for k: String in safim: safim[k] = mini(safim[k], ceili(safim[k] * minf(1.0, nb)))
	var sj: int = safim.values().reduce(func(a, b): return a + b)
	dushman_jami = d
	bir = maxf(1.0, maxi(sj, d) / float(KOP))
	d = _maydonga(d)
	if qm: d = maxi(d, mini(dushman_jami, 16)) # holdan toygan kichik garnizon ham devor va binolarga yetsin
	var n := _maydonga(safim.otliq)
	var kn := _maydonga(safim.kamonchi)
	if n >= 40: _boluk(0, n)
	elif n >= 9:
		var y := int(n / 3.0)
		_guruh(0, "otliq", y, "Chap qanot", -34, 58)
		_guruh(0, "otliq", n - 2 * y, "Markaz", 0, 54)
		_guruh(0, "otliq", y, "O'ng qanot", 34, 58)
	elif n >= 4:
		_guruh(0, "otliq", n - int(n / 2.0), "Chap qanot", -14, 56)
		_guruh(0, "otliq", int(n / 2.0), "O'ng qanot", 14, 56)
	elif n > 0: _guruh(0, "otliq", n, "Otliqlar", 0, 56)
	if kn >= 20:
		_guruh(0, "kamonchi", kn - int(kn / 2.0), "Chap kamonchilar", -21, 73)
		_guruh(0, "kamonchi", int(kn / 2.0), "O'ng kamonchilar", 21, 73)
	elif kn > 0: _guruh(0, "kamonchi", kn, "Kamonchilar", 0, 72)
	for x: Array in [["nayzachi", "Nayzachilar", 47.0], ["qalqonchi", "Qalqonchilar", 65.0]]:
		var pn := _maydonga(safim[x[0]])
		if pn: _guruh(0, "otliq", pn, x[1], 0, x[2], -1, true, x[0])
		n += pn
	for q in guruh: q.ruh = minf(100.0, 78.0 + Shaxs.ruh())
	biz_jami = n + kn
	if H.s.ittifoq and H.husayn_tirik() and param.joy != "husayn":
		var h := _guruh(0, "otliq", clampi(int(biz_jami * 0.6), 6, 45), "Husayn", 74, 66, 2)
		h.husayn = true
		h.hol = "betaraf"
	var km := int(d * 0.18)
	var ot := d - km
	var b: Array[Guruh] = []
	if qm: b = _himoyachilar(d)
	elif ot >= 40: b = _boluk(1, ot)
	elif ot >= 12:
		var y := int(ot * 0.28)
		b = [_guruh(1, "otliq", ot - 2 * y, "Dushman markazi", 0, -58), _guruh(1, "otliq", y, "Dushman chap qanoti", 38, -62), _guruh(1, "otliq", y, "Dushman o'ng qanoti", -38, -62)]
	else: b = [_guruh(1, "otliq", ot, "Dushman", 0, -56)]
	if km and not qm:
		var kc := int(km / 2.0) if km >= 20 else 0
		b.append(_guruh(1, "kamonchi", km - kc, "Dushman kamonchilari", -21 if kc else 0, -76))
		if kc: b.append(_guruh(1, "kamonchi", kc, "Dushman o'ng kamonchilari", 21, -76))
	for q in b: q.ruh = 88.0 if joy.aql else 62.0
	for q in guruh:
		q.orqa = 0 if q.ust or q.husayn else int(q.bosh * minf(bir - 1.0, 0.8))
		q.hajm = q.bosh + q.orqa
	var bizniki: Array = guruh.filter(func(g): return g.tomon == 0 and not g.husayn and g.bosh > 1)
	bizniki.sort_custom(func(x, y): return x.hajm > y.hajm)
	var lar: Array = H.sarkarda_lar().filter(func(i): return not H.bandmi(i))
	lar.sort_custom(func(x, y): return H.mahorat(x) > H.mahorat(y))
	for i in mini(lar.size(), bizniki.size()): # eng mohiri eng katta guruhga bosh bo'ladi
		var a: Askar = bizniki[i].a[0]
		a.sarkarda = true
		a.kim = lar[i]
		a.toliq = 150.0 + 14.0 * H.mahorat(a.kim)
		a.jon = a.toliq
		a.olcham = 1.05
	# avvalgi janglarda ko'ringan askarlar oldingi safda turadi
	var oddiy: Array = []
	for g: Guruh in bizniki: for a in g.a: if not a.sarkarda: oddiy.append(a)
	for x: Dictionary in H.s.jasur:
		var mos: Array = oddiy.filter(func(a): return a.g.tur == x.tur and not a.g.xil)
		if mos.is_empty(): continue
		var a: Askar = mos[0]
		oddiy.erase(a)
		a.jas = x
		a.toliq += minf(45.0, float(x.ball) * 0.6)
		a.jon = a.toliq
	var zor: float = minf(3.0, H.zor())
	for q in b: for a in q.a: # katta davlatga qarshi saralangan askar chiqadi
		a.toliq *= 1.0 + 0.25 * (zor - 1.0)
		a.jon = a.toliq
	if H.ziyofatda(): for q in guruh: if q.tomon == 0: q.ruh += 10.0
	var s := b[0].a[0]
	s.sarkarda = true
	s.jon = 260.0
	s.toliq = 260.0
	s.olcham = 1.14
	s.rang = 1.25

func _boluk(tomon: int, n: int) -> Array[Guruh]: # Temur tuzuklaridagi tartib: qo'l, ikki qanot, hirovul va zaxira
	var y := 1 if tomon == 0 else -1
	var r: Array[Guruh] = []
	var qoldi := n
	for x: Array in [["Chap qanot", "Dushman chap qanoti", 0.21, -40, 58], ["O'ng qanot", "Dushman o'ng qanoti", 0.21, 40, 58], ["Hirovul", "Dushman hirovuli", 0.14, 0, 42], ["Zaxira", "Dushman zaxirasi", 0.18, 0, 86], ["Markaz", "Dushman markazi", 1.0, 0, 57]]:
		var k := mini(qoldi, maxi(1, roundi(n * x[2])))
		qoldi -= k
		var g := _guruh(tomon, "otliq", k, x[tomon], x[3] * y, x[4] * y)
		g.zaxira = x[0] == "Zaxira"
		r.push_front(g) # markaz birinchi: sarkarda o'shanda
	return r

func _orin(q: Guruh, i: int, n: int) -> Vector2:
	if q.saf == 1: return Vector2.from_angle(TAU * i / n) * maxf(2.5, n * (1.3 if q.piyoda else 2.4) / TAU)
	if q.saf == 3: # pona: uchida bitta, har qatorda ikkitadan ko'proq
		var qt := int(sqrt(float(i)))
		var qn := ceili(sqrt(float(n)))
		return Vector2(-q.qara.y, q.qara.x) * (i - qt * qt - qt) * (1.6 if q.piyoda else 2.5) - q.qara * (qt - qn * 0.62) * (1.9 if q.piyoda else 3.5)
	var ust := maxi(3, ceili(sqrt(n * 3.2)) if q.saf == 0 else ceili(n / 2.0)) # qalqon devor: ikki qator
	var qat := int(i / float(ust))
	var bu := mini(ust, n - qat * ust)
	var yon := Vector2(-q.qara.y, q.qara.x)
	# saf markazi langarda: aks holda guruh har kadr orqaga surilib ketardi
	return yon * ((i % ust) - (bu - 1) / 2.0) * (1.7 if q.piyoda else 2.7) * (0.75 if q.saf == 2 else 1.0) - q.qara * (qat - (ceili(n / float(ust)) - 1) / 2.0) * (2.0 if q.piyoda else 3.7)

func _bayroq(q: Guruh) -> void:
	q.bayroq = Node3D.new()
	var t := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.035
	c.bottom_radius = 0.05
	c.height = 5.0
	c.radial_segments = 6
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.12, 0.06)
	c.material = m
	t.mesh = c
	t.position.y = 2.5
	q.bayroq.add_child(t)
	var b := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.orientation = PlaneMesh.FACE_Z
	pl.size = Vector2(1.7, 1.0)
	pl.center_offset = Vector3(0.87, 4.4, 0)
	pl.subdivide_width = 8
	b.mesh = pl
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://shader/bayroq.gdshader")
	sm.set_shader_parameter("rang", Jangchilar.RANG[q.rang] * 1.3)
	b.material_override = sm
	q.bayroq.add_child(b)
	add_child(q.bayroq)

# ---------- Reja bosqichi ----------
func _reja_kamera() -> void:
	kam.fov = 56.0
	yer.muhit.fog_enabled = false
	if yer.yomgir: yer.yomgir.hide()
	if yer.qor: yer.qor.hide()
	kam.position = Vector3(0, 138, 90)
	kam.look_at(Vector3(0, 0, 10))

func _reja_ui() -> void:
	var bl := Control.new()
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl.draw.connect(func(): _belgilar(bl))
	ui.add_child(bl)
	get_tree().process_frame.connect(bl.queue_redraw)
	var s := Ui.yozuv(joy.nom if not ish else "%s: %s" % [joy.nom, Topshiriq.NOM[param.ish]], 32, Ui.OLTIN, true)
	s.position = Vector2(28, 14)
	ui.add_child(s)
	var i := Ui.yozuv("Guruhdan barmoq bilan yo'l chizing. Yo'l chizilmagan guruhni sarkardasi boshqaradi. Jangda bergan buyrug'ingiz yangisigacha kuchda qoladi.", 21)
	i.position = Vector2(28, 58)
	i.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.add_child(i)
	i.size = Vector2(440, 60)
	if ish: i.text = Topshiriq.IZOH[param.ish]
	if qm: i.text = "Yo'lni devorga chizsangiz, guruh narvon qo'yadi. Darvozaga chizsangiz, uni buzadi. Devorga bossangiz, manjaniq o'sha yerni uradi."
	var kuch := Ui.yozuv("Siz: %d     Dushman: %d%s" % [safim.values().reduce(func(a, b): return a + b), dushman_jami, "     Oltin: %d" % H.s.oltin if qm else ""] + ("\nHar askar ortida %d kishi" % roundi(bir) if bir >= 1.5 else ""), 24)
	kuch.position = Vector2(28, 148)
	var bz: int = safim.values().reduce(func(a, b): return a + b)
	var yt := H.yutish(bz, dushman_jami, qm != null)
	var mh: String = "Kuchingiz yetadi." if yt > 0.72 else "Teng jang: taktika hal qiladi." if yt > 0.42 else "Juda xavfli."
	if yt <= 0.72: mh += " Avval uzoq qamal qiling." if qm else " Kamonchilarni tepalikka qo'ying, soxta chekinishni sinang." if bz < dushman_jami else " Chapar va handaq yordam beradi."
	kuch.text += "\nG'alaba ehtimoli taxminan %d%%\n%s" % [roundi(yt * 100.0), mh]
	ui.add_child(kuch)
	var q := Ui.qator()
	q.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 20)
	q.grow_horizontal = Control.GROW_DIRECTION_BOTH
	q.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ui.add_child(q)
	if qm:
		for k: String in Qamal.NARX:
			var nom: String = {"manjaniq": "Manjaniq", "narvon": "Narvon", "taran": "Qo'chqor"}[k]
			var b := Ui.tugma("", func(): pass, 170)
			b.text = "%s: 0\n%d oltin" % [nom, Qamal.NARX[k]]
			b.pressed.connect(func():
				jihoz[k] += 1
				if jihoz[k] > Qamal.KOP[k] or jihoz_narxi() > H.s.oltin: jihoz[k] = 0
				b.text = "%s: %d\n%d oltin" % [nom, jihoz[k], Qamal.NARX[k] * maxi(1, jihoz[k])])
			q.add_child(b)
	else:
		for x: Array in [["chapar", "Chapar", 60], ["handaq", "Handaq", 120]]: # yog'och qalqon qatori o'qdan, qoziqli handaq otliqdan himoya qiladi
			var b := Ui.tugma("%s: yo'q\n%d oltin" % [x[1], x[2]], func(): pass, 170)
			b.pressed.connect(func():
				istehkom[x[0]] = 1 - istehkom[x[0]]
				if istehkom_narxi() > H.s.oltin: istehkom[x[0]] = 0
				b.text = "%s: %s\n%d oltin" % [x[1], "bor" if istehkom[x[0]] else "yo'q", x[2]])
			q.add_child(b)
	var j := Ui.tugma("Joylash", func(): pass, 170)
	j.pressed.connect(func():
		joylash = not joylash
		j.text = "Yo'l chizish" if joylash else "Joylash"
		i.text = "Guruhni barmoq bilan ushlab, kerakli joyga suring." if joylash else "Guruhdan barmoq bilan yo'l chizing. Yo'l chizilmagan guruhni sarkardasi boshqaradi. Jangda bergan buyrug'ingiz yangisigacha kuchda qoladi.")
	q.add_child(j)
	q.add_child(Ui.tugma("Tozalash", func():
		for g in guruh:
			g.yol.clear()
			_tasma(g), 170))
	q.add_child(Ui.tugma("Ortga", orqaga, 130))
	var b := Ui.tugma("JANGNI BOSHLASH", boshla, 300)
	b.add_theme_stylebox_override("normal", Ui.quti(Color(0.48, 0.09, 0.06, 0.95)))
	q.add_child(b)

func jihoz_narxi() -> int: return Qamal.NARX.keys().reduce(func(a, k): return a + jihoz[k] * Qamal.NARX[k], 0)

func orqaga() -> void:
	if bosqich == "reja": H.asosiy.och("dunyo")
	elif tepa: tepadan(false)
	elif bosqich == "jang": _chekinish_oynasi()

func _yer_nuqta(e: Vector2) -> Vector2:
	var a := kam.project_ray_origin(e)
	var d := kam.project_ray_normal(e)
	var p := a + d * (-a.y / minf(d.y, -0.01))
	return Vector2(clampf(p.x, -108, 108), clampf(p.z, -100, 100))

func _unhandled_input(e: InputEvent) -> void:
	if tepa: return _tepa_barmoq(e)
	if bosqich != "reja": return
	if e is InputEventScreenTouch and e.index == 0:
		if e.pressed:
			var p := _yer_nuqta(e.position)
			tanlangan = null
			var eng := 16.0
			for g in guruh:
				if g.tomon == 0 and not g.husayn and g.langar.distance_to(p) < eng:
					eng = g.langar.distance_to(p)
					tanlangan = g
			if not tanlangan and qm and absf(p.y - Qamal.ZD) < 12.0: qm.nishon = Qamal.bolak(p.x)
			if tanlangan and not joylash: tanlangan.yol = PackedVector2Array([tanlangan.langar])
		else: tanlangan = null
	elif e is InputEventScreenDrag and e.index == 0 and tanlangan:
		var p := _yer_nuqta(e.position)
		if joylash:
			tanlangan.langar = Vector2(p.x, clampf(p.y, 26, 90))
			tanlangan.yol.clear()
			for i in tanlangan.a.size(): tanlangan.a[i].p = tanlangan.langar + _orin(tanlangan, i, tanlangan.a.size())
			tanlangan.mar = tanlangan.langar
		elif tanlangan.yol[-1].distance_to(p) > 4.0 and tanlangan.yol.size() < 90: tanlangan.yol.append(p)
		_tasma(tanlangan)

func _tasma(g: Guruh) -> void: # yerda yonib turuvchi yo'l va o'q uchi
	if g.tasma: g.tasma.queue_free()
	g.tasma = null
	if g.yol.size() < 2: return
	var m := ImmediateMesh.new()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := g.yol.size()
	for i in n:
		var d := (g.yol[mini(i + 1, n - 1)] - g.yol[maxi(i - 1, 0)]).normalized()
		var y := Vector2(-d.y, d.x) * 1.1
		for q: Vector2 in [g.yol[i] - y, g.yol[i] + y]: m.surface_add_vertex(Vector3(q.x, yer.bal(q.x, q.y) + 0.6, q.y))
	m.surface_end()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var u := g.yol[-1]
	var d := (u - g.yol[maxi(0, n - 3)]).normalized()
	for q: Vector2 in [u + d * 5.0, u + Vector2(d.y, -d.x) * 3.2, u + Vector2(-d.y, d.x) * 3.2]: m.surface_add_vertex(Vector3(q.x, yer.bal(q.x, q.y) + 0.7, q.y))
	m.surface_end()
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.no_depth_test = true
	mt.disable_fog = true
	mt.albedo_color = Color(0.35, 0.72, 1.0, 0.85) if g.tur == "otliq" else Color(1.0, 0.8, 0.35, 0.85)
	g.tasma = MeshInstance3D.new()
	g.tasma.mesh = m
	g.tasma.material_override = mt
	add_child(g.tasma)

func boshla() -> void:
	if qm:
		H.s.oltin -= jihoz_narxi()
		H.saqla()
		qm.jihoz(jihoz.manjaniq, jihoz.narvon, jihoz.taran)
	elif istehkom_narxi():
		H.s.oltin -= istehkom_narxi()
		_istehkom_qur()
	bosqich = "jang"
	joylash = false
	yer.muhit.fog_enabled = true
	if yer.yomgir: yer.yomgir.show()
	yer.fasl_qoy()
	for c in ui.get_children(): c.queue_free()
	for g in guruh:
		if g.tasma: g.tasma.queue_free()
		g.tasma = null
		if g.tomon == 0 and g.yol.size() > 1: g.hol = "yol"
		g.qol = 14.0
		for i in range(1, g.yol.size()): g.qol += g.yol[i].distance_to(g.yol[i - 1]) / 6.0 # chizilgan yo'l tugaguncha buyruqqa amal qiladi, keyin guruh o'zi qaror qiladi
	var m: Guruh
	for g in guruh:
		if g.tomon == 0 and not g.husayn and (not m or g.tirik > m.tirik): m = g
	tp = m.langar + Vector2(0, -7)
	tkr = preload("res://kod/takror.gd").new()
	tkr.j = self
	add_child(tkr)
	hud = Hud.new()
	hud.j = self
	ui.add_child(hud)
	if odat != "" and not qm: hud.xabar({"hujum": "Ayg'oqchi: dushman birdaniga hujum qilishingizni biladi, o'rnida kutadi", "kut": "Ayg'oqchi: dushman himoyada turishingizni biladi, yondan aylanadi", "kamon": "Ayg'oqchi: dushman kamonchilaringizga birinchi hujum qiladi"}[odat], false)
	if qm and Shaxs.darvoza_ochiq(param.joy):
		qm.zarar(Qamal.DAR, 9999.0)
		Shaxs.x().josus.erase(param.joy)
	if ish:
		ish.boshlandi()
		hud.xabar(Topshiriq.NOM[param.ish], true)
	if qm and H.qamal_kuni(param.joy) > 0: _qamal_foydasi()
	if yer.hv.y > 0.4: hud.xabar("Qum bo'roni: uzoq ko'rinmaydi, kamonlar yaqinroqqa yetadi", false)
	O.chal("karnay", 0.9)
	O.fonlar({"yomgir": 0.2 if joy.ob == "yomgir" else 0.0, "dasht": 0.7, "olomon": 0.45})

func _qamal_foydasi() -> void: # oldingi qamal kunlari hamlani yengillashtiradi: har usul o'z yo'li bilan
	var u: Dictionary = H.s.qamal.get("usul", {})
	var l := []
	for i in mini(3, int(u.get("otish", 0))): qm.zarar([Qamal.DAR + 1, Qamal.DAR - 2, Qamal.DAR + 3][i], 999.0)
	if u.get("otish", 0): l.append("devorda yoriq bor")
	for g in guruh:
		if g.tomon != 1: continue
		g.ruh -= minf(36.0, 9.0 * int(u.get("och", 0)))
		for a in g.a: a.jon *= maxf(0.6, 1.0 - 0.1 * int(u.get("suv", 0)))
	if u.get("och", 0): l.append("himoyachilar och, ruhi past")
	if u.get("suv", 0): l.append("suvsizlikdan holdan toygan")
	if l: hud.xabar("Qamal foydasi: " + ", ".join(l), true)

func _belgilar(c: Control) -> void: # rejada guruhlar ustidagi nom va son
	if qm and jihoz.manjaniq: # manjaniq nishoni
		var n: Vector2 = c.get_global_transform_with_canvas().affine_inverse() * kam.unproject_position(Vector3(qm.x_ol(qm.nishon), 4, Qamal.ZD))
		c.draw_arc(n, 20, 0, TAU, 32, Color(1, 0.35, 0.2), 4.0, true)
		c.draw_circle(n, 5, Color(1, 0.35, 0.2))
	var xk := 1.0 - smoothstep(0.18, 0.5, yaq) # yaqinlashganda belgilar o'rniga askarlarning o'zi
	if tepa and xk > 0.0: # har askar: jamoa rangida, qaragan tomoniga cho'zilgan belgi
		var tr := c.get_global_transform_with_canvas().affine_inverse()
		for a in hamma:
			if a.olim >= 0.0: continue
			var e := tr * kam.unproject_position(Vector3(a.p.x, 3, a.p.y))
			var f := Vector2(-sin(a.yon), -cos(a.yon)) * (5.5 if not a.piyoda else 2.5)
			c.draw_line(e - f, e + f, [Color(0.35, 0.65, 1.0), Color(1.0, 0.32, 0.24), Color(0.35, 0.9, 0.45)][a.g.rang] * Color(1, 1, 1, xk), 4.0)
		var t := tr * kam.unproject_position(Vector3(tp.x, 3, tp.y))
		var y := Vector2(-sin(tyon), -cos(tyon))
		c.draw_colored_polygon(PackedVector2Array([t + y * 16, t - y * 9 + y.orthogonal() * 10, t - y * 9 - y.orthogonal() * 10]), Color(Ui.OLTIN, xk))
	for g in guruh:
		if g.tirik == 0: continue
		var o := g.mar if tepa else g.langar
		if kam.is_position_behind(Vector3(o.x, 5, o.y - 4)): continue
		var e: Vector2 = c.get_global_transform_with_canvas().affine_inverse() * kam.unproject_position(Vector3(o.x, 5, o.y - 4))
		var m := "%s: %d" % [g.nom, g.tirik * bir] if g.tomon == 0 else ("Kamonchi %d" if g.tur == "kamonchi" else "%d") % (g.tirik * bir)
		var w := Ui.MATN.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 20
		var r := Rect2(e.x - w / 2, e.y - 34, w, 28)
		if tepa and tanlangan and g == tanlangan.nishon: c.draw_arc(r.get_center(), w * 0.62, 0, TAU, 32, Color(1, 0.35, 0.2), 4.0, true)
		c.draw_rect(r, Color(Jangchilar.RANG[g.rang], 0.4 if g.hol == "qoch" else 0.92))
		c.draw_rect(r, Color.WHITE if g == tanlangan else Ui.OLTIN, false, 2.0)
		c.draw_string(Ui.MATN, r.position + Vector2(10, 21), m, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Ui.QOGOZ)

# ---------- Dushman sarkardasining aqli ----------
func _yol_top(a: Vector2, b: Vector2) -> PackedVector2Array:
	var eng := PackedVector2Array([b])
	var narx: float = a.distance_to(b) * (1.0 + 4.0 * yer.loy_yol(a, b))
	var y := (b - a).orthogonal().normalized()
	for s: float in [-30.0, 30.0, -55.0, 55.0]:
		var o := (a + b) / 2.0 + y * s
		o = o.clamp(Vector2(-100, -95), Vector2(100, 95))
		var q: float = a.distance_to(o) * (1.0 + 4.0 * yer.loy_yol(a, o)) + o.distance_to(b) * (1.0 + 4.0 * yer.loy_yol(o, b))
		if q < narx:
			narx = q
			eng = PackedVector2Array([o, b])
	return eng

func _yubor(g: Guruh, b: Vector2) -> void:
	b = b.clamp(-CHET * 0.95, CHET * 0.95)
	if g.hol == "yol" and g.yol.size() and g.yol[-1].distance_to(b) < 10.0: return # o'sha yoqqa ketyapti
	g.yol = _yol_top(g.mar, b) if (joy.aql or g.tomon == 0) and not qm else qm.yollar(g.mar, b) if qm else PackedVector2Array([b])
	if g.langar.distance_to(g.mar) > 9.0 or g.hol != "yol": g.langar = g.mar
	g.vaqt = 0.0
	g.hol = "yol"

func yorildi(i: int) -> void: # devor yoki darvoza ochildi
	hud.xabar("Darvoza ochildi!" if i == Qamal.DAR else "Devor yorildi!", true)
	var x := Qamal.x_ol(i)
	for a in hamma: # ustidagilar yiqiladi
		if i != Qamal.DAR and a.tom in [2, 3] and absf(a.p.x - x) < Qamal.EN / 2:
			if a.q == 3 or a.tom == 2: a.p.y = Qamal.ZD + (3.0 if a.g.tomon == 0 else -3.0)
			_qula(a)
	for g in guruh:
		if g.hol == "devor": g.hol = "hujum"
		if g.tomon == 1 and not g.ust and not g.bino and g.hol != "qoch" and g.tirik > 0: _yubor(g, Vector2(x, Qamal.ZD - (11.0 if g.piyoda else 20.0)))

func _qula(a: Askar) -> void: # balanddan yerga
	a.tom = Qamal.tomon(a.p)
	a.q = 0
	_yiqit(a, Vector2(randf_range(-1, 1), randf_range(-1, 1)), 0.5)

func _qamal_oyla() -> void:
	var biz := 0
	var ular := 0
	for g in guruh:
		if g.hol == "qoch" or g.hol == "betaraf": continue
		if g.tomon == 0: biz += g.tirik
		elif not g.ust and not g.bino: ular += g.tirik
	if not qm.yol_bor() and joy.aql and vaqt > 25.0 and ular > biz * (1.3 if vaqt < 120.0 else 0.6): # ancha kuchli himoyachi o'zi chiqib uradi
		hud.xabar("Dushman darvozadan chiqib hujum qilyapti!", false)
		qm.darvoza_och(false)
		for g in guruh:
			var y := _yaqin_guruh(g)
			if g.tomon == 1 and not g.ust and not g.bino and g.hol != "qoch" and y: _yubor(g, y.mar)

# Har guruh o'zi o'ylaydi: kimga, qaysi tomondan, hozirmi yoki kutib, yoki kuch yig'ish uchun ortga
func _kuchi(g: Guruh) -> float: return g.tirik * (0.4 + g.ruh / 160.0) * (0.55 if g.tur == "kamonchi" else 1.0) * (0.6 if g.piyoda else 1.0)

func _jangovar(tomon: int) -> Array: return guruh.filter(func(g): return g.tomon == tomon and g.tirik > 0 and not g.hol in ["qoch", "betaraf", "yoq"])

func _aql(tomon: int) -> void:
	if qm:
		if tomon == 1: _qamal_oyla()
		else: _qamal_avto()
		return
	var biz := _jangovar(tomon)
	var ular := _jangovar(1 - tomon)
	if ular.is_empty(): return
	var ong: bool = joy.aql or tomon == 0 # qaroqchi hiyla bilmaydi: botqoqni aylanmaydi, kutmaydi, yondan o'tmaydi
	var bk := 0.0
	var dk := 0.0
	for g: Guruh in biz: bk += _kuchi(g)
	for q: Guruh in ular: dk += _kuchi(q)
	var yuk := {} # raqib -> unga yo'naltirilgan kuch
	biz.sort_custom(func(a, b): return _kuchi(a) > _kuchi(b))
	if tomon == 0 and hujum_v < 0.0 and biz.any(func(g): return g.hol in ["hujum", "yol"] and not g.husayn): hujum_v = vaqt
	if tomon == 1 and ong and not hiyla and dushman_jami >= 60 and vaqt > 12.0: _soxta_chekin(biz)
	for g: Guruh in biz:
		if g.tomon == 0 and not g.husayn and vaqt < g.qol: continue
		if g.amr in ["kut", "chekin", "ergash", "reja"]: continue
		if g.hol == "chekin": continue
		if g.amr == "hujum" and g.buyurt and g.buyurt.tirik > 0 and g.buyurt.hol != "qoch":
			g.nishon = g.buyurt
			if g.hol != "hujum": _yubor(g, g.buyurt.mar)
			continue
		var yaq := _yaqin_guruh(g)
		if not yaq: continue
		var uz := yaq.mar.distance_to(g.mar)
		if g.tur == "kamonchi":
			_kamonchi_oyla(g, yaq, uz, biz, ong)
			continue
		if g.zaxira and g.amr == "": # zaxira qiyin ahvoldagi guruhni kutadi va o'shaning raqibiga uradi
			var zor: Guruh
			for q: Guruh in biz: if q != g and q.tur == "otliq" and q.hol == "hujum" and (q.ruh < 58.0 or q.tirik < q.bosh * 0.65) and (not zor or q.ruh < zor.ruh): zor = q
			if not zor and uz > 40.0 and vaqt < 75.0 and biz.size() > 2: continue
			g.zaxira = false
			if zor and zor.nish:
				g.nishon = zor.nish
				hud.xabar("Zaxira yordamga otildi: %s" % zor.nom if tomon == 0 else "Dushman zaxirasini jangga soldi!", tomon == 0)
				_yubor(g, zor.nish.mar)
				continue
		if g.amr == "" and g.hol == "hujum" and g.charch > 1.0 and g.tirik > g.bosh * 0.3 and biz.any(func(q): return q != g and q.tur == "otliq" and q.hol == "hujum"): # otlar horidi: chekinib, saf tuzib, yana hamla qiladi
			g.panoh = (g.mar + (g.mar - yaq.mar).normalized() * 34.0 + Vector2(0, 8.0 if tomon == 0 else -8.0)).clamp(-CHET * 0.85, CHET * 0.85)
			g.hol = "chekin"
			g.vaqt = 0.0
			if tomon == 0: hud.xabar("%s saf tuzatishga chekindi" % g.nom, true)
			continue
		if g.amr == "" and g.hol == "kut" and g.charch > 0.45 and uz > 24.0: continue
		# atrofdagi kuchlar nisbati
		var yb := 0.0
		var yd := 0.0
		for q: Guruh in biz: if q.mar.distance_to(g.mar) < 38.0: yb += _kuchi(q)
		for q: Guruh in ular: if q.mar.distance_to(g.mar) < 38.0: yd += _kuchi(q)
		if ong and g.amr == "" and g.hol == "hujum" and g.ruh < 46.0 and yb < yd * 0.6 and g.chekindi < 1 and biz.size() > 1 and bk > dk * 0.35: # ezilyapti: do'stlar oldiga chekinib, saf tuzatadi
			var dost: Guruh
			for q: Guruh in biz: if q != g and (not dost or _kuchi(q) > _kuchi(dost)): dost = q
			g.chekindi += 1
			g.panoh = dost.mar + (dost.mar - yaq.mar).normalized() * 14.0
			g.hol = "chekin"
			g.vaqt = 0.0
			continue
		var eng := -1e9
		var tan: Guruh
		for q: Guruh in ular:
			var ball: float = -q.mar.distance_to(g.mar) / 45.0 - (1.5 * yer.loy_yol(g.mar, q.mar) if ong else 0.0)
			ball += 0.8 * minf(1.6, _kuchi(g) / maxf(1.0, _kuchi(q))) + (100.0 - q.ruh) * 0.006
			if q == g.nishon: ball += 0.35 # fikrini bekorga o'zgartirmaydi
			if q.tur == "kamonchi": ball += 1.1 if tomon == 1 and odat == "kamon" else 0.35
			var y: float = yuk.get(q, 0.0) / maxf(1.0, _kuchi(q))
			ball += 0.3 if y > 0.0 and y < 1.1 else (-0.7 if y > 1.6 else 0.0) # yordam kerak bo'lsa qo'shiladi, yetarli bo'lsa boshqasini topadi
			for k: Guruh in biz: if k.tur == "kamonchi" and q.tur == "otliq" and q.mar.distance_to(k.mar) < 32.0: ball += 0.6 # kamonchimizga yopishganini haydaydi
			if ball > eng:
				eng = ball
				tan = q
		var yordam: bool = yuk.get(tan, 0.0) > 0.0
		yuk[tan] = yuk.get(tan, 0.0) + _kuchi(g)
		g.nishon = tan
		if ong and g.amr == "" and (bk < dk * 0.95 or (tomon == 1 and odat == "hujum" and vaqt < 30.0)) and uz > 42.0 and vaqt < 45.0 and g.tirik > g.bosh * 0.9: # kam bo'lsa, o'rnida kutib oladi
			if g.hol != "kut": g.hol = "kut"
			continue
		if g.hol == "hujum" and uz < 26.0: continue # jang ichida
		var m := tan.mar
		if ong and (yordam or (tomon == 1 and odat == "kut")) and m.distance_to(g.mar) > 34.0: # boshqasi oldidan ushlab turibdi: yon tomondan uradi
			var yn := tan.qara.orthogonal()
			m += yn * 24.0 * (1.0 if yn.dot(g.mar - m) > 0.0 else -1.0) - tan.qara * 6.0
		_yubor(g, m)

func _soxta_chekin(biz: Array) -> void: # dasht usuli: markaz qochgandek chekinadi, quvganlarni qanotlar yondan o'raydi
	var otliq := biz.filter(func(g): return g.tur == "otliq" and not g.piyoda and g.ruh > 55.0)
	if otliq.size() < 3: return
	var m: Guruh = otliq[0]
	var r := _yaqin_guruh(m)
	if m.hol != "hujum" or not r or r.mar.distance_to(m.mar) > 16.0 or m.tirik < m.bosh * 0.6: return
	hiyla = true
	if randf() < 0.4: return # har jangda emas: oldindan bilib bo'lmasin
	m.hol = "chekin"
	m.vaqt = 2.0
	m.panoh = m.mar + (m.mar - r.mar).normalized() * 45.0
	for i in [1, 2]:
		var yn := r.qara.orthogonal()
		otliq[i].nishon = r
		_yubor(otliq[i], r.mar + yn * 22.0 * (1.0 if yn.dot(otliq[i].mar - r.mar) > 0.0 else -1.0) - r.qara * 8.0)
	hud.xabar("Ehtiyot bo'ling: markazi soxta chekinyapti, qanotlari o'ramoqchi!", false)

func _kamonchi_oyla(g: Guruh, yaq: Guruh, uz: float, biz: Array, ong: bool) -> void:
	var otish := 34.0 if yer.xira() else 46.0
	if yaq.tur == "otliq" and uz < 24.0 and ong and g.amr == "": # otliq yopishdi: o'z otliqlari ortiga
		for q: Guruh in biz:
			if q.tur == "otliq" and q.mar.distance_to(yaq.mar) > 8.0 and q.mar.distance_to(g.mar) > 12.0:
				g.panoh = q.mar + (q.mar - yaq.mar).normalized() * 20.0
				g.hol = "chekin"
				g.vaqt = 3.0
				return
	if uz < otish: # o'q yetadi: joyidan otadi
		if g.hol != "kut": g.hol = "kut"
		return
	if g.vaqt < 3.0: return
	var m := yaq.mar.move_toward(g.mar, otish * 0.8)
	if ong: # yaqinroqda tepalik bo'lsa, o'sha yerdan uzoqroqqa otadi
		for t: Vector4 in yer.tepalar:
			var c := Vector2(t.x, t.y)
			if c.distance_to(yaq.mar) < otish * 1.1 and c.distance_to(yaq.mar) > 26.0 and c.distance_to(g.mar) < m.distance_to(g.mar) + 25.0: m = c
	_yubor(g, m)

func _qamal_avto() -> void: # avto: manjaniq yo'l ochguncha o'q yetmas joyda kutadi, keyin hujum
	for g: Guruh in _jangovar(0):
		if g.husayn or vaqt < g.qol or g.amr in ["kut", "chekin", "ergash"]: continue
		if bin and g.hol == "yol" and qm.yol_bor() and not (g.nish and _yetadimi(g, g.nish)): continue # bino olishga ketyapti
		if g.tur == "kamonchi":
			if g.mar.y > 6.0: _yubor(g, Vector2(clampf(g.mar.x, -60, 60), 0))
		elif g.hol in ["kut", "yol"] and (qm.yol_bor() or (qm.mashina.is_empty() and not qm.taran) or vaqt > 110.0):
			g.hol = "hujum"
			g.langar = Vector2(g.mar.x if absf(g.mar.x) > 10.0 else 24.0, g.mar.y)
			if not qm.yol_bor(): _devorga(g)

# ---------- Simulyatsiya ----------
func _yaqin_guruh(g: Guruh) -> Guruh:
	var n := g.nishon # tanlangan raqib yaqinroq xavf bo'lmasa ustun
	if n and (n.tirik == 0 or n.hol == "qoch"): g.nishon = null
	var r: Guruh
	var eng := 1e9
	for q in guruh:
		if q.tomon == g.tomon or q.tirik == 0 or q.hol == "qoch" or q.hol == "betaraf": continue
		var d := q.mar.distance_squared_to(g.mar)
		if q.ust and g.tur == "otliq": d += 1e6 # avval yerdagilar
		if d < eng:
			eng = d
			r = q
	if g.nishon and r and (eng > 900.0 or g.nishon.mar.distance_squared_to(g.mar) < 900.0) and (not qm or _yetadimi(g, g.nishon)): return g.nishon
	return r

func _buyruq(hol: String, faqat: Guruh = null, turi := "") -> void: # faqat: bitta guruhga, turi: bir tur askarga, bo'lmasa hammaga
	O.chal("karnay", 0.6, 1.12 if hol == "hujum" else 0.94)
	if hol == "hujum": O.chal("sur", 0.7)
	O.gap("temur", [{"hujum": ["Olg'a! Hujum!", "Olg'a, bahodirlar! G'alaba bizniki!"].pick_random(), "kut": "To'xtang! Turib himoyalaning!", "ergash": "Ortimdan yuring!", "chekin": "Chekinamiz!"}.get(hol, "")])
	if avto and not faqat: avto_qoy(false)
	if not faqat: _tak_tugat()
	for g in guruh:
		if faqat and g != faqat or turi and hud.turi(g.tur) != turi: continue
		if g.tomon == 0 and not g.husayn and g.hol != "qoch" and g.tirik > 0 and not (hol == "hujum" and g.hol == "devor"):
			g.hol = hol
			g.amr = hol
			g.joyi = g.mar
			g.buyurt = null
			if hol == "hujum": _hayqir(g, 3)
			g.qol = vaqt + {"hujum": 12.0, "kut": 60.0, "ergash": 1e6, "chekin": 25.0}[hol]
			g.nishon = null
			g.panoh = Vector2(clampf(g.mar.x, -70, 70), 78)
			if hol == "kut": g.langar = g.mar
			g.yol.clear()
			_tasma(g)
			if hol == "hujum" and qm and not qm.yol_bor():
				g.langar = g.mar
				_devorga(g)
			g.vaqt = 0.0

func _devorga(g: Guruh) -> void: # guruh devorga yetdi: narvon bo'lsa chiqadi, bo'lmasa darvozani buzadi
	g.hol = "hujum"
	if g.tur == "kamonchi": g.hol = "kut"
	elif not qm.yol_bor() and qm.narvon > 0 and absf(g.langar.x) > Qamal.EN / 2:
		var i := Qamal.bolak(g.langar.x)
		if i == Qamal.DAR: i += 1 if g.langar.x > 0 else -1
		g.narvon.clear()
		for k in mini(2, qm.narvon):
			qm.narvon -= 1
			g.narvon.append(qm.narvon_qoy(clampf(Qamal.x_ol(i), -98, 98) + (k * 2 - 1) * randf_range(1.6, 3.2)))
		g.hol = "devor"

func _yetadimi(g: Guruh, q: Guruh) -> bool: return not qm or (not g.ust and not q.ust and (qm.yol_bor() or qm.tomon(g.mar) == qm.tomon(q.mar)))

func _guruhlar(dt: float) -> void:
	if qm:
		ichkarida = 0
		ich_dushman = 0
		var dar := 0
		for a in hamma:
			if a.olim >= 0.0 or a.tom != -1 or a.g.hol == "qoch": continue
			if a.g.tomon == 1: ich_dushman += 1
			else:
				ichkarida += 1
				if a.p.distance_to(Vector2(0, Qamal.ZD - 4.0)) < 6.0: dar += 1
		qm.ichkari(dar, dt)
	for g in guruh:
		if g.hol == "yoq": continue
		var c := Vector2.ZERO
		var n := 0
		for a in g.a:
			if a.olim < 0.0:
				c += a.p
				n += 1
		g.tirik = n
		if n == 0:
			g.hol = "yoq"
			g.bayroq.hide()
			continue
		g.mar = c / n
		g.vaqt += dt
		g.nish = _yaqin_guruh(g)
		if g.orqa and n < g.bosh and g.hol != "qoch" and (kadr + g.bosh) % 24 == 0: _toldir(g)
		var uz: float = g.nish.mar.distance_to(g.mar) if g.nish else 999.0
		g.tartib = clampf(g.tartib + dt * (-0.09 if g.hol == "hujum" else 0.12), 0.0, 1.0)
		g.charch = maxf(0.0, g.charch + dt * (0.05 if g.hol == "hujum" and uz < 18.0 else -0.09))
		# Temur yaqinda bo'lsa ruh ko'tariladi
		if g.tomon == 0 and g.hol != "qoch" and tolim < 0.0 and g.mar.distance_to(tp) < 26.0: g.ruh = minf(100.0, g.ruh + 3.0 * dt)
		if g.tomon == 0 and not g.hol in ["qoch", "betaraf"]: # sarkarda ham ruhni ushlaydi; Temur yiqilsa, butun safni o'zi tutadi
			var sk := _boshliq(g.mar)
			if sk and (sk.g == g or sk.p.distance_to(g.mar) < (26.0 if tolim < 0.0 else 45.0)): g.ruh = maxf(g.ruh, minf(100.0 if tolim < 0.0 else 75.0, g.ruh + (0.6 if tolim < 0.0 else 1.6 + 0.2 * H.mahorat(sk.kim)) * dt))
		if g.ust and ich_dushman == 0: g.ruh -= 0.6 * mini(ichkarida, 5) * dt # shahar olindi: devordagilar qurol tashlaydi
		if g.nish and not _yetadimi(g, g.nish): uz = 999.0
		if g.ruh < 24.0 and g.orqa > g.bosh * 0.15 and not g.qaytdi and (not qm or g.tomon == 1): # orqada kuchi bor: qochib ketmaydi, uzoqqa chekinib yangi saf tuzadi
			g.qaytdi = true
			g.ruh = 48.0
			g.hol = "chekin"
			g.vaqt = -4.0
			g.panoh = Vector2(clampf(g.mar.x, -80, 80), 84.0 if g.tomon == 0 else -84.0)
			hud.xabar("%s orqaga chekinib, yangi saf tuzyapti" % g.nom, g.tomon == 1)
		if g.ruh < 24.0 and g.hol != "qoch" and g.hol != "betaraf":
			g.hol = "qoch"
			if g.tomon == 0 and not g.husayn and not oddiy and tolim < 0.0: O.gap("temur", ["Safda turing! Qochgan nomard!"])
			hud.xabar("%s %s" % [g.nom, "taslim bo'ldi!" if g.ust else "qochyapti!"], g.tomon == 1)
		match g.hol:
			"betaraf": # Husayn: sodiqligi yuqori bo'lsa darrov, past bo'lsa faqat siz yutayotganda keladi
				var bk := 0.0
				var dk := 0.0
				for q in guruh:
					if q.husayn: continue
					if q.tomon == 0: bk += q.tirik / float(maxi(1, biz_jami))
					elif q.hol != "qoch": dk += q.tirik * bir / float(dushman_jami)
				if vaqt > 8.0 and (H.s.husayn >= 60 or (vaqt > 20.0 and bk > dk + 0.08)):
					g.hol = "hujum"
					hud.xabar("Husayn jangga kirdi!", true)
			"kut":
				g.langar = g.langar if g.vaqt > 0.0 else g.mar
				if g.nish: g.qara = g.qara.slerp((g.nish.mar - g.mar).normalized(), 0.06).normalized()
				if g.tur == "otliq" and g.amr != "chekin" and uz < (7.0 if g.xil or g.saf else 24.0): # piyoda va qurilgan saf joyida kutib oladi
					g.hol = "hujum"
					_hayqir(g, 2)
			"yol":
				if g.yol.is_empty(): g.hol = "kut"
				else:
					var m := g.yol[0] - g.langar
					if m.length() < 3.0: g.yol.remove_at(0)
					elif g.langar.distance_to(g.mar) < 9.0: # langar orqada qolganlarni kutadi
						g.qara = m.normalized()
						var yn: Vector2 = g.langar + g.qara * (PIYODA_TEZ if g.piyoda else TEZ[g.tur]) * (0.6 if g.saf else 0.92) * dt * (1.0 - 0.6 * yer.loy(g.mar.x, g.mar.y))
						g.langar = yn if not qm else qm.tosiq(g.langar, yn)
				if qm and not qm.yol_bor() and g.tomon == 0 and g.langar.y > Qamal.ZD and g.langar.y < Qamal.ZD + 17.0 and (g.yol.is_empty() or g.yol[-1].y < Qamal.ZD + 14.0): _devorga(g)
				if g.tur == "otliq" and uz < 22.0:
					g.hol = "hujum"
					_hayqir(g, 2)
			"hujum":
				if not g.nish: g.hol = "kut"
				g.langar = g.mar
				if g.amr == "kut" and not qm and (uz > 30.0 or g.mar.distance_to(g.joyi) > 24.0): # joyidan uzoqqa quvib ketmaydi
					g.hol = "kut"
					g.langar = g.joyi
					g.vaqt = 0.01
				if uz < 30.0 and randf() < dt * 0.35: _hayqir(g, 1)
				if g.tur == "kamonchi" and g.nish: g.langar = g.mar.move_toward(g.nish.mar, clampf(g.mar.distance_to(g.nish.mar) - 40.0, 0.0, 4.0))
			"reja": # taktika: langar rejadagi joyga hamma bilan baravar yuradi (_taktika_yur)
				if g.nish and uz < 60.0: g.qara = g.qara.slerp((g.nish.mar - g.mar).normalized(), 0.04).normalized()
				if g.tur == "otliq" and uz < (9.0 if tak_r.get("joy", {}).get(g, g.mar).distance_to(g.mar) > 14.0 else 17.0) and not (tak == "soxta" and tak_q == 2 and g.vaqt < 7.0): # yov ustiga bostirib keldi: shu guruh jangga kiradi, reja davom etadi
					g.hol = "hujum"
					_hayqir(g, 2)
			"devor": g.langar = g.mar
			"chekin":
				g.langar = g.langar.move_toward(g.panoh, 9.5 * dt) if g.langar.distance_to(g.mar) < 14.0 else g.mar
				if g.panoh.distance_to(g.mar) > 6.0: g.qara = (g.panoh - g.mar).normalized()
				if g.vaqt > 9.0 or g.panoh.distance_to(g.mar) < 6.0:
					g.hol = "kut"
					g.langar = g.mar
					g.ruh = minf(100.0, g.ruh + 6.0) # nafas rostladi
					if g.nish: g.qara = (g.nish.mar - g.mar).normalized()
			"qoch": # quvilmasa, Temur yoki sarkarda yonida bir marta qayta saf tuzadi
				var sar: Vector2 = tp if g.tomon == 0 and tolim < 0.0 else Vector2.INF
				if g.tomon == 1: sar = _sarkarda_joy()
				elif _boshliq(g.mar) and _boshliq(g.mar).p.distance_to(g.mar) < sar.distance_to(g.mar): sar = _boshliq(g.mar).p
				if not g.qaytdi and not g.ust and sar.distance_to(g.mar) < 30.0: g.ruh += 5.0 * dt
				if g.ruh > 44.0 and uz > 26.0 and bosqich == "jang":
					g.qaytdi = true
					g.hol = "kut"
					g.langar = g.mar
					g.ruh = 52.0
					hud.xabar("%s yana safga turdi!" % g.nom, g.tomon == 0)
			"ergash":
				var f := Vector2(-sin(tyon), -cos(tyon))
				g.qara = f
				var tr := guruh.find(g)
				g.langar = tp - f * (9.0 + 8.0 * int(tr / 2.0)) + f.orthogonal() * (11.0 if tr % 2 else -11.0)
				if tolim >= 0.0: g.hol = "hujum"

func _toldir(g: Guruh) -> void: # orqa safdan yangi askar keladi; uzoqda yotgan halok bo'lganning o'rniga chiziladi
	for a in g.a:
		if a.olim < 1.0 or a.sarkarda or a.jas or (not a.ketdi and a.p.distance_to(tp) < 28.0): continue
		var y := 1.0 if g.tomon == 0 else -1.0
		a.p = Vector2(clampf(g.mar.x + randf_range(-9, 9), -100, 100), y * (CHET.y - 1.0))
		a.v = Vector2(0, -y * 5.0)
		a.d = a.v
		a.yon = atan2(-a.v.x, -a.v.y)
		a.olim = -1.0
		a.ketdi = false
		a.havo = false
		a.jon = a.toliq
		a.h = 0.0
		a.vh = 0.0
		a.yiq = 0.0
		a.tash = 0.0
		if lt.bor(a.lat, a): lt.jism[a.lat] = null
		a.lat = -1
		a.turt = Vector2.ZERO
		a.zarba = 0.0
		a.q = 0
		a.tom = qm.tomon(a.p) if qm else 1
		if a.piyoda != g.piyoda:
			a.piyoda = g.piyoda
			_kal(a)
		g.orqa -= 1
		return

func _boshliq(p := Vector2.ZERO) -> Askar: # shu joyga eng yaqin tirik sarkardamiz
	var r: Askar
	for g in guruh:
		var a := g.a[0]
		if a.kim >= 0 and a.olim < 0.0 and g.hol != "qoch" and (not r or a.p.distance_squared_to(p) < r.p.distance_squared_to(p)): r = a
	return r

func _sarkarda_joy() -> Vector2:
	for g in guruh:
		if g.tomon == 1 and g.hol != "qoch" and g.a[0].sarkarda and g.a[0].olim < 0.0: return g.a[0].p
	return Vector2.INF

func _panjara() -> void:
	panjara.clear()
	pan[0].clear()
	pan[1].clear()
	for a in hamma:
		if a.olim >= 0.0: continue
		var k := Vector2i(floori(a.p.x / KATAK), floori(a.p.y / KATAK))
		if panjara.has(k): panjara[k].append(a)
		else: panjara[k] = [a]
		var o: Dictionary = pan[a.g.tomon]
		if o.has(k): o[k].append(a)
		else: o[k] = [a]

func _kor(a: Askar, tom: int, p: Vector2) -> bool: # bir-biriga yeta oladimi: orada devor yo'qmi
	return a.tom == tom or (a.tom + tom == 0 and qm and qm.teshik(p, 4.5))

func _oyla(a: Askar, i: int, dt: float) -> void:
	var g := a.g
	var tez: float = (PIYODA_TEZ if a.piyoda else TEZ[g.tur]) * (1.0 - 0.62 * yer.loy(a.p.x, a.p.y)) * (0.93 if yer.namlik > 0.5 else 1.0) * ((0.75 if a.piyoda else 0.3) if _handaqda(a.p) else 1.0)
	var ist := Vector2.ZERO
	var turt := Vector2.ZERO
	var su := Vector2.ZERO
	a.nish = null
	var eng := 200.0
	var kx := floori(a.p.x / KATAK)
	var ky := floori(a.p.y / KATAK)
	var tom := a.tom
	var ap := a.p
	var otda := not a.piyoda
	var ular: Dictionary = pan[1 - g.tomon]
	for x in range(kx - 1, kx + 2):
		for y in range(ky - 1, ky + 2):
			var l = ular.get(Vector2i(x, y))
			if l == null: continue
			for b: Askar in l:
				var f := ap - b.p
				var d := f.length_squared()
				if d > 200.0 or (b.tom != tom and not _kor(b, tom, ap)): continue
				if d < 5.8: su += _joy_ber(a, b, f)
				if d < 5.5 and (otda or not b.piyoda or d < 1.7): turt += f / (d + 0.15) * 2.4
				if b.g.hol == "betaraf": continue
				if d < 5.0 and otda: _toqnash(a, b)
				if d < eng:
					eng = d
					a.nish = b
	var biz: Dictionary = pan[g.tomon] # safdoshlardan faqat yonidagilar: itarishish uchun
	for x in range(floori((ap.x - 2.4) / KATAK), floori((ap.x + 2.4) / KATAK) + 1):
		for y in range(floori((ap.y - 2.4) / KATAK), floori((ap.y + 2.4) / KATAK) + 1):
			var l = biz.get(Vector2i(x, y))
			if l == null: continue
			for b: Askar in l:
				var f := ap - b.p
				var d := f.length_squared()
				if d > 5.8 or b == a or not (b.tom == tom or _kor(b, tom, ap)): continue
				su += _joy_ber(a, b, f)
				if d < 5.5 and (otda or not b.piyoda or d < 1.7): turt += f / (d + 0.15) * 2.4
	a.su = (su * 5.0).limit_length(3.2)
	if a.tom == 2 or a.tom == 3 or (g.hol == "devor" and a.tom == 1): return _devorchi(a, i, tez, eng, turt, dt)
	if g.hol == "qoch":
		ist = _yolga(a, Vector2(a.p.x * 1.2, 160.0 if g.tomon == 0 else -160.0)).normalized() * tez * 1.05
	elif g.hol == "betaraf": pass
	elif g.tur == "kamonchi" and g.hol != "chekin" and a.nish and eng < 60.0 and g.hol != "ergash":
		ist = (a.p - a.nish.p).normalized() * tez * 0.75 # kamonchi yaqin jangdan qochadi
	elif g.hol in ["hujum", "devor"] and g.tur == "otliq":
		if g.tomon == 1 and tolim < 0.0 and tp.distance_squared_to(a.p) < minf(eng, 90.0) and _kor(a, _ttom(), tp):
			var f := tp - a.p
			if f.length() > 2.3: ist = f.normalized() * tez
		elif a.nish:
			var f := a.nish.p - a.p
			if f.length() > (1.4 if a.piyoda and a.nish.piyoda else 2.1): ist = f.normalized() * tez
		elif qm and not qm.yol_bor() and a.tom == -1 and g.tomon == 0: # narvondan tushganlar darvozani ochadi
			var f := Vector2((i % 5 - 2) * 1.3, Qamal.ZD - 3.4 - i % 3) - a.p
			ist = f.normalized() * minf(tez, f.length() * 2.0)
		elif g.nish:
			if qm and g.tomon == 0 and not qm.yol_bor() and qm.tomon(g.nish.mar) != a.tom: # darvozaga
				var nv := i * 3 + guruh.find(g) % 3 # guruhlar bir joyni talashmasin
				var f := Vector2((nv % 7 - 3) * 1.3, Qamal.ZD + Qamal.T + 0.6 + int(nv / 7.0) * 2.8) - a.p
				ist = f.normalized() * minf(tez, f.length() * 1.6)
			elif g.nish.ust: # faqat devordagilar qoldi: shaharni egallash
				var f := _yolga(a, Vector2(clampf(a.p.x * 0.3 + i % 9 * 2.0 - 8.0, -30, 30), Qamal.ZD - 12.0 - i % 5 * 2.0))
				ist = f.normalized() * minf(tez, f.length())
			else: ist = _yolga(a, g.nish.mar).normalized() * tez
	else:
		var m := _yolga(a, g.langar + _orin(g, i, g.a.size()))
		if m.length() > 0.8: ist = m.normalized() * minf(tez * (1.25 if m.length() > 6.0 else 1.0), m.length() * 1.6)
	a.d = ist + turt

func _yolga(a: Askar, m: Vector2) -> Vector2: return (qm.yol(a.p, m) if qm else m) - a.p

func _devorchi(a: Askar, i: int, tez: float, eng: float, turt: Vector2, dt: float) -> void: # narvon, devor usti va zina
	var g := a.g
	var ist := Vector2.ZERO
	if a.tom == 1: # narvon tomon, yaqinida otdan tushadi
		if a.nish and eng < 30.0: ist = (a.nish.p - a.p).normalized() * tez if eng > 2.0 else Vector2.ZERO
		elif g.narvon.size():
			var n: Array = qm.narvonlar[g.narvon[i % g.narvon.size()]]
			var oldi := Vector2(n[0], Qamal.ZD + 4.6)
			var f := oldi - a.p
			if not a.piyoda and f.length() < 15.0: _otdan_tush(a)
			if f.length() < 1.7:
				if n[1] <= 0.0 and not a.havo and a.yiq <= 0.0:
					n[1] = 1.25
					a.q = 2
					a.tom = 3
					a.p.x = n[0]
			else: ist = f.normalized() * minf(tez, f.length() * 2.0)
		a.d = ist + turt * 0.5
		return
	if a.tom == 3: # tepadagi himoyachi narvondan itarib yuborishi mumkin
		a.d = Vector2.ZERO
		if a.h > 4.0:
			for x in range(-1, 2):
				for b: Askar in panjara.get(Vector2i(floori(a.p.x / KATAK) + x, floori(Qamal.ZD / KATAK)), []):
					if b.tom == 2 and b.g.tomon != g.tomon and b.g.hol != "qoch" and absf(b.p.x - a.p.x) < 2.4 and randf() < dt * 0.22:
						b.zarba = 0.01
						return _yiqit(a, Vector2(0, 3.0), 1.0)
		return
	if a.q == 4: # zinadan pastga
		a.d = Vector2(signf(a.p.x) * 3.2, (Qamal.ZD - 3.1 - a.p.y) * 3.0)
		return
	var uy := a.orin.y if g.ust else Qamal.ZD + 0.2
	var tx := a.p.x
	if g.hol == "qoch" and g.ust: pass
	elif a.nish and eng < (2.6 if g.tur == "kamonchi" else 190.0): tx = a.nish.p.x - signf(a.nish.p.x - a.p.x) * 1.3
	elif g.ust: tx = a.orin.x
	else: # devor bo'ylab zinaga; yo'lda uzilgan joy bo'lsa, o'sha yerdan sakraydi
		tx = signf(a.p.x) * 9.6
		if absf(a.p.x) < 10.4:
			a.q = 4
			a.d = Vector2.ZERO
			return
		if not qm.ustida(a.p.x - signf(a.p.x) * 1.0):
			a.p.y = Qamal.ZD - 3.0
			return _qula(a)
	a.d = Vector2(clampf((tx - a.p.x) * 2.5, -tez * 0.8, tez * 0.8), (uy - a.p.y) * 3.0) + Vector2(turt.x * 0.6, 0)

# ---------- To'qnashuv va yiqilish ----------
func _toqnash(a: Askar, b: Askar) -> void: # a otda: tezligi va og'irligi bilan uriladi
	var nv := a.v - b.v
	var yaq := nv.dot((b.p - a.p).normalized())
	if yaq < 4.5 or b.yiq > 0.0: return
	if b.g.xil == "nayzachi" and b.g.hol != "qoch" and Vector2(-sin(b.yon), -cos(b.yon)).dot((a.p - b.p).normalized()) > 0.3: # nayza ustiga chopgan ot o'zi yiqiladi
		b.zarba = 0.01
		_zarar(a, yaq * 4.0, b.p, b)
		a.v *= -0.2
		if a.olim < 0.0 and yaq > 6.0 and not a.sarkarda and randf() < 0.5: _yiqit(a, a.v, 2.4)
	elif b.piyoda:
		_yiqit(b, a.v * 0.75, 1.0 + yaq * 0.22)
		_zarar(b, yaq * 1.0, a.p, a)
		a.v *= 0.78
	else: # ikki ot: tezliklar tenglashadi, kuchli zarbada chavandoz otdan uchadi
		var o := (a.v + b.v) / 2.0
		a.v = a.v.lerp(o, 0.7)
		b.v = b.v.lerp(o, 0.7)
		if yaq > 11.0 and randf() < 0.18 and not b.sarkarda: _yiqit(b, nv * 0.35, 2.4)
		_zarar(b, yaq * 0.25, a.p, a)
	_ov("tan", b, 0.7)
	if randf() < 0.25: _ov("kishna", b, 0.6, 1.0, 0.8)

func _otdan_tush(a: Askar) -> void: # ot egasiz qoladi va chetga qochadi
	if a.piyoda: return
	if ozod.size() < 40: ozod.append([a.p, a.v, a.faza, a.kal, a.yon, 14.0, a.rang])
	a.piyoda = true
	_kal(a)

func _yiqit(a: Askar, v: Vector2, vh: float) -> void:
	if not a.piyoda:
		a.h += 0.7
		_otdan_tush(a)
	a.v = v
	a.vh = vh
	a.havo = true
	a.yiq = 1.7
	if a.tom == 3 or (a.tom == 2 and a.q == 4):
		a.tom = 1 if a.tom == 3 else -1
		a.q = 0

func portla(p: Vector2, r: float, h: float) -> void: # tosh tushgan joydagilar uchadi
	for a in hamma:
		if a.olim >= 0.0 or absf(a.p.x - p.x) > r or absf(a.p.y - p.y) > r or absf(a.h - h) > 3.0: continue
		var f := (a.p - p).normalized()
		_yiqit(a, f * randf_range(2.0, 5.0), randf_range(2.0, 5.0))
		_zarar(a, randf_range(35.0, 80.0), p)
	if tolim < 0.0 and h < 3.0 and tp.distance_to(p) < r: _temur_zarar(22.0, p)

func _fizika(a: Askar, dt: float) -> void:
	if a.havo:
		a.vh -= 9.8 * dt
		a.h += a.vh * dt
		if a.tom == 2 and not qm.ustida(a.p.x): a.tom = Qamal.tomon(a.p)
		if a.tom == 2 and absf(a.p.y - Qamal.ZD) > 1.9: a.tom = Qamal.tomon(a.p) # devordan uchib ketdi
		var pol := Qamal.HD if a.tom == 2 else 0.0
		if a.h <= pol:
			a.h = pol
			var u := -a.vh
			if u > 6.0 and a.olim < 0.0: _zarar(a, (u - 6.0) * 11.0, a.p)
			a.v *= 0.55
			if u > 2.5: a.vh = u * 0.28
			else: a.havo = false
	elif a.tom == 3: # narvonda ko'tarilish
		a.h = minf(Qamal.HD, a.h + 1.9 * dt)
		a.p.y = Qamal.ZD + lerpf(4.3, 1.5, a.h / Qamal.HD)
		if a.h >= Qamal.HD:
			a.q = 3
			a.tom = 2
			a.p.y = Qamal.ZD + 0.6
			if a.g.tomon == 0 and not a.g.has_meta("chiqdi"):
				a.g.set_meta("chiqdi", true)
				hud.xabar("Askarlarimiz devorga chiqdi!", true)
	elif a.q == 4 and a.olim < 0.0:
		a.h = Qamal.HD * clampf((19.5 - absf(a.p.x)) / 10.0, 0.0, 1.0)
		if a.h <= 0.05:
			a.h = 0.0
			a.q = 0
			a.tom = -1
	if a.yiq > 0.0 and not a.havo: a.yiq -= dt

func _qurol_tushdi(a: Askar) -> void: # yaqinda o'lsa, quroli qo'lidan otilib, yerda qoladi
	if a.p.distance_to(tp) > 60.0: return
	a.tash = 2.0
	var b := Basis(Vector3.UP, a.yon)
	var o := Vector3(a.p.x, yer.bal(a.p.x, a.p.y) + a.h + (0.0 if a.piyoda else 0.72), a.p.y)
	if a.kal == "echki0": return # ovdagi kiyikda qurol yo'q
	jsm.tashla("qilich" if a.kal.begins_with("sarkarda") else jch.kim(a.kal, a.rang), Transform3D(b, o + b * Vector3(0.35, 1.5, -0.4)), Vector3(a.v.x, 1.5, a.v.y) + Vector3(randf_range(-2, 2), randf() * 2.0, randf_range(-2, 2)), Vector3(randf_range(-7, 7), randf_range(-3, 3), randf_range(-7, 7)))

func _ov(n: String, a: Askar, kuch: float, baland := 1.0, zich := 0.05) -> void: # jangchining turgan joyidan eshitiladi
	if a.p.distance_squared_to(tp) < 8100.0: O.joyda(n, Vector3(a.p.x, 1.2 + a.h, a.p.y), kuch, baland, zich)

func _hayqir(g: Guruh, n: int) -> void: # hamlaga o'tgan guruh baqiradi
	for a: Askar in g.a:
		if n > 0 and a.olim < 0.0 and randf() < 0.5:
			n -= 1
			_ov("nara", a, 0.95 if g.tomon == 0 else 0.75, randf_range(0.86, 1.08), 0.0)

func _hissa(a: Askar, ball: float, m := "") -> void: # jasorat hisobga olinadi: faqat o'z oddiy askarlarimiz
	if not a or a.g.tomon != 0 or a.g.husayn or a.kim >= 0 or a.olim >= 0.0: return
	a.hissa += ball
	if m == "" or m in a.ish: return
	a.ish.append(m)
	if a.jas: hud.xabar("%s %s: %s" % [H.unvon(a.jas), a.jas.ism, m], true)

func _zarar(a: Askar, z: float, dan: Vector2, urgan: Askar = null) -> void:
	if a.olim >= 0.0: return
	# orqadan yoki yondan zarba kuchliroq; jips saf kam zarar oladi
	var old := Vector2(-sin(a.yon), -cos(a.yon))
	var oldi := old.dot((dan - a.p).normalized())
	if oldi < -0.2 and a.g.saf != 1: z *= 1.6 # halqada orqa yo'q
	if oldi > 0.2: z *= (0.6 if a.g.xil == "qalqonchi" else 1.0) * (0.7 if a.g.saf == 2 and a.g.hol != "qoch" else 1.0)
	z *= 1.25 - 0.45 * a.g.tartib
	a.jon -= z
	a.lat_it = (a.p - dan).normalized() * clampf(z * 0.035, 1.2, 4.0)
	if a.jon > 0.0:
		a.turt = (a.turt + a.lat_it * 0.09).limit_length(0.3)
		return
	a.olim = 0.0
	a.lat = -2
	a.lat_ot = not a.piyoda
	if not urgan and dan == tp and a.g.tomon == 1: men_yiq += 1
	if urgan:
		urgan.yiqitgan += 1
		_hissa(urgan, 1.0)
		if a.sarkarda and a.g.tomon == 1: _hissa(urgan, 14.0, "dushman sarkardasini yiqitdi")
		if urgan.jon < urgan.toliq * 0.35: _hissa(urgan, 1.5, "og'ir yarador holda ham safni tashlamadi")
		if tolim >= 0.0: _hissa(urgan, 1.0, "Temur yiqilganda ham jangni davom ettirdi")
		if urgan.yiqitgan == 5: _hissa(urgan, 3.0, "bir jangda besh dushmanni yiqitdi")
	_qurol_tushdi(a)
	var it := (a.p - dan).normalized()
	if a.piyoda: _yiqit(a, a.v + it * 2.2, maxf(a.vh, 1.4))
	elif randf() < 0.6: _yiqit(a, a.v * 0.7 + it * 2.5, 2.6) # chavandoz otdan uchib tushadi, ot qochadi
	a.g.ruh -= 50.0 / a.g.hajm
	_ov("tan", a, 0.7)
	if randf() < 0.6: _ov("dod", a, 0.75, randf_range(0.9, 1.1), 0.25)
	if not a.piyoda and randf() < 0.3: _ov("kishna", a, 0.7, 0.95, 0.8)
	if a.kim >= 0: # o'lmaydi: yaralanib safdan chiqadi, keyingi jangda yana bor
		var qoldi := _boshliq(a.p)
		hud.xabar("%s yaralanib safdan chiqdi%s" % [H.sarkarda_nomi(a.kim), "" if qoldi or tolim < 0.0 else "! Qo'shin boshsiz qoldi"], false)
		for g in guruh: if g.tomon == 0: g.ruh -= 6.0 if qoldi or tolim < 0.0 else 26.0
	elif a.sarkarda:
		hud.xabar("Dushman sarkardasi yiqildi!", true)
		for g in guruh:
			if g.tomon == 1: g.ruh -= 18.0

func _lat_pol(x: float, y: float, z: float) -> float: # yiqilgan gavda yotadigan sirt: yer, uyum yoki devor usti
	var b: float = yer.bal(x, z)
	if not qm: return b - 0.12 * yer.loy(x, z)
	return b + (Qamal.HD if y > b + Qamal.HD - 1.0 and absf(z - Qamal.ZD) < 1.9 and qm.ustida(x) else qm.tepa(Vector2(x, z)))

func _lat_tosiq(e: Vector2, p: Vector2, y: float) -> Vector2:
	if qm and y < yer.bal(p.x, p.y) + Qamal.HD - 1.0: p = qm.tosiq(e, p)
	return yer.tos.itar(p, 0.35)

func _lat_boshla(a: Askar, y: float, kp: Vector3) -> int: # o'lgan ondagi turishidan davom etadi
	if not a.piyoda or jch.kal[a.kal][0].is_empty(): return -1 # oti bilan birga yiqiladi; ovdagi kiyikning suyagi boshqacha
	var tz := a.v.length()
	var am := ["", 0.0, 0.0]
	if a.yiq > 0.0 and a.yiq < 1.65: am = ["yiqil", minf(1.0, (1.7 - a.yiq) * 4.0), 1.0]
	elif a.zarba > 0.0 and not a.lat_ot: am = ["zarba1" if a.usl != 1 else "zarba2", a.zarba, smoothstep(0.0, 0.12, a.zarba) * smoothstep(1.0, 0.85, a.zarba)]
	return lt.boshla(a, jch.kim(a.kal, a.rang), Vector3(a.p.x, y - (a.h if a.lat_ot else 0.0), a.p.y), a.yon, a.olcham, a.lat_ot, minf(1.4, tz / 7.5) if a.lat_ot else minf(1.0, tz / 4.4), a.faza, am, Vector3(a.v.x, a.vh, a.v.y), Vector3(a.lat_it.x, 0.3, a.lat_it.y), kp)

func _askarlar(dt: float) -> void:
	var tir := tolim < 0.0
	var kp := Vector2(kam.position.x, kam.position.z)
	var kf := -Vector2(kam.basis.z.x, kam.basis.z.z).normalized()
	var yuqori := tepa or bosqich == "reja"
	var yur := bosqich != "reja" and dt > 0.0
	jch.boshla(kam)
	if yur: lt.yur(dt)
	hrk.clear()
	var surar := {} # yerda yotgan jismlarni oyog'i bilan suradiganlar
	for g in guruh:
		var n := g.a.size()
		for i in n:
			var a := g.a[i]
			if a.ketdi: continue
			if a.olim >= 0.0:
				a.olim = minf(1.0, a.olim + dt * 1.6)
				if not a.havo: a.v = a.v.move_toward(Vector2.ZERO, 14.0 * dt)
			elif yur:
				if a.yiq > 0.0:
					if not a.havo: a.v = a.v.move_toward(Vector2.ZERO, 9.0 * dt)
				else:
					if (i + kadr) % oy == 0: _oyla(a, i, dt * oy)
					a.v = a.v.move_toward(a.d, 13.0 * dt)
					a.kut -= dt
					_urush(a, dt)
			if a.havo or a.yiq > 0.0 or a.tom >= 2: _fizika(a, dt)
			if a.olim < 0.0 and g.hol == "qoch" and not a.havo and (absf(a.p.x) >= CHET.x or absf(a.p.y) >= CHET.y) and not (qm and a.p.y < -59.0): # qochgan askar maydon chetida jangni tark etadi
				a.ketdi = true
				a.olim = 1.0
				g.ketgan += 1
				_sochil(a.p, true)
				continue
			hrk.append(a)
			var f := a.p - kp
			var uz := f.length()
			if not yuqori and (uz < 3.6 or (uz > 9.0 and f.dot(kf) < 0.0)): continue # kamera orqasida yoki uni to'sib turibdi
			if uz < 32.0: # yer va jismlarga ta'siri: o'tgan kadrdagi joyi bo'yicha
				var tz := a.v.length()
				var y: float = yer.bal(a.p.x, a.p.y) + a.h + (qm.tepa(a.p) if qm and a.tom < 2 else 0.0)
				if a.h < 0.1:
					if uz < 16.0 and tz > 0.5 and a.olim < 0.0 and a.yiq <= 0.0 and surar.size() < 13: surar[a] = [Vector3(a.p.x, y, a.p.y), a.yon, a.piyoda]
					if uz < 28.0 and tz > 1.0 and not tepa: yer.iz_bos(a.p, a.v)
				if a.lat == -2 and not (uz > 40.0 and a.tom != 3): a.lat = _lat_boshla(a, y, kam.position) if not yuqori else -1
			elif a.lat == -2: a.lat = -1
		g.bayroq.position = Vector3(g.mar.x if not g.ust else g.langar.x, yer.bal(g.mar.x, g.mar.y) + (Qamal.HD if g.ust else 0.0), g.mar.y)
	_otlar(dt, kp)
	if qm:
		for m: Array in qm.mashina: # manjaniqchilar
			for k in 3:
				var q := Vector2(m[0].position.x + [-2.6, 2.5, 1.1][k], m[0].position.z + [1.5, 2.6, 5.6][k])
				jch.chiz("piyoda0", Jangchilar.daraja(q.distance_to(kp)), q.x, yer.bal(q.x, q.y), q.y, [-0.3, 0.4, 0.1][k], 1.0, 0.0, 0.0, 0.8 + k * 0.13, vaqt * 0.3, 0.25 if m[3] else 0.0, 0.0, 0.0)
	var ty: float = yer.bal(tp.x, tp.y) + tdevh + (qm.tepa(tp) if qm and not tdev else 0.0)
	if tolim < 0.0: surar[self] = [Vector3(tp.x, ty, tp.y), tyon, tpiy]
	jsm.sur(surar)
	var tqx: float = (yer.bal(tp.x + 1.0, tp.y) - ty) * (1.0 - sakr)
	var tqz: float = (yer.bal(tp.x, tp.y + 1.0) - ty) * (1.0 - sakr)
	ty += th - 0.12 * yer.loy(tp.x, tp.y)
	if tolim < 0.0: jch.yot = Vector2(ogish, gavda)
	if sakr > 0.0:
		jch.ot_amal = ["sakra", clampf(0.5 - thv / 11.0, 0.0, 1.0), sakr]
		jch.odam_amal = ["otsakra", jch.ot_amal[1], sakr]
	elif toxt > 0.0 and tolim < 0.0:
		jch.ot_amal = ["toxta", fposmod(tfaza, 1.0), toxt]
		if tzarba <= 0.0: jch.odam_amal = ["ottoxta", fposmod(tfaza, 1.0), toxt]
	if tolim < 0.0: jch.boyin = boyin
	if qalqon and tzarba <= 0.0: jch.odam_amal = ["qalqon", 0.5, 1.0]
	if tpiy:
		if tchap > 0.0: jch.odam_amal = ["sakra", 0.5, 1.0]
		elif tmin_y: jch.odam_amal = ["min", tmin, 1.0]
		var oy2: float = yer.bal(ot[0].x, ot[0].y)
		if not tmin_y:
			jch.yot = Vector2.ZERO
			jch.chiz(tkalp, Jangchilar.temur_d(kam.position.distance_to(Vector3(tp.x, kam.position.y, tp.y))), tp.x, ty, tp.y, tyon, 1.03, 0.0, 0.0, 1.0, tfaza, minf(1.3, tv.length() / 4.4), tzarba + tusl if tzarba > 0.0 else 0.0, maxf(0.0, tolim))
		jch.chiz(tkal, Jangchilar.temur_d(kam.position.distance_to(Vector3(tp.x, kam.position.y, tp.y))), ot[0].x, oy2, ot[0].y, ot[1], 1.03, yer.bal(ot[0].x + 1.0, ot[0].y) - oy2, yer.bal(ot[0].x, ot[0].y + 1.0) - oy2, 1.0, ot[2], minf(1.4, ot[3] / 7.5), 0.0, 0.0 if tmin_y else -1.0)
	else: jch.chiz(tkal, Jangchilar.temur_d(kam.position.distance_to(Vector3(tp.x, kam.position.y, tp.y))), tp.x, ty, tp.y, tyon, 1.03, tqx, tqz, 1.0, tfaza, minf(1.4, maxf(tv.length(), absf(burt) * 0.7) / 7.5), tzarba + tusl if tzarba > 0.0 else 0.0, maxf(0.0, tolim))
	if qm:
		qm.xalq_yur(dt, kadr)
		qm.xalq_chiz(jch, kam.position)
		qm.taran_chiz(jch, kam.position)
	if yarador: jch.chiz("piyoda0", 0, tp.x + sin(tyon) * 0.75, ty + (0.15 if tpiy else 1.0), tp.y + cos(tyon) * 0.75, tyon + PI / 2.0, 1.0, 0.0, 0.0, yarador.rang, 0.0, 0.0, 0.0, 1.0)
	_qoshimcha()
	_orqaga(dt, kf, yuqori)
	jch.tugat()

# Har askarning yurishi va chizishga tayyorlanishi faqat o'ziga tegishli hisob: kadr chizilayotgan paytda orqa ipda bajariladi, kelasi kadr boshida tayyor turadi.
# Yurishi kechikmaydi, faqat rasmi bir kadr keyin chiqadi. Bir nechta ipga bo'lish foyda bermadi: GDScript umumiy massivlarni navbat bilan o'qiydi
var hrk: Array[Askar] = [] # shu kadrda yuradigan va chiziladiganlar
var orqa_ish := -1
var orqa_kut := false # kadr chizila boshlashini kutyapti
var orqa_b: Array = [] # [chiziladigani, orqa ip yozayotgani]
var orqa_bor := false # oldingi kadrning natijasi bormi
var orqa := {} # orqa ip o'qiydigan nusxalar: o'yinchi tugma bosganda o'zgarib qolmaydi

func kut() -> void: # orqa ip tugaydi: askarlarga endi bemalol tegish mumkin
	if orqa_kut: _yur_hamma() # kadr chizilmadi (oyna yopiq, sinov): shu yerning o'zida hisoblanadi
	orqa_kut = false
	if orqa_ish < 0: return
	WorkerThreadPool.wait_for_task_completion(orqa_ish)
	orqa_ish = -1

func _input(_e: InputEvent) -> void: kut() # tugmalar jang holatini o'zgartiradi

func _ipga() -> void: # RenderingServer.frame_pre_draw: shu kadrda boshqa skript ishlamaydi, orqa ip bilan to'qnashmaydi
	if not orqa_kut: return
	orqa_kut = false
	orqa_ish = WorkerThreadPool.add_task(_yur_hamma, true)

func _orqaga(dt: float, kf: Vector2, yuqori: bool) -> void:
	kut()
	if orqa_b.is_empty(): orqa_b = [jch.bufer(), jch.bufer()]
	for g in guruh:
		for a in g.a:
			a.g_saf = g.mar if g.saf == 1 else Vector2.INF
			a.g_ust = g.ust
			a.nish_p = a.nish.p if a.nish else Vector2.INF
	orqa = {"dt": dt, "kam": kam.position, "kf": kf, "yuqori": yuqori, "chet": jch.chet, "cheg": Jangchilar.CHEGARA[H.s.grafika], "tir": tolim < 0.0, "yur": bosqich != "reja" and dt > 0.0, "katta": lerpf(1.5, 1.0, minf(1.0, yaq * 2.0)) if tepa else 1.0, "l": hrk.duplicate(), "b": orqa_b[1]}
	if not orqa_bor: # birinchi kadr: kutmasdan chiziladi
		_yur_hamma()
		orqa.merge({"dt": 0.0, "yur": false, "b": orqa_b[0]}, true)
	orqa_b.reverse()
	jch.quy(orqa_b[0])
	orqa_bor = true
	orqa_kut = true
	if not RenderingServer.frame_pre_draw.is_connected(_ipga): RenderingServer.frame_pre_draw.connect(_ipga)

func _yur_hamma() -> void: # orqa ipda: yozadigani faqat askarning o'zi va o'z buferi. Tugunlarga (kam) tegmaydi
	var buf: Array = orqa.b
	var dt: float = orqa.dt
	var chz_kam: Vector3 = orqa.kam
	var chz_f: Vector2 = orqa.kf
	var yuqori: bool = orqa.yuqori
	var chet: Array = orqa.chet
	var katta: float = orqa.katta
	var cheg: Array = orqa.cheg
	var tir: bool = orqa.tir
	var yur: bool = orqa.yur
	var kp := Vector2(chz_kam.x, chz_kam.z)
	var nv := kadr
	for a: Askar in orqa.l:
		nv += 1
		var yn := a.p + (a.v + a.su if yur and a.olim < 0.0 and a.tom < 2 else a.v) * dt
		if qm and yur and a.tom != 3:
			if a.tom != 2:
				if absf(yn.y - Qamal.ZD) < 20.0 or yn.y < -59.0:
					yn = qm.tosiq(a.p, yn)
					a.tom = qm.tomon(yn)
			elif a.q != 4 and not a.havo and not qm.ustida(yn.x): yn.x = a.p.x
		if a.olim < 0.0 and (absf(yn.x) > CHET.x or absf(yn.y) > CHET.y) and not (qm and yn.y < -59.0): # qochgani chetga yetgach chiqib ketadi: _askarlar
			yn = yn.clamp(-CHET, CHET)
		var kuz := yn.distance_squared_to(kp)
		if yur and a.tom < 2 and a.olim < 0.0 and (kuz < 700.0 or nv % 6 == 0):
			var ichda := absf(yn.x) <= CHET.x and absf(yn.y) <= CHET.y
			yn = _sig(a, yn, kuz < 700.0, tir)
			if ichda: yn = yn.clamp(-CHET, CHET)
		a.p = yn
		var tz := a.v.length()
		if tz > 0.7 and not a.piyoda:
			a.burt = Jangchilar.buril(a.burt, wrapf(atan2(-a.v.x, -a.v.y) - a.yon, -PI, PI), clampf(24.0 / tz, 2.4, 5.0), tz * 0.4, dt)
			a.yon = wrapf(a.yon + a.burt * dt, -PI, PI)
		elif a.yiq > 0.0 or a.olim >= 0.0: # uchgan tomoniga chalqancha yiqiladi
			if a.havo and tz > 0.7: a.yon = lerp_angle(a.yon, atan2(a.v.x, a.v.y), minf(1.0, 9.0 * dt))
		elif tz > 0.7: a.yon = lerp_angle(a.yon, atan2(-a.v.x, -a.v.y), minf(1.0, 6.0 * dt))
		elif a.olim < 0.0 and a.nish_p != Vector2.INF: a.yon = lerp_angle(a.yon, atan2(a.p.x - a.nish_p.x, a.p.y - a.nish_p.y), 4.0 * dt)
		elif a.g_saf != Vector2.INF and a.olim < 0.0: a.yon = lerp_angle(a.yon, atan2(a.g_saf.x - a.p.x, a.g_saf.y - a.p.y), 4.0 * dt)
		elif a.g_ust and a.olim < 0.0: a.yon = lerp_angle(a.yon, PI, 4.0 * dt)
		if a.tom == 3: a.yon = 0.0
		a.faza = fmod(a.faza + dt * (Jangchilar.odam(tz) if a.piyoda else Jangchilar.qadam(tz)), 64.0)
		if a.zarba > 0.0:
			a.zarba += dt * (1.45 + 0.5 * fposmod(a.rang * 7.7, 1.0)) # hamma bir tekis urmaydi
			if a.zarba >= 1.0:
				a.zarba = 0.0
				a.usl = (a.usl + 1 + int(a.faza * 50.0) % 2) % 3
		var f := a.p - kp
		var uz := f.length()
		if not yuqori and (uz < 3.6 or (uz > 9.0 and f.dot(chz_f) < 0.0)): continue # kamera orqasida yoki uni to'sib turibdi
		var y: float = yer.bal(a.p.x, a.p.y) + a.h + (qm.tepa(a.p) if qm and a.tom < 2 else 0.0)
		if uz > 40.0 and a.tom != 3 and Jangchilar.chetdami(chet, Vector3(a.p.x, y + 1.2, a.p.y), 7.0 + uz * 0.04): continue # soyasi ham ko'rinmaydi
		var qx := 0.0
		var qz := 0.0
		var yot := Vector2.ZERO
		var boyin_ := 0.0
		var dr := 3
		if not yuqori: dr = Jangchilar.daraja_c(cheg, uz)
		elif yaq > 0.3: dr = Jangchilar.daraja_c(cheg, chz_kam.distance_to(Vector3(a.p.x, y, a.p.y)) * 0.7) # tor burchakli kamera kattaroq ko'rsatadi
		if dr < 2 and a.h < 0.1:
			qx = yer.bal(a.p.x + 1.0, a.p.y) - y
			qz = yer.bal(a.p.x, a.p.y + 1.0) - y
			if not a.piyoda and tz > 2.0: # burilishda ichkariga yotadi
				yot.x = clampf(a.burt * tz * 0.03, -0.18, 0.18)
				boyin_ = clampf(a.burt * 0.5, -1.0, 1.0)
		var w := maxf(0.0, a.olim)
		if a.yiq > 0.0 and a.olim < 0.0: w = minf(minf(1.0, (1.7 - a.yiq) * 4.0 + (0.6 if a.havo else 0.0)), a.yiq * 1.8)
		if a.tom == 3 and not a.havo: # narvonda oyoq-qo'l qimirlaydi
			a.faza = fmod(a.faza + dt * 0.45, 64.0)
			tz = 3.0
		if lt.bor(a.lat, a):
			var j: RefCounted = lt.jism[a.lat]
			jch.askar(buf, chet, a.kal, dr, j.t.x, j.t.y, j.t.z, j.yon, j.b * katta, 0.0, 0.0, a.rang, a.faza, 0.0, 0.0, 2.0, Vector2.ZERO, 0.0, a.lat)
			continue
		if a.turt != Vector2.ZERO: # zarba yegan gavda silkinadi, oyog'i joyida
			a.turt = a.turt * exp(-7.0 * dt) if a.turt.length_squared() > 1e-4 else Vector2.ZERO
			yot.x -= a.turt.x * cos(a.yon) - a.turt.y * sin(a.yon)
			if a.piyoda: yot.y = -a.turt.x * sin(a.yon) - a.turt.y * cos(a.yon)
		jch.askar(buf, chet, a.kal, dr, a.p.x, y - 0.12 * yer.loy(a.p.x, a.p.y), a.p.y, a.yon, a.olcham * katta, qx, qz, a.rang, a.faza, minf(1.0, tz / 4.4) if a.piyoda else minf(1.4, tz / 7.5), a.zarba + a.usl if a.zarba > 0.0 else 0.0, w + a.tash, yot, boyin_, -1)

func _qoshimcha() -> void:
	if ish: ish.chiz(Vector2(kam.position.x, kam.position.z)) # kod/mashq.gd o'z jismlarini shu yerda chizadi

func _sig(a: Askar, p: Vector2, yaqin: bool, tir: bool) -> Vector2: # tosh, burj, zina, daraxt va boshqa jismlarning ichiga kirmaydi
	p = yer.tos.tana(p, a.yon, 0.7, 0.6, 0.45) if not a.piyoda else yer.tos.itar(p, 0.4)
	if not yaqin or a.havo: return p
	if tir and a.tom == _ttom(): p = Yer.Tosiq.ajrat(p, tp, tyon, 1.7 if a.piyoda else 2.4, 0.85 if a.piyoda else 1.2)
	return p

func _joy_ber(a: Askar, b: Askar, f: Vector2) -> Vector2: # f = a.p - b.p: ot yonidan tor, oldi-orqasidan uzun
	var u := 2.4
	var e := 1.1
	if a.piyoda:
		u = 0.8 if b.piyoda else 1.6
		e = 0.8
	elif b.piyoda: return Vector2.ZERO # otliq piyodaga yo'l bermaydi
	var c := -cos(b.yon)
	var s := -sin(b.yon)
	var n := Vector2((f.x * s + f.y * c) / u, (f.x * c - f.y * s) / e).length()
	if n >= 1.0: return Vector2.ZERO
	return f * (1.0 / n - 1.0) if n > 0.08 else Vector2.from_angle(a.rang * 40.0) * 0.5

func _otlar(dt: float, kp: Vector2) -> void: # egasiz otlar chetga qochadi
	var i := ozod.size() - 1
	while i >= 0:
		var o: Array = ozod[i]
		o[5] -= dt
		var p: Vector2 = o[0]
		var ist := Vector2(signf(p.x + 0.1) * 6.5, 4.0 if qm and qm.tomon(p) > 0 else -1.5) * clampf(o[5] / 3.0, 0.0, 1.0)
		o[1] = (o[1] as Vector2).move_toward(ist, 7.0 * dt)
		var yn: Vector2 = p + o[1] * dt
		yn = yer.tos.tana(yn, o[4], 0.7, 0.6, 0.45)
		if qm: yn = qm.tosiq(p, yn)
		o[0] = yn
		var tz: float = o[1].length()
		o[2] = fmod(o[2] + dt * tz * 0.21, 64.0)
		if tz > 0.5: o[4] = lerp_angle(o[4], atan2(-o[1].x, -o[1].y), minf(1.0, 5.0 * dt))
		if absf(yn.x) > CHET.x or absf(yn.y) > CHET.y or o[5] < -60.0: ozod.remove_at(i)
		else:
			var y: float = yer.bal(yn.x, yn.y)
			jch.chiz(o[3], Jangchilar.daraja(yn.distance_to(kp)), yn.x, y, yn.y, o[4], 1.0, yer.bal(yn.x + 1.0, yn.y) - y, yer.bal(yn.x, yn.y + 1.0) - y, o[6], o[2], minf(1.0, tz / 7.5), 0.0, -1.0)
		i -= 1

func _urush(a: Askar, _dt: float) -> void:
	if a.kut > 0.0 or a.tom == 3: return
	var g := a.g
	if g.hol == "betaraf" or g.hol == "qoch": return
	if g.tur == "kamonchi" and g.nish and g.hol != "chekin":
		var ustun: float = yer.bal(a.p.x, a.p.y) + a.h - yer.bal(g.nish.mar.x, g.nish.mar.y)
		var masofa := (48.0 + clampf(ustun, 0.0, 8.0) * 3.5) * (0.72 if yer.xira() else 1.0)
		if g.nish.mar.distance_to(a.p) < masofa and not (a.nish and a.nish.p.distance_to(a.p) < 6.0):
			var b := g.nish.a[randi() % g.nish.a.size()]
			if b.olim >= 0.0: return
			a.kut = randf_range(2.6, 3.6) * (1.5 if g.ust else 1.0) # tishlar orasidan sekinroq otadi
			a.zarba = 0.01
			if g.ust and tolim < 0.0 and randf() < 0.1 and tp.distance_to(a.p) < masofa:
				var tt := a.p.distance_to(tp) / 32.0
				return _oq(a.p, tp + tv * tt * 0.7 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (0.4 + tt), tt, 30.0, 1, false, a.h)
			var t := a.p.distance_to(b.p) / 32.0
			_oq(a.p, b.p + b.v * t * 0.8 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (0.6 + t), t, 9.0 if not (g.ust or b.g.ust) else 11.0, g.tomon, false, a.h, b.h, a)
			if randf() < 0.5: _ov("kamon", a, 0.45, 1.0, 0.09)
			return
	if qm and g.tomon == 0 and a.tom == 1 and g.hol == "hujum" and g.tur == "otliq" and not a.nish and not qm.yol_bor() and absf(a.p.x) < 4.2 and a.p.y < Qamal.ZD + Qamal.T + 3.4:
		a.kut = randf_range(1.1, 1.6) # darvozani bolta va gurzi bilan urish
		a.zarba = 0.01
		_hissa(a, 0.25, "darvozani buzishda oldinda turdi")
		qm.zarar(Qamal.DAR, 0.9) # eshik oldiga 14 kishi sig'adi
		if randf() < 0.4: _ov("qalqon", a, 0.9, 0.7, 0.15)
	elif g.tomon == 1 and tolim < 0.0 and a.p.distance_squared_to(tp) < 7.3 and _kor(a, _ttom(), tp):
		a.kut = randf_range(1.1, 1.6)
		a.zarba = 0.01
		_temur_zarar(7.0 if g.tur == "otliq" else 4.0, a.p)
	elif a.nish and a.nish.olim < 0.0 and a.p.distance_squared_to(a.nish.p) < 7.0:
		a.kut = randf_range(1.1, 1.6)
		a.zarba = 0.01
		var b := a.nish
		if b.yiq <= 0.0 and randf() < QAYTAR and Vector2(-sin(b.yon), -cos(b.yon)).dot((a.p - b.p).normalized()) > 0.1:
			if b.zarba <= 0.0: b.zarba = 0.01
			_ov("qalqon" if b.g.tur != "kamonchi" and randf() < 0.4 else "qilich", b, 0.7)
			return
		_zarar(a.nish, ZARBA[g.tur] * (0.8 if a.piyoda else 1.0) * (2.2 if g.xil == "nayzachi" and not b.piyoda else 1.0) * (0.75 + a.v.length() * 0.11), a.p, a) # tez kelgan otliq kuchliroq uradi
		_ov("tan" if randf() < 0.55 else "qilich", a.nish, 0.6)
		if randf() < 0.07: _ov("nara", a, 0.6, randf_range(0.9, 1.1), 0.5)

# ---------- O'qlar ----------
func _oq_tayyorla() -> void:
	var s := SurfaceTool.new() # uchi temir, dumi uch patli o'q; uchi -z da
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dum := func(r0: float, z0: float, r1: float, z1: float, c: Color) -> void:
		s.set_color(c)
		for k in 5:
			var a := Vector3.RIGHT.rotated(Vector3.BACK, k * TAU / 5.0)
			var e := Vector3.RIGHT.rotated(Vector3.BACK, (k + 1) * TAU / 5.0)
			for q: Vector3 in [a * r0 + Vector3(0, 0, z0), e * r0 + Vector3(0, 0, z0), e * r1 + Vector3(0, 0, z1), a * r0 + Vector3(0, 0, z0), e * r1 + Vector3(0, 0, z1), a * r1 + Vector3(0, 0, z1)]: s.add_vertex(q)
	dum.call(0.006, 0.45, 0.006, -0.42, Color(0.40, 0.29, 0.16))
	dum.call(0.014, -0.40, 0.0, -0.50, Color(0.30, 0.31, 0.33))
	s.set_color(Color(0.72, 0.66, 0.55))
	for k in 3:
		var a := Vector3.UP.rotated(Vector3.BACK, k * TAU / 3.0) * 0.032
		for q: Vector3 in [Vector3(0, 0, 0.26), a + Vector3(0, 0, 0.34), a + Vector3(0, 0, 0.45), Vector3(0, 0, 0.26), a + Vector3(0, 0, 0.45), Vector3(0, 0, 0.45)]: s.add_vertex(q)
	s.generate_normals()
	var b := s.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	b.surface_set_material(0, m)
	oq_mm = MultiMesh.new()
	oq_mm.transform_format = MultiMesh.TRANSFORM_3D
	oq_mm.mesh = b
	oq_mm.instance_count = 160
	oq_mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = oq_mm
	mi.custom_aabb = AABB(Vector3(-160, -20, -160), Vector3(320, 90, 320))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _oq(a: Vector2, b: Vector2, t: float, z: float, tomon: int, temur: bool, h0 := 0.0, h1 := 0.0, kim: Askar = null) -> void:
	if qm and h0 < 2.0 and h1 < 2.0 and Qamal.tomon(a) != Qamal.tomon(b): # past uchgan o'q devorga sanchiladi
		var u := (Qamal.ZD + Qamal.tomon(a) * 2.2 - a.y) / (b.y - a.y)
		var c := a.lerp(b, u)
		if not qm.teshik(c):
			b = c
			t *= u
			z = 0.0
			h1 = 3.0
	if oqlar.size() >= 160: return
	var olov := kim != null and not temur and _olovli(kim)
	oqlar.append([a, b, 0.0, maxf(0.12, t), z, tomon, temur, h0, h1, kim, olov, 0.0])
	_otish_izi(a, b, h0, olov)

func _olovli(a: Askar) -> bool: # handaq, chapar yoki devordan otayotgan piyoda olovli o'q otadi
	if yer.namlik > 0.5: return false # yomg'irda olov yonmaydi
	return a.tom == 2 or a.g.saf == 2 or (a.g.tomon == 0 and (istehkom.chapar > 0 or istehkom.handaq > 0) and absf(a.p.y - chiziq) < 26.0) or (a.g.piyoda and a.rang > 0.95)

func _otish_izi(a: Vector2, b: Vector2, h: float, olov: bool) -> void: # kamondan chiqqan joyda: oyoq ostidan chang, olovli o'qda tutun va uchqun
	if a.distance_squared_to(Vector2(kam.position.x, kam.position.z)) > 8100.0: return
	var f := (b - a).normalized()
	var p := Vector3(a.x + f.x * 0.9, yer.bal(a.x, a.y) + 1.75 + h, a.y + f.y * 0.9)
	var v := Vector3(f.x, 0.25, f.y) * 2.4
	if olov:
		tut.qosh(p, v, 0.2, 0.7, 1.3, Color(1.0, 0.72, 0.3, 1.0))
		tut.qosh(p, v, 2.6, 1.7, 5.2, Color(0.54, 0.53, 0.5, 1.0))
	elif randf() < 0.6: tut.qosh(p - Vector3(0, 1.3, 0), v * 0.5, 1.7, 1.0, 3.8, Color(0.52, 0.44, 0.32, 0.8) if yer.namlik < 0.5 else Color(0.8, 0.84, 0.88, 0.35))

const IZ := 7
func _oqlar(dt: float) -> void:
	var iz := 0
	var i := oqlar.size() - 1
	while i >= 0:
		var o: Array = oqlar[i]
		o[2] += dt
		if o[2] >= o[3]:
			oqlar.remove_at(i)
			_tegdi(o)
		i -= 1
	for k in oqlar.size():
		var o: Array = oqlar[k]
		var p := _oq_joy(o, o[2] / o[3])
		var q := _oq_joy(o, minf(1.0, o[2] / o[3] + 0.03))
		var oy := Basis.looking_at((q - p).normalized() if q.distance_to(p) > 0.001 else Vector3.FORWARD, Vector3.RIGHT)
		var qal := clampf(p.distance_to(kam.position) * 0.11, 1.0, 3.5) # uzoqda ingichka o'q yo'qolib qolmasin
		if o[10] and dt > 0.0:
			iz += 1
			o[11] -= dt
			if o[11] <= 0.0 and iz < IZ and p.distance_squared_to(kam.position) < 3600.0: # olovli o'q ortidan tutun tortiladi; eng oldingi IZ tasi: uzuq-uzuq ko'p izdan uzluksiz oz iz chiroyli
				o[11] = 0.05
				tut.qosh(p, Vector3.ZERO, 0.1, 0.8 * qal, 0.5, Color(1.0, 0.6, 0.15, 1.0))
				tut.qosh(p, Vector3(0, 0.3, 0), 1.0, 0.7, 2.2, Color(0.5, 0.49, 0.47, 0.6))
		oq_mm.set_instance_transform(k, Transform3D(Basis(oy.x * qal, oy.y * qal, oy.z), p))
	oq_mm.visible_instance_count = oqlar.size()

func _oq_joy(o: Array, t: float) -> Vector3:
	var p: Vector2 = o[0].lerp(o[1], t)
	return Vector3(p.x, lerpf(yer.bal(o[0].x, o[0].y) + 2.1 + o[7], yer.bal(o[1].x, o[1].y) + 1.4 + o[8], t) + 4.0 * t * (1.0 - t) * o[3] * (1.2 if o[6] else 3.4), p.y)

func _tegdi(o: Array) -> void:
	var b: Vector2 = o[1]
	var ot := b.distance_squared_to(tp)
	if b.distance_squared_to(Vector2(kam.position.x, kam.position.z)) < 6400.0: # tushgan joyida chang yoki olov
		var tj := Vector3(b.x, yer.bal(b.x, b.y) + 0.25 + o[8], b.y)
		if o[10]:
			tut.qosh(tj, Vector3(0, 0.6, 0), 0.5, 0.5, 0.25, Color(1.0, 0.55, 0.15, 0.9))
			tut.qosh(tj, Vector3(0, 1.3, 0), 2.6, 1.0, 3.6, Color(0.42, 0.41, 0.39, 0.7))
		elif randf() < 0.4: tut.qosh(tj, Vector3(0, 0.9, 0), 0.8, 0.4, 1.4, Color(0.56, 0.48, 0.36, 0.6))
	if ot < 3600.0: O.joyda("oqv" if ot < 49.0 and randf() < 0.6 else "oq", Vector3(b.x, 1.0 + o[8], b.y), 0.6, 1.0, 0.07)
	if o[4] <= 0.0: return
	if o[5] == 1 and o[8] < 2.0 and tolim < 0.0 and tp.distance_to(b) < 1.4: return _temur_zarar(9.0 * _panoh(tp, o[0], 0), o[0])
	var eng: Askar
	var d := 1.9 if o[6] else 1.5
	for x in range(floori(b.x / KATAK) - 1, floori(b.x / KATAK) + 2):
		for y in range(floori(b.y / KATAK) - 1, floori(b.y / KATAK) + 2):
			for a: Askar in panjara.get(Vector2i(x, y), []):
				if a.g.tomon != o[5] and a.olim < 0.0 and absf(a.h - o[8]) < 2.6 and a.p.distance_to(b) < d:
					d = a.p.distance_to(b)
					eng = a
	if eng: _zarar(eng, o[4] * _panoh(eng.p, o[0], eng.g.tomon), o[0], o[9])

func _panoh(p: Vector2, dan: Vector2, tomon: int) -> float: # qalqonchilar o'zini va orqasida turganlarni o'qdan to'sadi
	for g in guruh:
		if g.xil != "qalqonchi" or g.tomon != tomon or g.tirik == 0 or g.hol == "qoch": continue
		var m := g.mar - p
		if m.length() < 5.0: return 0.2
		if m.length() < 22.0 and m.normalized().dot((dan - p).normalized()) > 0.6: return 0.45
	if istehkom.chapar and tomon == 0 and dan.y < chiziq and p.y > chiziq and p.y < chiziq + 15.0 and absf(p.x) < 36.0: return 0.35
	return 1.0

# ---------- Temur ----------
func _ttom() -> int: return 2 if tdev else Qamal.tomon(tp) if qm else 1

func _temur_zarar(z: float, dan: Vector2) -> void:
	if tchap > 0.0 or tolim >= 0.0 or bosqich != "jang": return
	var old := Vector2(-sin(tyon), -cos(tyon))
	if qalqon and old.dot((dan - tp).normalized()) > -0.3:
		O.chal("qalqon", 0.9)
		z *= 0.2
	else: O.chal("tan", 0.9)
	z *= Shaxs.qiyin() if oddiy else (1.0 - 0.1 * H.s.sovut) * Shaxs.jarohat(qalqon)
	if int(H.s.tetik) == int(H.s.kun): z *= 0.88 # bugun saroyda sharbat ichib, dam olib chiqqan
	tjon -= z
	ktitra = minf(1.0, ktitra + z * 0.05)
	if H.s.titra and OS.has_feature("mobile"): Input.vibrate_handheld(40)
	if tjon <= 0.0:
		tjon = 0.0
		tolim = 0.0
		if not oddiy: O.gap("temur", ["Yarador bo'ldim! Meni yoping!"])
		var sk := _boshliq(tp)
		hud.xabar("Yaralanib yiqildingiz! %s" % ("Qo'shinni %s boshqaradi" % H.sarkarda_nomi(sk.kim) if sk else "Qo'shin sarosimada"), false)
		for g in guruh:
			if g.tomon != 0: continue
			g.ruh -= 32.0 if not sk else (10.0 if g.a[0].kim >= 0 and g.a[0].olim < 0.0 else 18.0)
			if sk and g.amr != "chekin": g.amr = ""
			if sk: g.qol = -1.0 # buyruqlaringiz o'rniga endi sarkardalar o'ylaydi (_aql)

func zarba_ber(ogir := false) -> void:
	if tolim >= 0.0 or tmin_y or tchap > 0.0: return
	if tzarba > 0.0 or tzarba_kut > 0.0:
		tnavbat = tzarba > 0.3
		return
	tzarba = 0.01
	tog_ir = ogir
	tzarba_kut = 1.1 if ogir else 0.55
	nishon = _eng_yaqin(5.0 if tpiy else 9.0)
	var yn := Vector2(cos(tyon), -sin(tyon)).dot((nishon.p - tp).normalized()) if nishon else 0.0 # dushman qaysi yonda: + o'ngda
	tusl = ([2, 2, 0] if yn < -0.35 else ([1, 0, 1] if yn > 0.35 else [1 + randi() % 2, randi() % 2 * 2, randi() % 2]))[tusl] # bir xil zarba ketma-ket kelmaydi
	turgan = false
	O.chal("siltash", 0.8)

func kamon_ot() -> void:
	if tkamon_kut > 0.0 or tmin_y or tolim >= 0.0 or toq <= 0: return
	toq -= 1
	tkamon_kut = 0.9
	O.chal("kamon", 0.8)
	var f := Vector2(-sin(tyon), -cos(tyon))
	if mol:
		var t := tp.distance_to(mol.p) / 48.0
		_oq(tp, mol.p + mol.v * t, t, 55.0 * (1.0 if oddiy else Shaxs.oq()), 0, true, tdevh, mol.h)
	else: _oq(tp, tp + f * 38.0, 0.8, 55.0, 0, true)

func _eng_yaqin(masofa: float) -> Askar:
	var r: Askar
	for a in hamma:
		if a.g.tomon == 1 and a.olim < 0.0 and a.p.distance_to(tp) < masofa and _kor(a, _ttom(), tp):
			masofa = a.p.distance_to(tp)
			r = a
	return r

func _temur(dt: float) -> void:
	tzarba_kut -= dt
	tkamon_kut -= dt
	if tzarba > 0.0:
		tushla -= dt
		tzarba += dt * (0.2 if tushla > 0.0 else (2.2 if tzarba < 0.36 else 1.9)) * (0.62 if tog_ir else 1.0)
		if tzarba >= 0.5 and not turgan:
			turgan = true
			var f := Vector2(-sin(tyon), -cos(tyon))
			var n := 0
			for a in hamma:
				if a.g.tomon == 1 and a.olim < 0.0 and n < 3 and _kor(a, _ttom(), tp):
					var m := a.p - tp
					if m.length() < (3.0 if tpiy else 4.5) and f.dot(m.normalized()) > -0.25:
						n += 1
						_zarar(a, ((95.0 if tog_ir else 42.0) + tv.length() * 3.0) * (1.0 if oddiy else Shaxs.zarba(tog_ir)), tp)
						if tog_ir and a.olim < 0.0 and not a.sarkarda: _yiqit(a, f * 3.0, 2.0)
						_sochil(a.p)
			if n:
				O.chal("tan" if n > 1 or randf() < 0.6 else "qilich", 0.9)
				ktitra = 0.25
				tushla = 0.07
		if tzarba >= 1.0:
			tzarba = 0.0
			if tnavbat:
				tnavbat = false
				tzarba_kut = 0.0
				zarba_ber()
	if tolim >= 0.0:
		tolim = minf(1.0, tolim + dt * 1.4)
		tv = tv.move_toward(Vector2.ZERO, 12.0 * dt)
	elif tpiy: _temur_piyoda(dt)
	else:
		var j: Vector2 = hud.joy
		var ist := Vector2.ZERO
		if tushadi:
			if tv.length() <= 3.0: return ot_tugma()
		elif j.length() > 0.12:
			ist = j.rotated(-kyon) * 11.5 * (1.0 - 0.6 * yer.loy(tp.x, tp.y)) * (0.6 if qalqon else 1.0)
		elif avto and bosqich == "jang": ist = _temur_avto() * 11.5 * (1.0 - 0.6 * yer.loy(tp.x, tp.y))
		if nishon: tv = tv.move_toward(ist, 15.0 * dt)
		if nishon and (tzarba <= 0.0 or nishon.olim >= 0.0): nishon = null
		if nishon:
			var m := nishon.p - tp
			tyon = lerp_angle(tyon, atan2(-m.x, -m.y), minf(1.0, 9.0 * dt))
			if m.length() > 3.0: tv = tv.move_toward(m.normalized() * 9.0, 34.0 * dt) # nishonga otiladi
		elif th <= 0.05: # ot boshi qaragan tomonga yuradi, yonlama sirg'almaydi
			var sr := tv.length()
			var farq := wrapf(atan2(-ist.x, -ist.y) - tyon, -PI, PI) if ist.length() > 0.5 else 0.0
			var bur := clampf(17.0 / maxf(sr, 0.1), 1.4, 4.2)
			var loy: float = yer.loy(tp.x, tp.y)
			burt = Jangchilar.buril(burt, farq, bur * (1.0 - 0.3 * loy), sr * 0.6, dt) # jangda ot chaqqonroq: tezligi past
			tyon = wrapf(tyon + burt * dt, -PI, PI)
			var ks := ist.length() * clampf(1.2 - absf(farq) * 0.45, 0.2, 1.0)
			tv = tv.lerp(Vector2(-sin(tyon), -cos(tyon)) * sr, 1.0 - exp(-lerpf(10.0, 4.5, maxf(loy, 0.6 * yer.namlik)) * dt)).limit_length(sr) # loy va ho'l yerda sirpanadi
			tv = tv.normalized() * move_toward(tv.length(), ks, (8.5 if ks > sr else 13.0 - 4.0 * yer.namlik) * dt) if sr > 0.2 else Vector2(-sin(tyon), -cos(tyon)) * move_toward(sr, ks, 8.5 * dt)
		for a in hamma: # otlar bir-birining ichidan o'tmasin
			if a.olim < 0.0 and absf(a.p.x - tp.x) < 1.7 and absf(a.p.y - tp.y) < 1.7:
				if a.tom >= 2: continue
				var m := tp - a.p
				var yaq := tv.dot(-m.normalized())
				if a.g.tomon == 1 and yaq > 5.0 and a.yiq <= 0.0: # chopib kelib turtish
					if a.piyoda: _yiqit(a, tv * 0.8, 1.5 + yaq * 0.2)
					else: a.v = a.v.lerp(tv, 0.5)
					_zarar(a, yaq * (2.0 if oddiy else 2.0 + 0.3 * Shaxs.qurol("ot")), tp)
					tv *= 0.75
					ktitra = 0.3
					O.chal("tan", 0.8, 0.8)
				tp += m.normalized() * (1.7 - minf(1.7, m.length())) * minf(1.0, 5.0 * dt)
	if nishon or tolim >= 0.0: burt = 0.0
	boyin = lerpf(boyin, clampf(burt * 0.6, -1.0, 1.0), 1.0 - exp(-7.0 * dt))
	toxt = Jangchilar.toxta(toxt, 0.0 if th > 0.05 or tzarba > 0.0 or tolim >= 0.0 else (tv.length() - tez0) / maxf(dt, 0.001), tv.length(), dt)
	ogish = lerpf(ogish, clampf(atan(burt * tv.length() / 9.8) * 0.42, -0.25, 0.25), minf(1.0, 5.0 * dt))
	gavda = lerpf(gavda, Jangchilar.chok((tv.length() - tez0) / maxf(dt, 0.001)) if th <= 0.05 else 0.0, minf(1.0, 6.0 * dt))
	tez0 = tv.length()
	var teski := tp
	tp = (tp + tv * dt).clamp(-CHET, CHET)
	var chetda := (absf(tp.x) >= CHET.x and tp.x * tv.x > 0.0) or (tp.y >= CHET.y and tv.y > 0.0) or (not qm and tp.y <= -CHET.y and tv.y < 0.0)
	chet_vaqt = chet_vaqt + dt if chetda and hud.joy.length() > 0.5 and tolim < 0.0 else 0.0
	if chet_vaqt > 0.7 and bosqich == "jang": # Temur ham maydondan chiqa oladi: bu chekinish
		chet_vaqt = 0.0
		tp -= Vector2(signf(tp.x) * 5.0 if absf(tp.x) >= CHET.x else 0.0, signf(tp.y) * 5.0 if absf(tp.y) >= CHET.y else 0.0)
		tv = Vector2.ZERO
		hud.toxtat()
		_chekinish_oynasi("Jang maydonidan chiqyapsiz")
	if th > 0.0 or thv > 0.0:
		thv -= 12.0 * dt
		th = maxf(0.0, th + thv * dt)
		if th == 0.0:
			thv = 0.0
			ktitra = 0.2
			O.chal("o", 0.8, 0.7)
			for i in 3: _sochil(tp + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)), true)
	sakr = move_toward(sakr, 1.0 if th > 0.08 else 0.0, (9.0 if th > 0.08 else 6.0) * dt)
	tp = yer.tos.tana(tp, tyon, 0.8, 0.7, 0.5, yer.bal(tp.x, tp.y) + th + 0.15 if th > 0.3 else -INF)
	if tdev: _devorda(teski, dt)
	elif qm: tp = qm.tosiq(teski, tp)
	if yarador: _yarador_elt()
	var tf0 := tfaza
	tfaza = fmod(tfaza + dt * Jangchilar.odam(tv.length(), 1.12) if tpiy else tfaza + dt * Jangchilar.qadam(maxf(tv.length(), absf(burt) * 0.7)) * (0.15 if th > 0.06 else 1.0), 64.0)
	yer.iz_oyna(tp)
	if tv.length() > 0.5: yer.iz_bos(tp, tv)
	if tpiy:
		if floorf(tf0 * 2.0) != floorf(tfaza * 2.0) and tv.length() > 0.5: O.chal("qt", 0.3 + tv.length() * 0.05)
	elif th < 0.06: O.tuyoq(tf0, tfaza, tv.length(), yer.loy(tp.x, tp.y) < 0.3, 0.75)
	tuyoq += dt * tv.length() * 0.21 * 2.0
	if tuyoq > 1.0:
		tuyoq -= 1.0
		if tv.length() > 4.0: _sochil(tp - tv.normalized() * 0.8, true)
	# kamon nishoni: oldindagi eng yaqin dushman
	if kadr % 8 == 0:
		mol = null
		var eng := 46.0
		var f := Vector2(-sin(kyon), -cos(kyon))
		for a in hamma:
			if a.g.tomon == 1 and a.olim < 0.0:
				var m := a.p - tp
				var d := m.length() * (0.8 if a.sarkarda else 1.0)
				if d < eng and f.dot(m.normalized()) > 0.6:
					eng = d
					mol = a

func _temur_piyoda(dt: float) -> void: # yerda qilichbozlik: chaqqon buriladi, chap beradi, lekin otliqdan sekin
	tturt -= dt
	if tmin_y:
		tv = Vector2.ZERO
		tmin = clampf(tmin + tmin_y * dt / 1.1, 0.0, 1.0)
		tp = _egar_yoni().lerp(ot[0], smoothstep(0.1, 0.9, tmin))
		if tmin_y > 0 and tmin >= 1.0:
			tpiy = false
			tp = ot[0]
			tyon = ot[1]
			tfaza = ot[2]
			tmin_y = 0
			O.chal("pishqiriq", 0.45)
		elif tmin_y < 0 and tmin <= 0.0:
			tmin_y = 0
			tyon = ot[1] - 1.36
			O.chal("qy", 0.8, 0.8)
		return
	tchap = maxf(-1.0, tchap - dt)
	var j: Vector2 = hud.joy
	var ist: Vector2 = j.rotated(-kyon) * 5.4 * (1.0 - 0.5 * yer.loy(tp.x, tp.y)) * (0.55 if qalqon else 1.0) if j.length() > 0.12 else Vector2.ZERO
	if ist == Vector2.ZERO and avto: ist = _temur_avto() * 5.0
	if nishon and (tzarba <= 0.0 or nishon.olim >= 0.0): nishon = null
	if tchap > 0.0: pass
	elif nishon:
		var m := nishon.p - tp
		tyon = lerp_angle(tyon, atan2(-m.x, -m.y), minf(1.0, 14.0 * dt))
		tv = tv.move_toward(m.normalized() * 6.0 if m.length() > 1.7 else Vector2.ZERO, 36.0 * dt)
	else:
		tv = tv.lerp(ist * (0.4 if tzarba > 0.0 else 1.0), 1.0 - exp(-9.0 * dt))
		if tv.length() > 0.3: tyon = lerp_angle(tyon, atan2(-tv.x, -tv.y), minf(1.0, 10.0 * dt))
		elif _eng_yaqin(6.0): tyon = lerp_angle(tyon, atan2(tp.x - _eng_yaqin(6.0).p.x, tp.y - _eng_yaqin(6.0).p.y), minf(1.0, 6.0 * dt))
	for a in hamma:
		if a.olim >= 0.0 or a.tom >= 2 or absf(a.p.x - tp.x) > 1.8 or absf(a.p.y - tp.y) > 1.8: continue
		var m := tp - a.p
		var r := 0.8 if a.piyoda else 1.35
		if m.length() >= r: continue
		if a.g.tomon == 1 and not a.piyoda and a.v.length() > 5.0 and tturt <= 0.0 and tchap <= 0.0: # ustiga ot bostirib keldi
			tturt = 1.2
			_temur_zarar(a.v.length() * 1.3, a.p)
			tv += a.v * 0.6
		tp += m.normalized() * (r - m.length()) * minf(1.0, 12.0 * dt)
	# oti: chaqirilsa yoki egasi uzoqlashsa ortidan keladi
	var om: Vector2 = tp - ot[0]
	var ist_t := clampf((om.length() - 2.2) * 1.3, 0.0, 11.0) if ot_kel or om.length() > 24.0 else 0.0
	ot[3] = move_toward(ot[3], ist_t, 9.0 * dt)
	if ot_kel and om.length() < 2.8: ot_kel = false
	if ot[3] > 0.05:
		ot[1] = lerp_angle(ot[1], atan2(-om.x, -om.y), minf(1.0, 4.0 * dt))
		var y: Vector2 = ot[0] + Vector2(-sin(ot[1]), -cos(ot[1])) * ot[3] * dt
		y = yer.tos.tana(y, ot[1], 0.7, 0.6, 0.45)
		ot[0] = y if not qm else qm.tosiq(ot[0], y)
		ot[2] = fmod(ot[2] + dt * Jangchilar.qadam(ot[3]), 64.0)

func _chiqish_joyi() -> Vector2: # yaqindagi narvon yoki ichki zina; yo'q bo'lsa INF
	if not qm or not tpiy or tmin_y: return Vector2.INF
	for n: Array in qm.narvonlar: if absf(tp.x - n[0]) < 2.6 and (tdev or tp.y > Qamal.ZD and tp.y < Qamal.ZD + 7.5) and qm.ustida(n[0]): return Vector2(n[0], Qamal.ZD + 4.6)
	for x: float in [-14.5, 14.5]: if absf(tp.x - x) < 3.0 and (tdev or tp.y < Qamal.ZD and tp.y > Qamal.ZD - 7.5) and qm.ustida(x): return Vector2(x, Qamal.ZD - 4.6)
	return Vector2.INF

func _devorda(eski: Vector2, dt: float) -> void: # devor usti: tor yo'lak, chetidan tushib ketmaydi
	tdevh = move_toward(tdevh, Qamal.HD, 3.4 * dt)
	tp.y = clampf(tp.y, Qamal.ZD - 1.2, Qamal.ZD + 1.2)
	if tdevh < Qamal.HD: tp.x = eski.x # hali ko'tarilyapti
	if not qm.ustida(tp.x):
		if qm.ustida(eski.x): tp.x = eski.x
		else: # tagidagi devor quladi
			tdev = false
			tdevh = 0.0
			tp.y = Qamal.ZD + 4.6
			_temur_zarar(25.0, tp + Vector2(0, 1))

func yarador_bor() -> Askar: # yaqinda yotgan o'z yigitimiz
	if yarador or tdev or tolim >= 0.0: return null
	for a in hamma: if a.g.tomon == 0 and a.olim >= 1.0 and a.kim < 0 and not a.has_meta("olindi") and a.p.distance_squared_to(tp) < 12.0: return a
	return null

func yarador_ol() -> void:
	var a := yarador_bor()
	if not a: return
	if tv.length() > 3.5: return hud.xabar("Yaradorni olish uchun sekinlating", false)
	a.set_meta("olindi", true)
	a.p = Vector2(9999, 9999)
	yarador = a
	hud.xabar("Yarador sizda. Uni jangdan uzoqqa eltib qo'ying", true)

func _yarador_elt() -> void: # 30 m atrofda yov yo'q joyda tabiblar qabul qiladi
	if tolim >= 0.0: yarador = null
	elif kadr % 15 == 0 and not _eng_yaqin(30.0):
		yarador = null
		qutqar += 1
		O.chal("tanga", 0.4)
		hud.xabar("Yarador qutqarildi: %d" % qutqar, true)
		for g in guruh: if g.tomon == 0 and g.hol != "qoch": g.ruh = minf(100.0, g.ruh + 4.0) # yigitlar ko'rib turibdi

func istehkom_narxi() -> int: return istehkom.chapar * 60 + istehkom.handaq * 120

func _istehkom_qur() -> void: # tanlangan yog'och chapar qatori va oldidagi handaq
	chiziq = INF
	for g in guruh: if g.tomon == 0 and not g.husayn: chiziq = minf(chiziq, g.langar.y)
	chiziq -= 8.0
	var m := StandardMaterial3D.new()
	m.albedo_texture = Jangchilar.Siqiq.rasm("s_yogoch.jpg") # paketda siqiq: preload telefonda ochilmaydi
	m.albedo_color = Color(0.72, 0.66, 0.5)
	m.roughness = 0.95
	var mm := func(b: Mesh, l: Array) -> void:
		var x := MultiMeshInstance3D.new()
		x.multimesh = MultiMesh.new()
		x.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		x.multimesh.mesh = b
		x.multimesh.instance_count = l.size()
		for i in l.size(): x.multimesh.set_instance_transform(i, l[i])
		x.material_override = m
		add_child(x)
	var taxta := BoxMesh.new()
	taxta.size = Vector3(1.9, 1.7, 0.12)
	var qoziq := CylinderMesh.new()
	qoziq.top_radius = 0.01
	qoziq.bottom_radius = 0.07
	qoziq.height = 1.7
	qoziq.radial_segments = 5
	var t := []
	var q := []
	if istehkom.chapar: for i in 26:
		var x := (i - 12.5) * 2.7
		t.append(Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3(x, yer.bal(x, chiziq) + 0.8, chiziq)))
	if istehkom.handaq: for i in 90:
		var x := (i - 44.5) * 0.9
		q.append(Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3(x, yer.bal(x, chiziq - 7.0) + 0.35, chiziq - 7.0 + (i % 3) * 0.5)))
	if istehkom.handaq: # qora chuqur va orqasiga uyulgan tuproq. shortcut: yer kesilmaydi, rang va uyum bilan ko'rsatiladi; haqiqiy chuqur kerak bo'lsa bal_m o'zgartiriladi
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var kes := [[-2.0, 0.02, 0.75], [-1.5, 0.05, 0.16], [-0.3, 0.05, 0.12], [0.0, 0.10, 0.45], [0.7, 0.55, 1.0], [1.7, 0.02, 0.8]]
		for i in 84: for k in kes.size() - 1: for v: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var c: Array = kes[k + v.y]
			var x := i + v.x - 42.0
			var z: float = chiziq - 7.4 + c[0] + 0.22 * sin(x * 1.7 + k + v.y)
			st.set_color(Color.WHITE * c[2])
			st.set_uv(Vector2(x, z) * 0.35)
			st.add_vertex(Vector3(x, yer.bal(x, z) + c[1] * (1.0 + 0.3 * sin(x * 2.3)), z))
		st.generate_normals()
		var tm := StandardMaterial3D.new()
		tm.albedo_texture = Jangchilar.Siqiq.rasm("yer_quruq.jpg")
		tm.albedo_color = Color(0.36, 0.31, 0.25)
		tm.vertex_color_use_as_albedo = true
		tm.roughness = 1.0
		tm.cull_mode = BaseMaterial3D.CULL_DISABLED
		var ti := MeshInstance3D.new()
		ti.mesh = st.commit()
		ti.material_override = tm
		add_child(ti)
	if t: mm.call(taxta, t)
	if q: mm.call(qoziq, q)

func _handaqda(p: Vector2) -> bool: return istehkom.handaq > 0 and absf(p.y - chiziq + 7.0) < 2.4 and absf(p.x) < 41.0

func _egar_yoni() -> Vector2: return ot[0] + Vector2(-sin(ot[1]), -cos(ot[1])).orthogonal() * Dunyo.EGAR

func ot_tugma() -> void: # tushadi, minadi yoki hushtak chaladi
	if tolim >= 0.0 or tmin_y or th > 0.0: return
	var ch := _chiqish_joyi()
	if ch != Vector2.INF: # narvondan devorga yoki devordan pastga
		tdev = not tdev
		tp = Vector2(ch.x, Qamal.ZD) if tdev else ch
		tdevh = 0.0
		tv = Vector2.ZERO
		O.chal("qy", 0.8, 0.8)
		return hud.xabar("Devor ustidasiz" if tdev else "Pastga tushdingiz", true)
	if tdev: return hud.xabar("Tushish uchun narvon yoki zinaga boring", false)
	if not tpiy:
		if tv.length() > 3.0: # ot o'zi to'xtaydi, keyin tushadi
			tushadi = true
			return
		tushadi = false
		tpiy = true
		ot = [tp, tyon, tfaza, 0.0]
		ot_kel = false
		tmin = 1.0
		tmin_y = -1
		tzarba = 0.0
		nishon = null
		burt = 0.0
		ogish = 0.0
		gavda = 0.0
		sakr = 0.0
		toxt = 0.0
	elif tp.distance_to(ot[0]) < 3.2:
		tmin = 0.0
		tmin_y = 1
		tzarba = 0.0
	else:
		ot_kel = true
		O.chal("pishqiriq", 0.6, 0.9)
		if not oddiy: O.gap("temur", ["Otimni keltiring!"])
		hud.xabar("Otingiz kelyapti", true)

# ---------- Taktikalar: oldindan berilgan reja bo'yicha yurish (kod/taktika.gd) ----------
func _tak_guruh() -> Array: return guruh.filter(func(g): return g.tomon == 0 and not g.husayn and g.tirik > 0 and not g.hol in ["qoch", "yoq"])

func taktika(k: String) -> String: # bo'sh qaytsa boshlandi, bo'lmasa sababi
	if qm: return "Devorli shaharda bu taktika ishlamaydi: devorga yo'l chizing"
	var biz := _tak_guruh()
	var ular := _jangovar(1)
	var x := Taktika.yaroqli(k, biz)
	if x or ular.is_empty(): return x
	if avto: avto_qoy(false)
	var c := Vector2.ZERO
	var m := Vector2.ZERO
	for g: Guruh in biz: c += g.mar / biz.size()
	for g: Guruh in ular: m += g.mar / ular.size()
	tak = k
	tak_o = [c, (m - c).normalized() if m.distance_to(c) > 1.0 else Vector2(0, -1), m]
	for g: Guruh in biz:
		g.hol = "reja"
		g.amr = "reja"
		g.buyurt = null
		g.nishon = null
		g.zaxira = false
		g.langar = g.mar
		g.saf = 0
	O.chal("karnay", 0.7, 1.05)
	O.gap("temur", ["Saf tuzing!"])
	hud.xabar("%s: %s" % [Taktika.T[k][0], "saf tuzilyapti"], true)
	tak_q = -1
	_tak_keyingi()
	return ""

func _tak_keyingi() -> void:
	tak_q += 1
	tak_t = 0.0
	tak_k = 0.0
	tak_r = Taktika.qadam(tak, tak_q, _tak_guruh(), tak_o[0], tak_o[1], tak_o[2])
	if tak_r.is_empty(): # reja tugadi: hamma birdan uradi
		var t := tak
		for g: Guruh in _tak_guruh():
			if g.amr != "reja": continue
			g.hol = "hujum"
			g.amr = ""
			g.qol = vaqt + 8.0
			if g.tur == "kamonchi": g.hol = "kut"
			else: _hayqir(g, 2)
			if t == "pona" and g.saf == 3: g.tartib = 1.0
		_tak_tugat()
		O.chal("sur", 0.8)
		O.gap("temur", ["Olg'a! Hujum!"])
		return hud.xabar("%s: hamma birdan hujumga!" % Taktika.T[t][0], true)
	for g: Guruh in tak_r.joy:
		if g.amr != "reja": continue
		g.saf = tak_r.saf.get(g, 0)
		if g.hol == "reja" or (tak == "soxta" and tak_q == 2): # chekinish bosqichi jangdagilarni ham qaytaradi
			g.hol = "reja"
			g.langar = g.mar
			g.vaqt = 0.0
			g.yol = PackedVector2Array([g.mar, tak_r.joy[g]])
			_tasma(g)
	if tak == "soxta" and tak_q == 2: hud.xabar("Chekiningiz: ortimizdan kelsin!", true)

func _taktika_yur(dt: float) -> void:
	if tak == "": return
	tak_t += dt
	var biz := _tak_guruh().filter(func(g): return g.hol == "reja")
	if biz.is_empty(): return _tak_tugat()
	var eng := 0.0 # eng ortda qolgan guruhning yo'li: qolganlar sekinlab, hamma bir vaqtda yetadi
	var tez := 99.0
	for g: Guruh in biz:
		if not tak_r.joy.has(g): continue
		eng = maxf(eng, g.mar.distance_to(tak_r.joy[g]))
		tez = minf(tez, (PIYODA_TEZ if g.piyoda else TEZ[g.tur]) * 0.85)
	if tak == "soxta": tez = 7.0
	for g: Guruh in biz:
		if not tak_r.joy.has(g): continue
		var j: Vector2 = tak_r.joy[g]
		if eng > 0.5 and g.langar.distance_to(g.mar) < 10.0: g.langar = g.langar.move_toward(j, tez * clampf(g.mar.distance_to(j) / eng, 0.25, 1.0) * dt)
		if g.langar.distance_to(j) > 5.0 and not (tak == "soxta" and tak_q == 2): g.qara = g.qara.slerp((j - g.langar).normalized(), minf(1.0, 2.0 * dt)).normalized()
	if tak_r.has("charx"): # kamonchilar doira bo'ylab chopadi
		var x: Array = tak_r.charx
		for i in x[2].size():
			var g: Guruh = x[2][i]
			if g.tirik == 0 or g.hol != "reja": continue
			var b: float = tak_t * 0.5 + TAU * i / x[2].size()
			g.langar = x[0] + Vector2.from_angle(b) * x[1]
			g.qara = Vector2.from_angle(b + PI / 2.0)
	if eng < 9.0: tak_k += dt
	if (eng < 9.0 and tak_k >= tak_r.kut) or tak_t > 26.0 + tak_r.kut: _tak_keyingi()

func _tak_tugat() -> void:
	if tak == "": return
	tak = ""
	tak_r = {}
	for g in guruh:
		if g.tomon or g.husayn: continue
		if g.saf == 3: g.saf = 0
		if g.amr == "reja": g.amr = ""
		if g.hol == "reja": g.hol = "kut"
		g.yol.clear()
		_tasma(g)

func taktika_oyna() -> void: # saflar va taktikalar: vaqt to'xtab turadi
	if bosqich != "jang": return
	hud.toxtat()
	get_tree().paused = true
	var o := Ui.oyna(ui, "Saf va taktika")
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	var yop := func():
		get_tree().paused = false
		o[0].queue_free()
	var q := Ui.qator(8)
	o[1].add_child(q)
	for i in 3: q.add_child(Ui.tugma(["Oddiy saf", "Halqa", "Qalqon devor"][i], func():
		yop.call()
		saf_qoy(i), 276))
	var biz := _tak_guruh()
	for k: String in Taktika.T:
		var x := "Devorli shaharda ishlamaydi" if qm else Taktika.yaroqli(k, biz)
		var b := Ui.lenta(Taktika.T[k][0], func():
			yop.call()
			taktika(k), 844, x if x else Taktika.T[k][1])
		b.disabled = x != ""
		if x: b.modulate = Color(1, 1, 1, 0.5)
		o[1].add_child(b)
	var s := salvo_sabab()
	var bs := Ui.lenta("O'q yomg'iri", func():
		yop.call()
		salvo(), 844, s if s else "Hamma kamonchi bir nishonga uch marta baravar otadi.")
	bs.disabled = s != ""
	if s: bs.modulate = Color(1, 1, 1, 0.5)
	o[1].add_child(bs)
	o[1].add_child(Ui.tugma("Yopish", yop, 844))

var salvo_v := -99.0 # oxirgi o'q yomg'iri vaqti
func _salvo_guruh() -> Guruh: # eng yaqin otib yetsa bo'ladigan dushman guruhi: devor ustidagilar ham
	var r: Guruh
	var km := guruh.filter(func(g): return g.tomon == 0 and g.tur == "kamonchi" and g.tirik > 0 and g.hol != "qoch")
	var eng := 62.0 if not yer.xira() else 44.0
	for g in guruh:
		if g.tomon != 1 or g.tirik == 0 or g.hol in ["qoch", "betaraf"]: continue
		for m: Guruh in km:
			if m.mar.distance_to(g.mar) < eng:
				eng = m.mar.distance_to(g.mar)
				r = g
	return r

func salvo_sabab() -> String: # bo'sh bo'lsa mumkin
	if not guruh.any(func(g): return g.tomon == 0 and g.tur == "kamonchi" and g.tirik > 0 and g.hol != "qoch"): return "Kamonchi guruhi yo'q"
	if vaqt < salvo_v + 25.0: return "Sadoqlar to'ldirilyapti: %d soniya" % ceili(salvo_v + 25.0 - vaqt)
	return "" if _salvo_guruh() else "Dushman otib yetmaydigan joyda"

func salvo() -> void:
	if salvo_sabab(): return
	salvo_v = vaqt
	var d := _salvo_guruh()
	O.chal("karnay", 0.6, 1.2)
	hud.xabar("O'q yomg'iri!", true)
	for n in 3:
		for a in hamma:
			if a.g.tomon != 0 or a.g.tur != "kamonchi" or a.olim >= 0.0 or a.tom > 1 or a.p.distance_to(d.mar) > 80.0: continue
			var b := d.a[randi() % d.a.size()]
			if b.olim >= 0.0: continue
			var t := a.p.distance_to(b.p) / 30.0
			a.zarba = 0.01
			a.kut = 2.6
			_oq(a.p, b.p + b.v * t + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (0.8 + t), t + randf() * 0.25, 11.0, 0, false, a.h, b.h, a)
		O.chal("kamon", 1.0, 0.85)
		await get_tree().create_timer(1.3, false).timeout
		if bosqich != "jang" or d.tirik == 0: return

func saf_qoy(s := -1) -> void: # oddiy, halqa, qalqon devor; -1 navbatdagisi. Saf turib kutilganda kuchga kiradi
	if s < 0:
		for g in guruh: if g.tomon == 0 and not g.husayn: s = g.saf
		s = (s + 1) % 3
	for g in guruh: if g.tomon == 0 and not g.husayn: g.saf = s
	_buyruq("kut")
	if s: O.gap("temur", [["Halqa bo'ling!", "Qalqon devor! Jips turing!"][s - 1]])
	hud.xabar(["Oddiy saf", "Halqa: orqadan hujum qilib bo'lmaydi", "Qalqon devor: old tomoni mustahkam"][s], true)

func _chang_tayyorla() -> void:
	var rm := Gradient.new() # paydo bo'lib, erib ketadi
	rm.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
	var dog := GradientTexture2D.new()
	dog.fill = GradientTexture2D.FILL_RADIAL
	dog.fill_from = Vector2(0.5, 0.5)
	dog.fill_to = Vector2(1.0, 0.5)
	dog.width = 64
	dog.height = 64
	dog.gradient = Gradient.new()
	dog.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	for i in 11: # oxirgi uchtasi qulagan devor changi
		var c := CPUParticles3D.new()
		c.one_shot = true
		c.emitting = false
		c.explosiveness = 0.95
		c.amount = 8
		c.lifetime = 0.8
		c.direction = Vector3.UP
		c.spread = 60.0
		c.initial_velocity_min = 0.6
		c.initial_velocity_max = 2.6
		c.gravity = Vector3(0, -1.2, 0)
		c.scale_amount_min = 0.6
		c.scale_amount_max = 1.5
		c.color_ramp = rm
		var s := QuadMesh.new()
		s.size = Vector2.ONE * (0.32 if yer.namlik > 0.5 else 0.7)
		var m := StandardMaterial3D.new()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = dog
		m.albedo_color = Color(0.24, 0.2, 0.15, 0.4) if yer.namlik > 0.5 else Color(0.62, 0.54, 0.41, 0.28)
		if i >= 8:
			m.albedo_color = Color(0.6, 0.5, 0.38, 0.42)
			c.amount = 22
			c.lifetime = 2.6
			c.initial_velocity_max = 6.0
			c.gravity = Vector3(0, 0.25, 0)
			c.damping_min = 2.0
			c.damping_max = 3.0
		s.material = m
		c.mesh = s
		add_child(c)
		chang.append(c)

func _sochil(p: Vector2, past := false) -> void:
	var c := chang[chang_i]
	chang_i = (chang_i + 1) % 8
	c.position = Vector3(p.x, yer.bal(p.x, p.y) + (0.15 if past else 1.5), p.y)
	c.restart()

func _tutun(p: Vector2, b: float, y := -1.0) -> void:
	var c := chang[8 + tutun_i]
	tutun_i = (tutun_i + 1) % 3
	c.position = Vector3(p.x, y if y >= 0.0 else yer.bal(p.x, p.y) + b, p.y + 1.5)
	c.scale_amount_min = b
	c.scale_amount_max = b * 2.4
	c.restart()

# ---------- Tepadan 2D ko'rinish: buyruqni jang vaqtida o'zgartirish ----------
func _sakra() -> void:
	if th > 0.0 or tolim >= 0.0 or tmin_y: return
	if tpiy: # piyodada: joystik tomonga chap beradi
		if tchap <= -0.6:
			tchap = 0.32
			tv = (hud.joy.rotated(-kyon).normalized() if hud.joy.length() > 0.12 else Vector2(sin(tyon), cos(tyon))) * 9.5
			O.chal("siltash", 0.5, 0.7)
		return
	thv = 4.7 + tv.length() * 0.07
	th = 0.01

func avto_qoy(b: bool) -> void:
	avto = b
	for g in guruh:
		if b:
			g.qol = -1.0
			g.amr = ""
	hud.xabar("Avto: jangni lashkarboshilaringiz boshqaradi" if b else "Boshqaruv yana sizda", true)

func tepadan(b: bool) -> void:
	if bosqich != "jang" or b == tepa: return
	tepa = b
	hud.toxtat()
	yer.muhit.fog_enabled = not b
	if yer.yomgir: yer.yomgir.visible = not b
	if b: yer.qor.hide()
	else: yer.fasl_qoy()
	yaq = 0.0
	tep_m = Vector2.ZERO
	tep_b = 0.0
	barmoq.clear()
	kam.h_offset = 0.0
	kam.v_offset = 0.0
	for g in guruh:
		if b and g.tomon == 0 and g.hol == "yol": _tasma(g)
		elif g.tasma: g.tasma.hide()
	if not b:
		tepa_ui.queue_free()
		tanlangan = null
		chizyapti = false
		return _kamera(1.0)
	_tepa_kamera()
	_tepa_ui()

func _tepa_kamera() -> void: # uzoqda tekis xarita, yaqinlashgan sari pastlab, ufqqa qarab egiladi
	kam.fov = lerpf(40.0, 52.0, yaq)
	tep_m = tep_m.clamp(-Vector2(130, 120), Vector2(130, 120))
	var a := lerpf(PI / 2.0 - 0.001, deg_to_rad(20.0), smoothstep(0.12, 1.0, yaq))
	var d := 294.0 * pow(0.062, yaq)
	var q := Vector3(tep_m.x, yer.bal(tep_m.x, tep_m.y) * yaq + 1.5 * yaq, tep_m.y)
	var k := q + Vector3(0, sin(a), cos(a)).rotated(Vector3.UP, tep_b) * d
	k.y = maxf(k.y, yer.bal(k.x, k.z) + 2.5)
	kam.look_at_from_position(k, q, Vector3.FORWARD.rotated(Vector3.UP, tep_b) if a > 1.5 else Vector3.UP)
	yer.muhit.fog_enabled = yaq > 0.55
	if yer.yomgir: yer.yomgir.visible = yaq > 0.55

func _tepa_barmoq(e: InputEvent) -> void: # bir barmoq: guruhga yo'l yoki surish; ikki barmoq: yaqinlashtirish
	if e is InputEventScreenTouch:
		if e.pressed:
			barmoq[e.index] = e.position
			if barmoq.size() == 1: _tepa_bos(_yer_nuqta(e.position))
			elif chizyapti:
				chizyapti = false
				if tanlangan.hol != "yol": tanlangan.yol.clear()
		else:
			barmoq.erase(e.index)
			_tepa_qoy()
	elif e is InputEventScreenDrag and barmoq.has(e.index):
		if barmoq.size() == 1:
			var p := _yer_nuqta(e.position)
			if chizyapti:
				if tanlangan.yol[-1].distance_to(p) > 4.0 and tanlangan.yol.size() < 90: tanlangan.yol.append(p)
				_tasma(tanlangan)
			else: tep_m += _yer_nuqta(barmoq[e.index]) - p
		else:
			for i: int in barmoq:
				if i == e.index: continue
				var o: Vector2 = barmoq[i]
				var m := _yer_nuqta((o + e.position) * 0.5) # barmoqlar orasidagi joy o'rnida qolsin
				yaq = clampf(yaq + log(maxf(30.0, e.position.distance_to(o)) / maxf(30.0, barmoq[e.index].distance_to(o))) / 2.6, 0.0, 1.0)
				tep_b += wrapf((e.position - o).angle() - (barmoq[e.index] - o).angle(), -PI, PI) # barmoqlar burilsa, xarita ham buriladi
				_tepa_kamera()
				tep_m += m - _yer_nuqta((o + e.position) * 0.5)
				break
		barmoq[e.index] = e.position
		_tepa_kamera()

func _tepa_ui() -> void:
	tepa_ui = Control.new()
	tepa_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	tepa_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(tepa_ui)
	var bl := Control.new()
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl.draw.connect(func(): _belgilar(bl))
	tepa_ui.add_child(bl)
	var yonlar: Array[VBoxContainer] = []
	for i in 2: # maydondan tashqarisini yopuvchi ikki yon taxta
		var p := PanelContainer.new()
		p.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE if i else Control.PRESET_LEFT_WIDE)
		p.custom_minimum_size.x = maxf(196.0, (ui.size.x - ui.size.y * 1.29) / 2.0)
		p.grow_horizontal = Control.GROW_DIRECTION_BEGIN if i else Control.GROW_DIRECTION_END
		p.add_theme_stylebox_override("panel", Ui.quti(Color(0.03, 0.06, 0.14, 0.96), Ui.OLTIN, 2, 12))
		tepa_ui.add_child(p)
		var v := Ui.ustun(8)
		p.add_child(v)
		yonlar.append(v)
	var tl := {} # guruh -> tugma
	yonlar[0].add_child(Ui.yozuv("Guruhlarim", 24, Ui.OLTIN))
	for g in guruh:
		if g.tomon or g.husayn: continue
		var b := Ui.tugma("", func(): tanlangan = g if tanlangan != g else null, 160)
		b.add_theme_font_size_override("font_size", 18)
		b.clip_text = false
		tl[g] = b
		yonlar[0].add_child(b)
	yonlar[0].add_child(Ui.matn("Guruhdan yo'l chizing yoki guruhni tanlab, dushmanga bosing. Bo'sh joydan sursangiz, xarita suriladi. Ikki barmoq: yaqinlashtirish va burish.", 160, 17))
	var kim := Ui.matn("", 160, 19)
	yonlar[1].add_child(kim)
	for x: Array in [["Hujum", "hujum"], ["Turib himoya", "kut"], ["Menga ergash", "ergash"], ["Chekin", "chekin"]]:
		yonlar[1].add_child(_kichik(x[0], func(): _buyruq(x[1], tanlangan)))
	yonlar[1].add_child(_kichik("Taktika", taktika_oyna))
	var av := _kichik("", func(): avto_qoy(not avto))
	yonlar[1].add_child(av)
	var tz := _kichik("", func(): sur = {0.25: 1.0, 1.0: 0.0, 0.0: 0.25}[sur])
	yonlar[1].add_child(tz)
	yonlar[1].add_child(_kichik("Jangga qaytish", func(): tepadan(false)))
	var yangila := func():
		bl.queue_redraw()
		kim.text = "Buyruq: " + (tanlangan.nom if tanlangan else "hammaga")
		av.text = "Avto: yoniq" if avto else "Avto: o'chiq"
		tz.text = {0.25: "Vaqt: sekin", 1.0: "Vaqt: odatdagi", 0.0: "Vaqt: to'xtagan"}[sur]
		for g: Guruh in tl:
			tl[g].text = "%s: %d\n%s" % [g.nom, g.tirik * bir, {"kut": "turibdi", "yol": "yo'lda", "hujum": "hujumda", "chekin": "chekinyapti", "ergash": "ergashyapti", "qoch": "qochyapti", "devor": "devorga chiqyapti", "yoq": "yo'q"}.get(g.hol, "")]
			tl[g].modulate = Color(1.0, 0.85, 0.5) if g == tanlangan else (Color.WHITE if not g.hol in ["yoq", "qoch"] else Color(1, 1, 1, 0.5))
	yangila.call()
	var soat := Timer.new()
	soat.wait_time = 0.05
	soat.autostart = true
	soat.timeout.connect(yangila)
	tepa_ui.add_child(soat)

func _kichik(m: String, ish: Callable) -> Button:
	var b := Ui.tugma(m, ish, 160)
	b.add_theme_font_size_override("font_size", 20)
	return b

func _tepa_bos(p: Vector2) -> void: # o'z guruhi: tanlash va yo'l chizish; dushman: tanlangan guruhga nishon
	var eng := 15.0
	var top: Guruh
	for g in guruh:
		if g.tirik > 0 and not g.husayn and not g.hol in ["qoch", "yoq"] and g.mar.distance_to(p) < eng:
			eng = g.mar.distance_to(p)
			top = g
	if not top: return
	if top.tomon == 0:
		tanlangan = top
		chizyapti = true
		top.yol = PackedVector2Array([top.mar])
	elif tanlangan and not tanlangan.hol in ["qoch", "yoq"]:
		_buyruq("hujum", tanlangan)
		tanlangan.nishon = top
		tanlangan.buyurt = top

func _tepa_qoy() -> void: # barmoq ko'tarildi: chizilgan yo'l kuchga kiradi
	if chizyapti and tanlangan and tanlangan.yol.size() > 1 and not tanlangan.hol in ["qoch", "yoq"]:
		tanlangan.langar = tanlangan.mar
		tanlangan.hol = "yol"
		tanlangan.amr = "kut"
		tanlangan.joyi = tanlangan.yol[-1]
		tanlangan.nishon = null
		tanlangan.vaqt = 0.0
		tanlangan.qol = vaqt + 40.0
		O.chal("karnay", 0.5, 1.1)
	chizyapti = false

func _temur_avto() -> Vector2: # avto: Temur eng kuchli guruh ortida yuradi, yaqin dushmanni o'zi uradi, yarador bo'lsa chetlanadi
	var eng := _eng_yaqin(34.0)
	if eng:
		var f := eng.p - tp
		if tjon < 35.0: return -f.normalized()
		if f.length() < 4.5: zarba_ber()
		elif mol and toq > 0: kamon_ot()
		if f.length() < 13.0: return f.normalized() * (1.0 if f.length() > 3.0 else 0.2)
	var g: Guruh
	for q: Guruh in _jangovar(0): if not q.husayn and (not g or _kuchi(q) > _kuchi(g)): g = q
	if not g: return Vector2.ZERO
	var m := g.mar - g.qara * 11.0 - tp
	return m.normalized() * clampf(m.length() / 8.0, 0.0, 1.0) if m.length() > 3.0 else Vector2.ZERO

func _kamera(dt: float) -> void:
	var sez: float = 0.004 * H.s.sezgir
	kbur += ksurish
	var bu := kbur * (1.0 - exp(-22.0 * dt))
	kbur -= bu
	kyon -= bu.x * sez
	kqiya = clampf(kqiya + bu.y * sez * 0.6, -0.25, 1.15)
	kqol = 4.0 if ksurish.length() > 0.5 or hud.kam_b >= 0 else kqol - dt # qo'shinga bemalol qarab olish uchun kamera darrov qaytmaydi
	if kqol < 0.0:
		kqiya = lerpf(kqiya, 0.0, minf(1.0, 1.5 * dt))
		var eng := _eng_yaqin(14.0)
		if eng and tolim < 0.0: # jang ichida kamera dushmanni ko'rsatib turadi
			kyon = lerp_angle(kyon, atan2(tp.x - eng.p.x, tp.y - eng.p.y), minf(1.0, 1.6 * dt))
		elif tv.length() > 2.0:
			var fr := wrapf(tyon - kyon, -PI, PI)
			# joystik orqaga tortilganda kamera aylanib ketmasin
			if absf(fr) < 2.2: kyon += fr * minf(1.0, 1.8 * dt)
	ksurish = Vector2.ZERO
	var tp := self.tp # Temur yiqilsa, kamera qo'shinni olib ketayotgan sarkardaga o'tadi
	if tolim >= 1.0 and _boshliq(kuzat): kuzat = kuzat.lerp(_boshliq(kuzat).p, minf(1.0, 1.8 * dt))
	elif tolim < 1.0: kuzat = tp
	tp = kuzat
	var f := Vector2(-sin(kyon), -cos(kyon))
	oyoq = move_toward(oyoq, 1.0 if tpiy else 0.0, 1.6 * dt)
	var kd := lerpf(4.9, 3.6, oyoq) * kuz
	var k := tp - f * kd * cos(kqiya) + f.orthogonal() * -0.85
	if qm and not tdev: k = qm.tosiq(tp, k)
	k = yer.tos.itar(k, 0.4)
	var y: float = maxf(yer.bal(tp.x, tp.y) + tdevh + th * 0.5 + 2.95 - 0.85 * oyoq + (kd - 0.4) * sin(kqiya) + (kuz - 1.0) * 1.1, yer.bal(k.x, k.y) + 0.9)
	var ay := minf(1.0, dt * (2.2 if vaqt < 2.2 else 15.0))
	kam.position = kam.position.lerp(Vector3(k.x, y, k.y), ay)
	kam.fov = lerpf(kam.fov, 58.0 + tv.length() * 0.9, minf(1.0, 3.0 * dt))
	var tik := smoothstep(0.35, 0.9, kqiya) # tikroq qaralsa, Temur o'rtada
	var q := tp + (f * 8.0 + f.orthogonal() * -0.5) * (1.0 - tik * 0.9)
	var t := Transform3D(Basis(), kam.position).looking_at(Vector3(q.x, yer.bal(tp.x, tp.y) + tdevh + th * 0.5 + 1.75 - 0.6 * oyoq - 3.0 * kqiya * (1.0 - tik), q.y))
	kam.basis = Basis(kam.basis.get_rotation_quaternion().slerp(t.basis.get_rotation_quaternion(), ay))
	if H.s.kamera == 3 and tolim < 0.0: # Temurning ko'zi bilan
		var fk := Vector2(-sin(tyon), -cos(tyon)) * lerpf(0.3, 0.2, oyoq)
		kam.position = Vector3(tp.x + fk.x, yer.bal(tp.x, tp.y) + tdevh + th + lerpf(2.5, 1.72, oyoq) + (qm.tepa(tp) if qm and not tdev else 0.0), tp.y + fk.y)
		kam.basis = Basis.from_euler(Vector3(-kqiya * 0.8 - 0.2, kyon, 0))
	ktitra = maxf(0.0, ktitra - dt * 2.5)
	kam.h_offset = randf_range(-1, 1) * ktitra * 0.12
	kam.v_offset = randf_range(-1, 1) * ktitra * 0.12 + sin(tfaza * TAU) * 0.02 * minf(1.0, tv.length() / 8.0)

# ---------- Asosiy sikl ----------
func _exit_tree() -> void: # askar va guruh bir-birini ushlab turadi: uzilmasa, har jangdan keyin hammasi xotirada qolib ketadi
	orqa_kut = false
	kut()
	for a in hamma: a.nish = null
	for g in guruh:
		g.nish = null
		g.nishon = null
		g.a.clear()

func _process(dt: float) -> void:
	kut()
	dt = minf(dt, 0.05)
	kadr += 1
	oy = 12 if Engine.max_fps > 90 else 6
	if bosqich == "reja": return _askarlar(dt)
	if tepa: dt *= sur
	vaqt += dt
	PhysicsServer3D.space_set_active(get_world_3d().space, not tepa or sur > 0.0)
	if tepa and sur == 0.0: return _askarlar(0.0) # vaqt to'xtagan: faqat chizamiz
	if bosqich == "jang": tkr.yoz(dt)
	if kadr % (oy - 1) == 0: _panjara()
	_taktika_yur(dt)
	_guruhlar(dt)
	if kadr % (oy * 15 / 2) == 0:
		_aql(1)
		_aql(0)
	_temur(dt)
	if not tepa: _kamera(dt)
	_askarlar(dt)
	_oqlar(dt)
	tut.yur(dt)
	if ish and bosqich == "jang": ish.yur(dt)
	if bin and bosqich == "jang": bin.yur(dt)
	if qm: qm.yur(dt, bosqich == "jang")
	if lsh: lsh.yur(dt)
	if joy.ob == "yomgir":
		momaq -= dt
		if momaq < 0.0:
			momaq = randf_range(9.0, 18.0)
			yer.chaqmoq = 1.0
			O.chal("momaqaldiroq", 0.8)
	if bosqich == "jang" and kadr % 20 == 0: _tekshir()

func nishon_qoy() -> void: # manjaniqlar Temur qarayotgan devorga uradi
	var f := Vector2(-sin(kyon), -cos(kyon))
	var x := tp.x + f.x * (Qamal.ZD - tp.y) / f.y if f.y < -0.15 else tp.x
	qm.nishon = Qamal.bolak(clampf(x, -98, 98))
	O.chal("karnay", 0.4, 1.4)

func kuch(tomon: int) -> float:
	var n := 0.0
	var b := 0.0
	for g in guruh:
		if g.tomon == tomon and not g.husayn:
			b += g.hajm
			if g.hol != "qoch": n += g.tirik + (g.orqa if g.tirik else 0)
	return n / maxf(1.0, b)

func _tekshir() -> void:
	if ish and kuch(0) > 0.0:
		if ish.holat(): tamom(ish.holat() > 0)
		return
	if kuch(1) <= 0.0 and (not bin or bin.tugadi()): tamom(true)
	elif kuch(0) <= 0.0 and (tolim >= 0.0 or vaqt > 3.0): tamom(false)

func _chekinish_oynasi(sarlavha := "To'xtab turish") -> void:
	get_tree().paused = true
	var o := Ui.oyna(ui, sarlavha)
	o[0].process_mode = Node.PROCESS_MODE_ALWAYS
	var yop := func():
		get_tree().paused = false
		o[0].queue_free()
	o[1].add_child(Ui.matn("Hozir chekinsangiz, bu mag'lubiyat hisoblanadi, lekin tirik askarlaringiz saqlanib qoladi.", 520))
	o[1].add_child(Ui.tugma("Jangni davom ettirish", yop, 520))
	o[1].add_child(Ui.tugma("Sozlamalar", func(): preload("res://kod/sozlama.gd").och(o[0]), 520))
	o[1].add_child(Ui.tugma("Chekinish", func():
		yop.call()
		tamom(false), 520))

func tamom(galaba: bool) -> void:
	if bosqich != "jang": return
	if tepa: tepadan(false)
	bosqich = "tamom"
	qalqon = false
	hud.joy = Vector2.ZERO
	hud.hide()
	O.chal("karnay", 0.9, 1.1 if galaba else 0.8)
	if galaba: O.chal("sur", 0.9)
	O.fonlar({"yomgir": 0.25 if joy.ob == "yomgir" else 0.0, "yurish": 0.8 if galaba else 0.45})
	if safim.is_empty(): for k: String in H.TURLAR: safim[k] = int(H.s[k]) # mashqlar o'z qo'shinini o'zi yig'adi
	var n := {"galaba": galaba, "otliq": 0, "kamonchi": 0, "nayzachi": 0, "qalqonchi": 0, "yaralandi": tolim >= 0.0, "dushman": 0}
	for g in guruh:
		var ul := g.bosh / float(g.hajm) # to'ldiruvchilar bilan birga hisoblangan ulush
		if g.tomon == 1: n.dushman += int((g.tirik + g.ketgan + g.orqa) * ul)
		if g.tomon == 0 and not g.husayn: n[g.xil if g.xil else g.tur] += int((g.ketgan * 0.8 + (g.tirik + g.orqa) * (1.0 if g.hol != "qoch" else 0.8)) * ul) # qochganlarning ko'pi keyin qaytib keladi
		if galaba and g.tomon == 1 and g.hol != "yoq": g.hol = "qoch"
	if bir > 1.0: # butun qo'shin maydondagidek yo'qotish ko'radi
		for k: String in H.TURLAR: n[k] = mini(safim[k], int(n[k] / float(maxi(1, _maydonga(safim[k]))) * safim[k]))
		n.dushman = mini(dushman_jami, int(n.dushman * bir))
	if not qm and not avto and dushman_jami >= 15: # dushmanlar usulingizni eshitadi
		var u := "kamon" if H.s.kamonchi > H.s.otliq else ("hujum" if hujum_v >= 0.0 and hujum_v < 14.0 else ("kut" if hujum_v < 0.0 or hujum_v > 30.0 else "aralash"))
		H.s.usul[u] = int(H.s.usul.get(u, 0)) + 1
		if H.s.usul.values().reduce(func(a, b): return a + b) > 8: for k: String in H.s.usul: H.s.usul[k] = int(H.s.usul[k]) / 2 # eskisi unutiladi
	for a: Askar in hamma:
		if a.kim < 0 or a.g.tomon != 0: continue
		if galaba: H.tajriba(a.kim, 0.3)
		H.daftar_yoz(H.sarkarda_nomi(a.kim), joy.nom, galaba, a.yiqitgan, "yaralanib safdan chiqdi" if a.olim >= 0.0 else "guruhi chekindi" if a.g.hol == "qoch" else "",
			hamma.reduce(func(n: int, b: Askar): return n + (b.yiqitgan if b.g == a.g and b != a else 0), 0))
	n.yarador = qutqar
	n.otliq = mini(int(safim.otliq), n.otliq + int(qutqar * bir * (1.0 + Shaxs.foyda("dovud", 0.5)))) # qutqarilgan yaradorlar safga qaytadi
	var r: Dictionary = H.yakunla(param.joy, n) if not ish else H.qamal_ishi(param.joy, param.ish, galaba, n, safim, dushman_jami - int(n.dushman))
	r.jasur = _jasurlar(galaba)
	await get_tree().create_timer(2.2).timeout
	_natija(galaba, n, r)

func _jasurlar(galaba: bool) -> Array: # kuzatuvdagilar va shu jangda eng ko'p hissa qo'shgan yangi askarlar yozib qo'yiladi
	var l := []
	var yangi: Array = []
	for a: Askar in hamma:
		if a.g.tomon != 0 or a.g.husayn or a.g.xil or a.kim >= 0: continue
		if a.jas or (a.hissa >= 5.0 and a.olim < 0.0 and a.g.hol != "qoch"): (l if a.jas else yangi).append(a)
	yangi.sort_custom(func(x, y): return x.hissa > y.hissa)
	return H.jasorat(joy.nom, (l + yangi.slice(0, 3)).map(func(a: Askar):
		var ish := a.ish.duplicate()
		if a.yiqitgan and not "bir jangda besh dushmanni yiqitdi" in ish: ish.append("%d dushmanni yiqitdi" % a.yiqitgan)
		var qochdi := a.g.hol == "qoch" and a.olim < 0.0
		if qochdi: ish.append("guruhi bilan chekindi")
		return {"x": a.jas, "tur": a.g.tur, "ball": maxf(0.0, a.hissa * 1.6 + (2.0 if galaba else 1.0) - (4.0 if qochdi else 0.0)), "yiqitgan": a.yiqitgan, "ish": ish, "halok": a.olim >= 0.0 and randf() < 0.35}), galaba) # yiqilganlarning ko'pi yarador bo'lib tirik qoladi

func _natija(galaba: bool, n: Dictionary, r: Dictionary) -> void:
	if not oddiy and tolim < 0.0 and (galaba or int(r.yoqotish) > 0): O.gap("temur", ["G'alaba! Yurt sizdan rozi bo'lsin!" if galaba else "[sigh] Yana shuncha yigit yotibdi..."])
	var o := Ui.oyna(ui, "G'ALABA" if galaba else "MAG'LUBIYAT")
	var v: VBoxContainer = o[1]
	var t := "Yo'qotish: %d askar\n" % r.yoqotish
	if galaba: t += "O'lja: %d oltin%s" % [r.oltin, " (yarmi Husaynga ketdi)" if H.s.ittifoq else ""]
	else: t += "Lekin bu oxiri emas. Kuch yig'ib, qaytib kelasiz."
	if r.has("matn"): t = "Yo'qotish: %d askar\n%s" % [r.yoqotish, r.matn]
	if r.olindi and not r.has("matn"): t += "\n%s endi sizniki! Har kuni %d oltin boj keladi, %d otliq safingizga qo'shildi." % [joy.nom, H.shahar_boji(param.joy), H.SAFGA]
	elif r.qoldi and not r.has("matn"): t += "\nQal'ada yana %d himoyachi qoldi. Yana hujum qilish kerak." % r.qoldi
	if n.yaralandi: t += "\nYaralandingiz: tuzalishga vaqt ketdi."
	if r.ketdi: t += "\nMaosh yetmadi: %d askar tashlab ketdi." % r.ketdi
	if r.get("jasur", []): t += "\nJasurlar: " + " ".join(r.jasur.slice(0, 3))
	var zo := [["Siz", men_yiq]] # shu jangda eng ko'p yov yiqitganlar
	for a: Askar in hamma: if a.g.tomon == 0 and a.yiqitgan and (a.kim >= 0 or a.jas): zo.append([H.sarkarda_nomi(a.kim) if a.kim >= 0 else a.jas.ism, a.yiqitgan])
	zo.sort_custom(func(x, y): return x[1] > y[1])
	t += "\nYiqitgan dushmani: " + ", ".join(zo.slice(0, 5).map(func(x): return "%s %d" % x))
	v.add_child(Ui.matn(t, 640, 25))
	var kq: Array = Boblar.tugat(param.bob, galaba) if param.has("bob") else ["dunyo", {}]
	if param.has("bob") and galaba: v.add_child(Ui.yozuv("Bob tugadi: %s" % Boblar.B[param.bob].nom, 25, Ui.OLTIN))
	var ket := func():
		if ish: H.qamal_q = [param.joy, r.matn]
		H.asosiy.och(kq[0], kq[1])
	if tkr and tkr.k.size() > 20: v.add_child(Ui.tugma("Jangni qayta ko'rish", func(): tkr.och(ui), 640))
	if r.asir > 0:
		v.add_child(Ui.yozuv("%d asir tushdi. Nima qilasiz?" % r.asir, 26, Ui.OLTIN))
		var q := Ui.qator()
		v.add_child(q)
		for x: Array in [["Safimga qo'shaman", "qosh"], ["Qo'yib yuboraman\n(munosabat +15)", "qoyib"], ["To'lov olaman\n(+%d oltin)" % (r.asir * 9), "tolov"]]:
			q.add_child(Ui.tugma(x[0], func():
				H.asirlar(x[1], r.asir, r.davlat)
				ket.call(), 215))
	else: v.add_child(Ui.tugma("Yo'lda davom etish", ket, 640))
