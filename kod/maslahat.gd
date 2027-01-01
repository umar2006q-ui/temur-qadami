extends RefCounted
# Saroydagi gaplar: tayyor ssenariy emas. Har gap hozirgi sonlardan (oltin, qo'shin, yurishlar, elchilar, munosabat) hisoblab chiqariladi
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const VAZIR := {"moliya": "Xazina vaziri", "lashkar": "Lashkar vaziri", "tashqi": "Elchilar vaziri"}
# mavzu: {k: kaliti, w: muhimligi, kim, m: gapi, nega: hisobi, q: taqqoslanadigan son, narx, d: davlat, n: kerakli kishi, dn: yov kishisi, ish: [[tugma, bajaradigan ish -> xato matni]]}

static func _nom(k: String) -> String: return Olam.J.joy[k].nom
static func _dnom(d: String) -> String: return Olam.J.davlat[d].nom
static func _t(k: String, w: float, kim: String, m: String, nega: String, q := 0.0, ish := [], x := {}) -> Dictionary: return {"k": k, "w": w, "kim": kim, "m": m, "nega": nega, "q": q, "ish": ish}.merged(x)
static func bosh_sarkardalar() -> Array:
	var l: Array = H.sarkarda_lar().filter(func(i): return not H.bandmi(i))
	l.sort_custom(func(a, b): return H.mahorat(a) > H.mahorat(b))
	return l

