extends Node3D
# Qishloq va shaharlarning atrofi: hovlilar, ko'chalar, dalalar, bog' va teraklar. Joylashuvini asbob/mahalla.py tayyorlaydi.
# Hovlilar o'z joyining balandligida turadi, katta yo'l va suv ustiga tushgani qo'yilmaydi. Dalani yer va o't shaderi chizadi (shader/dala.gdshaderinc)
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const Yer = preload("res://kod/yer.gd")
const Siqiq = preload("res://kod/siqiq.gd")
const Din = preload("res://kod/din.gd")
const NOM := ["hovli0", "hovli1", "hovli2", "hovli3", "hovli4", "hovli5", "hovli6", "hovli7", "bozor", "xirmon", "hovli8", "hovli9", "hovli10", "masjidcha", "butxona", "cherkovcha", "cherkovx"]
const BUYUM := ["buyum0", "buyum1", "buyum2", "buyum3", "buyum4", "chiroq", "buyum5",
	"rasta", "hauz", "fasad0", "fasad1", "fasad2", "fasadd", "fasadx", "fasadr", "kema", "kir", "chigir_g", "chigir"] # qal'a ichi va daryo bo'yi (asbob/ichkari.py); ko'cha buyumlari: faqat yaqinda chiziladi
const B_UZOQ := 85.0
const ESHIK := { # uy eshigining yuzi: x, z, burchak, eni, bo'yi, pasti (modellar: asbob/qala.py, asbob/shimol.py, asbob/ichkari.py)
	"hovli0": [-3.6, -1.585, 0.0, 1.25, 2.15, 0.0], "hovli1": [2.6, -1.985, 0.0, 1.25, 2.15, 0.0], "hovli2": [5.6, -1.985, 0.0, 1.25, 2.15, 0.0], "hovli3": [-2.6, -1.085, 0.0, 1.25, 2.15, 0.0],
	"hovli4": [1.2, -2.065, 0.0, 1.7, 2.2, 0.1], "hovli5": [1.2, -1.765, 0.0, 1.7, 2.2, 0.1], "hovli6": [-2.665, 1.135, 0.15, 1.26, 1.84, 0.0], "hovli7": [-2.665, 1.135, 0.15, 1.26, 1.84, 0.0],
	"hovli8": [-7.65, 0.524, -PI / 2.0, 1.15, 1.95, 0.35], "hovli9": [1.15, 0.232, -PI / 2.0, 1.15, 1.95, 0.35], "hovli10": [-3.4, 3.28, 0.0, 1.2, 2.0, 0.2],
	"fasad0": [0.0, 0.115, 0.0, 1.25, 2.15, 0.0], "fasad1": [-0.7, 0.115, 0.0, 1.25, 2.15, 0.0], "fasad2": [0.8, 0.115, 0.0, 1.5, 2.35, 0.0], "fasadx": [0.0, 0.135, 0.0, 1.7, 2.2, 0.1], "fasadr": [0.0, 0.18, 0.0, 1.2, 2.0, 0.2]}
