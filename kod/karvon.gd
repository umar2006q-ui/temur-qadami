extends RefCounted
# Karvonlar: Temur ko'rmasa ham shahardan shaharga haqiqiy yo'lda yuradi. Mol kelsa narx tushadi, karvon talansa qimmatlashadi. Temurning yonida ular jonli ko'rinadi (kod/dunyo.gd), hammasi xaritada.
# s.karvon: [{id, dan, ga, m (mol), son (tuya), u (yo'lda bosgan metri), hol "yol"|"tur", t (yana necha soat turadi), r (nechanchi yo'li), soq (Temur bergan soqchilar), ozim (Temurning moli, dona)}]
# s.ombor: "shahar:mol" -> -1 kamchil .. 1 to'la
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const Bozor = preload("res://kod/bozor.gd")
const IPAK := ["xonbaliq", "chanan", "lanchjou", "ganchjou", "dunxuan", "turfon", "qumul", "kucha", "qashqar", "xotan", "andijon", "toshkent", "samarqand", "buxoro", "termiz", "balx", "marv", "hirot", "nishopur", "urganch", "saroy", "ray", "sultoniya", "tabriz", "bagdod", "mosul", "halab", "dimashq", "trabzon", "kafa", "kostantiniya", "hurmuz", "sheroz", "isfahon", "multon", "dehli", "kobul", "bulgor", "moskva"]
const YAQIN := ["samarqand", "buxoro", "termiz", "balx", "toshkent", "andijon", "qashqar", "marv", "hirot"]
const SON := 26
const TEZ := 65.0 # metr/soat: ochiq dunyodagi 2.6 m/s bilan bir xil
static var jonli := {} # id -> true: hozir Temurning yonida, uni dunyo sahnasi yurgizadi
static var _chiz := {} # id -> [r, chiziq, uzunligi har nuqtagacha]
static var _yig := 0.0

static func _nom(k: String) -> String: return Olam.J.joy[k].nom
static func boshla() -> void: # yangi o'yin yoki eski saqlov
	if H.s.karvon.size() >= SON: return
	Olam.yukla()
	while H.s.karvon.size() < SON:
		var kv := {"id": _id(), "dan": "", "ga": (YAQIN if H.s.karvon.size() < 10 else IPAK).pick_random(), "m": "ipak", "son": randi_range(3, 6), "u": 0.0, "hol": "yol", "t": 0.0, "r": 0, "soq": 0, "ozim": 0}
		H.s.karvon.append(kv)
		yangi_yol(kv)
		kv.u = randf() * uzunlik(kv) * 0.9
static func tayyorla() -> void: # yuklash paytida: keyin kadrda qotib qolmasin
	boshla()
	for kv: Dictionary in H.s.karvon: chiziq(kv)
static func _id() -> int: return H.s.karvon.reduce(func(a, k): return maxi(a, int(k.id)), 0) + 1

static func chiziq(kv: Dictionary) -> Array: # [r, nuqtalar, har nuqtagacha metr]; shaharlarni aylanib o'tadi, darvoza yonida boshlanib tugaydi
	var c: Array = _chiz.get(int(kv.id), [])
	if c and c[0] == [kv.dan, kv.ga]: return c
	var top := Olam.yol_top(kv.dan, kv.ga)
	var l := Olam.yol_chiziq(top)
	for i in top.size(): l = Olam.aylan(l, top[i], turar(kv.dan), i == top.size() - 1)
	l.insert(0, turar(kv.dan, kv.id))
	l.append(turar(kv.ga, kv.id))
	var u := PackedFloat32Array([0.0])
	for i in range(1, l.size()): u.append(u[-1] + l[i].distance_to(l[i - 1]))
	_chiz[int(kv.id)] = [[kv.dan, kv.ga], l, u]
	return _chiz[int(kv.id)]
static func uzunlik(kv: Dictionary) -> float: return chiziq(kv)[2][-1]
static func turar(k: String, id := 0) -> Vector2: # shahar darvozasi oldida, yo'l chetida yuk tushiradi
	var e := Olam.eshik(k)
	return e - (e - Olam.joy(k)).normalized().orthogonal() * (16.0 + 11.0 * (int(id) % 3)) # bir necha karvon ustma-ust turmasin
static func joyi(kv: Dictionary) -> Vector2:
	var c := chiziq(kv)
	var i := clampi(c[2].bsearch(float(kv.u)), 1, c[1].size() - 1)
	return c[1][i - 1].lerp(c[1][i], clampf((kv.u - c[2][i - 1]) / maxf(0.01, c[2][i] - c[2][i - 1]), 0.0, 1.0))
static func kechami() -> bool: return H.s.soat > 21.0 or H.s.soat < 4.5 # kechasi gulxan yonida tunaydi

static func yangi_yol(kv: Dictionary) -> void: # yetgan shahridan qayerga nima olib borsa ko'p foyda ko'radi
	var k: String = kv.ga
	var eng := -1e9
	for i in 9:
		var g: String = (IPAK if randf() < 0.8 else Olam.J.joy.keys()).pick_random()
		var uz := Olam.joy(g).distance_to(Olam.joy(k))
		if g == k or uz < 350.0 or uz > 9000.0 or H.JOY.has(g) or int(Olam.J.joy[g].asos) <= 0 and g != "kesh": continue
		if H.s.yurish.any(func(y): return y.ga == g): continue # qamal bo'layotgan shaharga bormaydi
		for m: String in Bozor.MOL:
			var f := (Bozor.sotish(g, m) - Bozor.narx(k, m)) * randf_range(0.6, 1.4) - uz * 0.0006
			if f > eng:
				eng = f
				kv.merge({"dan": k, "ga": g, "m": m}, true)
	if kv.dan != k: kv.merge({"dan": k, "ga": "samarqand" if k != "samarqand" else "buxoro"}, true)
	kv.merge({"u": 0.0, "hol": "yol", "t": 0.0, "r": int(kv.r) + 1, "son": randi_range(3, 6)}, true)
	ombor(k, kv.m, -0.03 * kv.son)

