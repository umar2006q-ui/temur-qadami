extends RefCounted
# Temurning o'zi: qobiliyatlari, qurollari, hamrohlari, oilasi, shaharlardagi imoratlari, josuslari va oziq zaxirasi. Hammasi H.s.shaxs ichida; qoidalarga ta'siri kod/holat.gd va kod/jang.gd dan chaqiriladi
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const ENG := 5 # har qobiliyat, qurol va imoratning eng yuqori darajasi
const QOBIL := {"jang": ["Jangovarlik", "Temurning zarbasi +10%, olgan jarohati -6%"], "buyruq": ["Sarkardalik", "Qo'shin ruhi jang boshida +3"], "siyosat": ["Siyosat", "Shaharlar boji +4%, sovg'a va elchilikdan munosabat ko'proq"]}
const QUROL := {"qilich": ["Damashq po'lati qilichi", "zarbasi +12%", 90], "kamon": ["Shoxli murakkab kamon", "o'qi +15%", 70], "qalqon": ["Bug'doyrang temir qalqon", "to'silgan zarba yana kuchsizlanadi", 60], "ot": ["Otning zirhi", "ot 5% sekin charchaydi va turtishi kuchliroq", 110]}
const BINO := {"devor": ["Devorni mustahkamlash", "garnizon +350", 500], "bozor": ["Usti yopiq bozor", "boj +15%", 450], "madrasa": ["Madrasa", "har 4 kunda 1 tajriba", 700], "ustaxona": ["Qurolsozlik ustaxonasi", "askar yollash 3% arzon", 600], "bog": ["Chorbog'", "har 5 kunda yurt mehri: atrofdagi davlatlar bilan +1", 550]}
# Doimiy hamrohlar va ularning o'z tashvishi: [nomi, kim, foydasi, topshirig'i, sharti (tur, son), tugagach aytadigani]
const HAMROH := {
	"joku": ["Amir Joku Barlos", "Bolalikdagi do'stingiz", "Qo'shin ruhi +4", "Kesh yo'lini qaroqchilardan tozalaylik. O'sha yerda ukamni yo'qotganman.", ["qaroqchi", 3], "Ukam endi tinch yotadi. Umrim sizniki."],
	"sayfiddin": ["Amir Sayfiddin", "Halol va qattiqqo'l bek", "Har kuni +25 oltin: xazina o'g'irlanmaydi", "Uch shaharni olsak, birida yetimlar uyi ochaman.", ["shahar", 3], "Yetimlar uyi ochildi. Bolalar ismingizni duoda aytadi."],
	"dovud": ["Amir Dovud", "Opangizning eri", "Yaradorlarning ko'pi safga qaytadi", "Sakkiz yarador yigitni maydondan olib chiqaylik, hech kimni tashlab ketmaymiz.", ["yarador", 8], "Onalari yig'lamadi. Buni unutmayman."],
	"oqbugo": ["Oqbug'o Bahodir", "Kurash tushmaydigan pahlavon", "Temurning og'ir zarbasi +20%", "Meni yengadigan odamni ko'rmaganman. Yakkama-yakkada bir marta g'olib chiqing!", ["yakka", 1], "Mana endi bilaman, kimning ortidan yurayotganimni!"]}
const BOLA := [["Jahongir", 6, "jasur, askar suyadi"], ["Umarshayx", 14, "jangovar, qattiqqo'l"], ["Mironshoh", 24, "shoshqaloq, saxiy"], ["Shohruh", 40, "bosiq, olim va adolatli"]] # ismi, tug'iladigan kuni (yoki shahar soni yetganda), fe'li
const OZIQ := 12 # bepul zaxira necha kunga yetadi

static func x() -> Dictionary:
	var q: Dictionary = H.s.shaxs
	if q.is_empty(): q.merge({"tajriba": 0, "ball": 0, "qobil": {}, "qurol": {}, "hamroh": {}, "sanoq": {}, "bola": [], "voris": "", "bino": {}, "josus": {}, "oziq": OZIQ, "bob": {}, "rekord": {}})
	return q
