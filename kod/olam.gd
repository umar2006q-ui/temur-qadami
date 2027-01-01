extends RefCounted
const Siqiq = preload("res://kod/siqiq.gd")
# Dunyo ma'lumoti: balandlik, suv, yo'llar, joylar va davlatlar. asbob/dunyo.py tayyorlaydi
const K := 5.0
static var J: Dictionary # json: joy, davlat, yol, h0
static var W: int
static var B: int
static var OX: float # (0,0) nuqta turgan katak: xarita g'arbga kengaysa ham eski joylar siljimaydi
static var OZ: float
const CHEKKA := Rect2(-12480, -9390, 32000, 13660) # dunyo chegarasi, metr (asbob/dunyo.py)
static var bal_i: Image
static var _h0: float # J.h0
static var _b: PackedByteArray
static var _t: PackedByteArray # rgb: suv, yo'l, ko'kat (yarim aniqlikda)
static var _tw: int
static var _o: PackedByteArray # o'rmon zichligi, 40 m katak
static var _ow: int
static var _joy := {} # joy nomi -> Vector2
static var graf := {} # joy -> [[qo'shni, uzunlik, yo'l raqami]]

static func yukla() -> void: # faqat joylar: xarita va qoidalar uchun yetarli
	if not J.is_empty(): return
	J = Siqiq.json("joylar.json")
	W = int(J.olcham[0])
	B = int(J.olcham[1])
	OX = J.orta[0]
	OZ = J.orta[1]
	_h0 = J.h0
	for k: String in J.joy: _joy[k] = Vector2(J.joy[k].xz[0], J.joy[k].xz[1])
	for i in J.yol.size():
		var y: Array = J.yol[i]
		var u := 0.0
		for k in range(3, y.size()): u += Vector2(y[k][0], y[k][1]).distance_to(Vector2(y[k - 1][0], y[k - 1][1]))
		for q: Array in [[y[0], y[1]], [y[1], y[0]]]:
			if not graf.has(q[0]): graf[q[0]] = []
			graf[q[0]].append([q[1], u, i])

static func yer_yukla() -> void:
	yukla()
	if bal_i: return
	bal_i = Image.new()
	bal_i.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://malumot/bal.bin"))
	bal_i.convert(Image.FORMAT_RG8) # r past, g yuqori bayt
	_b = bal_i.get_data()
	var t := Image.new()
	t.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://malumot/tur.bin"))
	_t = t.get_data()
	_tw = t.get_width()
	var o := Image.new()
	o.load_png_from_buffer(FileAccess.get_file_as_bytes("res://malumot/orm.bin"))
	o.convert(Image.FORMAT_L8)
	_o = o.get_data()
	_ow = o.get_width()

static func joy(k: String) -> Vector2: return _joy[k]

static func bal(x: float, z: float) -> float: # shader bilan bir xil: silliq B-splayn (dunyo_bal.gdshaderinc)
	var u := clampf(x / K + OX - 0.5, 1.0, W - 2.51)
	var v := clampf(z / K + OZ - 0.5, 1.0, B - 2.51)
	var i := int(u + 0.5)
	var j := int(v + 0.5)
	u -= i
	v -= j
	var a := 0.5 * (0.5 - u) * (0.5 - u)
	var c := 0.5 * (0.5 + u) * (0.5 + u)
	var b := 1.0 - a - c
	var o := ((j - 1) * W + i - 1) * 2
	var q := W * 2
	var m := _b
	var r := 0.5 * (0.5 - v) * (0.5 - v) * (a * m.decode_u16(o) + b * m.decode_u16(o + 2) + c * m.decode_u16(o + 4))
	o += q
	r += (0.75 - v * v) * (a * m.decode_u16(o) + b * m.decode_u16(o + 2) + c * m.decode_u16(o + 4))
	o += q
	r += 0.5 * (0.5 + v) * (0.5 + v) * (a * m.decode_u16(o) + b * m.decode_u16(o + 2) + c * m.decode_u16(o + 4))
	return r * 0.04 + _h0