const FASAD := {"hovli4": ["fasadx", 1.2, -2.2, 0.0], "hovli5": ["fasadx", 1.2, -1.9, 0.0], "hovli10": ["fasadr", -3.4, 3.1, 0.0]} # modelida eshigi yo'q hovlilarga
const ICH_UY := {"xitoy": "hovli4", "rus": "hovli8"} # qal'a ichidagi uyda kim yashaydi (Oila.tuz)
const Jangchilar = preload("res://kod/jangchilar.gd")
const Motor = preload("res://kod/motor.gd")
const N := 6 # shader bir vaqtda ko'radigan joylar
static var J: Dictionary
static var ICH: Dictionary # qal'a ichi: buyumlar, daraxtlar, uy eshiklari, odam yuradigan nuqtalar
var chigirlar: Array = [] # aylanib turgan g'ildiraklar joyi
var motor := Motor.new()
var joylar := {} # nom -> {c, a, q: joylashuv, uy: [[model, joyi, burchak, balandlik, nomi, Transform3D]], kat: 64 m katak -> daraxtlar}. Kalitlari qosh() da to'liq ochiladi: orqa ip o'qiyotganda lug'at qayta tuzilmaydi
var mm: Array = [] # har modelning yaqin va uzoq MultiMeshi
var soya: Array = [] # yaqin hovlilarning soyasi (o'rta model), rus hovlilarida null
var bm: Array[MultiMesh] = [] # BUYUM tartibida, har biriga ikkitadan: yaqindagisi va 24 m dan narida yengili
var matlar: Array = []
var yaqin: Array = [] # shaderdagi joylar, eng yaqini birinchi
var tun := 0.0
const MORI := {"hovli0": Vector3(-3, 3.3, -4.5), "hovli1": Vector3(2, 3.5, -4.5), "hovli2": Vector3(5.5, 4.4, -4.5), "hovli3": Vector3(-2, 6.0, -4), "hovli4": Vector3(2, 5.7, -4.2), "hovli5": Vector3(0, 8.5, -4.2), "hovli6": Vector3(-3.3, 4.2, -2.1), "hovli7": Vector3(-3.3, 4.2, -2.1), "hovli8": Vector3(-4, 6.6, 2), "hovli9": Vector3(4, 6.6, 2), "hovli10": Vector3(-3, 10.5, 3)} # tutun chiqadigan joy: o'tovda tuynuk, uyda mo'ri
var tutun := preload("res://kod/tutun.gd").new(84)
var _mori: Array = [] # hozir tutayotgan eng yaqin mo'rilar
var _mori_t := 0.0
var oxirgi := Vector2.INF
var R_KAT := 0.0 # eng katta joyning radiusi
var kor: Array = [] # atrofdagi hovlilar: [model, yaqin yoki uzoq, joylashuvi, joyi]
var nurlar: Array[OmniLight3D] = [] # tunda eng yaqin ikki fonus chindan yoritadi
const UZOQ := 1000.0 # bundan narida hovli bir necha piksel

func _init() -> void:
	motor.olindi = tasdiq
	if J.is_empty(): J = Siqiq.json("mahalla.json")
	if ICH.is_empty(): ICH = Siqiq.json("ichkari.json")

static func _model(nom: String, u: int) -> String: # o'rta modeli yo'q bo'lsa (rus hovlilari) yaqini
	var y := "res://model/%s%s.glb" % [nom, ["", "_orta", "_uzoq"][u]]
	return y if u != 1 or ResourceLoader.exists(y) else "res://model/%s.glb" % nom

func boshla(mat: Material, rus: Material) -> void:
	for nom: String in NOM:
		var q := []
		for u in 3: # yaqin, o'rta va uzoq modeli
			var m := MultiMesh.new()
			m.transform_format = MultiMesh.TRANSFORM_3D
			m.mesh = Yer.mesh_ol(load(_model(nom, u)))
			m.instance_count = [16, 40, int(260 * maxf(1.0, Motor.korish() ** 2))][u]
			m.visible_instance_count = 0
			var i := MultiMeshInstance3D.new()
			i.multimesh = m
			i.material_override = rus if nom in ["hovli8", "hovli9", "hovli10", "cherkovx"] else mat
			i.custom_aabb = Yer.CHEKSIZ
			if u == 2 or u == 0 and _model(nom, 1) != _model(nom, 0): i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(i)
			q.append(m)
			if u == 1: # yaqindagisining soyasini ham o'rta model tushiradi: uch barobar yengil
				var s := i.duplicate()
				s.multimesh = m.duplicate()
				s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				add_child(s)
				soya.append(s.multimesh if _model(nom, 1) != _model(nom, 0) else null)
		mm.append(q)
	for ni in BUYUM.size() * 2:
		var nom: String = BUYUM[ni / 2]
		var i := MultiMeshInstance3D.new()
		i.multimesh = MultiMesh.new()
		i.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		i.multimesh.mesh = Yer.mesh_ol(load(_model(nom, ni % 2)))
		i.multimesh.instance_count = 200 if nom == "fasadd" else 60
		i.multimesh.visible_instance_count = 0
		i.material_override = rus if nom == "fasadr" else mat
		i.custom_aabb = Yer.CHEKSIZ
		if nom == "chiroq": i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(i)
		bm.append(i.multimesh)
	tutun.custom_aabb = Yer.CHEKSIZ
	add_child(tutun)
	for i in 2:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.28)
		l.omni_range = 11.0
		l.hide()
		add_child(l)
		nurlar.append(l)

