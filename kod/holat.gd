extends RefCounted
# O'yinchining holati va qoidalari. Ssenariy yo'q: hamma narsa shu sonlardan kelib chiqadi.
const Olam = preload("res://kod/olam.gd")
const FAYL := "user://saqlov.json"
const YANGI := {"rejim": "hikoya", "kun": 1, "otliq": 6, "kamonchi": 2, "nayzachi": 0, "qalqonchi": 0, "oltin": 60, "husayn": 50, "ittifoq": false,
	"yengilgan": {}, "ovoz": 0.8, "musiqa": 0.6, "grafika": 2, "avto": false, "tejash": false, "korish": 1, "hisob": 1, "titra": true, "fps": false, "sezgir": 1.0, "boshlangan": false, "organdi": false, "tuman": {}, "talafot": {}, "qamal": {}, "voris": {}, "choqqi": 0, "korilgan": [], "shaxs": {}, "qiyin": 1, "ishora": 0, "tugma": {}, "tugma_k": 1.0, "chapaqay": false, "yozuv": 1.0, "ranglar": false, "kamera": 1,
	"egalik": {}, "kuch": {}, "munosabat": {}, "todalar": {}, "joyim": [], "nishon": "", "yol": 0.0, "soat": 8.0, "kuch_ot": 100.0, "dunyo_organdi": false,
	"uylar": {}, "mol": {}, "sovut": 0, "oq": 0, # xonadonlar (kod/oila.gd), bozordan olingan mol, sovut darajasi va qo'shimcha o'q (kod/bozor.gd)
	"olcham": 0, "yurish": [], "xabar": [], "usul": {}, "soliq": true, "karvon": [], "ombor": {}, "talangan": {}, "sorov": [], "nikoh": {}, # karvonlar va shaharlardagi mol (kod/karvon.gd)
	"sarkarda": [], "yangi_sarkarda": [], "ketgan": [], "jasur": [], "daftar": {}, "malham": 0, "tetik": -1, "ziyofat": -99, "aytilgan": {}, "buyruq": [], "elchi": [], "tugilgan": {}, "qissa": {"ochiq": [], "bolgan": {}, "ahd": [], "solnoma": []}} # soliq: har shahar kamida SOLIQ oltin to'laydi; yurish: davlatlarning yo'ldagi qo'shinlari; xabar: dunyo yangiliklari
const TELEFON := ["ovoz", "musiqa", "grafika", "avto", "tejash", "korish", "hisob", "titra", "fps", "sezgir", "tugma", "tugma_k", "chapaqay", "yozuv", "ranglar", "kamera"] # sozlama telefonniki, saqlovniki emas
const KAM := [0.8, 1.0, 1.7, 1.0] # kamera rejimlari: yaqin, o'rta, uzoq, ko'z bilan
const FASL := 7.0 # bir fasl necha kun
const KUN := 600.0 # bir kecha-kunduz necha soniya
const BOJ := 6 # kunlar uzaydi: bir kunlik boj ham shuncha barobar
const SOLIQ := 300 # katta soliq yoqilganda har shahar kuniga kamida shuncha to'laydi
const SHAHAR_OTLIQ := 1000 # olingan shaharda qoladigan otliqlar; ularni shaharning o'zi boqadi
const SHAHAR_PIYODA := 500 # va piyodalar: ikkalasi birga garnizon
const SAFGA := 200 # shahar olinganda Temurning o'z safiga qo'shiladigan otliqlar
const NARX := {"otliq": 12, "kamonchi": 9, "nayzachi": 7, "qalqonchi": 8}
const TURLAR := ["otliq", "kamonchi", "nayzachi", "qalqonchi"]
# Joylar: [uzunlik, kenglik] haqiqiy koordinata
const JOY := {
	"qaroqchi": {"nom": "Qaroqchilar", "izoh": "Buxoro yo'lida karvonlarni talayapti. Botqoqni bilmaydi, to'g'ri bostirib keladi.",
		"joy": [63.9, 38.7], "asos": 8, "osish": 4, "oltin": 70, "ob": "kunduz", "aql": false},
	"soliqchi": {"nom": "Mo'g'ul soliqchilari", "izoh": "Xo'jand atrofida turgan to'da. Intizomli, botqoqni aylanib o'tadi.",
		"joy": [69.3, 39.9], "asos": 30, "osish": 10, "oltin": 190, "ob": "shom", "aql": true},
	"husayn": {"nom": "Amir Husayn", "izoh": "Balxdagi kuchli amir. Do'st ham, raqib ham bo'lishi mumkin. Buni siz hal qilasiz.",
		"joy": [66.9, 36.9], "asos": 240, "osish": 0, "oltin": 1500, "ob": "kunduz", "aql": true},
	"ilyos": {"nom": "Ilyosxo'ja: Loy jangi", "izoh": "Mo'g'uliston xoni o'g'lining katta qo'shini Chirchiq bo'yida. Yomg'ir va botqoq.",
		"joy": [69.0, 41.1], "asos": 1050, "osish": 250, "oltin": 6000, "ob": "yomgir", "aql": true},
}
static var s: Dictionary = YANGI.duplicate(true)
static var asosiy: Node
static var sinov := false # Sozlamalar -> Sinov paytida saqlov yozilmaydi (kod/olchov.gd)
static var asl_qoshin := {} # mashq paytida haqiqiy qo'shin shu yerda: saqlovga doim shu yoziladi
static var toda := {} # hozir jang qilinayotgan yo'ldagi to'da: {id, nom, davlat, n}

static func yoqolgan(k: String) -> bool: return JOY.has(k) and (s.rejim == "ochiq" or int(s.yengilgan.get(k, 0)) > 0) # hikoya qarorgohi: bir marta yengilgach qaytib chiqmaydi, ochiq dunyoda umuman yo'q

# ---------- Ochiq dunyo: joylar, davlatlar, munosabat ----------
static func joy(k: String) -> Dictionary: # jang uchun joy ta'rifi: maxsus to'da, yo'ldagi to'da yoki shahar
	if JOY.has(k): return JOY[k]
	Olam.yukla()
	var ob := "shom" if s.soat < 7.5 or s.soat > 16.5 else "kunduz" # osmonning o'zi soatga qarab chiziladi
	var hv := havo(Vector2(s.joyim[0], s.joyim[1]) if k == "toda" and s.get("joyim") else Olam.joy(k) if k != "toda" else Vector2.ZERO)
	if hv.x == 1.0 and hv.y > 0.4: ob = "yomgir"
	if k == "toda": return {"nom": toda.nom, "ob": ob, "aql": toda.davlat != "qaroqchi", "oltin": 15 + int(toda.n * 3.5) + (40 if toda.get("karvon", false) else 0)}
	var j: Dictionary = Olam.J.joy[k]
	return {"nom": j.nom, "ob": ob, "aql": true, "oltin": 60 + int(j.boj) * 10 + 4 * maxi(0, kishi(k) - int(j.asos))}

static func kishi(k: String) -> int: # shahar qo'shini: kichik qal'ada 30-40 kishi, Samarqandda 3 ming, Xonbaliqda 38 ming
	var a: float = Olam.J.joy[k].asos
	return int(a) if a <= 40.0 else int(40.0 * pow(a / 40.0, 3.3))

static var _zor := [-1, 1.0] # [egalik xeshi, shaharlar hissasi]
static func zor() -> float: # siz kuchaygan sari raqiblar ham qo'shinini ko'paytiradi: shaharlaringizdan 2, eng katta qo'shiningizdan 5 barobargacha qo'shiladi
	var h: int = s.egalik.hash()
	if h != _zor[0]: _zor = [h, minf(2.0, shaharlar() / 25.0)]
	return (1.0 + _zor[1] + minf(5.0, int(s.choqqi) / 40000.0)) * [0.8, 1.0, 1.25][clampi(int(s.qiyin), 0, 2)] * (1.0 + _zor[1] * 0.15) # davlatingiz o'sgan sari qal'alar 30% gacha qo'shimcha odam oladi
static func choqqi() -> void: # shu paytgacha to'plangan eng katta qo'shin (sarkardalar bilan): askarni yashirib raqibni kuchsizlantirib bo'lmaydi
	var n := jami()
	for k: String in s.tuman: n += int(s.tuman[k])
	for b: Dictionary in s.buyruq: n += int(b.n)
	s.choqqi = maxi(int(s.choqqi), n)
static func toliq(k: String) -> int: # begona shaharning to'liq garnizoni
	return int(kishi(k) * zor())

static func egasi(k: String) -> String: return s.egalik.get(k, Olam.J.joy[k].davlat)
static func meniki(k: String) -> bool: return egasi(k) == "temur"
static func garnizon(k: String) -> int:
	if k == "balx" and not meniki(k): return soni("husayn")
	if JOY.has(k): return soni(k)
	return 0 if meniki(k) else int(s.kuch.get(k, toliq(k)))
