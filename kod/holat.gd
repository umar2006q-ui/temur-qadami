extends RefCounted
# O'yinchining holati va qoidalari. Ssenariy yo'q: hamma narsa shu sonlardan kelib chiqadi.
const Olam = preload("res://kod/olam.gd")
const FAYL := "user://saqlov.json"
const YANGI := {"kun": 1, "otliq": 6, "kamonchi": 2, "oltin": 60, "husayn": 50, "ittifoq": false,
	"yengilgan": {}, "ovoz": 0.8, "musiqa": 0.6, "grafika": 2, "titra": true, "sezgir": 1.0, "boshlangan": false, "organdi": false,
	"egalik": {}, "kuch": {}, "munosabat": {}, "todalar": {}, "joyim": [], "nishon": "", "yol": 0.0, "soat": 8.0, "kuch_ot": 100.0, "dunyo_organdi": false,
	"olcham": 0, "yurish": [], "xabar": [], "usul": {}, "soliq": true} # soliq: har shahar kamida SOLIQ oltin to'laydi; yurish: davlatlarning yo'ldagi qo'shinlari; xabar: dunyo yangiliklari
const FASL := 7.0 # bir fasl necha kun
const KUN := 600.0 # bir kecha-kunduz necha soniya
const BOJ := 6 # kunlar uzaydi: bir kunlik boj ham shuncha barobar
const SOLIQ := 300 # katta soliq yoqilganda har shahar kuniga kamida shuncha to'laydi
const SHAHAR_OTLIQ := 1000 # olingan shahar beradigan otliqlar; ularni shaharning o'zi boqadi
const NARX := {"otliq": 12, "kamonchi": 9}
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
static var toda := {} # hozir jang qilinayotgan yo'ldagi to'da: {id, nom, davlat, n}

# ---------- Ochiq dunyo: joylar, davlatlar, munosabat ----------
static func joy(k: String) -> Dictionary: # jang uchun joy ta'rifi: maxsus to'da, yo'ldagi to'da yoki shahar
	if JOY.has(k): return JOY[k]
	Olam.yukla()
	var ob := "shom" if s.soat < 7.5 or s.soat > 16.5 else "kunduz" # osmonning o'zi soatga qarab chiziladi
	if k == "toda": return {"nom": toda.nom, "ob": ob, "aql": toda.davlat != "qaroqchi", "oltin": 15 + int(toda.n * 3.5) + (40 if toda.get("karvon", false) else 0)}
	var j: Dictionary = Olam.J.joy[k]
	return {"nom": j.nom, "ob": ob, "aql": true, "oltin": 60 + int(j.boj) * 10 + 4 * maxi(0, kishi(k) - int(j.asos))}

static func kishi(k: String) -> int: # shahar qo'shini: kichik qal'ada 30-40 kishi, Samarqandda 3 ming, Xonbaliqda 38 ming
	var a: float = Olam.J.joy[k].asos
	return int(a) if a <= 40.0 else int(40.0 * pow(a / 40.0, 3.3))

static func egasi(k: String) -> String: return s.egalik.get(k, Olam.J.joy[k].davlat)
static func meniki(k: String) -> bool: return egasi(k) == "temur"
static func garnizon(k: String) -> int:
	if k == "balx" and not meniki(k): return soni("husayn")
	if JOY.has(k): return soni(k)
	return 0 if meniki(k) else int(s.kuch.get(k, kishi(k)))
static func posbon(k: String) -> int: return int(kishi(k) * 0.6) # o'z shahringizdagi soqchilar
static func shahar_boji(k: String) -> int: return maxi(SOLIQ if s.soliq else 0, int(Olam.J.joy[k].boj * BOJ * maxf(1.0, kishi(k) * 0.5 / maxf(1.0, Olam.J.joy[k].asos)))) # kuniga
static func munosabat(d: String) -> int: return 100 if d == "temur" or (d == "husayn" and s.ittifoq) else int(s.munosabat.get(d, Olam.J.davlat[d].munosabat))
static func munosabat_ozgar(d: String, n: int) -> void:
	if d != "temur": s.munosabat[d] = clampi(munosabat(d) + n, -100, 100)