static func mavzular() -> Array: # hozirgi vaziyatdan kelib chiqadigan hamma gap, eng muhimi birinchi
	Olam.yukla()
	var s := H.s
	var r := []
	var sar := bosh_sarkardalar()
	var otliq: int = s.otliq
	for y: Dictionary in s.yurish: # bizga qarshi yurish
		if not H.meniki(y.ga): continue
		var kun := maxi(0, int(y.kun) + int(H.YUR_KUN) - int(s.kun))
		var pos: int = H.posbon(y.ga)
		var kerak := maxi(20, int((int(y.n) * 1.2 - pos) / (1.0 + 0.1 * (H.mahorat(sar[0]) if sar else 0.0))))
		var yet: bool = pos >= int(y.n)
		var ish := []
		if sar and not yet and otliq > 25:
			var n := clampi(kerak, 20, otliq - 3)
			ish.append(["%s %d otliq bilan himoyaga borsin" % [H.sarkarda_nomi(sar[0]), n], func(): return H.yubor(sar[0], y.ga, n)])
		ish.append(["Tovon berib qaytaraylik (%d oltin)" % H.tovon_narxi(y), func(): return H.tovon(y)])
		r.append(_t("hujum:" + y.dan + y.ga, 100.0 if not yet else 45.0, "lashkar", "%s %s ustiga %d kishi bilan kelyapti, %s yetadi. Shaharda %d soqchi bor%s" % [_dnom(y.davlat), _nom(y.ga), y.n, "bugun" if kun == 0 else "%d kunda" % kun, pos, ", o'zi turib beradi." if yet else ". Yordam bormasa, shahar ketadi."],
			"Yovda %d, bizda %d kishi. Ushlab turish uchun yana %d otliq kerak, bo'sh otlig'imiz %d." % [y.n, pos, 0 if yet else kerak, otliq], int(y.n), ish, {"d": y.davlat, "n": kerak, "dn": int(y.n), "narx": H.tovon_narxi(y)}))
	for e: Dictionary in s.elchi: # javob kutayotgan elchi
		var kun: int = int(e.kun) + H.ELCHI_KUN - int(s.kun)
		var dk := H.davlat_kuchi(e.davlat)
		var olt := H.elchi_oltin(e)
		var ol: bool = {"tahdid": dk > H.jami() * 1.3 and s.oltin >= olt, "sulh": true, "tobe": true, "yordam": not e.has("yov") or H.davlat_kuchi(e.yov) < H.jami() * 2.0}.get(e.tur, true)
		var gap: String = {"tahdid": "%d oltin tovon so'rayapti. %s" % [olt, "Kuchi biznikidan ustun, to'lab vaqt yutgan ma'qul" if ol else "Kuchimiz yetadi, qo'rqib pul berish shart emas"], "sulh": "sulh uchun %d oltin beryapti, olsak yutamiz" % olt, "tobe": "o'zi bosh egib kelyapti, %d oltin o'lpon bilan" % olt,
			"yordam": "%s qarshi yordam so'rayapti. %s" % [("%sga" % _dnom(e.yov)) if e.has("yov") else "Yovga", "Bersak do'st orttiramiz" if ol else "Aralashsak, kuchli dushman orttiramiz"], "ittifoq": "ittifoq taklif qilyapti, orqamiz tinch bo'ladi"}[e.tur]
		r.append(_t("elchi:" + e.davlat + e.tur, 72.0 + (8 - kun) * 2.0, "tashqi", "%s elchisi %s. Javobni yana %d kun kutadi." % [_dnom(e.davlat), gap, maxi(0, kun)], "Ularning qo'shini %d, bizniki %d. Munosabat %d." % [dk, H.jami(), H.munosabat(e.davlat)], dk,
			[["Taklifini qabul qiling", func(): return _elchi(e, true)], ["Rad eting", func(): return _elchi(e, false)]] if ol else [["Rad eting", func(): return _elchi(e, false)], ["Baribir qabul qiling", func(): return _elchi(e, true)]], {"d": e.davlat, "dn": dk}))
	for b: Dictionary in s.buyruq: # qamaldagi sarkarda
		if b.hol != "qamal" or H.meniki(b.ga): continue
		var d := H.garnizon(b.ga)
		var kim := H.sarkarda_nomi(int(b.kim))
		var nis := float(b.n) / maxf(1.0, d)
		var ish := []
		if nis > 2.0 and b.usul != "hamla": ish.append(["Hamlaga o'tsin", func(): b.usul = "hamla"; H.saqla(); return ""])
		elif nis < 0.9: ish.append(["Orqaga qaytsin", func(): H.qaytar(b); return ""])
		elif b.usul == "hamla" and nis < 1.6: ish.append(["Qurshovga o'tsin", func(): b.usul = "qurshov"; H.saqla(); return ""])
		r.append(_t("qamal:" + b.ga, 66.0 if ish else 30.0, "lashkar", "%s %s qamalida: unda %d otliq, qal'ada %d himoyachi. %s" % [kim, _nom(b.ga), b.n, d, "Ustunligimiz katta, hamla qilib tezroq tugatsa bo'ladi." if nis > 2.0 else ("Kuch yetmayapti, odamni behuda yo'qotamiz." if nis < 0.9 else "Shoshmasa, qal'a ochlikdan beriladi.")],
			"Har himoyachiga %.1f otlig'imiz to'g'ri keladi. Hamlada kuniga taxminan %d, qurshovda %d kishi yo'qotamiz." % [nis, int(d * 0.16), int(d * 0.04)], d, ish, {"n": int(b.n), "dn": d}))
	var maosh := H.maosh()
	if maosh > s.oltin:
		var ish := []
		if not s.soliq: ish.append(["Katta soliqni yoqing", func(): s.soliq = true; H.saqla(); return ""])
		r.append(_t("maosh", 80.0, "moliya", "Xazinada %d oltin, askarlar maoshi esa %d. Navbatdagi jangdan keyin to'lay olmasak, askar tarqaladi." % [s.oltin, maosh], "Kuniga %d oltin kirim bor. Yetishmayotgani %d, ya'ni %s." % [H.boj(), maosh - s.oltin, "%d kunlik kirim" % ceili((maosh - s.oltin) / float(maxi(1, H.boj())))], maosh, ish, {"narx": 0}))
	elif not s.soliq and H.shaharlar() > 0:
		r.append(_t("soliq", 34.0, "moliya", "Katta soliq o'chiq turibdi. Yoqsak, har shahar kuniga kamida %d oltin beradi." % H.SOLIQ, "Hozir kirim kuniga %d." % H.boj(), H.boj(), [["Yoqing", func(): s.soliq = true; H.saqla(); return ""]]))
	var joy: int = H.sigim() - H.jami()
	var pul: int = s.oltin - maosh
	if joy > 0 and pul > H.NARX.otliq * 2:
		var n := mini(joy, int(pul * 0.6 / H.NARX.otliq))
		if n > 0: r.append(_t("yolla", 30.0 + minf(30.0, 30.0 * n / maxf(1.0, H.jami())), "moliya", "Xazinada %d oltin bekor yotibdi, yana %d askarga joy bor. %d otliq yollasak bo'ladi." % [s.oltin, joy, n], "%d otliqqa %d oltin ketadi, maoshga %d zaxira qoladi." % [n, n * H.NARX.otliq, s.oltin - n * H.NARX.otliq], s.oltin, [["%d otliq yollang" % n, func(): H.yolla("otliq", n); return ""], ["Yarmi kamonchi bo'lsin", func(): H.yolla("otliq", int(n / 2.0)); H.yolla("kamonchi", int(n / 2.0)); return ""]], {"narx": n * H.NARX.otliq}))
	var nish := H.nishonlar()
	if nish and H.jami() > 25: # eng foydali nishon: boji katta, himoyachisi kam
		var eng: String = nish[0]
		var bah := func(k: String) -> float: return float(H.shahar_boji(k)) / maxf(20.0, H.garnizon(k)) * (0.4 if H.munosabat(H.egasi(k)) > 20 else 1.0)
		for k: String in nish.slice(0, 12): if H.garnizon(k) * 1.5 < otliq and bah.call(k) > bah.call(eng): eng = k
		var d := H.garnizon(eng)
		var n := clampi(int(d * 2.2), 20, maxi(20, otliq - 3))
		var yet: bool = n > d * 1.4
		var ish := []
		if yet and sar and otliq > 25: ish.append(["%s %d otliq bilan borsin" % [H.sarkarda_nomi(sar[0]), n], func(): return H.yubor(sar[0], eng, n)])
		r.append(_t("nishon:" + eng, 44.0 if yet else 22.0, "lashkar", ("%s ustiga yursak bo'ladi: qal'ada %d himoyachi, bizda %d otliq." if yet else "%s eng yaqin nishon, lekin unda %d himoyachi bor, bizda %d otliq. Hali erta.") % [_nom(eng), d, otliq],
			"Olsak, kuniga %d oltin boj keladi va %d otliq qo'shiladi. Egasi: %s, munosabat %d." % [H.shahar_boji(eng), H.SAFGA, _dnom(H.egasi(eng)), H.munosabat(H.egasi(eng))], d, ish, {"d": H.egasi(eng), "n": n, "dn": d, "narx": int(n * H.YUR_NARX)}))
	var xavf := {} # chegaramizdagi dushman qo'shni
	for k: String in Olam.J.joy:
		if not H.meniki(k): continue
		for q: Array in Olam.graf.get(k, []):
			var d := H.egasi(q[0])
			if d in ["temur", "qaroqchi", "husayn"] or H.munosabat(d) >= 0 or not H.urushqoqmi(q[0]): continue
			var f := H.garnizon(q[0]) / float(maxi(1, H.posbon(k)))
			if f > xavf.get("f", 1.2): xavf = {"f": f, "k": k, "g": q[0], "d": d}
	if xavf: r.append(_t("chegara:" + xavf.k + xavf.d, 38.0 + minf(12.0, xavf.f), "tashqi", "%s chegarasi notinch: yonidagi %sda %s %d kishi ushlab turibdi, munosabat %d. Sovg'a yuborsak, yumshaydi." % [_nom(xavf.k), _nom(xavf.g), _dnom(xavf.d), H.garnizon(xavf.g), H.munosabat(xavf.d)],
		"Munosabat -30 dan past bo'lsa, bizga hujum qilishi mumkin. Shaharda bor-yo'g'i %d soqchi." % H.posbon(xavf.k), H.garnizon(xavf.g), [["Sovg'a yuboring (%d oltin)" % H.sovga_narxi(xavf.d), func(): return H.sovga(xavf.d)]], {"d": xavf.d, "narx": H.sovga_narxi(xavf.d), "dn": H.garnizon(xavf.g)}))
	if H.nomzodlar():
		var x: Dictionary = H.nomzodlar()[0]
		r.append(_t("nomzod:" + x.ism, 52.0, "lashkar", "Askarlar orasidan %s ko'zga tashlandi: %d jangda %d dushmanni yiqitgan. Sarkardalikka loyiq." % [x.ism, x.jang, x.yiqitgan], "Sarkardalar xonasida uning qilgan ishlarini batafsil o'qishingiz mumkin. Hozir %d sarkardamiz bor." % H.sarkarda_lar().size(), x.ball, [["Tayinlayman", func(): return H.tayinla(x)]]))
	elif sar.is_empty() and H.jami() > 60: r.append(_t("sarkarda", 40.0, "lashkar", "Bo'sh sarkardamiz qolmadi. Yangi yurishga boshchilik qiladigan odam kerak.", "Jangda jasorat ko'rsatganlar o'zi ko'tariladi, yoki %d oltinga yangisini tayinlash mumkin." % H.sarkarda_narxi(), H.jami()))
	if H.shaharlar() == 0: # hali davlat yo'q
		for k: String in ["qaroqchi", "soliqchi"]:
			if H.yoqolgan(k): continue
			var n := H.soni(k)
			var kuch: bool = H.jami() >= n * 0.8
			r.append(_t("toda:" + k, 48.0 if kuch else 20.0, "lashkar", "%s: %d kishi. %s" % [H.JOY[k].nom, n, "Kuchimiz yetadi, borsak bo'ladi." if kuch else "Hozir borsak, yutqazamiz. Avval askar yig'aylik."], "Bizda %d kishi. Yutsak, kamida %d oltin o'lja tushadi." % [H.jami(), H.JOY[k].oltin], n, [], {"dn": n, "n": H.jami()}))
	if H.husayn_tirik() and not s.ittifoq and s.rejim == "hikoya": r.append(_t("husayn", 28.0, "tashqi", "Amir Husaynda %d kishi bor. Unga ittifoqchi bo'lish ham, raqib bo'lish ham sizning qo'lingizda." % H.soni("husayn"), "Bizda %d kishi. Ittifoqda o'ljaning yarmi unga ketadi." % H.jami(), H.soni("husayn"), [], {"dn": H.soni("husayn")}))
	if s.kun - int(s.ziyofat) > 6 and pul > H.ziyofat_narxi() * 2 and H.jami() > 30: r.append(_t("ziyofat", 24.0, "moliya", "Askarlar anchadan beri dam olgani yo'q. %d oltinga ziyofat bersak, ruhi ko'tariladi." % H.ziyofat_narxi(), "Ziyofatdan keyin ikki kun qo'shin jangda sarosimaga kamroq tushadi.", 0.0, [["Ziyofat bering", func(): return H.ziyofat_ber()]], {"narx": H.ziyofat_narxi()}))
	if s.kuch_ot < 45.0: r.append(_t("ot", 26.0, "lashkar", "Otingiz charchagan, kuchi yuzdan %d. Yo'lga chiqishdan oldin dam bering." % int(s.kuch_ot), "Bog'da dam olsangiz, ot ham to'yib oladi.", s.kuch_ot))
	var kat := ""
	var kk := 0
	for d: String in Olam.J.davlat:
		if d in ["temur", "qaroqchi", "husayn"]: continue
		var n := H.davlat_kuchi(d)
		if n > kk:
			kk = n
			kat = d
	if kat: r.append(_t("kuchli:" + kat, 14.0, "tashqi", "Dunyodagi eng katta qo'shin hozir %sda: %d kishi, %d shahar. Biz bilan munosabati %d." % [_dnom(kat), kk, H.davlat_shaharlari(kat), H.munosabat(kat)], "Bizniki %d kishi, %d shahar. %s" % [H.jami(), H.shaharlar(), "Unga yaqinlashishga hali erta." if kk > H.jami() * 3 else "Farq yopilib boryapti."], kk, [["Sovg'a yuboring (%d oltin)" % H.sovga_narxi(kat), func(): return H.sovga(kat)]], {"d": kat, "dn": kk, "narx": H.sovga_narxi(kat)}))
	r.append(_t("kirim", 12.0, "moliya", "Kirim kuniga %d oltin, qo'shin %d kishi, yana %d kishiga joy bor." % [H.boj(), H.jami(), maxi(0, joy)], "Navbatdagi jangdan keyin %d oltin maosh ketadi." % maosh, H.boj()))
	for t: Dictionary in r: # yaqinda aytilgani orqaga suriladi, son keskin o'zgarsa yana oldinga chiqadi
		var a: Array = s.aytilgan.get(t.k, [])
		if a.size() < 3: continue
		var ozg := absf(t.q - float(a[1])) / maxf(1.0, absf(float(a[1])))
		t.w -= maxf(0.0, (55.0 if a[2] else 40.0) - 12.0 * (s.kun - int(a[0]))) * (0.3 if ozg > 0.25 else 1.0)
		t.eski = a
	r.sort_custom(func(a, b): return a.w > b.w)
	return r