static func posbon(k: String) -> int: # o'z shahringiz himoyasi: 1000 otliq, 500 piyoda va mahalliy soqchilar; jangdagi talafot kun sayin to'ladi
	return maxi(0, SHAHAR_OTLIQ + SHAHAR_PIYODA + 350 * shaxs().bino(k, "devor") + int(kishi(k) * 0.6) - int(s.talafot.get(k, 0)))
static func shahar_boji(k: String) -> int: return maxi(SOLIQ if s.soliq else 0, int(Olam.J.joy[k].boj * BOJ * maxf(1.0, kishi(k) * 0.5 / maxf(1.0, Olam.J.joy[k].asos)) * (1.0 + 0.15 * shaxs().bino(k, "bozor") + 0.04 * shaxs().qobil("siyosat")))) # kuniga
static func munosabat(d: String) -> int: return 100 if d == "temur" or (d == "husayn" and s.ittifoq) else int(s.munosabat.get(d, Olam.J.davlat[d].munosabat))
static func munosabat_ozgar(d: String, n: int) -> void:
	if d != "temur": s.munosabat[d] = clampi(munosabat(d) + n, -100, 100)
static func dushmanmi(d: String) -> bool: return munosabat(d) < -30
static func boj() -> int:
	Olam.yukla()
	var n := 0 if s.egalik.has("kesh") else shahar_boji("kesh") # uyingiz ham to'laydi
	for k: String in s.egalik: if meniki(k): n += shahar_boji(k)
	return n
# Kichik shahar kuchi olti barobar katta qo'shinga jangsiz taslim bo'lishi mumkin; katta qal'a faqat qamal yoki jang bilan olinadi
static func taslim(k: String) -> bool: return not JOY.has(k) and k != "balx" and garnizon(k) < 3000 and jami() >= garnizon(k) * 6
static func egalla(k: String) -> void:
	var eski := egasi(k)
	if not meniki(k): s.otliq += SAFGA
	s.egalik[k] = "temur"
	for y: Dictionary in s.yurish.duplicate(): # shu shahardan chiqqan qo'shin ortsiz qoldi, do'st davlatniki esa o'zi qaytadi: xaritada eski hujum belgisi qolmaydi
		if y.dan == k or y.ga == k and eski != "temur" and munosabat(y.davlat) > -30: s.yurish.erase(y)
	if eski != "temur": qissa().yoz("%s shahri sizniki bo'ldi." % Olam.J.joy[k].nom)
	if eski != "temur": _dunyo_ozgardi(k, eski, "temur")
	s.kuch.erase(k)
	s.talafot.erase(k)

# ---------- Uzoq qamal: Temur qal'a ostida kunlab turib, garnizonni holdan toydiradi ----------
# [kuniga garnizonning qancha ulushi kamayadi, bizdan qancha (himoyachiga nisbatan), har 100 askarga oltin, nomi]
static var qamal_q: Array = [] # [shahar, natija matni]: qamal topshirig'idan keyin dunyoda qamal oynasi yana ochiladi
const QAMAL_FOYDA := {"och": "Garnizon sekin kamayadi. Hamlada himoyachilar ruhi past, taslim bo'lish ehtimoli tez o'sadi.", "suv": "Garnizon tezroq kamayadi. Hamlada himoyachilar holsiz: tezroq yiqiladi.", "otish": "Eng tez, lekin qimmat. Har kun devorda bitta yoriq ochiladi: hamlaga narvonsiz kirasiz."}
const QAMAL := {"och": [0.09, 0.02, 0.0, "Yo'llarini to'sib, och qoldirish"], "suv": [0.15, 0.05, 2.0, "Suvini burib yuborish"], "otish": [0.22, 0.09, 5.0, "Manjaniqdan kecha-kunduz otish"]}
static func qamal_kuni(k: String) -> int: return int(s.qamal.kun) if s.qamal.get("joy", "") == k and s.kun - int(s.qamal.oxir) <= 1 else 0
static func qamal_narxi(usul: String) -> int: return int(jami() * QAMAL[usul][2] / 100.0)
static func qamal_xato(k: String, usul: String) -> String:
	if s.oltin < qamal_narxi(usul): return "Oltin yetmaydi: %d kerak." % qamal_narxi(usul)
	if jami() * 2 < garnizon(k): return "Qal'ani qurshashga askar yetmaydi: kamida %d kerak." % ceili(garnizon(k) / 2.0)
	return ""
static func qamal_taslim(k: String) -> float: # keyingi tongda darvoza o'zi ochilish ehtimoli
	if qamal_kuni(k) < 2 or jami() < garnizon(k) * 3: return 0.0
	return minf(0.75, 0.2 + 0.12 * int(s.qamal.get("usul", {}).get("och", 0)) + 0.05 * qamal_kuni(k))
static func qamal_ishi(k: String, usul: String, galaba: bool, n: Dictionary, safim: Dictionary, yov: int) -> Dictionary: # kod/topshiriq.gd dan keyin: kun natijasi shu jangga bog'liq
	var yoq := 0
	for t: String in TURLAR:
		var y := maxi(0, int(safim[t]) - int(n.get(t, 0)))
		s[t] = maxi(0, int(s[t]) - y)
		yoq += y
	shaxs().jang_tugadi(galaba, int(safim.values().reduce(func(a, b): return a + b)), egasi(k), int(n.get("yarador", 0)))
	if n.yaralandi and int(s.malham) > 0: s.malham = int(s.malham) - 1
	var m := qamal_qil(k, usul, 1 if galaba else -1, yov)
	return {"yoqotish": yoq, "oltin": 0, "davlat": egasi(k), "asir": 0, "olindi": meniki(k), "qoldi": garnizon(k), "ketdi": 0, "matn": ("Topshiriq bajarildi. " if galaba else "Topshiriq bajarilmadi: bu kungi qamal kam foyda berdi. ") + m}
static func qamal_qil(k: String, usul: String, jang := 0, yov := 0) -> String: # bir kun o'tadi; natijasini matn qilib qaytaradi. jang: 1 topshiriqni o'zim bajardim, -1 uddalay olmadim, 0 sarkardalarga topshirdim
	var u: Array = QAMAL[usul]
	var nom: String = Olam.J.joy[k].nom
	if jang == 0 and qamal_xato(k, usul): return qamal_xato(k, usul)
	s.oltin = maxi(0, int(s.oltin) - qamal_narxi(usul))
	var n := qamal_kuni(k)
	if n == 0: munosabat_ozgar(egasi(k), -45)
	var egasi_ := egasi(k)
	var us: Dictionary = s.qamal.get("usul", {}) if n else {}
	if jang >= 0: us[usul] = int(us.get(usul, 0)) + 1
	s.qamal = {"joy": k, "kun": n + 1, "oxir": s.kun + 1, "usul": us}
	soat_ot(24.0) # qamaldagi shaharga yordam kirmaydi: garnizoni bu kun to'lmaydi (kunlar)
	if egasi(k) != egasi_: return "%s ni shu kuni boshqa qo'shin egalladi: endi u %sniki." % [nom, Olam.J.davlat[egasi(k)].nom]
	var d := garnizon(k)
	var chiqdi: bool = jang == 0 and randf() < 0.22
	var u_d := mini(d - 1, int(d * minf(0.4, u[0] * (1.0 + 0.2 * n)) * randf_range(0.8, 1.2) * [1.0, 1.6, 0.4][jang]))
	u_d = mini(d - 1, maxi(u_d, yov))
	var yoq := mini(int(jami() * 0.12), int(d * u[1] * (2.5 if chiqdi else 1.0) * randf_range(0.7, 1.3)))
	yoq = clampi(yoq, 0, maxi(0, jami() - 3))
	if jang: yoq = 0 # yo'qotish jangda hisoblandi
	_kamay(yoq)
	s.kuch[k] = d - u_d
	var m := "Qamalning %d-kuni. Qal'a %d kishi yo'qotdi, %d qoldi. Bizdan %d kishi ketdi." % [n + 1, u_d, d - u_d, yoq]
	if chiqdi: m += " Tunda himoyachilar darvozadan chiqib, qarorgohga hujum qilishdi."
	if randf() < qamal_taslim(k):
		egalla(k)
		m += " Ertalab darvoza ochildi: %s taslim bo'ldi!" % nom
	saqla()
	return m

static func qissa() -> GDScript: return load("res://kod/qissa.gd") # preload bo'lsa, ikki skript bir-birini kutib qoladi

static var _shx: GDScript
static func shaxs() -> GDScript:
	if not _shx: _shx = load("res://kod/shaxs.gd")
	return _shx

static var _kv: GDScript
static func karvon() -> GDScript:
	if not _kv: _kv = load("res://kod/karvon.gd")
	return _kv