static func qobil(k: String) -> int: return int(x().qobil.get(k, 0))
static func qurol(k: String) -> int: return int(x().qurol.get(k, 0))
static func hamroh(k: String) -> bool: return int(x().hamroh.get(k, 0)) >= 1 # xizmatda
static func sodiq(k: String) -> bool: return int(x().hamroh.get(k, 0)) >= 2 # topshirig'i bajarilgan: foydasi ikki barobar
static func foyda(k: String, n: float) -> float: return 0.0 if not hamroh(k) else n * (2.0 if sodiq(k) else 1.0)
static func qiyin() -> float: return [0.7, 1.0, 1.35][clampi(int(H.s.qiyin), 0, 2)]

# ---------- Jang ----------
static func zarba(ogir: bool) -> float: return (1.0 + 0.1 * qobil("jang") + 0.12 * qurol("qilich")) * (1.0 + (foyda("oqbugo", 0.2) if ogir else 0.0))
static func ot_chidam() -> float: return 1.0 + 0.2 * qurol("ot_kuch") + 0.05 * qurol("ot") # ot shuncha barobar sekin charchaydi; ot_kuch darajasi cheksiz
static func ot_narx() -> int: return 120 + 60 * qurol("ot_kuch")
static func oq() -> float: return 1.0 + 0.15 * qurol("kamon") + 0.05 * qobil("jang")
static func jarohat(qalqon: bool) -> float: return qiyin() * (1.0 - 0.06 * qobil("jang")) * (1.0 - 0.12 * qurol("qalqon") if qalqon else 1.0)
static func ruh() -> float: return 3.0 * qobil("buyruq") + foyda("joku", 4.0)

static func sana(k: String, n := 1) -> void: # hamrohlar topshirig'i shu sonlarga qaraydi
	x().sanoq[k] = int(x().sanoq.get(k, 0)) + n

static func yutuqlar() -> Array: # [nomi, izohi, hozirgi, kerakli]. Hammasi bor sonlardan hisoblanadi, alohida saqlanmaydi
	var s: Dictionary = H.s
	var q: Dictionary = x().sanoq
	var g := int(q.get("galaba", 0))
	var n := H.shaharlar()
	var bino := 0
	for b: String in BINO: bino += bino_jami(b)
	var r: Dictionary = x().rekord
	return [["Birinchi g'alaba", "Bitta jangda g'alaba", g, 1], ["Sohibqiron", "50 jangda g'alaba", g, 50],
		["Bek", "5 shahar sizniki", n, 5], ["Movarounnahr amiri", "25 shahar sizniki", n, 25], ["Jahongir", "100 shahar sizniki", n, 100],
		["Ming otliq", "1000 kishilik qo'shin", int(s.choqqi), 1000], ["Tumanboshi", "10 000 kishilik qo'shin", int(s.choqqi), 10000],
		["Yo'llar posboni", "10 qaroqchi to'dasini tarqatish", int(q.get("qaroqchi", 0)), 10], ["Hech kim qolmaydi", "30 yaradorni qutqarish", int(q.get("yarador", 0)), 30],
		["Bahodir", "3 marta yakkama-yakkada g'alaba", int(q.get("yakka", 0)), 3], ["Bunyodkor", "10 imorat qurish", bino, 10],
		["Quda-anda", "Bir xonadon bilan quda bo'lish", s.nikoh.size(), 1], ["Xazina", "Xazinada 10 000 oltin", int(s.oltin), 10000], ["Ovchi", "Ovda qatnashish", int(r.has("ov")), 1]]

static func tajriba(n: int) -> int: # nechta yangi ball chiqdi; har keyingisi qiyinroq
	var q := x()
	q.tajriba = int(q.tajriba) + n
	var b := 0
	while int(q.tajriba) >= kerak():
		q.tajriba = int(q.tajriba) - kerak()
		q.ball = int(q.ball) + 1
		b += 1
	return b
