extends RefCounted
# Uylarda kimlar yashaydi. Oila uy raqamidan doim bir xil chiqadi, gaplari esa davlatning hozirgi ahvolidan hisoblanadi.
# s.uylar: "shahar:uy" -> {sovga: qaysi kuni, askar: o'g'li safga ketgan}
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const Bozor = preload("res://kod/bozor.gd")
const XITOY := [["Li Vey", "Chjan Shan", "Van Bo", "Chen Gui", "Lyu An"], ["Mey", "Lan", "Syu In", "Fan", "Yu"]]
const RUS := [["Ivan", "Fyodor", "Gleb", "Mikula", "Danila"], ["Marya", "Anna", "Ulyana", "Darya", "Fekla"]]
const KASB := {"dehqon": "dehqon", "kulol": "kulol", "to'quvchi": "to'quvchi", "temirchi": "temirchi", "savdogar": "savdogar", "olim": "mudarris", "chorvador": "chorvador"}
const SOVGA := 20

static func tuz(k: String, i: int, model: String) -> Dictionary: # k: shahar yoki qishloq kaliti, i: uy raqami
	var g := RandomNumberGenerator.new()
	g.seed = hash([k, i, "uy"])
	var kasb: String = "chorvador" if model in ["hovli6", "hovli7"] else ["dehqon", "dehqon", "kulol", "to'quvchi", "temirchi", "savdogar", "olim"][g.randi() % 7]
	var tur: int = {"dehqon": 0, "savdogar": 2, "olim": 2, "chorvador": 3}.get(kasb, 1)
	var nomlar: Array = XITOY if model in ["hovli4", "hovli5"] else RUS if model in ["hovli8", "hovli9", "hovli10"] else [H.ISMLAR + H.OGIL, H.QIZ]
	var ol := func(q: int, band: Array) -> String:
		var l: Array = nomlar[q].filter(func(x): return not x in band)
		if l.is_empty(): l = nomlar[q] # katta oilada ism takrorlanishi mumkin
		var x: String = l[g.randi() % l.size()]
		band.append(x)
		return x
	var band := []
	var ota: String = ol.call(0, band)
	var kal: String = {"savdogar": "usmonli0", "olim": "olim0", "temirchi": "temirchi0", "kulol": "temirchi0", "to'quvchi": "bobo0", "chorvador": "chopon0"}.get(kasb, "ketmonchi0")
	if model in ["hovli4", "hovli5"]: kal = "xitoy0"
	elif model in ["hovli6", "hovli7"]: kal = "mogul0" if g.randf() < 0.5 else "chopon0"
	var a := [{"rol": "ota", "nom": ota, "kal": kal, "bo": 1.0}, {"rol": "ona", "nom": ol.call(1, band), "kal": "ayol0", "bo": 0.95}]
	if g.randf() < 0.45: a.append({"rol": "bobo", "nom": "%s bobo" % ol.call(0, band), "kal": "bobo0", "bo": 0.96})
	if g.randf() < 0.55: a.append({"rol": "o'g'il", "nom": ol.call(0, band), "kal": "yolovchi0", "bo": 1.0})
	for b in g.randi_range(1, 3):
		var qiz := g.randf() < 0.5
		a.append({"rol": "bola", "nom": ol.call(1 if qiz and nomlar[1].any(func(x): return not x in band) else 0, band), "kal": "qiz0" if qiz else "bola0", "bo": g.randf_range(0.6, 0.78)})
	return {"id": "%s:%d" % [k, i], "joy": k, "kasb": kasb, "tur": tur, "ota": ota, "azo": a, "beshik": g.randf() < 0.4, "urug": g.seed & 0xffff, "nom": "%s %sning uyi" % [ota, KASB[kasb]]}

static func uyda(u: Dictionary) -> Array: # kunduzi kattalar ishda bo'lishi mumkin; hunarmand uyida ishlaydi
	var s: float = H.s.soat
	var ish: bool = s > 7.0 and s < 17.0
	return u.azo.filter(func(a): return not (ish and (a.rol == "o'g'il" or a.rol == "ota" and u.kasb in ["dehqon", "chorvador"]) and hash([u.id, a.nom, H.s.kun]) % 2 == 0) and not (a.rol == "o'g'il" and holat(u).get("askar", false)))

static func holat(u: Dictionary) -> Dictionary: return H.s.uylar.get(u.id, {})
static func rozi(u: Dictionary) -> bool: # xonadon Temurdan mamnunmi
	var n: float = 0.55 - (0.2 if H.s.soliq else -0.15) + (0.35 if H.s.kun - int(holat(u).get("sovga", -99)) < 10 else 0.0) + minf(0.2, H.shaharlar() * 0.02)
	return (absi(hash(u.id)) % 100) / 100.0 < n