const QUM := ["marv", "kat", "xeva", "jand", "mangishloq", "tabas", "yazd", "kirmon", "bam", "zaranj", "tadmur", "basra", "gazza", "qohira", "lop", "charchan", "kucha", "dunxuan", "xaraxoto"] # cho'l bo'yidagi joylar
static func havo(p: Vector2) -> Vector2: # shu yer va soatdagi ob-havo: 0 ochiq, 1 yomg'ir, 2 qum bo'roni; kuchi. Har 5 soat bir bo'lak, kunga bog'liq: saqlovda joy egallamaydi
	var t: float = (s.kun * 24.0 + s.soat) / 5.0
	var chol := QUM.any(func(k): return Olam.joy(k).distance_to(p) < 420.0)
	var r := fposmod(sin(floorf(t) * 12.9898 + floorf(p.x / 4000.0) * 3.1) * 43758.5453, 1.0)
	var f := fposmod(t, 1.0)
	var kuch := smoothstep(0.0, 0.16, f) * smoothstep(1.0, 0.84, f)
	if chol: return Vector2(2, kuch) if r < 0.3 else Vector2.ZERO
	return Vector2(1, kuch) if r < [0.34, 0.12, 0.3, 0.0][["bahor", "yoz", "kuz", "qish"].find(fasl_nomi())] else Vector2.ZERO

static func fasl_nomi() -> String: return ["bahor", "yoz", "kuz", "qish"][int(fposmod((s.kun - 1.0 + s.soat / 24.0) / FASL + 0.2, 4.0))]
static func soat_ot(n: float) -> int: # n soat o'tdi; nechta yangi kun boshlandi
	s.soat = float(s.soat) + n
	var k := int(s.soat / 24.0)
	s.soat -= k * 24.0
	kunlar(k)
	karvon().yur(n)
	return k

static func kunlar(n: int) -> void: # vaqt o'tdi: boj yig'iladi, qamaldagi shaharlar kuch to'playdi
	if n <= 0: return
	Olam.yukla()
	s.kun += n
	s.oltin += boj() * n
	for k: String in s.kuch.keys():
		if s.qamal.get("joy", "") == k and s.kun <= int(s.qamal.oxir): continue
		s.kuch[k] = int(s.kuch[k]) + n * maxi(6, int(toliq(k) * 0.05))
		if s.kuch[k] >= toliq(k): s.kuch.erase(k)
	for k: String in s.talafot.keys():
		s.talafot[k] = int(s.talafot[k]) - n * 100
		if s.talafot[k] <= 0: s.talafot.erase(k)
	for k: String in s.tuman: # har sarkarda o'z qo'shiniga odam yig'ib boradi
		if s.tuman[k] > 0: s.tuman[k] = mini(tuman_sigim(k), int(s.tuman[k]) + n * maxi(2, int(s.tuman[k] * 0.01)))
	for k: String in s.todalar.keys(): if s.kun - int(s.todalar[k]) > 1: s.todalar.erase(k) # tarqalgan to'da o'rniga yangisi yig'iladi
	choqqi()
	vorislar()
	for i in mini(n, 20):
		_urushlar()
		_buyruqlar()
		karvon().kun_otdi()
		shaxs().kun_otdi(int(s.kun) - mini(n, 20) + i + 1)
	for i in mini(n, 4): qissa().kun_otdi()
	for i in mini(n, 3): sorov().kun_otdi()
	s.elchi = s.elchi.filter(func(e): return s.kun < int(e.kun) + ELCHI_KUN)
	for k: String in s.aytilgan.keys(): if s.kun - int(s.aytilgan[k][0]) > 12: s.aytilgan.erase(k)

# ---------- Davlatlar o'zaro urushadi: Temur aralashmasa ham dunyo o'zgarib turadi ----------
const YUR_KUN := 2.0 # qo'shin qo'shni shaharga ikki kunda yetadi
static func yol_kuni(b: Dictionary) -> float: return 1.0 if b.hol == "yol" and meniki(b.ga) else YUR_KUN # o'z yurtida yo'l qisqa: himoyaga bir kunda yetadi
static func sorov() -> GDScript: return load("res://kod/sorov.gd")
static func urushqoqmi(k: String) -> bool: return not JOY.has(k) and k != "kesh" and int(Olam.J.joy[k].asos) > 0 and (k != "balx" or not husayn_tirik())
static func yutish(biz: int, ular: int, qala := false) -> float: # jangdan oldingi taxmin: 0..1. Devor ortidagi himoyachi 1.7 barobar kuchli
	var r := biz / maxf(1.0, ular * (1.7 if qala else 1.0))
	return clampf(r * r / (1.0 + r * r), 0.02, 0.98)
static func xavf(k: String) -> int: return s.yurish.reduce(func(a, y): return a + (int(y.n) if y.ga == k else 0), 0) # shu shahar ustiga kelayotgan askarlar
static func xabar_turi(m: String) -> int: # 2 xavf, 1 yutuq, 0 yangilik
	for x: String in ["ustiga yurdi", "shahringiz", "isyon", "chekindi", "boy berdi", "tortib oldi", "tovon olib"]: if x in m: return 2
	for x: String in ["ni oldi!", "oldingiz", "qaytib keldi", "tor-mor", "sarkarda bo'ldi", "xizmatga qaytdi", "sovg'a", "qildingiz"]: if x in m: return 1
	return 0
static func xabar_joyi(m: String) -> String: # xabarda aytilgan shahar; bo'sh: joy aytilmagan. Uzun nom birinchi: "Xo'jand" ichidan "Jand" chiqmasin
	var r := ""
	m = m.replace("Saroyda ", "").replace("Saroyingiz", "") # Saroy shahri emas
	for k: String in Olam.J.joy: if m.contains(Olam.J.joy[k].nom) and RegEx.create_from_string("\\b%s(ni|ga|da|dan|ning)?\\b" % Olam.J.joy[k].nom).search(m) and (r == "" or Olam.J.joy[k].nom.length() > Olam.J.joy[r].nom.length()): r = k
	return r
static func xabar(m: String) -> void:
	s.xabar.push_front([s.kun, m])
	s.xabar.resize(mini(s.xabar.size(), 14))

# Taxt vorislari: [qaysi kundan, hukmdor, urushqoqligi, sizga munosabati qanchaga o'zgaradi]. Tarixdagi tartibda, o'yin vaqtiga zichlab
const VORIS := {"usmonli": [[0, "Sulton Murod", 0.7, 0], [60, "Sulton Boyazid Yildirim", 1.0, -30]], "mogul": [[0, "Tug'luq Temurxon", 0.9, 0], [30, "Ilyosxo'ja", 0.9, 0], [70, "Amir Qamariddin", 1.0, -10]],
	"misr": [[0, "Sulton Sha'bon", 0.4, 0], [70, "Sulton Barquq", 0.7, -25]], "jaloiriy": [[0, "Shayx Uvays", 0.4, 0], [65, "Sulton Ahmad Jaloyir", 0.6, -10]], "qoraqoyunli": [[0, "Bayram Xoja", 0.8, 0], [75, "Qora Yusuf", 1.0, -20]],
	"muzaffar": [[0, "Shoh Shujo", 0.4, 0], [65, "Shoh Mansur", 0.8, -30]], "xorazm": [[0, "Husayn So'fi", 0.4, 0], [40, "Yusuf So'fi", 0.6, -10]], "dehli": [[0, "Feruzshoh Tug'luq", 0.3, 0], [80, "Mahmudshoh Tug'luq", 0.4, 0]], "litva": [[0, "Buyuk knyaz Olgerd", 0.6, 0], [80, "Buyuk knyaz Vitovt", 0.7, 0]]}
static func vorislar() -> void:
	for d: String in VORIS:
		var x: Array = VORIS[d].filter(func(v): return s.kun >= v[0])[-1]
		Olam.J.davlat[d].hukmdor = x[1]
		Olam.J.davlat[d].xulq = x[2]
		if x[0] == 0 or s.voris.get(d, "") == x[1]: continue
		s.voris[d] = x[1]
		munosabat_ozgar(d, x[3])
		if davlat_shaharlari(d) > 0: xabar("%s taxtiga %s o'tirdi." % [Olam.J.davlat[d].nom, x[1]])