func qosh(nom: String, tur: String, c: Vector2, a: float) -> void:
	motor.qosh(nom, c)
	if not J.has(tur): return
	joylar[nom] = {"c": c, "a": a, "q": J[tur], "tur": tur, "din": ""}
	bosh(nom)
	R_KAT = maxf(R_KAT, J[tur].R)
	var R: float = J[tur].R # atrofi sug'oriladi: o't va daraxt ko'proq o'sadi
	var k := Olam.K * 2.0
	for z in range(int(-R / k), int(R / k) + 1):
		for x in range(int(-R / k), int(R / k) + 1):
			var p := c + Vector2(x, z) * k
			Olam.yashart(p.x, p.y, 0.85 * smoothstep(R, R * 0.62, c.distance_to(p)))

func bosh(nom: String) -> void: # xotiradan chiqadi; kerak bo'lsa aynan o'zi qayta quriladi. ish: qurilish holati, yo va uyl: ko'chalar tarmog'i va uylar ro'yxati (kod/aholi.gd)
	joylar[nom].merge({"uy": [], "by": [], "ich": [], "kat": {}, "ib": [], "tayyor": false, "qur": false, "ish": [], "yo": null, "uyl": null}, true)

static func dunyo(j: Dictionary, x: float, z: float) -> Vector2: return j.c + Vector2(x, z).rotated(-j.a)

static func eshik(m: String, p: Vector2, a: float, y: float) -> Dictionary: # p - eshik yuzining markazi, t - tashqariga yo'nalish
	var e: Array = ESHIK[m]
	return {"p": p + Vector2(e[0], e[1]).rotated(-a), "a": a + e[2], "t": Vector2(sin(a + e[2]), cos(a + e[2])), "en": e[3], "b": e[4], "y": y + e[5]}

static var _yol: Array = [] # katta yo'llar: [chegarasi, nuqtalari]
var qurildi: Array = [] # orqa ip qurib bo'lgan, asosiy ip hali olmagan joylar
func tasdiq() -> void: # asosiy ip joyni shundan keyingina ishlatadi: chala ko'rinib qolmaydi
	for j: Dictionary in qurildi: j.tayyor = true
	qurildi.clear()

func _yasa(j: Dictionary) -> void:
	var asosiy := OS.get_thread_caller_id() == OS.get_main_thread_id()
	if asosiy: motor.kut()
	while not j.qur: _bolak(j)
	if asosiy: tasdiq()

func _bolak(j: Dictionary) -> void: # joy qurilishining bitta bo'lagi
	if j.ish.is_empty():
		var yl := [] # yaqindan o'tgan katta yo'llar
		if _yol.is_empty(): for y: Array in Olam.J.yol:
			var p := PackedVector2Array()
			var ch := Rect2(Vector2(y[2][0], y[2][1]), Vector2.ZERO)
			for i in range(2, y.size()):
				p.append(Vector2(y[i][0], y[i][1]))
				ch = ch.expand(p[-1])
			_yol.append([ch, p])
		for y: Array in _yol: if y[0].grow(j.q.R + 21.0).has_point(j.c):
			var p: PackedVector2Array = y[1]
			for i in range(1, p.size()): if Geometry2D.get_closest_point_to_segment(j.c, p[i - 1], p[i]).distance_to(j.c) < j.q.R + 20.0: yl.append([p[i - 1], p[i]])
		j.ish = [yl, joylar.values().filter(func(o): return o != j and o.c.distance_to(j.c) < o.q.R + j.q.R), 0, 0, 0] # yo'llar, yaqin qo'shnilar (yerni teng bo'lishadi), nechta uy, qaysi bosqich, ibodatxona uchun nechta joy ko'rildi
		return
	var ish: Array = j.ish
	var yl: Array = ish[0]
	var qosh_: Array = ish[1]
	if ish[2] < j.q.uy.size():
		for u: Array in j.q.uy.slice(ish[2], ish[2] + 8): _uy(j, u, yl, qosh_)
		ish[2] += 8
		return
	ish[3] += 1
	match ish[3]:
		1: for b: Array in j.by.duplicate(): # qo'shni hovlining devori ichiga tushgani olinadi
			if j.uy.any(func(u):
				var l: Vector2 = (b[1] - u[1]).rotated(u[2])
				return u[4] != "bozor" and l.length() < 13.0 and absf(l.x) < 10.6 and absf(l.y) < 9.6 and not (b[5] == u[1])): j.by.erase(b)
		2: if _ibodatxona(j, yl, qosh_, ish[4]): # joy topilmaguncha bo'lib-bo'lib qidiradi
			ish[4] += 60
			ish[3] = 1
		3: _quduqlar(j, yl, qosh_)
		4: _daryo(j, yl, qosh_)
		5: _ichkari(j)
		6:
			for d: Array in j.q.dar:
				var p := dunyo(j, d[1], d[2])
				if j.ib.any(func(b): return b[0].distance_to(p) < 14.0): continue # ibodat maydonida daraxt bo'lmaydi
				if not qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p)) and not yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 6.0):
					j.kat.get_or_add(Vector2i((p / 64.0).floor()), []).append([int(d[0]), p, d[3]])
			for u: Array in j.uy: u.append(Transform3D(Basis(Vector3.UP, u[2]), Vector3(u[1].x, u[3], u[1].y)))
			j.ish = []
			j.qur = true
			qurildi.append(j)