static func yur(soat: float) -> void: # H.soat_ot() har kadrda chaqiradi
	if soat > 1.0: jonli.clear() # vaqt birdan o'tdi: karvonlar boshqa joyda
	_yig += soat
	if _yig < 0.1 or H.s.karvon.is_empty(): return
	soat = _yig
	_yig = 0.0
	var yo := 0.0 if soat < 1.0 and kechami() else soat if soat < 1.0 else soat * 16.5 / 24.0
	for kv: Dictionary in H.s.karvon.duplicate():
		if kv.hol == "tur":
			kv.t -= soat
			if kv.t <= 0.0: yangi_yol(kv)
		elif not jonli.has(int(kv.id)):
			kv.u += TEZ * yo
			if kv.u >= uzunlik(kv): yetdi(kv)

static func yetdi(kv: Dictionary) -> void:
	var nom := "%d tuya %s" % [kv.son, Bozor.MOL[kv.m][0].to_lower()]
	if int(kv.ozim):
		var x: int = int(kv.ozim) * Bozor.sotish(kv.ga, kv.m)
		H.s.oltin += x
		H.s.otliq += int(kv.soq)
		H.xabar("Karvoningiz %sga yetdi: %d ta %s sotildi, +%d oltin. Soqchilar qaytdi." % [_nom(kv.ga), kv.ozim, Bozor.MOL[kv.m][0].to_lower(), x])
		ombor(kv.ga, kv.m, 0.06 * kv.son)
		H.s.karvon.erase(kv)
		return
	if int(kv.soq):
		var x: int = int(kv.son) * 12
		H.s.oltin += x
		H.s.otliq += int(kv.soq)
		H.munosabat_ozgar(H.egasi(kv.ga), 4)
		H.xabar("Siz qo'riqlagan karvon %sga eson-omon yetdi. Savdogarlar +%d oltin berdi, soqchilar qaytdi." % [_nom(kv.ga), x])
		kv.soq = 0
	elif H.meniki(kv.ga):
		H.s.oltin += int(kv.son) * 6
		H.xabar("%s: %sdan %s keldi. Karvon boji +%d oltin." % [_nom(kv.ga), _nom(kv.dan), nom, int(kv.son) * 6])
	ombor(kv.ga, kv.m, 0.06 * kv.son)
	kv.merge({"hol": "tur", "t": randf_range(5.0, 9.0), "u": uzunlik(kv)}, true)

static func talandi(kv: Dictionary) -> void:
	ombor(kv.ga, kv.m, -0.45)
	H.s.talangan = {"kun": H.s.kun, "dan": kv.dan, "ga": kv.ga, "m": kv.m}
	if int(kv.ozim): H.xabar("Karvoningizni %s yo'lida qaroqchilar taladi: %d ta %s ketdi." % [_nom(kv.ga), kv.ozim, Bozor.MOL[kv.m][0].to_lower()])
	elif H.meniki(kv.ga) or H.meniki(kv.dan) or int(kv.soq): H.xabar("%sdan %sga ketayotgan karvon talandi. %sda %s qimmatlashdi." % [_nom(kv.dan), _nom(kv.ga), _nom(kv.ga), Bozor.MOL[kv.m][0].to_lower()])
	if int(kv.ozim): return H.s.karvon.erase(kv)
	kv.merge({"soq": 0, "ga": kv.dan, "u": 0.0, "hol": "tur", "t": 24.0}, true) # qolgani ortiga qaytib, yangi mol yig'adi
	kv.u = uzunlik(kv)

static func xavf(kv: Dictionary) -> float: # bir kunda talanish ehtimoli
	return 0.022 * (0.25 if H.meniki(Olam.yaqin_joy(joyi(kv))) else 1.0) * (0.3 if int(kv.soq) else 1.0) * (0.4 if H.qissa().boldi("yorliq", 0) else 1.0)

static func kun_otdi() -> void:
	for k: String in H.s.ombor.keys():
		H.s.ombor[k] = float(H.s.ombor[k]) * 0.86
		if absf(H.s.ombor[k]) < 0.03: H.s.ombor.erase(k)
	for kv: Dictionary in H.s.karvon.duplicate(): if kv.hol == "yol" and not jonli.has(int(kv.id)) and randf() < xavf(kv): talandi(kv)

static func ombor(k: String, m: String, n: float) -> void:
	var q := k + ":" + m
	H.s.ombor[q] = clampf(float(H.s.ombor.get(q, 0.0)) + n, -1.0, 1.0)

const SOQCHI := 5
static func yubor(k: String, m: String) -> String: # Temur qo'lidagi molni karvon bilan qimmat shaharga yuboradi; bo'sh matn: bo'lmadi
	var n: int = int(H.s.mol.get(m, 0))
	if n < 10 or H.s.otliq < SOQCHI + 3: return ""
	var g := Bozor.qayerda(k, m)
	if g == k: return ""
	H.s.mol.erase(m)
	H.s.otliq -= SOQCHI
	H.s.karvon.append({"id": _id(), "dan": k, "ga": g, "m": m, "son": clampi(int(n / 25.0), 2, 6), "u": 0.0, "hol": "yol", "t": 0.0, "r": 0, "soq": SOQCHI, "ozim": n})
	return g
static func kun_qoldi(kv: Dictionary) -> int: return ceili((uzunlik(kv) - kv.u) / (TEZ * 16.5))