static func chochish() -> int: return mini(10, shaharlar() - 10) # davlatingiz kattalashgan sari betaraf qo'shnilar ham sizdan cho'chib, bostirib keladi
static func _urushlar() -> void:
	var yetdi: Array = s.yurish.filter(func(y): return s.kun >= int(y.kun) + YUR_KUN)
	s.yurish = s.yurish.filter(func(y): return s.kun < int(y.kun) + YUR_KUN)
	for y: Dictionary in yetdi: _qamal(y)
	var band := {}
	for y: Dictionary in s.yurish: band[y.davlat] = true
	for k: String in Olam.J.joy:
		var d := egasi(k)
		if d == "temur" or band.has(d) or not urushqoqmi(k) or randf() > float(Olam.J.davlat[d].xulq) * 0.05: continue
		# hukmdor eng foydali va kuchi yetadigan qo'shnini tanlaydi; do'stiga va kuchlisiga tegmaydi
		var n := int(garnizon(k) * 0.75)
		var hamma := maxi(n, int(davlat_kuchi(d) * 0.35)) # sizga qarshi butun davlatdan qo'shin yig'iladi
		var eng := 1.25
		var tan := ""
		for q: Array in Olam.graf.get(k, []):
			var g: String = q[0]
			var e := egasi(g)
			if e == d or not urushqoqmi(g) or (e == "temur" and munosabat(d) >= chochish()): continue
			var nisbat := (hamma if e == "temur" else n) / float(maxi(1, int(posbon(g) * 0.5) if e == "temur" else garnizon(g))) * (1.0 + 0.02 * float(Olam.J.joy[g].boj))
			if nisbat > eng:
				eng = nisbat
				tan = g
		if tan != "" and meniki(tan) and randf() < 0.33: continue # sizga hujum kamroq, lekin kelgani kuchliroq
		if tan != "" and meniki(tan): n = mini(hamma, int(posbon(tan) * randf_range(0.6, 1.9))) # goh garnizonning o'zi yetadi, goh yordam kerak bo'ladi
		if tan == "" or n < 20: continue
		s.kuch[k] = maxi(int(garnizon(k) * 0.25), garnizon(k) - n)
		s.yurish.append({"dan": k, "ga": tan, "davlat": d, "n": n, "kun": s.kun})
		band[d] = true
		if munosabat(egasi(tan)) > 5 and not meniki(tan): elchi_kel(egasi(tan), "yordam", {"yov": d, "joy": tan, "n": n})
		if meniki(tan) and posbon(tan) < n * 1.1: sorov().himoya(tan, n, d)
		if meniki(tan): xabar("%s qo'shini %s ustiga yurdi: %d kishi! Ikki kunda yetadi. Garnizon %d: %s" % [Olam.J.davlat[d].nom, Olam.J.joy[tan].nom, n, posbon(tan), "kuchi yetadi." if posbon(tan) >= n * 1.1 else "kuchi yetmaydi, himoyaga sarkarda yuboring!"])
		elif n >= 1500: xabar("%s %s ustiga qo'shin tortdi: %d kishi." % [Olam.J.davlat[d].nom, Olam.J.joy[tan].nom, n])

static func _yordam(k: String, n: int) -> void: # garnizon yetmasa, bo'sh sarkarda o'z qo'shini bilan buyruq kutmay yetib boradi
	if posbon(k) >= n * 1.1: return
	var l: Array = sarkarda_lar().filter(func(i): return not bandmi(i) and tuman(i) >= 200)
	l.sort_custom(func(a, b): return tuman(a) > tuman(b))
	if l: yubor(l[0], k, 0)

static func _qamal(y: Dictionary) -> void: # yurish manziliga yetdi
	var g: String = y.ga
	var ega := egasi(g)
	if ega == y.davlat: # yo'lda ekan, shahar o'ziniki bo'lib qolgan
		return
	var h := posbon(g) if ega == "temur" else garnizon(g)
	for b: Dictionary in s.buyruq: if b.ga == g and (b.hol == "himoya" or b.hol == "yol" and s.kun >= int(b.kun) + yol_kuni(b)) and ega == "temur": h += int(b.n * (1.0 + 0.1 * mahorat(int(b.kim))))
	var nom: String = Olam.J.joy[g].nom
	var kim: String = Olam.J.davlat[y.davlat].nom
	if int(y.n) * randf_range(0.8, 1.2) > h * 1.1:
		s.egalik[g] = y.davlat
		s.kuch[g] = mini(toliq(g), maxi(12, int(y.n) - int(h * 0.6)))
		_dunyo_ozgardi(g, ega, y.davlat)
		s.talafot.erase(g)
		if ega == "temur":
			munosabat_ozgar(y.davlat, -20)
			qissa().yoz("%s qo'ldan ketdi: uni %s oldi." % [nom, kim])
		xabar(("%s shahringiz %sni bosib oldi!" if ega == "temur" else "%s %sni egalladi.") % [kim, nom])
	else:
		if ega == "temur": s.talafot[g] = int(s.talafot.get(g, 0)) + mini(int(posbon(g) * 0.8), int(int(y.n) * 0.5))
		else: s.kuch[g] = maxi(10, h - int(int(y.n) * 0.5))
		xabar(("Soqchilaringiz %s hujumini %s ostida qaytardi." if ega == "temur" else "%s %sni ololmay qaytdi.") % [kim, nom])

# ---------- Sarkardalar: Temur saroydan turib boshqa janglarni boshqaradi ----------
const SARKARDA := [["Amir Joku Barlos", 5], ["Amir Sayfiddin", 4], ["Oqbug'o Bahodir", 4], ["Xitoy Bahodir", 5], ["Shayx Nuriddin", 6], ["Amir Shohmalik", 6],
	["Mironshoh Mirzo", 5], ["Umarshayx Mirzo", 6], ["Shohruh Mirzo", 5], ["Muhammad Sulton Mirzo", 6], ["Pirmuhammad Mirzo", 4], ["Sulton Husayn Mirzo", 4]] # oxirgi oltitasi: Temurning o'g'il va nabiralari
const YUR_NARX := 0.5 # har askarga kuniga emas, bir yurishga ketadigan oltin
static func sarkardalar() -> int: return mini(SARKARDA.size(), 1 + int(shaharlar() / 2.0)) if shaharlar() or jami() >= 100 else 0
static func sarkarda_lar() -> Array: # raqamlari: 0-11 tarixiy amirlar va shahzodalar, 100 dan boshlab o'yinchi yaratganlari (yangi_sarkarda: [ismi, mahorati, tajribasi])
	return range(sarkardalar()).filter(func(i): return not ketganmi(i)) + range(100, 100 + s.yangi_sarkarda.size())
static func ketganmi(i: int) -> bool: return s.ketgan.any(func(x): return int(x) == i) # bo'shatilgan tarixiy amir
static func sarkarda_nomi(i: int) -> String: return SARKARDA[i][0] if i < 100 else str(s.yangi_sarkarda[i - 100][0])
static func mahorat(i: int) -> float:
	if i >= 100: return float(s.yangi_sarkarda[i - 100][1]) + minf(5.0, float(s.yangi_sarkarda[i - 100][2]))
	return SARKARDA[i][1] + minf(4.0, float(s.sarkarda[i]) if i < s.sarkarda.size() else 0.0)
static func tajriba(i: int, x: float) -> void:
	if i >= 100: s.yangi_sarkarda[i - 100][2] = float(s.yangi_sarkarda[i - 100][2]) + x
	else:
		while s.sarkarda.size() < SARKARDA.size(): s.sarkarda.append(0.0)
		s.sarkarda[i] = float(s.sarkarda[i]) + x
const YANGI_SARKARDA := 18 # eng ko'pi: 12 tarixiy sarkarda bilan jami 30
const ISMLAR := ["Botir", "Temirtosh", "Jahongir", "Alp Arslon", "Sulton", "Qutlug'", "Bahrom", "Elchibek", "Tog'ay", "Rustam", "Siyovush", "Yodgor", "Berdibek", "Mirzo Said", "Qorabotir", "Davlatyor"]
static func sarkarda_narxi() -> int: return 40 + 80 * s.yangi_sarkarda.size()
static func sarkarda_yarat(ism: String) -> String: # xato bo'lsa sababi
	ism = ism.strip_edges().left(24)
	if ism == "": return "Sarkardaga ism qo'ying"
	if sarkarda_lar().any(func(i): return sarkarda_nomi(i) == ism): return "Bunday ismli sarkarda bor"
	if s.yangi_sarkarda.size() >= YANGI_SARKARDA: return "Yangi sarkardalar soni to'ldi"
	if s.oltin < sarkarda_narxi(): return "Oltin yetmaydi: %d kerak" % sarkarda_narxi()
	s.oltin -= sarkarda_narxi()
	s.yangi_sarkarda.append([ism, 3.0, 0.0])
	xabar("%s sarkarda bo'ldi." % ism)
	saqla()
	return ""
static func boshat(i: int) -> String: # sarkardani xizmatdan bo'shatadi; xato bo'lsa sababi
	if not i in sarkarda_lar(): return "Bunday sarkarda yo'q"
	if bandmi(i): return "%s hozir yurishda. Avval uni qaytaring." % sarkarda_nomi(i)
	xabar("%s xizmatdan bo'shatildi." % sarkarda_nomi(i))
	s.otliq += tuman(i) # qo'shini Temurga qaytadi
	s.tuman.erase(sarkarda_nomi(i))
	if i < 100: s.ketgan.append(i)
	else:
		s.daftar.erase(sarkarda_nomi(i))
		s.yangi_sarkarda.remove_at(i - 100)
		for b: Dictionary in s.buyruq: if int(b.kim) > i: b.kim = int(b.kim) - 1 # ro'yxat siljidi: yurishdagilar o'z raqamida qoladi
	saqla()
	return ""
static func chaqir(i: int) -> void: # bo'shatilgan tarixiy amir qaytadi
	s.ketgan = s.ketgan.filter(func(x): return int(x) != i)
	xabar("%s xizmatga qaytdi." % sarkarda_nomi(i))
	saqla()

# ---------- Tuman: har sarkardaning o'z qo'shini. Temurning qo'shini (jami) hisobiga kirmaydi, sarkarda bilan yuradi ----------
static func tuman(i: int) -> int: return int(s.tuman.get(sarkarda_nomi(i), 0))
static func tuman_sigim(ism: String) -> int: # mohir sarkarda ko'proq odamni boshqaradi
	for i: int in sarkarda_lar(): if sarkarda_nomi(i) == ism: return int(mahorat(i) * 1000.0)
	return 3000
