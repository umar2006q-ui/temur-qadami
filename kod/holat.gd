extends RefCounted
# O'yinchining holati va qoidalari. Ssenariy yo'q: hamma narsa shu sonlardan kelib chiqadi.
const FAYL := "user://saqlov.json"
const YANGI := {"kun": 1, "otliq": 6, "kamonchi": 2, "oltin": 60, "obro": 10, "husayn": 50, "ittifoq": false,
	"yengilgan": {}, "ovoz": 0.8, "musiqa": 0.6, "grafika": 2, "titra": true, "sezgir": 1.0, "boshlangan": false, "organdi": false}
const NARX := {"otliq": 12, "kamonchi": 9}
# Joylar: [uzunlik, kenglik] haqiqiy koordinata
const JOY := {
	"qaroqchi": {"nom": "Qaroqchilar", "izoh": "Buxoro yo'lida karvonlarni talayapti. Botqoqni bilmaydi, to'g'ri bostirib keladi.",
		"joy": [63.9, 38.7], "asos": 8, "osish": 4, "oltin": 70, "obro": 6, "ob": "kunduz", "aql": false},
	"soliqchi": {"nom": "Mo'g'ul soliqchilari", "izoh": "Xo'jand atrofida turgan to'da. Intizomli, botqoqni aylanib o'tadi.",
		"joy": [69.3, 39.9], "asos": 30, "osish": 10, "oltin": 190, "obro": 14, "ob": "shom", "aql": true},
	"husayn": {"nom": "Amir Husayn", "izoh": "Balxdagi kuchli amir. Do'st ham, raqib ham bo'lishi mumkin. Buni siz hal qilasiz.",
		"joy": [66.9, 36.9], "asos": 55, "osish": 0, "oltin": 420, "obro": -10, "ob": "kunduz", "aql": true},
	"ilyos": {"nom": "Ilyosxo'ja: Loy jangi", "izoh": "Mo'g'uliston xoni o'g'lining katta qo'shini Chirchiq bo'yida. Yomg'ir va botqoq.",
		"joy": [69.0, 41.1], "asos": 105, "osish": 25, "oltin": 900, "obro": 40, "ob": "yomgir", "aql": true},
}
static var s: Dictionary = YANGI.duplicate(true)
static var asosiy: Node

static func yukla() -> void:
	if not FileAccess.file_exists(FAYL): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(FAYL))
	if d is Dictionary:
		for k in YANGI:
			if d.has(k) and (typeof(d[k]) == typeof(YANGI[k]) or (d[k] is float and YANGI[k] is int)):
				s[k] = int(d[k]) if YANGI[k] is int else d[k]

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
	saqla()

static func jami() -> int: return s.otliq + s.kamonchi
static func sigim() -> int: return mini(140, 10 + maxi(0, s.obro) * 2) # obro' oshsa, ortingizdan ko'proq odam ergashadi
static func soni(joy: String) -> int:
	var j: Dictionary = JOY[joy]
	return mini(150, j.asos + j.osish * int(s.yengilgan.get(joy, 0)) + (int(s.kun / 2.0) if joy == "ilyos" else 0))
static func husayn_tirik() -> bool: return int(s.yengilgan.get("husayn", 0)) == 0

static func yolla(tur: String) -> bool:
	if s.oltin < NARX[tur] or jami() >= sigim(): return false
	s.oltin -= NARX[tur]
	s[tur] += 1
	saqla()
	return true

# Jang yakuni. n: {galaba, otliq, kamonchi (omon qolganlar), yaralandi, husayn_keldi}
static func yakunla(joy: String, n: Dictionary) -> Dictionary:
	var j: Dictionary = JOY[joy]
	var r := {"oltin": 0, "obro": 0, "asir": 0, "yoqotish": jami() - n.otliq - n.kamonchi, "ketdi": 0}
	s.otliq = n.otliq
	s.kamonchi = n.kamonchi
	s.kun += 3 if n.yaralandi else 1
	if n.galaba:
		r.oltin = j.oltin + 15 * int(s.yengilgan.get(joy, 0))
		if s.ittifoq and joy != "husayn":
			r.oltin = int(r.oltin / 2.0) # o'ljaning yarmi Husaynga
			s.husayn = mini(100, s.husayn + 12)
		r.obro = j.obro
		r.asir = int(soni(joy) * 0.25)
		s.yengilgan[joy] = int(s.yengilgan.get(joy, 0)) + 1
	else:
		r.obro = -4
		if s.ittifoq: s.husayn = maxi(0, s.husayn - 10)
	if joy == "husayn":
		s.ittifoq = false
		if not n.galaba: s.husayn = 0
	s.oltin += r.oltin
	s.obro = maxi(0, s.obro + r.obro)
	# maosh: oltin yetmasa, askar ketadi
	if s.oltin >= jami(): s.oltin -= jami()
	else:
		r.ketdi = int((jami() - s.oltin) / 4.0)
		s.oltin = 0
		var k := mini(r.ketdi, s.otliq)
		s.otliq -= k
		s.kamonchi = maxi(0, s.kamonchi - (r.ketdi - k))
	if jami() < 3: s.otliq += 3 - jami() # eng sodiqlari hech qachon tashlab ketmaydi
	saqla()
	return r

static func asirlar(qaror: String, soni_: int) -> void:
	if qaror == "qosh": s.otliq += mini(soni_, maxi(0, sigim() - jami()))
	elif qaror == "qoyib": s.obro += 8
	else:
		s.oltin += soni_ * 9
		s.obro = maxi(0, s.obro - 3)
	saqla()