static func _elchi(e: Dictionary, rozi: bool) -> String:
	var x := H.elchi_javob(e, rozi)
	return x if x.begins_with("Xazinada") else ""

static func ayt(t: Dictionary) -> String: # gapni aytadi va eslab qoladi: qayta aytilsa, nima o'zgarganini qo'shadi
	var m: String = t.m
	if t.has("eski"):
		var a: Array = t.eski
		var kun: int = H.s.kun - int(a[0])
		var oldin := "Bugun aytgan edim" if kun == 0 else ("Kecha ham aytgandim" if kun == 1 else "%d kun oldin ham aytgandim" % kun)
		var f: float = t.q - float(a[1])
		m = "%s%s. %s" % [oldin, "" if absf(f) < 1.0 else ", o'shanda %d edi, endi %d" % [int(a[1]), int(t.q)], m]
	H.s.aytilgan[t.k] = [H.s.kun, t.q, false]
	return m

static func qabul(t: Dictionary) -> void: H.s.aytilgan[t.k] = [H.s.kun, t.q, true]

static func xavfi(t: Dictionary) -> String: # "Men boshqacha o'ylayman": vazir raqamlar bilan bahslashadi yoki yon beradi
	if t.has("narx") and t.narx > H.s.oltin * 0.6: return "To'g'ri aytasiz, bu xazinaning katta qismi: %d oltindan %d. Shoshmasak ham bo'ladi." % [H.s.oltin, t.narx]
	if t.has("dn") and t.has("n") and t.n < t.dn * 1.3: return "Xavotiringiz o'rinli: %d ga qarshi %d kishi, natija omadga bog'liq bo'lib qoladi." % [t.dn, t.n]
	if t.w > 60.0: return "Ixtiyor sizda, amirim, lekin kechiksak narxi qimmatga tushadi. " + t.nega
	return "Bu shoshilinch ish emas. Siz aytgancha kutamiz, vaziyat o'zgarsa o'zim xabar beraman."