static func tuman_ber(i: int, n: int) -> String: # Temur safidan sarkardaga o'tkazadi; manfiy: qaytarib oladi. Xato bo'lsa sababi
	if bandmi(i): return "%s hozir yurishda" % sarkarda_nomi(i)
	n = clampi(n, -tuman(i), mini(maxi(0, s.otliq - 3), maxi(0, tuman_sigim(sarkarda_nomi(i)) - tuman(i))))
	if n == 0: return "Bo'sh otliq yo'q yoki uning qo'shini to'lgan"
	s.otliq -= n
	s.tuman[sarkarda_nomi(i)] = tuman(i) + n
	saqla()
	return ""

# ---------- Jasurlar: jangda o'zini ko'rsatgan oddiy askar asta-sekin nomzodgacha ko'tariladi ----------
# s.jasur: [{ism, yurt, tur, ball, jang, yiqitgan, ish: [[kun, joy, matn]]}]
const JASUR := 14 # kuzatuvdagilar eng ko'pi; to'lsa, eng kam hissa qo'shgani unutiladi
const UNVON := [[0.0, "Navkar"], [10.0, "O'nboshi"], [24.0, "Yuzboshi"], [44.0, "Mingboshi"]]
const NOMZOD := 60.0
const NOMZOD_JANG := 3 # bitta omadli jang yetmaydi
const YURT := ["Kesh", "Samarqand", "Buxoro", "Termiz", "Nasaf", "Xo'jand", "Toshkent", "Balx", "Andijon", "Xuttalon"]
# Jang daftari: ismi -> {jang, galaba, yiq: o'zi yiqitgan, guruh: guruhi yiqitgan, l: [[kun, joy, g'alaba, yiqitgan, guruhi, ishi]]} (l: yangisi birinchi)
const DAFTAR := 20
static func daftar_yoz(ism: String, joy_nomi: String, galaba: bool, yiq: int, ish := "", guruh := 0) -> void:
	var d: Dictionary = s.daftar.get_or_add(ism, {"jang": 0, "galaba": 0, "yiq": 0, "guruh": 0, "l": []})
	d.jang = int(d.jang) + 1
	d.galaba = int(d.galaba) + int(galaba)
	d.yiq = int(d.yiq) + yiq
	d.guruh = int(d.guruh) + guruh
	d.l.push_front([s.kun, joy_nomi, int(galaba), yiq, guruh, ish])
	d.l.resize(mini(d.l.size(), DAFTAR))
static func daftar(ism: String) -> String: # bir qatorlik xulosa
	if not ism in s.daftar: return "Hali jang ko'rmagan"
	var d: Dictionary = s.daftar[ism]
	return "%d jang, %d g'alaba. O'zi %d dushmanni yiqitgan%s, bir jangda eng ko'pi %d" % [d.jang, d.galaba, d.yiq, ", guruhi %d" % d.guruh if int(d.guruh) else "", d.l.map(func(x): return int(x[3])).max()]
static func unvon(x: Dictionary) -> String:
	if nomzodmi(x): return "Sarkardalikka nomzod"
	return UNVON.filter(func(u): return float(x.ball) >= u[0])[-1][1]
static func nomzodmi(x: Dictionary) -> bool: return float(x.ball) >= NOMZOD and int(x.jang) >= NOMZOD_JANG
static func nomzodlar() -> Array: return s.jasur.filter(nomzodmi)
static func yangi_ism() -> String:
	var bor: Array = s.jasur.map(func(x): return x.ism) + sarkarda_lar().map(sarkarda_nomi)
	var l := []
	for a: String in ISMLAR + OGIL + ["Polvon", "Xudoyberdi", "To'xta", "Eson", "Tangriberdi", "Olloyor", "Norbo'ta", "Qilich", "Bo'ri", "O'rmon"]:
		for b: String in ["", " Barlos", " Jaloyir", " Arlot", " Qavchin", " Bahodir"]: if not a + b in bor and not "Amir " + a in bor: l.append(a + b)
	return l.pick_random()
# natija: jasurlar va yangi ajralganlar [{x: ro'yxatdagisi yoki {}, tur, ball, yiqitgan, ish: [matn], halok}]
static func jasorat(joy_nomi: String, natija: Array, galaba := true) -> Array: # ekranda ko'rsatiladigan xabarlarni qaytaradi
	var r := []
	for n: Dictionary in natija:
		var x: Dictionary = n.x
		if n.halok:
			if x.is_empty(): continue
			s.jasur.erase(x)
			s.daftar.erase(x.ism)
			r.append("%s %s jangda halok bo'ldi." % [unvon(x), x.ism])
			continue
		if x.is_empty():
			x = {"ism": yangi_ism(), "yurt": YURT.pick_random(), "tur": n.tur, "ball": 0.0, "jang": 0, "yiqitgan": 0, "ish": []}
			s.jasur.append(x)
		var u := unvon(x)
		x.ball = float(x.ball) + n.ball
		x.jang = int(x.jang) + 1
		x.yiqitgan = int(x.yiqitgan) + n.yiqitgan
		daftar_yoz(x.ism, joy_nomi, galaba, n.yiqitgan, ", ".join(n.ish))
		for m: String in n.ish: x.ish.push_front([s.kun, joy_nomi, m])
		x.ish.resize(mini(x.ish.size(), 6))
		if unvon(x) != u: r.append("%s endi %s." % [x.ism, unvon(x).to_lower()])
	for m: String in r: xabar(m)
	s.jasur.sort_custom(func(a, b): return float(a.ball) > float(b.ball))
	for x: Dictionary in s.jasur.slice(JASUR): s.daftar.erase(x.ism)
	s.jasur.resize(mini(s.jasur.size(), JASUR))
	return r
static func nomzod_mahorat(x: Dictionary) -> float: return minf(6.0, 3.0 + float(x.ball) / 60.0)
static func tayinla(x: Dictionary) -> String: # nomzod sarkarda bo'ladi; xato bo'lsa sababi
	if not nomzodmi(x): return "%s hali nomzod emas" % x.ism
	if s.yangi_sarkarda.size() >= YANGI_SARKARDA: return "Sarkardalar soni to'ldi. Avval birini bo'shating."
	var ism := ("Amir " + str(x.ism)).left(24)
	s.yangi_sarkarda.append([ism, nomzod_mahorat(x), 0.0])
	s.jasur.erase(x)
	if x.ism in s.daftar: # daftari o'zi bilan ketadi
		s.daftar[ism] = s.daftar[x.ism]
		s.daftar.erase(x.ism)
	xabar("%s sarkarda bo'ldi: %d jangda %d dushmanni yiqitgan." % [ism, x.jang, x.yiqitgan])
	saqla()
	return ""

# Ziyofat: qo'shin ruhi ikki kun baland turadi
const MALHAM := [40, 3] # narxi va ko'pi bilan nechta olib yurish mumkin
static func malham_ol() -> String:
	if int(s.malham) >= MALHAM[1]: return "Xurjuningizda %d ta malham bor, amirim. Shu yetadi." % s.malham
	if s.oltin < MALHAM[0]: return "Dorivor o'tlarga oltin yetmaydi: %d kerak." % MALHAM[0]
	s.oltin -= MALHAM[0]
	s.malham = int(s.malham) + 1
	saqla()
	return ""
static func faslgacha() -> int: # keyingi faslga necha kun qoldi
	return ceili((1.0 - fposmod((s.kun - 1.0 + s.soat / 24.0) / FASL + 0.2, 1.0)) * FASL)
static func ziyofat_narxi() -> int: return 40 + int(jami() * 0.1)
static func ziyofatda() -> bool: return s.kun - int(s.ziyofat) <= 2
static func ziyofat_ber() -> String:
	if ziyofatda(): return "Yaqinda ziyofat bo'ldi, qo'shin kayfiyati hali baland."
	if s.oltin < ziyofat_narxi(): return "Oltin yetmaydi: %d kerak" % ziyofat_narxi()
	s.oltin -= ziyofat_narxi()
	s.ziyofat = s.kun
	xabar("Saroyda katta ziyofat berildi.")
	saqla()
	return ""

static func bandmi(i: int) -> bool: return s.buyruq.any(func(b): return int(b.kim) == i)
static func nishonlar() -> Array: # sarkarda yetib bora oladigan shaharlar: o'zimiznikiga qo'shnilar
	var r := []
	for k: String in Olam.J.joy:
		if meniki(k) or k == "kesh":
			for q: Array in Olam.graf.get(k, []): if not meniki(q[0]) and urushqoqmi(q[0]) and not q[0] in r and not s.buyruq.any(func(b): return b.ga == q[0]): r.append(q[0])
	r.sort_custom(func(a, b): return garnizon(a) < garnizon(b))
	return r