static func kerak() -> int: # keyingi ballgacha
	var n: int = int(x().ball)
	for k: String in QOBIL: n += qobil(k)
	return 3 + 2 * n

static func jang_tugadi(galaba: bool, dushman: int, davlat: String, yarador: int) -> void:
	if yarador: sana("yarador", yarador)
	if not galaba: return
	if davlat == "qaroqchi": sana("qaroqchi")
	sana("galaba")
	if tajriba(1 + mini(4, int(dushman / 800.0))): H.xabar("Yangi qobiliyat balli: Temur oynasida sarflang.")

# ---------- Imorat, boj, garnizon ----------
static func bino(k: String, tur: String) -> int: return int(x().bino.get(k, {}).get(tur, 0))
static func bino_jami(tur: String) -> int: return x().bino.keys().filter(H.meniki).reduce(func(a, k): return a + bino(k, tur), 0)
static func bino_narxi(k: String, tur: String) -> int: return int(BINO[tur][2] * (1 + bino(k, tur)) * (1.0 + minf(4.0, H.kishi(k) / 2500.0)))
static func qur(k: String, tur: String) -> String:
	if not H.meniki(k) and k != "kesh": return "Bu shahar sizniki emas"
	if bino(k, tur) >= ENG: return "Bundan ortiq qurib bo'lmaydi"
	if H.s.oltin < bino_narxi(k, tur): return "Oltin yetmaydi: %d kerak" % bino_narxi(k, tur)
	H.s.oltin -= bino_narxi(k, tur)
	x().bino.get_or_add(k, {})[tur] = bino(k, tur) + 1
	H.saqla()
	return ""
static func hammasiga(tur: String) -> Array: # hamma shaharga bitta buyruq: arzonidan boshlab, oltin yetganicha. [nechta qurildi, sarflangan oltin]
	var l: Array = H.s.egalik.keys().filter(func(k): return H.meniki(k) and bino(k, tur) < ENG)
	l.sort_custom(func(a, b): return bino_narxi(a, tur) < bino_narxi(b, tur))
	var n := 0
	var b0: int = H.s.oltin
	for k: String in l:
		if H.s.oltin < bino_narxi(k, tur): break
		H.s.oltin -= bino_narxi(k, tur)
		x().bino.get_or_add(k, {})[tur] = bino(k, tur) + 1
		n += 1
	H.saqla()
	return [n, b0 - int(H.s.oltin)]
static func narx(tur: String) -> int: return maxi(1, int(ceil(H.NARX[tur] * (1.0 - 0.03 * mini(8, bino_jami("ustaxona"))))))