func _uy(j: Dictionary, u: Array, yl: Array, qosh_: Array) -> void:
	var p := dunyo(j, u[1], u[2])
	if qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p) + 12.0): return
	if Olam.tur(p.x, p.y).x > 0.08 or yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < (21.0 if u[0] != "bozor" else 8.5)): return
	var past := 1e9
	var tepa := -1e9
	for e: Vector2 in [Vector2(-9, -8), Vector2(9, -8), Vector2(9, 8), Vector2(-9, 8)]:
		var h := Olam.bal(p.x + e.x, p.y + e.y)
		past = minf(past, h)
		tepa = maxf(tepa, h)
	if tepa - past > (1.3 if u[0] in ["hovli6", "hovli7"] else 2.5): return
	var y := (past + tepa) / 2.0 - (0.2 if tepa - past > 0.3 else 0.02)
	if FASAD.has(u[0]): # eshigi yerga botgan yoki suvga qaragan uy qurilmaydi
		var e := eshik(u[0], p, j.a + u[3], y)
		var q: Vector2 = e.p + e.t * 1.2
		var f: Vector2 = p + Vector2(FASAD[u[0]][1], FASAD[u[0]][2]).rotated(-j.a - u[3])
		if absf(Olam.bal(q.x, q.y) - e.y) > 0.9 or absf(Olam.bal(f.x, f.y) - y) > 1.1 or Olam.tur(q.x, q.y).x > 0.08 or Olam.tur(f.x, f.y).x > 0.08: return
	j.uy.append([NOM.find(u[0]), p, j.a + u[3], y, u[0]])
	_buyumlar(j, j.uy[-1])
	if FASAD.has(u[0]):
		var f: Array = FASAD[u[0]]
		j.by.append([BUYUM.find(f[0]), p + Vector2(f[1], f[2]).rotated(-j.uy[-1][2]), j.uy[-1][2] + f[3], j.uy[-1][3], f[0], p])

func mintaqalar(tp: Vector2) -> void: # yaqin mintaqalarning joylari orqa ipda oldindan quriladi, uzoqdagisi chiqadi
	if not motor.bosh(): return # orqa ip o'qiyotgan joy ostidan olib qo'yilmasin
	var r := motor.yangila(tp, UZOQ * maxf(1.0, Motor.korish()) + R_KAT + 300.0)
	for k: String in r[1]: if joylar.has(k): bosh(k)
	for k: String in r[0]: if joylar.has(k): motor.ber(1, "joy", _yasa.bind(joylar[k]), func(_n): pass)

func _buyumlar(j: Dictionary, u: Array) -> void: # hovlining ko'cha devori yoniga; joyi doim bir xil
	var nom: String = u[4]
	if nom in ["xirmon", "hovli6", "hovli7"]: return
	var g := hash(Vector2i(u[1]))
	var r := [[-3.0, 1.1, "buyum4", 0.0], [3.0, 1.1, "buyum4", 1.3]] if nom == "bozor" else []
	if nom != "bozor":
		if g % 5: r.append([-5.6 + (g / 7 % 5) * 0.4, 8.6, "buyum%d" % (g / 11 % 4), 0.0])
		if g / 3 % 3 == 0: r.append([6.4, 8.6, "buyum%d" % (g / 13 % 4), 0.0])
		if g / 5 % 2: r.append([-2.15, 8.3, "chiroq", 0.0])
	for b: Array in r:
		var p: Vector2 = u[1] + Vector2(b[0], b[1]).rotated(-u[2])
		var y := Olam.bal(p.x, p.y)
		if absf(y - u[3]) > 1.1 or Olam.tur(p.x, p.y).x > 0.08: continue # yonbag'irda devorga taqalmaydi, suvga tushmaydi
		j.by.append([BUYUM.find(b[2]), p, u[2] + b[3], u[3] if b[2] == "chiroq" else y - 0.03, b[2], u[1]])