static func boshqa_fikr(kim: String, t: Dictionary) -> String: # ikkinchi vazir o'z sohasidan qaraydi
	match kim:
		"moliya":
			if t.get("narx", 0) > 0: return "Bunga %d oltin ketadi, xazinada %d bor. %s" % [t.narx, H.s.oltin, "Ko'taramiz." if t.narx < H.s.oltin * 0.4 else ("Og'ir, lekin iloji bor." if t.narx <= H.s.oltin else "Bunga pul yetmaydi.")]
			return "Xazina tomondan e'tirozim yo'q: %d oltin bor, kuniga %d keladi." % [H.s.oltin, H.boj()]
		"lashkar":
			if t.has("dn"): return "Ularda %d, bizda jami %d kishi. %s" % [t.dn, H.jami(), "Qo'rqadigan joyi yo'q." if H.jami() > t.dn * 1.4 else ("Kuchlar teng, ehtiyot bo'laylik." if H.jami() > t.dn * 0.7 else "Ochiq jangda yutqazamiz, hiyla yoki elchi kerak.")]
			return "Qo'shin tayyor: %d otliq, %d kamonchi, bo'sh sarkarda %d ta." % [H.s.otliq, H.s.kamonchi, bosh_sarkardalar().size()]
	if t.has("d"):
		var m := H.munosabat(t.d)
		return "%s bilan munosabatimiz %d. %s" % [_dnom(t.d), m, "Ularni ranjitmaslik kerak." if m > 20 else ("Hali kelishsa bo'ladi." if m > -30 else "Ular baribir dushman, yo'qotadigan narsa yo'q.")]
	var dus: Array = Olam.J.davlat.keys().filter(func(d): return not d in ["temur", "qaroqchi", "husayn"] and H.dushmanmi(d) and H.davlat_shaharlari(d) > 0)
	return "Tashqarida %d davlat bizga dushman ko'zi bilan qaraydi. Ichki ishga mablag' sarflashdan oldin shuni ham o'ylang." % dus.size() if dus else "Qo'shnilar tinch, ichki ishlarga vaqt bor."