static func yubor(i: int, ga: String, n: int) -> String: # sarkardani yurishga yoki o'z shahringiz himoyasiga yuboradi; xato bo'lsa sababi
	if not i in sarkarda_lar() or bandmi(i): return "Bu sarkarda band"
	var oz := tuman(i)
	if n + oz < 20 or n > 0 and n > s.otliq - 3: return "Otliq yetmaydi"
	var bizdan := n
	n += oz
	var narx := int(n * YUR_NARX)
	if s.oltin < narx: return "Oltin yetmaydi: %d kerak" % narx
	s.oltin -= narx
	s.otliq -= bizdan
	s.tuman.erase(sarkarda_nomi(i))
	s.buyruq.append({"tuman": oz, "kim": i, "ga": ga, "n": n, "bosh": n, "kun": s.kun, "hol": "yol", "usul": "qurshov"})
	xabar("%s %d otliq bilan %s tomon yo'l oldi." % [sarkarda_nomi(i), n, Olam.J.joy[ga].nom])
	saqla()
	return ""

static func buyruq_matni(b: Dictionary) -> String: # sarkarda hozir nima qilyapti: saroy va xaritada bir xil
	var ga: String = Olam.J.joy[b.ga].nom
	var kun := maxi(1, int(b.kun) + yol_kuni(b) - int(s.kun))
	match b.hol:
		"yol": return "%s sari yo'lda: %d otliq, %d kunda yetadi" % [ga, b.n, kun]
		"qayt": return "%sdan qaytyapti: %d otliq, %d kunda yetadi" % [ga, b.n, kun]
		"himoya": return "%s himoyasida: %d otliq" % [ga, b.n]
	return "%s qamalida: %d otliq, qal'ada %d himoyachi" % [ga, b.n, garnizon(b.ga)]
static func buyruq_ulush(b: Dictionary) -> float: # yo'lning qancha qismi bosildi: 0 jo'nagan joyi, 1 manzil
	var u := clampf((s.kun + s.soat / 24.0 - float(b.kun)) / yol_kuni(b), 0.0, 1.0)
	return u if b.hol == "yol" else 1.0 - u if b.hol == "qayt" else 1.0

static func qaytar(b: Dictionary) -> void: # yo'lda ikki kun
	b.hol = "qayt"
	b.kun = s.kun
	saqla()

static func _buyruqlar() -> void: # bir kun o'tdi: har sarkarda o'z vaziyatini o'zi baholaydi
	for b: Dictionary in s.buyruq.duplicate():
		var kim: String = sarkarda_nomi(int(b.kim))
		var nom: String = Olam.J.joy[b.ga].nom
		if b.hol == "qayt":
			if s.kun >= int(b.kun) + YUR_KUN:
				var oz := mini(int(b.get("tuman", 0)), int(b.n))
				if oz: s.tuman[kim] = oz
				s.otliq += int(b.n) - oz
				s.buyruq.erase(b)
				xabar("%s %d otliq bilan qaytib keldi." % [kim, b.n])
			continue
		if b.hol == "himoya":
			if not meniki(b.ga): qaytar(b)
			continue
		if b.hol == "yol":
			if s.kun < int(b.kun) + yol_kuni(b): continue
			b.hol = "himoya" if meniki(b.ga) else "qamal"
			if b.hol == "qamal": munosabat_ozgar(egasi(b.ga), -45)
			xabar("%s %s." % [kim, "%s himoyasiga turdi" % nom if b.hol == "himoya" else "%sni qamal qildi" % nom])
			continue
		if meniki(b.ga):
			qaytar(b)
			continue
		var d := garnizon(b.ga)
		var k := mahorat(int(b.kim)) / 5.0 * randf_range(0.8, 1.2)
		if b.n > d * 3.0: b.usul = "hamla" # ustunligi katta: sarkarda o'zi hamlaga o'tadi
		var ham: bool = b.usul == "hamla"
		var yoq := mini(int(b.n), int(d * (0.16 if ham else 0.04) / k)) # hamla tez, lekin qimmat; qurshov sekin va arzon
		var u := mini(d, int(b.n * (0.22 if ham else 0.07) * k) + 2)
		d -= u
		b.yov = int(b.get("yov", 0)) + u # yurishda yiqitilganlar: jang daftariga
		b.n = int(b.n) - yoq
		if d <= int(b.n * 0.12) and b.n > 0:
			tajriba(int(b.kim), 0.5)
			s.oltin += int(Olam.J.joy[b.ga].boj) * 12
			egalla(b.ga)
			daftar_yoz(kim, nom, true, 0, "mustaqil yurishda qal'ani oldi", b.yov + d)
			xabar("%s %sni oldi! Omon qolgan otliq: %d." % [kim, nom, b.n])
			qaytar(b)
			continue
		s.kuch[b.ga] = maxi(1, d)
		if b.n < b.bosh * 0.35 and b.n < d * 1.2: # yengilishini ko'rdi: buyruq kutmay, qolganini olib qaytadi
			daftar_yoz(kim, nom, false, 0, "qal'ani ololmay chekindi", b.yov)
			xabar("%s %sdan chekindi: %d otliq qoldi, qal'ada %d himoyachi." % [kim, nom, b.n, d])
			qaytar(b)

# ---------- Elchilar: vaqt bo'yicha emas, dunyodagi o'zgarishga javoban keladi ----------
const ELCHI_KUN := 8 # shuncha kun javob kutadi
static func davlat_shaharlari(d: String) -> int: return Olam.J.joy.keys().filter(func(k): return egasi(k) == d and int(Olam.J.joy[k].asos) > 0).size()
static func davlat_kuchi(d: String) -> int:
	if d == "temur": return jami()
	var n := 0
	for k: String in Olam.J.joy: if egasi(k) == d: n += garnizon(k)
	return n

static func olis(a: String, b: String) -> float:
	var p: Array = Olam.J.joy[a].xz
	var q: Array = Olam.J.joy[b].xz
	return Vector2(p[0], p[1]).distance_to(Vector2(q[0], q[1]))

static func elchi_kel(d: String, tur: String, m := {}) -> void:
	if d in ["temur", "qaroqchi", "husayn"] or not s.boshlangan or shaharlar() == 0: return # shahri yo'q amirga elchi kelmaydi
	var meni: Array = Olam.J.joy.keys().filter(meniki)
	if tur in ["yordam", "ittifoq"] and not Olam.J.joy.keys().any(func(k): return egasi(k) == d and meni.any(func(q): return olis(k, q) < 3000.0)): return # olis yurtlar hali Temurni bilmaydi
	if s.elchi.any(func(e): return e.davlat == d) or s.elchi.size() >= 4: return
	s.elchi.append({"davlat": d, "tur": tur, "kun": s.kun}.merged(m))
	xabar("Saroyingizga %s elchisi keldi." % Olam.J.davlat[d].nom)

static func _dunyo_ozgardi(g: String, eski: String, yangi: String) -> void: # shahar qo'ldan qo'lga o'tdi: qo'shnilar shunga qarab ish tutadi
	if eski != "husayn" and davlat_shaharlari(eski) == 0: xabar("%s davlati quladi: so'nggi shahri %sni %s oldi." % [Olam.J.davlat[eski].nom, Olam.J.joy[g].nom, Olam.J.davlat[yangi].nom])
	elif yangi == "temur": elchi_kel(eski, "tahdid" if davlat_kuchi(eski) > jami() * 1.5 else "sulh", {"joy": g})
	elif munosabat(eski) > -30: elchi_kel(eski, "yordam", {"yov": yangi, "joy": g})
	for q: Array in Olam.graf.get(g, []):
		var d := egasi(q[0])
		if d == yangi or d == eski or d == "temur": continue
		if yangi == "temur": # kuchayib borayotgan Temurdan qo'rqqan yoki unga havas qilgan qo'shni
			if davlat_kuchi(d) < jami() * 0.6: elchi_kel(d, "tobe")
			elif munosabat(d) > -20: elchi_kel(d, "ittifoq")
		elif munosabat(yangi) < 0 and munosabat(d) > -20: elchi_kel(d, "ittifoq", {"yov": yangi})

static func elchi_matn(e: Dictionary) -> Array: # [gapi, rozi tugmasi, rad tugmasi]
	var joy_: String = Olam.J.joy[e.joy].nom if e.has("joy") else ""
	var yov: String = Olam.J.davlat[e.yov].nom if e.has("yov") else ""
	match e.tur:
		"sulh": return ["%sni oldingiz, qon yetarli to'kildi. Hukmdorim %d oltin yuborib, sulh so'raydi." % [joy_, elchi_oltin(e)], "Sulhga roziman (+%d oltin)" % elchi_oltin(e), "Rad etaman"]
		"tahdid": return ["%s bizniki edi! %d oltin tovon to'lang, yo'qsa qo'shinimiz yo'lga chiqadi." % [joy_, elchi_oltin(e)], "Tovon to'layman (−%d oltin)" % elchi_oltin(e), "Kelaversin!"]
		"yordam": return ["%s %s ustiga bostirib keldi. %d oltin beramiz, bizni yolg'iz qoldirmang." % [yov, joy_, elchi_oltin(e)], "Yordam beraman (+%d oltin)" % elchi_oltin(e), "Bu mening urushim emas"]
		"tobe": return ["Qudratingizni ko'rdik. Hukmdorim qilich yalang'ochlamay, har yili o'lpon to'lashga tayyor: hozir %d oltin." % elchi_oltin(e), "Qabul qilaman (+%d oltin)" % elchi_oltin(e), "Shaharlaringizni o'zim olaman"]
		_: return ["Hukmdorim sizni do'st deb biladi%s. Ittifoq tuzaylik." % (", ayniqsa %s kuchayib ketgach" % yov if yov else ""), "Ittifoqqa roziman", "Hozircha yo'q"]