static func qiya(p: Vector2) -> Vector2: # tepaga qaragan yo'nalish, uzunligi tiklik (1 = 45 daraja)
	var y := bal(p.x, p.y)
	return Vector2(bal(p.x + 1.0, p.y) - y, bal(p.x, p.y + 1.0) - y)

static func bal_rasm() -> Texture2DArray: # shader uchun: 4096 dan keng rasmni ko'p telefon olmaydi, ikki qatlam
	var t := Texture2DArray.new()
	t.create_from_images([bal_i.get_region(Rect2i(0, 0, W / 2, B)), bal_i.get_region(Rect2i(W / 2, 0, W / 2, B))])
	return t

static func qor_y(x: float, z: float) -> float: # doimiy qor chizig'i (shader/dunyo_bal.gdshaderinc bilan bir xil)
	return 104.0 + 46.0 * smoothstep(3800.0, 6500.0, x) * smoothstep(-900.0, 300.0, z)

static func tur(x: float, z: float) -> Vector3: # suv (1 dengiz, ~0.6 daryo), yo'l, ko'kat
	var i := clampi(int((x / K + OX) * 0.5), 0, _tw - 1)
	var j := clampi(int((z / K + OZ) * 0.5), 0, int(B / 2.0) - 1)
	var o := (j * _tw + i) * 3
	return Vector3(_t[o], _t[o + 1], _t[o + 2]) / 255.0

static func suv(x: float, z: float) -> float: # tur().x ning silliq ko'rinishi: qirg'oqni topish uchun; daryo o'rtasi ~0.35, qirg'og'i ~0.2
	var u := (Vector2(x, z) / K + Vector2(OX, OZ)) * 0.5 - Vector2(0.25, 0.25)
	var i := clampi(int(u.x), 0, _tw - 2)
	var j := clampi(int(u.y), 0, int(B / 2.0) - 2)
	var o := (j * _tw + i) * 3
	var f := (u - Vector2(i, j)).clamp(Vector2.ZERO, Vector2.ONE)
	return lerpf(lerpf(_t[o], _t[o + 3], f.x), lerpf(_t[o + _tw * 3], _t[o + _tw * 3 + 3], f.x), f.y) / 255.0

static func orm(x: float, z: float) -> float: # o'rmon zichligi 0..1
	var i := clampi(int((x / K + OX) * 0.125), 0, _ow - 1)
	var j := clampi(int((z / K + OZ) * 0.125), 0, _o.size() / _ow - 1)
	return _o[j * _ow + i] / 255.0

static func yashart(x: float, z: float, k: float) -> void: # sug'oriladigan yer (kod/mahalla.gd)
	var o := (clampi(int((z / K + OZ) * 0.5), 0, int(B / 2.0) - 1) * _tw + clampi(int((x / K + OX) * 0.5), 0, _tw - 1)) * 3 + 2
	if _t[o] < k * 255.0: _t[o] = int(k * 255.0)

static func yol_top(a: String, b: String) -> Array: # Deykstra: joylar ro'yxati [a, ..., b]
	var uz := {a: 0.0}
	var ota := {}
	var och := {a: true}
	while not och.is_empty():
		var k := ""
		for x: String in och: if k == "" or uz[x] < uz[k]: k = x
		if k == b: break
		och.erase(k)
		for q: Array in graf.get(k, []):
			var u: float = uz[k] + q[1]
			if u < uz.get(q[0], 1e18):
				uz[q[0]] = u
				ota[q[0]] = k
				och[q[0]] = true
	if not uz.has(b): return []
	var r := [b]
	while r[0] != a: r.push_front(ota[r[0]])
	return r