static func kim(u: Dictionary, a: Dictionary) -> String: # "Siz kimsiz?"
	var sh: String = Olam.yaqin_joy(Vector2(H.s.joyim[0], H.s.joyim[1])) if not Olam.J.joy.has(u.joy) else u.joy
	var q: Array = u.azo.filter(func(x): return x.rol == "bola")
	match a.rol:
		"ota": return "Ismim %s, amirim. %s" % [a.nom, {"dehqon": "Shahar tashqarisida bug'doy va tariq ekaman.", "kulol": "Kulolman, ustaxonam mana shu yerda. Kosa-ko'zalarimni bozorda sotishadi.", "to'quvchi": "To'quvchiman. Bir to'p mato uch kunda bitadi.", "temirchi": "Temirchiman: taqa, omoch, kerak bo'lsa qilich ham yasayman.", "savdogar": "Savdogarman, karvonim yiliga ikki marta yo'lga chiqadi.", "olim": "Madrasada dars beraman, amirim. Shogirdlarim o'ttizta.", "chorvador": "Chorvadorman. Yozda yaylovga, qishda shu yerga ko'chamiz."}[u.kasb]]
		"ona": return "Men %sman, %sning ayoli. %d farzandimiz bor%s." % [a.nom, u.ota, q.size() + int(u.beshik), ", kichigi beshikda" if u.beshik else ""]
		"bobo": return "Meni %s deyishadi. %s." % [a.nom, "%s necha marta qo'ldan qo'lga o'tganini ko'rganman" % Olam.J.joy[sh].nom]
		"o'g'il": return "%sman, %sning katta o'g'liman. Otamning ishini o'rganyapman." % [a.nom, u.ota]
	return "Ismim %s! Siz rostdan ham Amir Temurmisiz?" % a.nom

static func hayot(u: Dictionary, a: Dictionary) -> String: # "Hayotingiz qanday?": hammasi haqiqiy holatdan
	var sh: String = Olam.yaqin_joy(Vector2(H.s.joyim[0], H.s.joyim[1]))
	var l := []
	if a.rol == "bola":
		l = ["Otlaringizni ko'rdim! Mening ham otim bo'ladi.", "Ko'chada to'p o'ynaymiz. Kecha biz yutdik!", "Katta bo'lsam, sizning safingizda yuraman."]
		if H.s.jasur: l.append("%s haqida gapirib berishdi. U rostdan ham shunaqa botirmi?" % H.s.jasur[0].ism)
		return l.pick_random()
	if H.s.soliq: l.append("Ochig'ini aytsam, amirim, soliq og'ir: shahar kuniga %d oltin to'laydi. Yengilroq bo'lsa, xalq duo qilardi." % H.shahar_boji(sh))
	else: l.append("Soliq yengil bo'ldi, amirim. Shu yil birinchi marta omborda don ortib qoldi.")
	for y: Dictionary in H.s.yurish: if y.ga == sh: l.append("%s qo'shini shu tomonga kelayotgan emish, %d kishi deyishadi. Bolalarni qayerga yashirsam ekan?" % [Olam.J.davlat[y.davlat].nom, int(y.n)])
	var asl: String = Olam.J.joy[sh].davlat
	if asl != "temur": l.append("Ilgari bu yerni %s boshqarardi. %s" % [Olam.J.davlat[asl].hukmdor, "Siz kelganingizdan beri kechasi eshikni qulflamay yotamiz." if rozi(u) else "Hokim almashadi, bizning mehnatimiz esa o'sha-o'sha."])
	l.append({"bahor": "Bahorgi ish boshlandi, tong otmay turamiz.", "yoz": "Issiqda ariq suvi kamaydi, navbat bilan sug'oryapmiz.", "kuz": "Hosilni yig'ib oldik, xudoga shukr.", "qish": "Qish uzoq. O'tin va un bahorgacha yetsa bas."}[H.fasl_nomi()])
	l.append("Bozorda %s bugun %d oltin turibdi." % [Bozor.MOL[Bozor.MOL.keys()[H.s.kun % Bozor.MOL.size()]][0].to_lower(), Bozor.narx(sh, Bozor.MOL.keys()[H.s.kun % Bozor.MOL.size()])])
	return l.pick_random()

static func sovga(u: Dictionary) -> String: # xato bo'lsa sababi
	if H.s.oltin < SOVGA: return "Oltin yetmaydi"
	if H.s.kun - int(holat(u).get("sovga", -99)) < 5: return "Bu xonadonga yaqinda sovg'a bergansiz"
	H.s.oltin -= SOVGA
	H.s.uylar.get_or_add(u.id, {}).sovga = H.s.kun
	return ""

static func askar(u: Dictionary) -> bool: # katta o'g'il safga keladimi: xonadon rozi bo'lsa
	if holat(u).get("askar", false) or H.jami() >= H.sigim() or not rozi(u): return false
	H.s.uylar.get_or_add(u.id, {}).askar = true
	H.s.otliq += 1
	return true