static func dushmanmi(d: String) -> bool: return munosabat(d) < -30
static func boj() -> int:
	Olam.yukla()
	var n := 0 if s.egalik.has("kesh") else shahar_boji("kesh") # uyingiz ham to'laydi
	for k: String in s.egalik: if meniki(k): n += shahar_boji(k)
	return n
# Kuchi ikki yarim barobar katta qo'shinga shahar jangsiz taslim bo'lishi mumkin
static func taslim(k: String) -> bool: return not JOY.has(k) and k != "balx" and jami() >= garnizon(k) * 2.5
static func egalla(k: String) -> void:
	if not meniki(k): s.otliq += SHAHAR_OTLIQ
	s.egalik[k] = "temur"
	s.kuch.erase(k)

static func fasl_nomi() -> String: return ["bahor", "yoz", "kuz", "qish"][int(fposmod((s.kun - 1.0 + s.soat / 24.0) / FASL + 0.2, 4.0))]
static func soat_ot(n: float) -> int: # n soat o'tdi; nechta yangi kun boshlandi
	s.soat = float(s.soat) + n
	var k := int(s.soat / 24.0)
	s.soat -= k * 24.0
	kunlar(k)
	return k

static func kunlar(n: int) -> void: # vaqt o'tdi: boj yig'iladi, qamaldagi shaharlar kuch to'playdi
	if n <= 0: return
	Olam.yukla()
	s.kun += n
	s.oltin += boj() * n
	for k: String in s.kuch.keys():
		s.kuch[k] = int(s.kuch[k]) + n * maxi(6, int(kishi(k) * 0.05))
		if s.kuch[k] >= kishi(k): s.kuch.erase(k)
	for k: String in s.todalar.keys(): if s.kun - int(s.todalar[k]) > 1: s.todalar.erase(k) # tarqalgan to'da o'rniga yangisi yig'iladi
	for i in mini(n, 20): _urushlar()

# ---------- Davlatlar o'zaro urushadi: Temur aralashmasa ham dunyo o'zgarib turadi ----------
const YUR_KUN := 2.0 # qo'shin qo'shni shaharga ikki kunda yetadi
static func urushqoqmi(k: String) -> bool: return not JOY.has(k) and k != "kesh" and int(Olam.J.joy[k].asos) > 0 and (k != "balx" or not husayn_tirik())
static func xabar(m: String) -> void:
	s.xabar.push_front([s.kun, m])
	s.xabar.resize(mini(s.xabar.size(), 14))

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
		var eng := 1.25
		var tan := ""
		for q: Array in Olam.graf.get(k, []):
			var g: String = q[0]
			var e := egasi(g)
			if e == d or not urushqoqmi(g) or (e == "temur" and munosabat(d) >= -30): continue
			var nisbat := n / float(maxi(1, posbon(g) if e == "temur" else garnizon(g))) * (1.0 + 0.02 * float(Olam.J.joy[g].boj))
			if nisbat > eng:
				eng = nisbat
				tan = g
		if tan != "" and meniki(tan): n = mini(n, int(jami() * 1.2) + posbon(tan)) # sizga qarshi yetarlicha kuch yuboradi, ortig'ini uyda qoldiradi
		if tan == "" or n < 20: continue
		s.kuch[k] = garnizon(k) - n
		s.yurish.append({"dan": k, "ga": tan, "davlat": d, "n": n, "kun": s.kun})
		band[d] = true
		if meniki(tan): xabar("%s qo'shini %s ustiga yurdi: %d kishi! Ikki kunda yetadi." % [Olam.J.davlat[d].nom, Olam.J.joy[tan].nom, n])
		elif n >= 1500: xabar("%s %s ustiga qo'shin tortdi: %d kishi." % [Olam.J.davlat[d].nom, Olam.J.joy[tan].nom, n])