func _quduqlar(j: Dictionary, yl: Array, qosh_: Array) -> void: # ko'cha bo'yida, uylardan va katta yo'ldan xoli joyda
	if j.tur.contains("ovul") or j.tur == "orda": return
	var bor := []
	for k: Array in j.q.kocha: for i in range(2, k.size() - 1, 2):
		if bor.size() >= (4 if j.q.R > 150.0 else 1): return
		var a := Vector2(k[i - 1][0], k[i - 1][1])
		var b := Vector2(k[i][0], k[i][1])
		var l := b + (b - a).normalized().orthogonal() * 4.6
		var p := dunyo(j, l.x, l.y)
		if bor.any(func(q): return q.distance_to(p) < 70.0) or j.uy.any(func(u): return u[1].distance_to(p) < 14.5) or j.ib.any(func(q): return q[0].distance_to(p) < 12.0): continue
		if Olam.tur(p.x, p.y).x > 0.05 or qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p)) or yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 6.5): continue
		if j.q.dar.any(func(d): return Vector2(d[1], d[2]).distance_to(l) < 3.0) or absf(Olam.bal(p.x + 2.0, p.y) - Olam.bal(p.x - 2.0, p.y)) > 0.5: continue
		bor.append(p)
		j.by.append([BUYUM.find("buyum5"), p, j.a, Olam.bal(p.x, p.y) - 0.03, "buyum5", p])

func _ichkari(j: Dictionary) -> void: # devor ichi: shahar modeli tekis, shuning uchun eshiklar shahar balandligida, qolgani yerda
	var q: Dictionary = ICH.get(j.tur, {})
	if q.is_empty(): return
	var y0 := Olam.bal(j.c.x, j.c.y)
	for b: Array in q.by:
		var p := dunyo(j, b[1], b[2])
		var y := Olam.bal(p.x, p.y)
		var devorda: bool = b[0].begins_with("fasad") or b[0] == "chiroq"
		if devorda and absf(y - y0) > 1.1 or Olam.tur(p.x, p.y).x > 0.08: continue
		if ESHIK.has(b[0]): # raqami kod/aholi.gd dagi uy raqami bilan bir xil: ichkari.json da har eshikka bitta fasad
			var i: int = q.eshik.find_custom(func(e): return absf(e[0] - 0.9 * sin(e[2]) - b[1]) + absf(e[1] - 0.9 * cos(e[2]) - b[2]) < 0.05)
			j.ich.append([1000 + i, eshik(b[0], p, j.a + b[3], y0)])
		j.by.append([BUYUM.find(b[0]), p, j.a + b[3], y0 + (b[4] if b.size() > 4 else 0.0) if devorda else y - 0.03, b[0], p])
	for d: Array in q.dar:
		var p := dunyo(j, d[1], d[2])
		j.kat.get_or_add(Vector2i((p / 64.0).floor()), []).append([int(d[0]), p, d[3]])