# Oddiy odamlarning gapi: yangilik, fasl, ish haqida
static func xalq_gapi(kim: String) -> String:
	Olam.yukla()
	var s := H.s
	var l := []
	for x: Array in s.xabar.slice(0, 5): l.append("%s eshitdim: %s" % ["Bugun" if int(x[0]) == s.kun else ("Kecha" if s.kun - int(x[0]) == 1 else "%d kun oldin" % (s.kun - int(x[0]))), x[1]])
	l.append("%s. %s" % [{"bahor": "Bahor keldi", "yoz": "Kunlar issiq", "kuz": "Kuz kirdi", "qish": "Qish sovuq keldi"}[H.fasl_nomi()], {"bahor": "Bog'da daraxtlar gullayapti", "yoz": "Hovuz yonida o'tirib dam oladiganlar ko'paydi", "kuz": "Omborlarga hosil tashiyapmiz", "qish": "Xonalarga ko'mir yetkazib turibmiz"}[H.fasl_nomi()]])
	match kim:
		"soqchi": l.append("Bugun darvozadan begona kirmadi. Saroyda %d elchi mehmon." % s.elchi.size())
		"xizmatkor": l.append("Ziyofatxonani yig'ishtiryapmiz." if H.ziyofatda() else "Ziyofat bo'lmaganiga %s bo'ldi, oshpazlar zerikib qoldi." % ("%d kun" % (s.kun - int(s.ziyofat)) if int(s.ziyofat) > 0 else "ancha"))
		"kanizak": l.append_array(["Sharbatni anordan siqdik, amirim, sovuq suvda turibdi." if H.fasl_nomi() in ["yoz", "kuz"] else "Sharbatga asal va za'faron qo'shdik, amirim.", "Xonalarni supurdik, isiriq tutatdik.", "%s kelishidan oldin dasturxonni yozib qo'yamiz." % ("Elchilar" if s.elchi else "Mehmonlar")])
		"oshpaz": l.append_array(["Qozonda qo'y go'shti qaynayapti: bugun saroyda %d kishiga ovqat ketadi." % (60 + mini(H.jami(), 4000) / 40), "Ziyofatga %d oltinlik mol kerak bo'ladi, amirim." % H.ziyofat_narxi()])
		"usta": l.append("Qurolxonada ish ko'p: %d kishilik qo'shinga qilich charxlaymiz." % H.jami())
	if s.jasur: l.append("Askarlar %s haqida gapirishyapti: %s." % [s.jasur[0].ism, str(s.jasur[0].ish[0][2]) if s.jasur[0].ish else "%d dushmanni yiqitgan" % s.jasur[0].yiqitgan])
	if s.oltin < H.maosh(): l.append("Odamlar maosh kechikadi deb xavotirda, amirim.")
	elif H.shaharlar() > 0: l.append("%d shahardan boj kelib turibdi, saroy to'kin." % H.shaharlar())
	return _yangi("xalq", l)