# ---------- Josuslar ----------
const JOSUS := {"kuzat": ["Kuzatuv", "Qal'aning aniq qo'shini va kimga hujum qilmoqchi ekani", 60, 0.9], "ombor": ["Omborni yoqish", "Garnizon 25% kamayadi", 220, 0.6], "darvoza": ["Darvozabonni og'dirish", "Keyingi hujumda darvoza ochiq turadi", 480, 0.45], "nifoq": ["Beklar orasiga nifoq", "O'sha davlat yaqin orada hujum qilmaydi", 350, 0.55]}
static func josus_narxi(tur: String, k: String) -> int: return int(JOSUS[tur][2] * (1.0 + minf(6.0, H.kishi(k) / 1500.0)))
static func josus(tur: String, k: String, tavakkal := randf()) -> String: # natija matni; tavakkal: 0..1, kichigi omad
	if H.s.oltin < josus_narxi(tur, k): return "Oltin yetmaydi: %d kerak" % josus_narxi(tur, k)
	H.s.oltin -= josus_narxi(tur, k)
	var nom: String = Olam.J.joy[k].nom
	var d := H.egasi(k)
	if tavakkal > float(JOSUS[tur][3]) + 0.04 * qobil("siyosat"):
		H.munosabat_ozgar(d, -12)
		H.saqla()
		return "Josus %sda qo'lga tushdi. Oltin ketdi, munosabat yomonlashdi." % nom
	var m := ""
	match tur:
		"kuzat":
			var y: Array = H.s.yurish.filter(func(q): return q.davlat == d)
			m = "%sda %d kishi bor. %s" % [nom, H.garnizon(k), "Hozir %s ustiga %d kishi yo'lda." % [Olam.J.joy[y[0].ga].nom, int(y[0].n)] if y else "Yurishga tayyorgarlik ko'rinmadi."]
		"ombor":
			H.s.kuch[k] = maxi(8, int(H.garnizon(k) * 0.75))
			m = "%s ombori yondi. Garnizonda %d kishi qoldi." % [nom, H.garnizon(k)]
		"darvoza":
			x().josus[k] = H.s.kun + 10
			m = "%s darvozaboni siz tomonda. 10 kun ichida hujum qilsangiz, darvoza ochiladi." % nom
		"nifoq":
			H.munosabat_ozgar(d, 25)
			for q: Dictionary in H.s.yurish.duplicate(): if q.davlat == d and H.meniki(q.ga): H.s.yurish.erase(q)
			m = "%s beklari bir-biri bilan ovora. Ular hozir sizga yurmaydi." % Olam.J.davlat[d].nom
	H.saqla()
	return m
static func darvoza_ochiq(k: String) -> bool: return int(x().josus.get(k, -1)) >= int(H.s.kun)

# ---------- Oziq: uzoq yurishda zaxira kamayadi ----------
static func yaqinmi() -> bool: # o'z shahringizdan bir necha kunlik yo'l ichida
	if H.s.joyim.size() < 2: return true
	var p := Vector2(H.s.joyim[0], H.s.joyim[1])
	if p.distance_to(Olam.joy("kesh")) < 1500.0: return true
	for k: String in H.s.egalik: if H.meniki(k) and p.distance_to(Olam.joy(k)) < 1500.0: return true
	return false
static func sigim() -> int: return OZIQ + 6 * int(x().get("arava", 0))
static func arava_narxi() -> int: return 80 + int(H.jami() * 0.05) * (1 + int(x().get("arava", 0)))
static func oziq_kun() -> void:
	var q := x()
	if yaqinmi() or H.jami() < 200: # kichik to'da yo'lda ov qilib yashaydi
		q.oziq = mini(sigim(), int(q.oziq) + 6)
		return
	q.oziq = int(q.oziq) - 1
	if int(q.oziq) == 3: H.xabar("Oziq uch kunga qoldi. Yaqin shaharga boring yoki arava ko'paytiring.")
	if int(q.oziq) >= 0: return
	q.oziq = 0
	var n := int(H.jami() * 0.03)
	H._kamay(n)
	H.xabar("Oziq tugadi: ochlikdan %d askar tashlab ketdi." % n)

# ---------- Oila ----------
static func voris_kuchi() -> int: # tanlangan vorisning tajribasi
	for b: Dictionary in x().bola: if b.ism == x().voris: return int(b.tarbiya)
	return 0
static func tarbiya(ism: String, tur: String) -> String: # farzandga vaqt: 40 oltin va yarim kun
	for b: Dictionary in x().bola:
		if b.ism != ism: continue
		if int(b.get("kun", -9)) == int(H.s.kun): return "Bugun u bilan mashq qildingiz."
		if H.s.oltin < 40: return "Oltin yetmaydi"
		H.s.oltin -= 40
		b.kun = int(H.s.kun)
		b.tarbiya = mini(20, int(b.tarbiya) + 1)
		b[tur] = int(b.get(tur, 0)) + 1
		H.soat_ot(6.0)
		H.saqla()
		return {"jang": "%s bilan qilichbozlik qildingiz. Bilagi baquvvat bo'lib boryapti.", "ilm": "%sga olimlar saboq berdi. Savollari kattalarnikidan o'tkir."}[tur] % ism
	return ""