func _daryo(j: Dictionary, yl: Array, qosh_: Array) -> void: # qirg'oqda: bitta chigir, kir yuviladigan joylar va qayiqlar
	var ich: float = Olam.DEVOR.get(j.tur, 0.0) + 12.0
	var bor := []
	var n := {"chigir": 0, "kir": 0, "kema": 0}
	var chek := {"chigir": 0 if j.tur.contains("ovul") or j.tur == "orda" else 1, "kir": 2, "kema": 2}
	for i in 1600:
		var p: Vector2 = j.c + Vector2.from_angle(i * 2.39996) * sqrt(i / 1600.0) * j.q.R * 0.9
		var s := Olam.suv(p.x, p.y)
		if s < 0.15 or s > 0.24 or p.distance_to(j.c) < ich: continue
		var g := Vector2(Olam.suv(p.x + 2.0, p.y) - Olam.suv(p.x - 2.0, p.y), Olam.suv(p.x, p.y + 2.0) - Olam.suv(p.x, p.y - 2.0)).normalized() # suv tomoni
		var o := p + g * 6.0
		if g == Vector2.ZERO or Olam.suv(o.x, o.y) < 0.26 or absf(Olam.bal(o.x, o.y) - Olam.bal(p.x, p.y)) > 1.2: continue
		if bor.any(func(q): return q.distance_to(p) < 17.0) or j.uy.any(func(u): return u[1].distance_to(p) < 14.0) or j.ib.any(func(q): return q[0].distance_to(p) < 15.0) or j.by.any(func(q): return q[1].distance_to(p) < 6.0): continue
		if qosh_.any(func(q): return q.c.distance_to(p) < j.c.distance_to(p)) or yl.any(func(q): return Geometry2D.get_closest_point_to_segment(p, q[0], q[1]).distance_to(p) < 8.0): continue
		var nom := ""
		for k: String in n: if nom == "" and n[k] < chek[k] and (k != "kir" or n.kir <= n.kema): nom = k
		if nom == "": return
		n[nom] += 1
		bor.append(p)
		var a := atan2(g.x, g.y) # +z suvga qaraydi
		if nom == "chigir": # g'ildirak suvda, novi qirg'oqqa cho'zilgan
			var m := p + g * 3.0
			var y := Olam.bal(m.x, m.y)
			for q in ["chigir_g", "chigir"]: j.by.append([BUYUM.find(q), m, a + PI / 2.0, y + (1.85 if q == "chigir" else 0.0), q, m])
		else:
			var m := p + g * (1.2 if nom == "kema" else -0.6)
			j.by.append([BUYUM.find(nom), m, a + (PI / 2.0 + 0.35 if nom == "kema" else 0.0), Olam.bal(m.x, m.y) - (0.1 if nom == "kema" else 0.0), nom, m])

func _ibodatxona(j: Dictionary, yl: Array, qosh_: Array, boshi: int) -> bool: # true: yana qidirish kerak. ko'chaga yaqin bo'sh joyga quriladi; yonida saf tortiladigan maydoni bor
	var sh: String = Olam.yaqin_joy(j.c)
	var n: String = Din.din(sh)
	j["din"] = n
	var b := Din.bino(n, j.tur)
	if b == "": return false
	var katta: bool = j.q.R > 150.0
	var yon := Din.yon(n, j.c)
	if j.tur in ["qishloq1", "rqishloq1", "xqishloq1"]: # bu qishloq modelining o'zida bor
		j.ib.append([dunyo(j, 0.0, -8.0), yon])
		return false
	var old := Vector2(sin(yon), cos(yon)) # eshik tomoni
	for i in range(boshi, mini(boshi + 60, 520)):
		var r: float = lerpf(76.0 if katta else 30.0, j.q.R * 0.72, fposmod(i * 0.618, 1.0) * minf(1.0, 0.3 + i / 120.0))
		var a := i * 2.4
		var l := Vector2(sin(a), cos(a)) * r
		var p := dunyo(j, l.x, l.y)
		var m: Vector2 = p + old * (Din.JOYI[b] + 1.0)
		if not katta and absf(l.x) < 47.0 and absf(l.y) < 38.0: continue
		if j.ib.any(func(q): return q[0].distance_to(p) < 150.0): continue
		if Olam.tur(p.x, p.y).x > 0.05 or Olam.tur(m.x, m.y).x > 0.05: continue
		if qosh_.any(func(o): return o.c.distance_to(p) < j.c.distance_to(p) + 12.0): continue
		if j.uy.any(func(u): return u[1].distance_to(p) < (18.5 if i < 340 else 16.0) or u[1].distance_to(m) < 13.5): continue
		if yl.any(func(s): return Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 17.0): continue
		var kd := 1e9
		var ml: Vector2 = (m - j.c).rotated(j.a)
		for k: Array in j.q.kocha: for e in range(1, k.size()):
			var x := Vector2(k[e - 1][0], k[e - 1][1])
			var y := Vector2(k[e][0], k[e][1])
			kd = minf(kd, minf(Geometry2D.get_closest_point_to_segment(l, x, y).distance_to(l), Geometry2D.get_closest_point_to_segment(ml, x, y).distance_to(ml) + 5.0))
		if kd < 10.5 or kd > (30.0 if i < 160 else 60.0): continue
		var h := PackedFloat32Array()
		for e: Vector2 in [Vector2(-7, -7), Vector2(7, -7), Vector2(7, 7), Vector2(-7, 7), Vector2(0, 11)]: h.append(Olam.bal((p + e.rotated(-yon)).x, (p + e.rotated(-yon)).y))
		var s := Array(h)
		if s.max() - s.min() > (1.3 if i < 200 else 2.0 if i < 340 else 2.8): continue
		j.uy.append([NOM.find(b), p, yon, (s.max() + s.min()) / 2.0 + 0.1, b])
		j.ib.append([p + old * Din.JOYI[b], yon])
		if not katta or j.ib.size() > 1: return false
	return boshi + 60 < 520