static func elchi_oltin(e: Dictionary) -> int: return clampi(int(davlat_kuchi(e.davlat) * {"sulh": 0.08, "tahdid": 0.05, "yordam": 0.05, "tobe": 0.12}.get(e.tur, 0.0) * float(e.get("savdo", 1.0))), 40, 6000)
static func elchi_savdo(e: Dictionary) -> String: # bir marta savdolashish: natija kuchlar nisbatiga bog'liq
	if e.has("savdo") or e.tur == "ittifoq": return "Hukmdorim boshqa so'z aytishni buyurmagan."
	var nisbat := jami() / float(maxi(1, davlat_kuchi(e.davlat)))
	var rozi := randf() < clampf(0.25 + nisbat * 0.4 + munosabat(e.davlat) * 0.003, 0.05, 0.9)
	e["savdo"] = (0.6 if e.tur == "tahdid" else 1.4) if rozi else 1.0
	if not rozi: munosabat_ozgar(e.davlat, -4)
	saqla()
	return ("Mayli, %d oltinga kelishdik." % elchi_oltin(e)) if rozi else "Yo'q. Kuchingiz bunday talabga yetmaydi, so'zimiz o'sha: %d oltin." % elchi_oltin(e)

# Vazirlar orqali diplomatiya: sovg'a munosabatni yaxshilaydi, tovon yo'ldagi qo'shinni qaytarishi mumkin
static func sovga_narxi(d: String) -> int: return clampi(int(davlat_kuchi(d) * 0.03), 40, 3000)
static func sovga(d: String) -> String:
	var k := "sovga:" + d
	if s.kun - int(s.aytilgan.get(k, [-99])[0]) < 3: return "Yaqinda sovg'a yuborganmiz, javobini kutaylik."
	if s.oltin < sovga_narxi(d): return "Xazinada buncha oltin yo'q: %d kerak." % sovga_narxi(d)
	s.oltin -= sovga_narxi(d)
	s.aytilgan[k] = [s.kun]
	munosabat_ozgar(d, 18)
	xabar("%sga sovg'a yuborildi. Munosabat: %d." % [Olam.J.davlat[d].nom, munosabat(d)])
	saqla()
	return ""
static func tovon_narxi(y: Dictionary) -> int: return clampi(int(int(y.n) * 0.35), 60, 8000)
static func tovon(y: Dictionary) -> String:
	if s.oltin < tovon_narxi(y): return "Xazinada buncha oltin yo'q: %d kerak." % tovon_narxi(y)
	if randf() > clampf(0.55 + munosabat(y.davlat) * 0.006 + 0.25 * jami() / float(maxi(1, int(y.n))), 0.1, 0.92):
		munosabat_ozgar(y.davlat, -5)
		saqla()
		return "Elchimizni qaytarib yuborishdi. Ular urushni istaydi."
	s.oltin -= tovon_narxi(y)
	s.yurish.erase(y)
	s.kuch[y.dan] = int(s.kuch.get(y.dan, 0)) + int(y.n)
	munosabat_ozgar(y.davlat, 15)
	xabar("%s qo'shini tovon olib, orqaga qaytdi." % Olam.J.davlat[y.davlat].nom)
	saqla()
	return ""

static func elchi_javob(e: Dictionary, rozi: bool) -> String:
	var d: String = e.davlat
	var olt := elchi_oltin(e)
	var r := "Elchi ta'zim qilib jo'nadi."
	if e.tur == "tahdid" and rozi and s.oltin < olt: return "Xazinada buncha oltin yo'q"
	s.elchi.erase(e)
	if rozi:
		match e.tur:
			"sulh", "tobe":
				s.oltin += olt
				s.munosabat[d] = maxi(munosabat(d), 20 if e.tur == "sulh" else 60)
			"tahdid":
				s.oltin -= olt
				s.munosabat[d] = maxi(munosabat(d), 0)
			"yordam": # yovning yo'ldagi qo'shini qaytadi, lekin endi u sizga dushman
				s.oltin += olt
				munosabat_ozgar(d, 40)
				munosabat_ozgar(e.yov, -35)
				s.yurish = s.yurish.filter(func(y): return not (y.davlat == e.yov and egasi(y.ga) == d))
				r = "%s qo'shinini qaytardi. Endi u sizdan alamzada." % Olam.J.davlat[e.yov].nom
			"ittifoq":
				munosabat_ozgar(d, 45)
				if e.has("yov"): munosabat_ozgar(e.yov, -15)
	else:
		munosabat_ozgar(d, {"tahdid": -30, "yordam": -10, "ittifoq": -8}.get(e.tur, -15))
		if e.tur == "tahdid": # tahdid quruq gap emas: eng yaqin shahridan qo'shin chiqadi
			for q: Array in Olam.graf.get(e.joy, []):
				var k: String = q[0]
				if egasi(k) != d or not urushqoqmi(k) or not meniki(e.joy) or s.yurish.any(func(y): return y.dan == k): continue
				var n := mini(int(garnizon(k) * 0.6), int(jami() * 1.2) + posbon(e.joy))
				s.kuch[k] = garnizon(k) - n
				s.yurish.append({"dan": k, "ga": e.joy, "davlat": d, "n": n, "kun": s.kun})
				xabar("%s qo'shini %s ustiga yurdi: %d kishi! Ikki kunda yetadi." % [Olam.J.davlat[d].nom, Olam.J.joy[e.joy].nom, n])
				break
	saqla()
	return r

# ---------- Tug'ilish: har qishloqda bolalar tug'iladi va ulg'ayadi ----------
const OGIL := ["Jahongir", "Umar", "Mirzo", "Ulug'bek", "Bobur", "Shohruh", "Yusuf", "Ibrohim", "Doniyor", "Sanjar"]
const QIZ := ["Oysha", "Zaynab", "Oyjamol", "Gulchehra", "Nodira", "Zulayho", "Saodat", "Oygul", "Mohim", "Bibisora"]
const ULGAY := 24.0 # shuncha kunda bola katta odam bo'ladi
static func tugilish(k: String) -> Array: # shu kungacha tug'ilganlar qo'shiladi; yangilarini qaytaradi: [kun, ism, qizmi]
	if not s.tugilgan.has(k): s.tugilgan[k] = [[s.kun - 9 - absi(hash(k)) % 9, OGIL[absi(hash(k)) % 10], false]] # birinchi kelganda shu yerda bir bola bor
	var l: Array = s.tugilgan[k]
	var yangi := []
	while l.size() < 14:
		var kun: int = int(l[-1][0]) + 3 + absi(hash([k, l.size()])) % 5
		if kun > s.kun: break
		var qiz := hash([k, l.size(), 1]) % 2 == 0
		l.append([kun, (QIZ if qiz else OGIL)[absi(hash([k, l.size(), 2])) % 10], qiz])
		yangi.append(l[-1])
	return yangi

static func yukla() -> void:
	if not FileAccess.file_exists(FAYL): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(FAYL))
	if d is Dictionary:
		for k in YANGI:
			if d.has(k) and (typeof(d[k]) == typeof(YANGI[k]) or (d[k] is float and YANGI[k] is int)):
				s[k] = int(d[k]) if YANGI[k] is int else d[k]
		if not d.has("rejim"): s.rejim = "ochiq" if s.egalik.values().count("temur") >= 10 else "hikoya" # 0.51 gacha rejim bitta edi: ko'p yurt olgan o'yinchiga hikoya qayta boshlanmaydi
	if s.olcham < 1: s.kuch.clear() # 0.10 gacha shahar qo'shinlari kichik sonlarda edi
	if s.olcham < 3: # 0.40: har qal'ada 1000 otliq garnizon qoladi. 0.14 gacha shaharlar otliq bermagan, ulardan olinmaydi
		Olam.yukla() # ilova endi ochildi: xarita hali o'qilmagan
		var g := mini(SHAHAR_OTLIQ * shaharlar(), int(s.otliq * 0.6)) if s.olcham == 2 else 0
		s.otliq -= g
		if g: xabar("Qal'alaringizga garnizon qo'yildi: %d otliq safdan shaharlarga o'tdi." % g)
		s.olcham = 3
	Olam.yukla()
	choqqi()
	vorislar()

static func saqla() -> void:
	if sinov: return
	var f := FileAccess.open(FAYL + ".yangi", FileAccess.WRITE) # yarim yozilgan fayl eski saqlovni buzmasin
	if not f: return
	f.store_string(JSON.stringify(s if asl_qoshin.is_empty() else s.merged(asl_qoshin, true)))
	f.close()
	DirAccess.rename_absolute(FAYL + ".yangi", FAYL)

