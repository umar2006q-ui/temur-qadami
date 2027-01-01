extends RefCounted
# Dunyo motori: xarita 512 m li mintaqalarga bo'lingan. Haritaning o'zi o'zgarmaydi: joylar kod/olam.gd dan faqat o'qiladi (asbob/xarita_qulf.gd tekshiradi).
# 1) indeks: "atrofimda nima bor" savoliga butun dunyoni aylanmasdan javob beradi
# 2) hayot davri: yaqin mintaqa oldindan orqa ipda tayyorlanadi, uzoqlashgani xotiradan chiqadi. Hammasi urug'dan quriladi, qaytganda aynan o'zi chiqadi
# 3) orqa ip: og'ir hisoblar navbat bilan, bir vaqtda bittadan. Umumiy ma'lumotni asosiy ip faqat ish yo'q paytda o'zgartiradi, shuning uchun qulf kerak emas
# 4) ko'rish masofasi (nima chiziladi) va hisob masofasi (kim to'liq yashaydi) bir-biridan mustaqil
const H = preload("res://kod/holat.gd")
const M := 512.0
const CHIQAR := 1.5 # mintaqa yuklash masofasidan shuncha mintaqa uzoqlashsa xotiradan chiqadi: chegarada yuklab-chiqarib turmaydi
var nomlar: Array[String] = [] # qo'shilgan tartibida
var joyi: PackedVector2Array = []
var mintaqa := {} # Vector2i -> shu yerdagi joylarning raqamlari
var faol := {} # yuklangan mintaqalar
var navbat: Array = [] # [muhimligi, kalit, hisob, qabul]
var ish := -1 # hozir orqa ipda bajarilayotgani
var hozir: Array = []
var natija: Variant
var olindi := Callable() # har ish tugagach chaqiriladi (kod/mahalla.gd tasdiq)

static func korish() -> float: return [0.7, 1.0, 1.35, 1.7][H.s.korish]
static func hisob() -> float: return [0.6, 1.0, 1.6][H.s.hisob] * (0.8 if H.s.grafika < 2 else 1.0)

static func oraliq(uz: float, v: float, dt: float, hm: float) -> int: # uzoqdagi odam necha kadrda bir qayta joylashadi: 60 m da 1/30, 120 m dan 1/15 soniya. Tez yurgani tez-tezroq, siljishi 2 pikseldan oshmaydi
	var s := uz / hm * minf(0.00055, 0.0022 / maxf(v, 1.0)) # hisob masofasi katta bo'lsa, silliq harakat ham uzoqroqqa yetadi
	return 4 if s >= dt * 3.9 else 2 if s >= dt * 1.95 else 1

static func kat(p: Vector2) -> Vector2i: return Vector2i((p / M).floor())

func qosh(nom: String, p: Vector2) -> void:
	mintaqa.get_or_add(kat(p), []).append(nomlar.size())
	nomlar.append(nom)
	joyi.append(p)

func atrof(p: Vector2, r: float) -> Array[String]: # markazi r dan yaqin joylar, qo'shilgan tartibida
	var q := PackedInt32Array()
	var a := kat(p - Vector2(r, r))
	var b := kat(p + Vector2(r, r))
	for x in range(a.x, b.x + 1): for y in range(a.y, b.y + 1):
		for i: int in mintaqa.get(Vector2i(x, y), []): if joyi[i].distance_squared_to(p) <= r * r: q.append(i)
	q.sort()
	var n: Array[String] = []
	for i in q: n.append(nomlar[i])
	return n

func yangila(p: Vector2, r: float) -> Array: # [yangi yuklanadigan joylar (yaqini oxirida), chiqariladigan joylar]
	var yangi := []
	var chiq := []
	for k: Vector2i in mintaqa:
		var uz := p.distance_to(p.clamp(Vector2(k) * M, Vector2(k + Vector2i.ONE) * M))
		if uz <= r:
			if not faol.has(k): for i: int in mintaqa[k]: yangi.append(i)
			faol[k] = true
		elif uz > r + CHIQAR * M and faol.erase(k): for i: int in mintaqa[k]: chiq.append(nomlar[i])
	yangi.sort_custom(func(a, b): return joyi[a].distance_squared_to(p) > joyi[b].distance_squared_to(p))
	return [yangi.map(func(i): return nomlar[i]), chiq]

func bosh() -> bool: return ish < 0 # orqa ip hozir hech narsaga tegmayapti

func bor(kalit: String) -> bool: return ish >= 0 and hozir[1] == kalit or navbat.any(func(n): return n[1] == kalit)

func ber(muhim: int, kalit: String, hisob_: Callable, qabul: Callable) -> void: # hisob_ orqa ipda, qabul(natija) asosiy ipda bajariladi
	navbat.append([muhim, kalit, hisob_, qabul])

func yur() -> void: # har kadrda: tayyorini oladi, keyingisini boshlaydi
	if ish >= 0:
		if not WorkerThreadPool.is_task_completed(ish): return
		_qabul()
	if ish >= 0 or navbat.is_empty(): return
	var e := 0
	for i in navbat.size(): if navbat[i][0] > navbat[e][0]: e = i
	hozir = navbat.pop_at(e)
	ish = WorkerThreadPool.add_task(_ishla, false, hozir[1])

func _ishla() -> void: natija = hozir[2].call()

func _qabul() -> void:
	WorkerThreadPool.wait_for_task_completion(ish)
	ish = -1
	if olindi.is_valid(): olindi.call()
	var n: Variant = natija
	natija = null
	hozir[3].call(n)

func kut() -> void: # natija hoziroq kerak yoki sahna yopilyapti
	if ish >= 0: _qabul()