func katakda(k: Vector2i) -> Array: # shu katakka tegadigan joylar
	var o := Vector2(k) * 64.0 + Vector2(32, 32)
	var r := []
	for n in motor.atrof(o, R_KAT + 48.0):
		if not joylar.has(n): continue
		var j: Dictionary = joylar[n]
		if j.c.distance_to(o) > j.q.R + 48.0: continue
		if not j.qur: _yasa(j)
		r.append(j)
	return r

func tosiq(k: Vector2i, ts: RefCounted, tos: Dictionary, qy: Array) -> void: # hovli devorlari daraxtlar bilan bitta katakda turadi
	var o := Rect2(Vector2(k) * 64.0, Vector2(64, 64)).grow(3.0)
	for j: Dictionary in qy:
		for u: Array in j.uy + j.by:
			if not o.grow(14.0).has_point(u[1]): continue
			for t: Array in tos[u[4]]:
				var p: Vector2 = u[1] + Vector2(t[0], t[1]).rotated(-u[2])
				if o.grow(maxf(t[2], t[3])).has_point(p): ts.qosh(p, t[2], t[3], u[2] + t[4], u[3] + t[5])

func chiz(kp: Vector2, kf: Vector2) -> void: # uzoq hovlilardan faqat kamera oldidagilari chiziladi
	for c: Array in chigirlar: c[0].set_instance_transform(c[1], c[2] * Transform3D(Basis(Vector3.BACK, Time.get_ticks_msec() * 0.00045), Vector3.ZERO))
	for l in nurlar:
		l.visible = tun > 0.15 and l.get_meta("bor", false)
		l.light_energy = 2.6 * tun
	var n := []
	for i in NOM.size(): n.append([0, 0, 0])
	for u: Array in kor:
		if u[1] == 2:
			var f: Vector2 = u[3] - kp
			if f.dot(kf) < f.length() * 0.4 - 14.0: continue
		elif (u[3] - kp).dot(kf) < -30.0: continue # orqada: soyasi ham kadrga yetmaydi
		var s: Array = n[u[0]]
		var m: MultiMesh = mm[u[0]][u[1]]
		if s[u[1]] >= m.instance_count: continue
		m.set_instance_transform(s[u[1]], u[2])
		if u[1] == 0 and soya[u[0]]: soya[u[0]].set_instance_transform(s[0], u[2])
		s[u[1]] += 1
	for i in NOM.size():
		for u in 3: mm[i][u].visible_instance_count = n[i][u]
		if soya[i]: soya[i].visible_instance_count = n[i][0]

func _mori_tanla() -> void: # qishda kun bo'yi, boshqa faslda ertalab va kechqurun (ovqat payti): eng yaqin 7 ta uy
	var s: float = H.s.soat
	var qish: bool = H.fasl_nomi() == "qish"
	var l := []
	if s > 5.0 and s < 23.0 and (qish or s < 8.5 or s > 16.5):
		for u: Array in kor:
			var d: float = u[3].distance_squared_to(oxirgi)
			if d < 12000.0 and MORI.has(NOM[u[0]]) and absi(hash(u[3].round())) % 5 < (4 if qish else 2): l.append([d, u[2] * MORI[NOM[u[0]]]])
	l.sort_custom(func(a, b): return a[0] < b[0])
	_mori = l.slice(0, 7).map(func(x): return x[1])

func tuta(dt: float, shamol: float) -> void:
	_mori_t -= dt
	if _mori_t < 0.0 and _mori:
		_mori_t = 0.6
		for p: Vector3 in _mori: tutun.qosh(p, Vector3(0, 2.6, 0), randf_range(5.6, 7.0), 0.9, randf_range(4.2, 5.8), Color(0.5, 0.5, 0.53, 0.62).darkened(tun * 0.7))
	tutun.yur(dt, Vector3(1.1 * shamol, 1.15, 0.6 * shamol))