static func yol_chiziq(yl: Array) -> PackedVector2Array: # joylar ketma-ketligi -> yo'l nuqtalari
	var r := PackedVector2Array()
	for i in yl.size() - 1:
		for q: Array in graf[yl[i]]:
			if q[0] != yl[i + 1]: continue
			var y: Array = J.yol[q[2]]
			var p := PackedVector2Array()
			for k in range(2, y.size()): p.append(Vector2(y[k][0], y[k][1]))
			if y[0] != yl[i]: p.reverse()
			r.append_array(p)
			break
	return r

static var _jn := PackedStringArray() # joy nomlari va o'rinlari ketma-ket: yaqin_joy har kadr chaqiriladi
static var _jp := PackedVector2Array()
static func yaqin_joy(p: Vector2, son := 9999) -> String: # son: faqat birinchi shuncha joy orasidan
	if _jn.size() != _joy.size():
		_jn = PackedStringArray(_joy.keys())
		_jp = PackedVector2Array(_joy.values())
	var r := 0
	var d := 1e18
	for i in mini(son, _jp.size()):
		var u := _jp[i].distance_squared_to(p)
		if u < d:
			d = u
			r = i
	return _jn[r]

# ---------- Shaharlar shakli va darvozasi ----------
const XITOY := ["yuan", "shensi", "gansu", "sya", "min", "chjan", "xan", "sun", "noxochu"]
const RUS := ["moskva", "suzdal", "tver", "ryazan", "yelets", "smolensk", "novgorod", "pskov", "livon", "litva", "yaroslavl", "rostov", "galich", "murom", "novosil"] # yog'och shaharlar
const SHIMOL := ["bulgor", "sibir"] # bular ham yog'ochdan quradi, lekin cherkov o'rnida masjid
const DEVOR := {"xitoy": 62.0, "rus": 56.0, "shahar": 56.0, "qala": 39.0, "orda": 0.0, "xaroba": 0.0}
static func qolip(k: String) -> String: # shahar modeli: Xitoy shaharlari o'z me'morchiligida
	var j: Dictionary = J.joy[k]
	if not j.tur in ["shahar", "qala"]: return j.tur
	return "xitoy" if j.davlat in XITOY else "rus" if j.davlat in RUS + SHIMOL else j.tur

static func darvoza(k: String) -> float: # darvoza eng yaqin yo'lga qaraydi
	for y: Array in J.yol:
		var i := 2 if y[0] == k else (y.size() - 1 if y[1] == k else -1)
		if i < 0: continue
		var p := joy(k)
		for s in range(1, y.size() - 2):
			var q: Array = y[i + (s if i == 2 else -s)]
			var f := Vector2(q[0], q[1]) - p
			if f.length() > 70.0: return atan2(f.x, f.y)
	return 0.0

static func eshik(k: String) -> Vector2: # shahar darvozasi oldi
	var a := darvoza(k)
	return joy(k) + Vector2(sin(a), cos(a)) * (DEVOR[qolip(k)] + 24.0 if DEVOR[qolip(k)] > 0.0 else 62.0)

static func aylan(l: PackedVector2Array, n: String, bosh: Vector2, oxiri: bool) -> PackedVector2Array: # shahar ichidan o'tgan yo'l devorni aylanib o'tadi, manzilda darvozaga boradi
	var c := joy(n)
	var tur := qolip(n)
	var r: float = {"orda": 42.0, "xaroba": 50.0}.get(tur, DEVOR[tur]) + 12.0
	var a := -1
	var b := -1
	for i in l.size():
		if l[i].distance_to(c) < r:
			if a < 0: a = i
			b = i
	if a < 0: return l
	var k0 := ((l[a - 1] if a > 0 else bosh) - c).angle()
	var k1 := PI / 2 - darvoza(n) if oxiri else (l[mini(b + 1, l.size() - 1)] - c).angle()
	var y := l.slice(0, a)
	var f := wrapf(k1 - k0, -PI, PI)
	var son := maxi(1, int(absf(f) / 0.35))
	for i in son + 1: y.append(c + Vector2.from_angle(k0 + f * i / son) * r)
	if not oxiri: y.append_array(l.slice(b + 1))
	return y