static func kun_otdi(kun: int) -> void:
	var q := x()
	for b: Array in BOLA:
		if q.bola.any(func(y): return y.ism == b[0]) or int(H.s.kun) < b[1]: continue
		q.bola.append({"ism": b[0], "kun": -9, "tarbiya": 0})
		H.xabar("Xonadoningizda o'g'il: %s. Uni Temur oynasidagi Oila bo'limida tarbiyalaysiz." % b[0])
	oziq_kun()
	H.s.oltin += int(foyda("sayfiddin", 25.0))
	if kun % 4 == 0 and bino_jami("madrasa"): tajriba(mini(4, bino_jami("madrasa")))
	if kun % 5 == 0 and bino_jami("bog"):
		for d: String in H.s.munosabat.keys(): if H.munosabat(d) < 60: H.munosabat_ozgar(d, mini(3, bino_jami("bog")))
	for k: String in q.josus.keys(): if int(q.josus[k]) < int(H.s.kun): q.josus.erase(k)
	sanoqni_kor()

static func sanoqni_kor() -> void: # hamroh topshirig'i bajarildimi
	for k: String in HAMROH:
		if int(x().hamroh.get(k, 0)) != 1: continue
		if topshiriq(k)[0] >= topshiriq(k)[1]:
			x().hamroh[k] = 2
			tajriba(4)
			H.xabar("%s: «%s»" % [HAMROH[k][0], HAMROH[k][5]])
static func topshiriq(k: String) -> Array: # [bajarilgani, kerakligi]
	var t: Array = HAMROH[k][4]
	return [mini(t[1], H.shaharlar() if t[0] == "shahar" else int(x().sanoq.get(t[0], 0))), t[1]]

# ---------- Yakun: umr oxirida nima qoldi ----------
static func yakun() -> Array: # [nomi, matni]
	var sh := H.shaharlar()
	var adolat := 0
	for v: String in H.s.munosabat: adolat += H.munosabat(v)
	adolat = int(adolat / maxf(1.0, H.s.munosabat.size()))
	var vk := voris_kuchi()
	var imorat := 0
	for t: String in BINO: imorat += bino_jami(t)
	var v: String = x().voris
	if v and vk >= 8 and adolat >= 0: return ["Bog' gullab qoldi", "%s yurtni parchalamadi. Olimlar rasadxona qurdi, savdogarlar qulfsiz yurdi. Odamlar sizni qilich uchun emas, tinchlik uchun esladi." % v]
	if imorat >= 25: return ["Toshga yozilgan nom", "Davlat bo'lindi, lekin %d imoratingiz qoldi. Olti yuz yildan keyin ham odamlar gumbazlar ostida boshini ko'tarib, ismingizni aytadi." % imorat]
	if sh >= 60 and adolat < -20: return ["Qo'rquv saltanati", "%d shahar sizdan qo'rqardi. Qo'rquv ketgan kuni darvozalar birin-ketin yopildi. Tarix ikkiga bo'lindi: biri buyuk dedi, biri qonli." % sh]
	if v and vk < 4: return ["Tayyor bo'lmagan taxt", "%s taxtga chiqdi, lekin unga hech kim hukmronlikni o'rgatmagan edi. Amirlar to'rt tomonga tortdi." % v]
	if not v: return ["Bog'i yechilgan o'qlar", "Voris aytilmadi. Bir hovuch o'q yana sochildi: o'g'illar va nabiralar bir-biriga qilich ko'tardi."]
	return ["Ko'ragon merosi", "%s o'n yil kurashib, yurtning yarmini saqlab qoldi. Samarqandda esa har bahor sizning bog'ingiz gullaydi." % v]