func yangila(tp: Vector2) -> void: # darrov: dunyo ochilayotganda
	motor.kut()
	oxirgi = tp
	_qoy(_tanla(tp, _batafsil()))

func yangila_ort(tp: Vector2) -> void: # yurganda: tanlash orqa ipda
	if oxirgi.distance_to(tp) < 6.0 or motor.bor("uylar"): return
	oxirgi = tp
	motor.ber(3, "uylar", _tanla.bind(tp, _batafsil()), _qoy)

func _batafsil() -> float: return Jangchilar.lod * [0.6, 0.8, 1.0, 1.5][H.s.grafika]

func _tanla(tp: Vector2, L: float) -> Array: # atrofdagi uy va buyumlar qaysi modelda chiziladi: faqat hisob, sahnaga tegmaydi
	var uy := []
	var soni := []
	for i in NOM.size(): soni.append([0, 0])
	var chek := UZOQ * Motor.korish()
	var tr := []
	for k in motor.atrof(tp, maxf(2600.0, chek + R_KAT)):
		if not joylar.has(k): continue
		var j: Dictionary = joylar[k]
		var uz: float = j.c.distance_to(tp)
		tr.append([uz - j.q.R, k])
		if uz > j.q.R + chek: continue
		if not j.qur: _yasa(j)
		for u: Array in j.uy:
			var d2: float = u[1].distance_squared_to(tp)
			if d2 > chek * chek: continue
			var yq := 0 if d2 < 1000.0 * L * L else 1 if d2 < 5600.0 * L * L else 2
			while yq < 2 and soni[u[0]][yq] >= mm[u[0]][yq].instance_count: yq += 1
			if yq < 2: soni[u[0]][yq] += 1
			uy.append([u[0], yq, u[5], u[1]])
	var by := [] # [bm raqami, joylashuvi, nomi, masofa]
	var bn := PackedInt32Array()
	bn.resize(bm.size())
	for k in motor.atrof(tp, R_KAT + B_UZOQ):
		if not joylar.has(k): continue
		var j: Dictionary = joylar[k]
		if j.c.distance_to(tp) > j.q.R + B_UZOQ: continue
		for b: Array in j.by:
			var uz: float = b[1].distance_to(tp)
			var i: int = b[0] * 2 + int(uz > 24.0 * L)
			if uz > (50.0 if b[4] == "fasadd" else B_UZOQ) or bn[i] >= bm[i].instance_count: continue
			bn[i] += 1
			by.append([i, Transform3D(Basis(Vector3.UP, b[2]), Vector3(b[1].x, b[3], b[1].y)), b[4], uz])
	tr.sort()
	return [uy, by, tr]

func _qoy(n: Array) -> void:
	kor = n[0]
	_mori_tanla()
	var tr: Array = n[2]
	for m in bm: m.visible_instance_count = 0
	var fonus := []
	chigirlar.clear()
	for b: Array in n[1]:
		var m := bm[b[0]]
		m.visible_instance_count += 1
		m.set_instance_transform(m.visible_instance_count - 1, b[1])
		if b[2] == "chigir": chigirlar.append([m, m.visible_instance_count - 1, b[1]])
		if b[2] == "chiroq": fonus.append([b[3], b[1] * Vector3(0, 2.4, 1.1)])
	fonus.sort_custom(func(a, b): return a[0] < b[0])
	for i in nurlar.size():
		nurlar[i].set_meta("bor", i < fonus.size())
		if i < fonus.size(): nurlar[i].position = fonus[i][1]
	yaqin.clear()
	var jo := PackedVector4Array()
	var jr := PackedVector4Array()
	for i in N:
		if i >= tr.size():
			jo.append(Vector4(1e7, 1e7, 1, 0))
			jr.append(Vector4(0, 1, 0, 0))
			continue
		yaqin.append(tr[i][1])
		var j: Dictionary = joylar[tr[i][1]]
		jo.append(Vector4(j.c.x, j.c.y, cos(j.a), sin(j.a)))
		jr.append(Vector4(j.q.q, j.q.R, Olam.DEVOR.get(j.tur, 0.0), 0)) # z: devor ichi, tosh ko'cha
	for m: ShaderMaterial in matlar:
		m.set_shader_parameter("jo", jo)
		m.set_shader_parameter("jr", jr)