static func _qamal(y: Dictionary) -> void: # yurish manziliga yetdi
	var g: String = y.ga
	var ega := egasi(g)
	if ega == y.davlat: # yo'lda ekan, shahar o'ziniki bo'lib qolgan
		return
	var h := posbon(g) if ega == "temur" else garnizon(g)
	var nom: String = Olam.J.joy[g].nom
	var kim: String = Olam.J.davlat[y.davlat].nom
	if int(y.n) * randf_range(0.8, 1.2) > h * 1.1:
		s.egalik[g] = y.davlat
		s.kuch[g] = mini(kishi(g), maxi(12, int(y.n) - int(h * 0.6)))
		if ega == "temur": munosabat_ozgar(y.davlat, -20)
		xabar(("%s shahringiz %sni bosib oldi!" if ega == "temur" else "%s %sni egalladi.") % [kim, nom])
	else:
		if ega != "temur": s.kuch[g] = maxi(10, h - int(int(y.n) * 0.5))
		xabar(("Soqchilaringiz %s hujumini %s ostida qaytardi." if ega == "temur" else "%s %sni ololmay qaytdi.") % [kim, nom])

static func yukla() -> void:
	if not FileAccess.file_exists(FAYL): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(FAYL))
	if d is Dictionary:
		for k in YANGI:
			if d.has(k) and (typeof(d[k]) == typeof(YANGI[k]) or (d[k] is float and YANGI[k] is int)):
				s[k] = int(d[k]) if YANGI[k] is int else d[k]
	if s.olcham < 1: s.kuch.clear() # 0.10 gacha shahar qo'shinlari kichik sonlarda edi
	if s.olcham < 2: # 0.14 gacha olingan shaharlar ham otliqlarini beradi
		Olam.yukla() # ilova endi ochildi: xarita hali o'qilmagan
		s.otliq += SHAHAR_OTLIQ * shaharlar()
		s.olcham = 2

static func saqla() -> void:
	var f := FileAccess.open(FAYL + ".yangi", FileAccess.WRITE) # yarim yozilgan fayl eski saqlovni buzmasin
	if not f: return
	f.store_string(JSON.stringify(s))
	f.close()
	DirAccess.rename_absolute(FAYL + ".yangi", FAYL)

static func yangi_oyin() -> void:
	var eski := s
	s = YANGI.duplicate(true)
	for k in ["ovoz", "musiqa", "grafika", "titra", "sezgir", "organdi"]: s[k] = eski[k]
	s.boshlangan = true
	s.olcham = 2
	saqla()

static func jami() -> int: return s.otliq + s.kamonchi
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
static func husayn_tirik() -> bool: return int(s.yengilgan.get("husayn", 0)) == 0

static func yolla(tur: String, n := 1) -> int: # nechta yollandi: oltin va joy yetganicha
	n = maxi(0, mini(n, mini(int(s.oltin / float(NARX[tur])), sigim() - jami())))
	s.oltin -= NARX[tur] * n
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
	var r := {"oltin": 0, "davlat": {"toda": toda.get("davlat", ""), "qaroqchi": "qaroqchi", "husayn": "husayn"}.get(joy_, "mogul" if JOY.has(joy_) else ("" if joy_ == "toda" else egasi(joy_))), "asir": 0, "olindi": false, "qoldi": 0, "yoqotish": jami() - n.otliq - n.kamonchi, "ketdi": 0}
	s.otliq = n.otliq
	s.kamonchi = n.kamonchi
	soat_ot(20.0 if n.yaralandi else 3.0) # yarador bo'lsa bir kun davolanadi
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
	# maosh: oltin yetmasa, askar ketadi
	if s.oltin >= maosh(): s.oltin -= maosh()
	else:
		r.ketdi = int((maosh() - s.oltin) / 4.0)
		s.oltin = 0
		var k := mini(r.ketdi, s.otliq)
		s.otliq -= k
		s.kamonchi = maxi(0, s.kamonchi - (r.ketdi - k))
	if jami() < 3: s.otliq += 3 - jami() # eng sodiqlari hech qachon tashlab ketmaydi
	saqla()
	return r

static func asirlar(qaror: String, soni_: int, davlat: String) -> void:
	if qaror == "qosh": s.otliq += mini(soni_, maxi(0, sigim() - jami()))
	elif qaror == "qoyib": munosabat_ozgar(davlat, 15)
	else: s.oltin += soni_ * 9
	saqla()