# ---------- Uch alohida nusxa: asosiy saqlov bilan bir xil fayl ----------
static func _nfayl(i: int) -> String: return "user://nusxa%d.json" % i
static func nusxa(i: int) -> Dictionary: return _korish(_nfayl(i))
static func _korish(yol: String) -> Dictionary: # ro'yxatda ko'rsatish uchun; bo'sh: nusxa yo'q yoki buzilgan
	if not FileAccess.file_exists(yol): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(yol))
	if not d is Dictionary or not d.has("kun") or not d.has("egalik"): return {}
	return {"joyim": d.get("joyim", []), "kun": int(d.kun), "shahar": d.egalik.values().count("temur"), "askar": TURLAR.reduce(func(a, t): return a + int(d.get(t, 0)), 0)}
static func nusxa_yoz(i: int) -> void:
	saqla()
	if not sinov: DirAccess.copy_absolute(FAYL, _nfayl(i))
static func nusxa_och(i: int) -> bool: return _och(_nfayl(i))
# Hikoya va Ochiq dunyo: har birining o'z saqlovi. Hozirgisi FAYL da, ikkinchisi chetda kutib turadi
static func _rfayl(r: String) -> String: return "user://rejim_%s.json" % r
static func rejim(r: String) -> Dictionary: # menyuda ko'rsatish uchun; bo'sh: bu rejim hali boshlanmagan
	if s.rejim == r: return {"joyim": s.joyim, "kun": int(s.kun), "shahar": shaharlar(), "askar": jami()} if s.boshlangan else {}
	return _korish(_rfayl(r))
static func rejim_saqla() -> void: # boshqa rejimga o'tishdan oldin
	saqla()
	if s.boshlangan and not sinov: DirAccess.copy_absolute(FAYL, _rfayl(s.rejim))
static func rejim_och(r: String) -> bool: # false: bu rejimda saqlov yo'q
	if s.rejim == r: return s.boshlangan
	rejim_saqla()
	return _och(_rfayl(r))
static func _och(yol: String) -> bool:
	if _korish(yol).is_empty() or DirAccess.copy_absolute(yol, FAYL) != OK: return false
	var eski := s
	s = YANGI.duplicate(true)
	yukla()
	for k in TELEFON: s[k] = eski[k] # sozlama telefonniki, nusxaniki emas
	saqla()
	return true

static func yangi_oyin(r := "hikoya") -> void:
	if s.rejim != r: rejim_saqla()
	var eski := s
	s = YANGI.duplicate(true)
	for k in TELEFON + ["organdi", "qiyin"]: s[k] = eski[k]
	s.boshlangan = true
	s.rejim = r
	s.olcham = 3
	Olam.yukla()
	vorislar()
	karvon().boshla()
	qissa().kun_otdi()
	saqla()

static func jami() -> int: return s.otliq + s.kamonchi + s.nayzachi + s.qalqonchi
static func _kamay(n: int) -> void: # yo'qotish: avval otliqdan, keyin qolganlardan
	for t: String in TURLAR:
		var k := mini(n, int(s[t]))
		s[t] -= k
		n -= k
static func shaharlar() -> int: return s.egalik.keys().filter(meniki).size()
static func sigim() -> int: # har bir olingan shahar qancha katta bo'lsa, shuncha ko'p askar boqadi
	Olam.yukla()
	var n := 60
	for k: String in s.egalik: if meniki(k): n += SHAHAR_OTLIQ + maxi(20, int(kishi(k) * 1.2))
	return n
static func maosh() -> int: return maxi(0, jami() - SHAHAR_OTLIQ * shaharlar()) # shaharlar bergan otliqlarni shaharning o'zi boqadi
static func soni(joy_: String) -> int:
	if joy_ == "toda": return toda.n
	if not JOY.has(joy_): return garnizon(joy_)
	var j: Dictionary = JOY[joy_]
	return j.asos + j.osish * int(s.yengilgan.get(joy_, 0)) + (int(s.kun) * 5 if joy_ == "ilyos" else 0)
static func husayn_tirik() -> bool: return s.rejim == "hikoya" and int(s.yengilgan.get("husayn", 0)) == 0

static func yolla(tur: String, n := 1) -> int: # nechta yollandi: oltin va joy yetganicha
	n = maxi(0, mini(n, mini(int(s.oltin / float(shaxs().narx(tur))), sigim() - jami())))
	s.oltin -= shaxs().narx(tur) * n
	s[tur] += n
	saqla()
	return n

static func odat() -> String: # o'yinchi ko'p qo'llaydigan usul: dushman sarkardalari buni eshitgan
	var n := 0
	for k: String in s.usul: n += int(s.usul[k])
	for k: String in s.usul: if n >= 3 and int(s.usul[k]) * 2 > n: return k
	return ""

# Jang yakuni. n: {galaba, otliq, kamonchi (omon qolganlar), yaralandi, husayn_keldi}
static func yakunla(joy_: String, n: Dictionary) -> Dictionary:
	var j := joy(joy_)
	var bor := soni(joy_)
	var gar := 0 if joy_ == "toda" else garnizon(joy_) # kunlar o'tib garnizon to'lishidan oldin
	var r := {"oltin": 0, "davlat": {"toda": toda.get("davlat", ""), "qaroqchi": "qaroqchi", "husayn": "husayn"}.get(joy_, "mogul" if JOY.has(joy_) else ("" if joy_ == "toda" else egasi(joy_))), "asir": 0, "olindi": false, "qoldi": 0, "yoqotish": jami() - n.otliq - n.get("nayzachi", 0) - n.get("qalqonchi", 0) - n.kamonchi, "ketdi": 0}
	for t: String in TURLAR: s[t] = n.get(t, 0)
	shaxs().jang_tugadi(n.galaba, bor, r.davlat, int(n.get("yarador", 0)))
	var malham: bool = n.yaralandi and int(s.malham) > 0
	if malham: s.malham = int(s.malham) - 1
	soat_ot((7.0 if malham else 20.0) if n.yaralandi else 3.0) # yarador bo'lsa bir kun davolanadi, tabib malhami bo'lsa yetti soat
	if n.galaba:
		r.oltin = j.oltin + 15 * int(s.yengilgan.get(joy_, 0))
		if s.ittifoq and joy_ != "husayn":
			r.oltin = int(r.oltin / 2.0) # o'ljaning yarmi Husaynga
			s.husayn = mini(100, s.husayn + 12)
		r.asir = int(bor * 0.25)
		if JOY.has(joy_): s.yengilgan[joy_] = int(s.yengilgan.get(joy_, 0)) + 1
	elif s.ittifoq: s.husayn = maxi(0, s.husayn - 10)
	if joy_ == "husayn":
		s.ittifoq = false
		if not n.galaba: s.husayn = 0
		else: egalla("balx")
	elif joy_ == "toda":
		munosabat_ozgar(toda.davlat, -8)
		if n.galaba: s.todalar[toda.id] = s.kun
		if n.galaba and toda.get("yordam", "") in Olam.J.davlat and toda.yordam != "qaroqchi": munosabat_ozgar(toda.yordam, 25)
		for y: Dictionary in s.yurish.duplicate():
			if toda.id != "y" + y.dan: continue
			y.n = int(n.get("dushman", 0)) # yo'ldagi qo'shinni siz to'xtatdingiz
			if n.galaba or y.n < 15:
				s.yurish.erase(y)
				xabar("%s qo'shinini yo'lda tor-mor qildingiz. %s qutuldi." % [Olam.J.davlat[y.davlat].nom, Olam.J.joy[y.ga].nom])
				munosabat_ozgar(egasi(y.ga), 25)
	elif not JOY.has(joy_):
		munosabat_ozgar(egasi(joy_), -45)
		var q := maxi(0, gar - (bor if n.galaba else bor - int(n.get("dushman", bor)))) # yiqilganlar garnizondan ayriladi
		if q == 0 and n.galaba:
			r.olindi = true
			r.oltin += int(Olam.J.joy[joy_].boj) * 12 + kishi(joy_)
			egalla(joy_)
		else:
			s.kuch[joy_] = maxi(1, q)
			r.qoldi = maxi(1, q)
	s.oltin += r.oltin
	qissa().jang(joy_, toda.get("davlat", "") if joy_ == "toda" else "", n.galaba)
	# maosh: oltin yetmasa, askar ketadi
	if s.oltin >= maosh(): s.oltin -= maosh()
	else:
		r.ketdi = int((maosh() - s.oltin) / 4.0)
		s.oltin = 0
		_kamay(r.ketdi)
	if jami() < 3: s.otliq += 3 - jami() # eng sodiqlari hech qachon tashlab ketmaydi
	saqla()
	return r

static func asirlar(qaror: String, soni_: int, davlat: String) -> void:
	if qaror == "qosh": s.otliq += mini(soni_, maxi(0, sigim() - jami()))
	elif qaror == "qoyib": munosabat_ozgar(davlat, 15)
	else: s.oltin += soni_ * 9
	saqla()