static func munajjim_gapi() -> String: # yulduzlar emas, haqiqiy yurishlar va fasl: munajjim ko'p eshitadi
	Olam.yukla()
	var l := ["Yulduzlar aytadi: %d kundan keyin fasl almashadi, %s keladi." % [H.faslgacha(), {"bahor": "yoz", "yoz": "kuz", "kuz": "qish", "qish": "bahor"}[H.fasl_nomi()]]]
	for y: Dictionary in H.s.yurish: l.append("Mirrix %s ustida qizardi: %s qo'shini o'sha tomonga yurgan ko'rinadi." % [Olam.J.joy[y.ga].nom, Olam.J.davlat[y.davlat].nom])
	if H.s.yurish.is_empty(): l.append("Osmon tinch, amirim: hozir hech kim katta yurishga chiqmagan.")
	l.append("Mushtariy va Zuhra yaqinlashgan. Ikki baxtli sayyora uchrashganini Qiron deyishadi.")
	return _yangi("munajjim", l)

static var _oxirgi := {}
static func _yangi(k: String, l: Array) -> String: # ketma-ket bir gap qaytarilmaydi
	var o: Array = _oxirgi.get_or_add(k, [])
	var q := l.filter(func(x): return not x in o)
	if q.is_empty():
		o.clear()
		q = l
	var m: String = q.pick_random()
	o.append(m)
	return m

static func olim_gapi() -> String: # olim: dunyo qayoqqa ketyapti
	Olam.yukla()
	var l := []
	for x: Array in H.s.xabar.slice(0, 8): l.append("Solnomaga yozib qo'ydim: %d-kun, %s" % [x[0], x[1]])
	var bor: int = Olam.J.joy.keys().filter(func(k): return int(Olam.J.joy[k].asos) > 0).size()
	l.append("Xaritamizda %d shahar bor, shundan %d tasi sizniki. Yo'l uzoq, amirim." % [bor, H.shaharlar()])
	var od := H.odat()
	if od: l.append("Dushmanlar odatingizni o'rganib qolgan: jangda ko'pincha %s. Ba'zan boshqacha yo'l tuting." % {"hujum": "darrov hujum qilasiz", "kut": "kutib turasiz", "kamon": "kamonchilarga tayanasiz", "aralash": "aralash usul qo'llaysiz"}.get(od, od))
	l.append("Hozir %s. %s" % [H.fasl_nomi(), "Qishda dovonlarni qor bosadi, yurishni hisoblab qiling." if H.fasl_nomi() == "qish" else "Yo'llar ochiq, elchi va karvonlar ko'p yuradi."])
	return _yangi("olim", l)
