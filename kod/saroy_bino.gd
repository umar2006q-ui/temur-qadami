extends Node3D
# Saroy binosi. Tartibi Klavixo 1404-yilda Keshda ko'rgan Oqsaroyga ko'ra: baland peshtoq, uzun yo'lak va kutish xonalari, oq taxtali hovuzli hovli,
# baland darvoza, zarhal qabul zali, ziyofatxona va bog'. Xonalarning aniq o'rni va o'lchami saqlanmagan: ular taxminiy va kichraytirilgan
const Siqiq = preload("res://kod/siqiq.gd")
const Tosiq = preload("res://kod/tosiq.gd")
const Yer = preload("res://kod/yer.gd")
# nomi -> [ko'rinadigan nomi, Rect2(x, z, eni, uzunligi), shift balandligi, eshik (devor o'rtasi), eshik tomoni (xonadan tashqariga)]
const XONA := {
	"zal": ["Taxt zali", Rect2(-11, -46, 22, 25.5), 11.0, Vector2(0, -20.25), Vector2(0, 1)],
	"devon": ["Devonxona", Rect2(-32, -20, 11.5, 15), 6.0, Vector2(-20.25, -12.5), Vector2(1, 0)],
	"xazina": ["Xazina", Rect2(-32, -4, 11.5, 15), 6.0, Vector2(-20.25, 3.5), Vector2(1, 0)],
	"qurol": ["Qurolxona", Rect2(-32, 12, 11.5, 15), 6.0, Vector2(-20.25, 19.5), Vector2(1, 0)],
	"lashkar": ["Sarkardalar xonasi", Rect2(20.5, -20, 11.5, 15), 6.0, Vector2(20.25, -12.5), Vector2(-1, 0)],
	"elchi": ["Elchilar xonasi", Rect2(20.5, -4, 11.5, 15), 6.0, Vector2(20.25, 3.5), Vector2(-1, 0)],
	"kitob": ["Kutubxona", Rect2(20.5, 12, 11.5, 15), 6.0, Vector2(20.25, 19.5), Vector2(-1, 0)],
	"xobgoh": ["Temurning xobgohi", Rect2(-26, -37, 14.5, 12), 6.0, Vector2(-11.25, -31), Vector2(1, 0)],
	"ziyofat": ["Ziyofatxona", Rect2(11.5, -37, 20.5, 14), 6.5, Vector2(11.25, -31), Vector2(-1, 0)],
}
const OCHIQ := {"hovli": ["Hovli", Rect2(-20.5, -20.5, 41, 48.5)], "yolak": ["Kirish yo'lagi", Rect2(-9, 28, 18, 23)], "bog": ["Bog'", Rect2(12, -73, 34, 36)], "maydon": ["Peshtoq oldi", Rect2(-30, 51, 60, 16)]}
const BOG_ESHIK := Vector2(22, -37.25)
const HOVUZ := Rect2(-5, -4, 10, 16)
const TEK := {"koshin": 1.6, "islim": 2.0, "gisht": 2.0, "marmar": 2.0, "yogoch": 1.0, "shift": 1.6, "ganch": 2.0, "gilam": 1.0, "zar": 0.0, "oddiy": 0.0}
const OQ := Color(1, 1, 1)
var tos := Tosiq.new()
var ich := {} # xona -> Node3D: eshigi yopiq paytda ko'rinmaydi
var eshik := {} # xona -> [chap tavaqa, o'ng tavaqa, ochiqligi 0..1]
var chiroqlar: Array[OmniLight3D] = []
var hovli_ch: Array[OmniLight3D] = []
var oyna_mat := StandardMaterial3D.new()
var mat := {}
var ish: Array = [] # [xona, joyi, nomi, vazifa]: yoniga borilsa tugma chiqadi
var _b := {} # xona|material -> massivlar
var _x := "hovli"
var _och := 1.0
var _nur := 0.0

func _material(n: String) -> Material:
	if mat.has(n): return mat[n]
	if n == "nur":
		var s := StandardMaterial3D.new()
		s.albedo_color = Color(1.0, 0.62, 0.25)
		s.emission_enabled = true
		s.emission = Color(1.0, 0.68, 0.32)
		s.emission_energy_multiplier = 1.5
		mat[n] = s
		return s
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/saroy.gdshader")
	m.set_shader_parameter("sh", Yer.SHOVQIN)
	if TEK[n] > 0.0:
		m.set_shader_parameter("rasm", Siqiq.rasm("s_%s.jpg" % n))
		m.set_shader_parameter("qiya", Siqiq.rasm("s_%s_n.jpg" % n))
	m.set_shader_parameter("asos", {"zar": Color(0.86, 0.62, 0.27), "gilam": Color(0.80, 0.74, 0.70), "marmar": Color(0.84, 0.82, 0.79), "koshin": Color(0.88, 0.88, 0.86), "yogoch": Color(0.84, 0.80, 0.78)}.get(n, Color.WHITE))
	m.set_shader_parameter("relyef", 0.0 if TEK[n] == 0.0 else 1.0)
	m.set_shader_parameter("yalt", {"zar": 0.36, "oddiy": 0.8}.get(n, 1.0))
	m.set_shader_parameter("metall", {"zar": 0.6, "shift": 0.12}.get(n, 0.0))
	mat[n] = m
	return m

# ---------- Sirt yasash ----------
func _qat(m: String) -> Dictionary: return _b.get_or_add(_x + "|" + m, {"v": PackedVector3Array(), "n": PackedVector3Array(), "t": PackedFloat32Array(), "u": PackedVector2Array(), "u2": PackedVector2Array(), "c": PackedColorArray(), "k": PackedFloat32Array(), "i": PackedInt32Array()})

func uchlik(m: String, v: Array, n: Array, u: Array, u2: Array, olch: Vector2, tang: Vector3, rang: Color, iz: Array) -> void:
	var q := _qat(m)
	var o: int = q.v.size()
	for i in v.size():
		q.v.append(v[i])
		q.n.append(n[i])
		q.t.append_array([tang.x, tang.y, tang.z, 1.0])
		q.u.append(u[i])
		q.u2.append(u2[i])
		q.c.append(rang)
		q.k.append_array([olch.x, olch.y, _och, _nur])
	for i: int in iz: q.i.append(o + i)

# To'rtburchak: a chap past, b o'ng past, c o'ng tepa, d chap tepa (old tomondan qaraganda). Naqsh dunyo o'lchamida, qo'shni bo'laklar choksiz ulanadi
func tort(m: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, rang := OQ, chet := Rect2(), uv := []) -> void:
	var n := (b - a).cross(d - a).normalized()
	var tg := Vector3.RIGHT if absf(n.y) > 0.7 else Vector3.UP.cross(n).normalized()
	var tk: float = TEK.get(m, 1.0)
	var u := []
	for p: Vector3 in [a, b, c, d]: u.append(Vector2.ZERO if tk == 0.0 else (Vector2(p.x, p.z) if absf(n.y) > 0.7 else Vector2(p.dot(tg), -p.y)) / tk)
	var e := (b - a).length()
	var h := (d - a).length()
	var l := [Vector2(500, 500), Vector2(500, 500), Vector2(500, 500), Vector2(500, 500)] # chekka soyasi yo'q
	var o := Vector2(1000, 1000)
	if chet.size.x > 0.0: # chet: katta sirt ichidagi o'rni va sirt o'lchami
		o = chet.size
		l = [chet.position, chet.position + Vector2(e, 0), chet.position + Vector2(e, h), chet.position + Vector2(0, h)]
	uchlik(m, [a, b, c, d], [n, n, n, n], uv if uv else u, l, o, tg, rang, [0, 2, 1, 0, 3, 2])

func quti(m: String, c: Vector3, o: Vector3, bur := 0.0, rang := OQ) -> void: # c: past markazi
	var x := Vector3(cos(bur), 0, -sin(bur)) * o.x / 2.0
	var z := Vector3(sin(bur), 0, cos(bur)) * o.z / 2.0
	var y := Vector3(0, o.y, 0)
	for f: Array in [[-x + z, x + z], [x + z, x - z], [x - z, -x - z], [-x - z, -x + z]]: tort(m, c + f[0], c + f[1], c + f[1] + y, c + f[0] + y, rang)
	tort(m, c - x + z + y, c + x + z + y, c + x - z + y, c - x - z + y, rang)
	if c.y > 0.3: tort(m, c - x - z, c + x - z, c + x + z, c - x + z, rang)

func aylanma(m: String, c: Vector3, pr: Array, qir := 16, rang := OQ) -> void: # pr: [radius, balandlik] pastdan tepaga
	var v := []
	var n := []
	var u := []
	var l := []
	var iz := []
	var tk: float = TEK.get(m, 1.0)
	for j in pr.size():
		var d := Vector2(pr[mini(j + 1, pr.size() - 1)][0] - pr[maxi(j - 1, 0)][0], pr[mini(j + 1, pr.size() - 1)][1] - pr[maxi(j - 1, 0)][1])
		for i in qir + 1:
			var a := TAU * i / qir
			var f := Vector3(sin(a), 0, cos(a))
			v.append(c + f * pr[j][0] + Vector3(0, pr[j][1], 0))
			n.append((f * d.y + Vector3(0, -d.x, 0)).normalized() if d.length() > 0.0001 else Vector3.UP)
			u.append(Vector2.ZERO if tk == 0.0 else Vector2(float(i) / qir * maxf(1.0, roundf(TAU * pr[0][0] / tk)), -(c.y + pr[j][1]) / tk))
			l.append(Vector2(500, 500))
			if i < qir and j < pr.size() - 1:
				var o := j * (qir + 1) + i
				iz.append_array([o, o + qir + 2, o + 1, o, o + qir + 1, o + qir + 2])
	uchlik(m, v, n, u, l, Vector2(1000, 1000), Vector3.RIGHT, rang, iz)

static func egri(aw: float, ah: float, ys: float) -> Array: # nayzali ravoq chizig'i: chapdan o'ngga nuqtalar
	var hs := ys + (ah - ys) * 0.56
	var r := []
	for i in 17:
		var k := i / 8.0 - 1.0
		var s := signf(k) * (1.0 - pow(1.0 - absf(k), 1.55)) # chetlarida nuqtalar zich
		r.append(Vector2(s * aw, hs + (ah - hs) * (0.86 * sqrt(maxf(0.0, 1.0 - s * s)) + 0.14 * (1.0 - absf(s)))))
	return r

# Bir tomonlama devor yuzi. op: [[markazi, yarim eni, balandligi, ostonasi, chuqurligi, ichining materiali yoki ""]]: "" - teshik
func yuz(o: Vector3, t: Vector3, w: float, h: float, m: String, op := [], iz := 0.0, fr := 0.0, hosh := "") -> void:
	var n := t.cross(Vector3.UP)
	var P := func(s: float, y: float, ic := 0.0) -> Vector3: return o + t * s + Vector3(0, y, 0) - n * ic
	var qism := func(mm: String, s0: float, s1: float, y0: float, y1: float) -> void:
		if s1 - s0 > 0.01 and y1 - y0 > 0.01: tort(mm, P.call(s0, y0), P.call(s1, y0), P.call(s1, y1), P.call(s0, y1), OQ, Rect2(s0, y0, w, h))
	var hb := h - fr
	if fr > 0.0:
		qism.call("islim", 0.0, w, hb, h)
		quti("zar", o + t * w / 2.0 + Vector3(0, hb - 0.05, 0) + n * 0.03, Vector3(w, 0.1, 0.09), atan2(-t.z, t.x))
	var s := 0.0
	for x: Array in op + [[w, 0.0]]:
		var aw: float = x[1]
		qism.call("koshin", s, x[0] - aw, 0.0, iz)
		qism.call(m, s, x[0] - aw, iz, hb)
		if iz > 0.0 and x[0] - aw - s > 0.05: quti("zar", o + t * (s + x[0] - aw) / 2.0 + Vector3(0, iz - 0.04, 0) + n * 0.025, Vector3(x[0] - aw - s, 0.08, 0.06), atan2(-t.z, t.x))
		s = x[0] + aw
		if aw == 0.0: continue
		var ys: float = x[3]
		var d: float = x[4]
		var e := egri(aw, x[2], ys)
		if ys > 0.0:
			qism.call("koshin", x[0] - aw, x[0] + aw, 0.0, minf(iz, ys))
			qism.call(m, x[0] - aw, x[0] + aw, minf(iz, ys), ys)
			tort("marmar", P.call(x[0] - aw, ys), P.call(x[0] + aw, ys), P.call(x[0] + aw, ys, d), P.call(x[0] - aw, ys, d))
		var orqa: Vector3 = -n * d
		var yp := [Vector2(-aw, ys)] + e + [Vector2(aw, ys)]
		for i in yp.size() - 1:
			var a: Vector3 = P.call(x[0] + yp[i].x, yp[i].y)
			var b: Vector3 = P.call(x[0] + yp[i + 1].x, yp[i + 1].y)
			if a.distance_to(b) > 0.001: tort(hosh if hosh else m, b, a, a + orqa, b + orqa)
		for i in e.size() - 1:
			var a: Vector2 = e[i] + Vector2(x[0], 0)
			var b: Vector2 = e[i + 1] + Vector2(x[0], 0)
			tort(m, P.call(a.x, a.y), P.call(b.x, b.y), P.call(b.x, hb), P.call(a.x, hb))
			if x[5]: tort(x[5], P.call(a.x, ys, d), P.call(b.x, ys, d), P.call(b.x, b.y, d), P.call(a.x, a.y, d), Color(0.92, 0.92, 0.92))
		if hosh: # ravoq atrofidagi hoshiya
			for i in e.size() - 1:
				var a: Vector2 = e[i]
				var b: Vector2 = e[i + 1]
				var a1 := a * Vector2(1.0 + 0.16 / aw, 1.0) + Vector2(0, 0.16)
				var b1 := b * Vector2(1.0 + 0.16 / aw, 1.0) + Vector2(0, 0.16)
				tort("zar", P.call(x[0] + a.x, a.y, -0.035), P.call(x[0] + b.x, b.y, -0.035), P.call(x[0] + b1.x, b1.y, -0.035), P.call(x[0] + a1.x, a1.y, -0.035), Color(0.85, 0.85, 0.85))
	return

func devor(a: Vector2, b: Vector2, q: float, tepa: float, esh := []) -> void: # to'siq: esh - ochiq joylar [markazi, yarim eni]
	var t := (b - a).normalized()
	var s := 0.0
	for x: Array in esh + [[a.distance_to(b), 0.0]]:
		var l: float = x[0] - x[1] - s
		if l > 0.01: tos.qosh(a + t * (s + l / 2.0), l / 2.0, q / 2.0, -t.angle(), tepa)
		s = x[0] + x[1]

func gilam(c: Vector2, w: float, l: float, y := 0.015, bur := false) -> void:
	var u := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)] if not bur else [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]
	tort("gilam", Vector3(c.x - w / 2, y, c.y + l / 2), Vector3(c.x + w / 2, y, c.y + l / 2), Vector3(c.x + w / 2, y, c.y - l / 2), Vector3(c.x - w / 2, y, c.y - l / 2), OQ, Rect2(), u)

func pol(m: String, r: Rect2, y := 0.0, rang := OQ, soya := true) -> void:
	tort(m, Vector3(r.position.x, y, r.end.y), Vector3(r.end.x, y, r.end.y), Vector3(r.end.x, y, r.position.y), Vector3(r.position.x, y, r.position.y), rang, Rect2(Vector2.ZERO, r.size) if soya else Rect2())
func shift(r: Rect2, y: float, m := "shift") -> void:
	tort(m, Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y), Vector3(r.end.x, y, r.end.y), Vector3(r.position.x, y, r.end.y), OQ, Rect2(Vector2.ZERO, r.size))

func ustun(c: Vector2, h: float, r := 0.3, m := "yogoch") -> void: # o'yma yog'och ustun, marmar poyda
	quti("marmar", Vector3(c.x, 0, c.y), Vector3(r * 3.6, 0.35, r * 3.6))
	aylanma("marmar", Vector3(c.x, 0.35, c.y), [[r * 1.6, 0], [r * 1.75, 0.18], [r * 1.2, 0.42], [r * 0.85, 0.5]])
	aylanma(m, Vector3(c.x, 0.85, c.y), [[r * 0.82, 0], [r * 1.15, 0.35], [r, 1.0], [r * 0.8, h - 2.3], [r * 0.72, h - 1.9]])
	aylanma(m, Vector3(c.x, h - 1.05, c.y), [[r * 0.72, 0], [r * 1.3, 0.25], [r * 1.5, 0.5], [r * 2.6, 0.85], [r * 3.1, 1.05]])
	aylanma("zar", Vector3(c.x, h - 1.1, c.y), [[r * 0.85, 0], [r * 0.95, 0.06], [r * 0.85, 0.12]])
	tos.qosh(c, r * 1.7, 0.0, 0.0, h)

func fonus(p: Vector3, b := 1.0, tag := 0.0) -> void: # osma chiroq; tag: shiftgacha zanjir
	aylanma("zar", p, [[0.02, -0.34 * b], [0.17 * b, -0.2 * b], [0.19 * b, -0.17 * b]], 8)
	aylanma("nur", p, [[0.15 * b, -0.17 * b], [0.18 * b, 0.02 * b], [0.13 * b, 0.17 * b]], 8)
	aylanma("zar", p, [[0.17 * b, 0.15 * b], [0.1 * b, 0.28 * b], [0.015, 0.42 * b], [0.012, maxf(tag, 0.45 * b)]], 8)

func tamga(c: Vector3, r: float) -> void: # Temur tamg'asi: uchburchak bo'lib turgan uch halqa
	for q: Vector2 in [Vector2(-0.62, 0), Vector2(0.62, 0), Vector2(0, 1.07)]:
		var m := c + Vector3(q.x, q.y, 0) * r
		for i in 20:
			var a := TAU * i / 20.0
			var b := TAU * (i + 1) / 20.0
			var A := Vector3(cos(a), sin(a), 0)
			var B := Vector3(cos(b), sin(b), 0)
			tort("zar", m + B * r * 0.34, m + A * r * 0.34, m + A * r * 0.52, m + B * r * 0.52)

func nur(p: Vector3, uz: float, kuch: float, rang := Color(1.0, 0.76, 0.48)) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.omni_range = uz
	l.light_energy = kuch
	l.light_color = rang
	l.omni_attenuation = 1.1
	l.set_meta("k", kuch)
	return l

# ---------- Xonalar ----------
func _xona(n: String) -> void:
	var z: Array = XONA[n]
	var r: Rect2 = z[1]
	var h: float = z[2]
	_x = n
	_och = 0.42
	_nur = 0.16
	pol("marmar", r, 0.0, Color(0.95, 0.92, 0.87))
	shift(r, h)
	var fr := 1.3 if n == "zal" else 0.8
	var nh := h - fr - 0.45 # tokcha tepasi
	var p := r.position
	var e := r.end
	# to'rt devor: ichkaridan qaraganda chapdan o'ngga
	for f: Array in [[Vector2(p.x, p.y), Vector2(1, 0), r.size.x], [Vector2(e.x, p.y), Vector2(0, 1), r.size.y], [Vector2(e.x, e.y), Vector2(-1, 0), r.size.x], [Vector2(p.x, e.y), Vector2(0, -1), r.size.y]]:
		var o: Vector2 = f[0]
		var t: Vector2 = f[1]
		var w: float = f[2]
		var tash := Vector2(t.y, -t.x) # devordan tashqariga
		var op := []
		var band := []
		for q: Array in _eshiklar(n):
			if q[1].dot(tash) > 0.9:
				var s: float = (q[0] - o).dot(t)
				op.append([s, 1.25 if n != "zal" else 1.9, 3.3 if n != "zal" else 5.2, 0.0, 0.25, ""])
				band.append([s, 1.05 if n != "zal" else 1.7])
		var ka := int(w / (3.6 if n != "zal" else 4.6))
		for i in ka: # qolgan joyga tokchalar
			var s := (i + 0.5) * w / ka
			if op.any(func(a): return a[4] == 0.25 and absf(a[0] - s) < a[1] + 1.5) or (n == "zal" and t.x > 0.5 and absf(s - w / 2) < 3.6): continue
			var deraza: bool = i % 2 == 1 or ka == 1
			op.append([s, 1.0 if n != "zal" else 1.35, nh, 1.5, 0.32, "islim"])
			if deraza: _deraza(Vector3(o.x, 0, o.y) + Vector3(t.x, 0, t.y) * s, Vector3(t.x, 0, t.y), 0.72 if n != "zal" else 1.0, 1.9, nh - 0.5)
		op.sort_custom(func(a, b): return a[0] < b[0])
		yuz(Vector3(o.x, 0, o.y), Vector3(t.x, 0, t.y), w, h, "ganch" if n != "zal" else "koshin", op, 1.45, fr, "zar" if n == "zal" else "yogoch")
		devor(o + tash * 0.25, o + tash * 0.25 + t * w, 0.5, h + 3.0, band)
	for k in (3 if n != "zal" else 5): # shift to'sinlari
		var q := (k + 0.5) / (3.0 if n != "zal" else 5.0)
		if r.size.x < r.size.y: quti("yogoch", Vector3(r.get_center().x, h - 0.32, p.y + r.size.y * q), Vector3(r.size.x, 0.32, 0.34))
		else: quti("yogoch", Vector3(p.x + r.size.x * q, h - 0.32, r.get_center().y), Vector3(0.34, 0.32, r.size.y))

func _eshiklar(n: String) -> Array: # xonaning hamma eshiklari: [joyi, tashqariga]
	var r := [[XONA[n][3], XONA[n][4]]]
	if n == "zal": r.append_array([[Vector2(-11.25, -31), Vector2(-1, 0)], [Vector2(11.25, -31), Vector2(1, 0)]])
	if n == "ziyofat": r.append([BOG_ESHIK, Vector2(0, -1)])
	return r

func _deraza(o: Vector3, t: Vector3, aw: float, y0: float, y1: float) -> void: # panjarali yorug' deraza, tokcha ichida
	var n := t.cross(Vector3.UP)
	var c := o - n * 0.3
	var e := egri(aw, y1, y0)
	for i in e.size() - 1: _oyna_qosh(c + t * e[i].x, c + t * e[i + 1].x, y0, e[i].y, e[i + 1].y)
	var bur := atan2(-t.z, t.x)
	for k in 5: quti("yogoch", c + n * 0.03 + t * (k / 2.0 - 1.0) * aw + Vector3(0, y0, 0), Vector3(0.05, (y1 - y0) * (0.93 if k in [1, 2, 3] else 0.6), 0.04), bur)
	for k in 6: quti("yogoch", c + n * 0.03 + Vector3(0, y0 + k * (y1 - y0) * 0.15, 0), Vector3(aw * (2.0 if k < 5 else 1.6), 0.05, 0.04), bur)

func _oyna_qosh(a: Vector3, b: Vector3, y0: float, ya: float, yb: float) -> void:
	mat.get_or_add("oyna", oyna_mat)
	tort("oyna", a + Vector3(0, y0, 0), b + Vector3(0, y0, 0), b + Vector3(0, yb, 0), a + Vector3(0, ya, 0))

func _tavaqa(n: String, p: Vector2, tash: Vector2, aw: float, ah: float) -> void: # ikki tavaqali o'yma eshik: yaqinlashganda ochiladi
	var l := []
	var t := tash.orthogonal()
	for s: float in [-1.0, 1.0]:
		var b := BoxMesh.new()
		b.size = Vector3(aw + 0.08, ah + 0.04, 0.09) # devorga va bir-biriga sal kirib turadi: tirqishdan yorug' hovli ko'rinmaydi
		var tg := Node3D.new()
		var ug := t * s * aw
		tg.position = Vector3(p.x + ug.x, 0, p.y + ug.y)
		tg.rotation.y = atan2(tash.x, tash.y)
		var mi := MeshInstance3D.new()
		mi.mesh = b
		mi.position = Vector3(-aw / 2.0 * signf(Vector3(cos(tg.rotation.y), 0, -sin(tg.rotation.y)).dot(Vector3(ug.x, 0, ug.y))), ah / 2.0, 0.012 * s)
		mi.material_override = mat.get_or_add("tavaqa", _tavaqa_mat())
		tg.add_child(mi)
		tg.set_meta("y", tg.rotation.y)
		tg.set_meta("s", -signf(mi.position.x))
		add_child(tg)
		l.append(tg)
	eshik[n] = [l[0], l[1], 0.0, p]

func _tavaqa_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Siqiq.rasm("s_yogoch.jpg")
	m.normal_enabled = true
	m.normal_texture = Siqiq.rasm("s_yogoch_n.jpg")
	m.normal_scale = 1.6
	m.roughness = 0.55
	m.uv1_scale = Vector3(3.0, 4.0, 1.0)
	return m


# ---------- Hovli, peshtoq, yo'lak ----------
func _hovli() -> void:
	_x = "hovli"
	_och = 1.0
	_nur = 0.0
	# oq taxtali hovli, o'rtasida hovuz
	for r: Rect2 in [Rect2(-16, -16, 11, 40), Rect2(5, -16, 11, 40), Rect2(-5, -16, 10, 12), Rect2(-5, 12, 10, 12)]: pol("marmar", r, 0.0, Color(0.74, 0.72, 0.68), false)
	for x: Array in [[Vector2(0, -4.15), 10.6, 0.3], [Vector2(0, 12.15), 10.6, 0.3], [Vector2(-5.15, 4), 0.3, 16.0], [Vector2(5.15, 4), 0.3, 16.0]]:
		quti("marmar", Vector3(x[0].x, 0, x[0].y), Vector3(x[1], 0.42, x[2]), 0.0, Color(0.8, 0.79, 0.76))
	tos.qosh(HOVUZ.get_center(), 5.3, 8.3, 0.0, 0.5)
	for f: Array in [[Vector3(-5, -0.9, -4), Vector3(1, 0, 0), 10.0], [Vector3(5, -0.9, -4), Vector3(0, 0, 1), 16.0], [Vector3(5, -0.9, 12), Vector3(-1, 0, 0), 10.0], [Vector3(-5, -0.9, 12), Vector3(0, 0, -1), 16.0]]: yuz(f[0], f[1], f[2], 1.3, "koshin")
	aylanma("marmar", Vector3(0, -0.9, 4), [[0.9, 0], [0.5, 0.4], [0.28, 0.9], [0.3, 1.5], [1.25, 1.9], [1.3, 2.0], [1.12, 1.96], [0.2, 1.72], [0.15, 2.4], [0.5, 2.6], [0.46, 2.62], [0.05, 2.5]], 24) # favvora
	# to'rt tomonda ikki qavatli ravoqlar
	for f: Array in [[Vector2(-16, 24), Vector2(0, -1), 40.0, 9, []], [Vector2(16, -16), Vector2(0, 1), 40.0, 9, []], [Vector2(16, 24), Vector2(-1, 0), 32.0, 7, []], [Vector2(-16, -16), Vector2(1, 0), 10.2, 2, []], [Vector2(5.8, -16), Vector2(1, 0), 10.2, 2, []]]:
		var o: Vector2 = f[0]
		var t: Vector2 = f[1]
		var w: float = f[2]
		var n: int = f[3]
		var b := w / n
		var o3 := Vector3(o.x, 0, o.y)
		var t3 := Vector3(t.x, 0, t.y)
		var past := []
		var tepa := []
		var ochiq := []
		for i in n:
			var s := (i + 0.5) * b
			past.append([s, b / 2 - 0.55, 4.5, 0.0, 0.8, ""])
			tepa.append([s, b / 2 - 0.75, 3.0, 0.75, 0.5, "islim" if i % 2 else "ganch"])
			ochiq.append([s, b / 2 - 0.55])
		yuz(o3, t3, w, 5.4, "koshin", past, 0.0, 0.5, "gisht")
		yuz(o3 + Vector3(0, 5.4, 0), t3, w, 4.4, "gisht", tepa, 0.0, 0.7, "koshin")
		quti("marmar", o3 + t3 * w / 2 + Vector3(0, 9.8, 0), Vector3(w + 0.4, 0.3, 0.9), atan2(-t3.z, t3.x))
		var ta := Vector2(t.y, -t.x)
		devor(o + ta * 0.4, o + ta * 0.4 + t * w, 0.8, 9.0, ochiq)
		# ravoqning orqa yuzi (dahliz tomondan)
		_och = 0.55
		_nur = 0.05
		var oq := []
		for x: Array in past: oq.append([w - x[0], x[1], x[2], 0.0, 0.0, ""])
		yuz(o3 + t3 * w + Vector3(ta.x, 0, ta.y) * 0.8, -t3, w, 5.0, "gisht", oq)
		_och = 1.0
		_nur = 0.0
	_och = 0.55
	_nur = 0.05
	# dahliz: pol, shift va xonalarning tashqi devori
	for r: Rect2 in [Rect2(-20, -20, 4, 48), Rect2(16, -20, 4, 48), Rect2(-16, 24, 32, 4), Rect2(-16, -20, 32, 4)]:
		pol("marmar", r, 0.0, Color(0.9, 0.85, 0.78), false)
		if r.position.y != -20.0 or r.size.x < 5.0: shift(r, 5.0, "yogoch")
	for r: Rect2 in [Rect2(-16, -20, 10, 4), Rect2(6, -20, 10, 4)]: shift(r, 5.0, "yogoch")
	var esh := func(l: Array, aw: float, ah: float) -> Array: return l.map(func(s): return [s, aw, ah, 0.0, 0.25, ""])
	yuz(Vector3(-20, 0, 28), Vector3(0, 0, -1), 48.0, 5.0, "gisht", esh.call([8.5, 24.5, 40.5], 1.25, 3.3), 1.45, 0.0, "koshin")
	yuz(Vector3(20, 0, -20), Vector3(0, 0, 1), 48.0, 5.0, "gisht", esh.call([7.5, 23.5, 39.5], 1.25, 3.3), 1.45, 0.0, "koshin")
	yuz(Vector3(20, 0, 28), Vector3(-1, 0, 0), 40.0, 5.0, "gisht", [[20.0, 2.2, 4.4, 0.0, 0.5, ""]], 1.45, 0.0, "koshin")
	for x: float in [-20.0, 5.8]: yuz(Vector3(x, 0, -20), Vector3(1, 0, 0), 14.2, 5.0, "gisht", [[7.1, 1.6, 4.0, 0.6, 0.35, "koshin"]], 1.45, 0.0, "yogoch")
	devor(Vector2(-20, 28.25), Vector2(20, 28.25), 0.5, 9.0, [[20.0, 2.2]])
	devor(Vector2(-20.5, -20.25), Vector2(-11, -20.25), 0.5, 9.0)
	devor(Vector2(11, -20.25), Vector2(20.5, -20.25), 0.5, 9.0)
	# qabul zali darvozasi: "juda baland va keng" (Klavixo)
	_och = 0.95
	_nur = 0.0
	yuz(Vector3(-5.8, 0, -15.6), Vector3(1, 0, 0), 11.6, 14.0, "koshin", [[5.8, 3.7, 10.6, 0.0, 4.2, ""]], 0.0, 1.4, "islim")
	tamga(Vector3(0, 11.15, -15.54), 0.75)
	for x: float in [-5.8, 5.8]: # yon yuzlari
		yuz(Vector3(x, 0, -15.6) + (Vector3(0, 0, -4.4) if x < 0 else Vector3.ZERO), Vector3(0, 0, 1) if x < 0 else Vector3(0, 0, -1), 4.4, 14.0, "gisht")
		aylanma("gisht", Vector3(x, 0, -15.7), [[0.55, 0], [0.5, 13.2]], 12)
		aylanma("koshin", Vector3(x, 13.2, -15.7), [[0.7, 0], [0.75, 0.5], [0.5, 1.0], [0.05, 1.7]], 12)
		tos.qosh(Vector2(x * 0.82, -17.8), 1.05, 2.2, 0.0, 14.0)
	quti("marmar", Vector3(0, 14.0, -17.4), Vector3(12.0, 0.35, 4.2))
	_och = 0.7
	yuz(Vector3(-5.8, 0, -20), Vector3(1, 0, 0), 11.6, 11.0, "islim", [[5.8, 1.9, 5.2, 0.0, 0.25, ""]], 1.45, 0.0, "zar")
	for x: Array in [[-13.0, -10.0], [13.0, -10.0], [-13.0, 18.0], [13.0, 18.0], [-9.0, 4.0], [9.0, 4.0]]: # hovlidagi mash'alalar
		aylanma("zar", Vector3(x[0], 0, x[1]), [[0.28, 0], [0.08, 0.15], [0.05, 1.5], [0.26, 1.7], [0.3, 1.85]], 10, Color(0.45, 0.4, 0.36))
		aylanma("nur", Vector3(x[0], 1.8, x[1]), [[0.24, 0], [0.2, 0.18], [0.02, 0.5]], 8)
		tos.qosh(Vector2(x[0], x[1]), 0.28, 0.0, 0.0, 1.9)
		var l := nur(Vector3(x[0], 2.6, x[1]), 13.0, 2.6)
		add_child(l)
		hovli_ch.append(l)
	_och = 1.0
	_gulzor([[Rect2(-15, -14.6, 7.6, 3.2), "c2182b"], [Rect2(7.4, -14.6, 7.6, 3.2), "c2182b"], [Rect2(-15, 19.4, 7.6, 3.0), "e8a0b4"], [Rect2(7.4, 19.4, 7.6, 3.0), "e8a0b4"], [Rect2(-13, -7.4, 3.4, 9.4), "e9c84a"], [Rect2(9.6, 6.2, 3.4, 9.4), "e9c84a"]])
	for x: Array in [[Rect2(-6.4, -5.4, 12.8, 0.7), 0], [Rect2(-6.4, 12.7, 12.8, 0.7), 0], [Rect2(-6.4, -4.7, 0.7, 17.4), 0], [Rect2(5.7, -4.7, 0.7, 17.4), 0], [Rect2(-15.9, -15.9, 0.6, 39.8), 0], [Rect2(15.3, -15.9, 0.6, 39.8), 0]]: pol("koshin", x[0], 0.012, OQ, false) # hovuz va hovli hoshiyasi
	for x: Rect2 in [Rect2(-1.6, -15.6, 3.2, 10.2), Rect2(-1.6, 13.4, 3.2, 10.4)]: pol("gisht", x, 0.012, Color(0.9, 0.84, 0.76), false) # darvozadan taxt zaligacha g'isht yo'lak
	_och = 0.7
	for i in 8: fonus(Vector3(-18 if i % 2 else 18, 3.9, -14 + int(i / 2.0) * 12), 1.0, 1.1)
	_yolak()

func _yolak() -> void: # uzun kirish yo'lagi, ikki yonida eshiksiz kutish xonalari; oldida baland peshtoq
	_x = "yolak"
	_och = 0.5
	_nur = 0.10
	pol("marmar", Rect2(-4, 28, 8, 18), 0.0, Color(0.9, 0.86, 0.8), false)
	var ochiq := [[4.5, 1.9, 4.0, 0.0, 0.4, ""], [13.5, 1.9, 4.0, 0.0, 0.4, ""]]
	yuz(Vector3(-4, 0, 46), Vector3(0, 0, -1), 18.0, 5.2, "gisht", ochiq, 1.45, 0.0, "koshin")
	yuz(Vector3(4, 0, 28), Vector3(0, 0, 1), 18.0, 5.2, "gisht", ochiq, 1.45, 0.0, "koshin")
	yuz(Vector3(-4, 0, 28.5), Vector3(1, 0, 0), 8.0, 8.5, "gisht", [[4.0, 2.2, 4.4, 0.0, 0.5, ""]], 1.45, 0.0, "koshin")
	yuz(Vector3(4, 0, 46), Vector3(-1, 0, 0), 8.0, 8.5, "gisht", [[4.0, 2.4, 5.2, 0.0, 1.0, ""]], 1.45, 0.0, "koshin")
	var e := egri(4.0, 8.4, 5.2) # nayzali gumbaz
	e = [Vector2(-4, 5.2)] + e + [Vector2(4, 5.2)]
	for i in e.size() - 1: tort("gisht", Vector3(e[i + 1].x, e[i + 1].y, 46), Vector3(e[i].x, e[i].y, 46), Vector3(e[i].x, e[i].y, 28), Vector3(e[i + 1].x, e[i + 1].y, 28))
	for sx: float in [-1.0, 1.0]:
		for z: float in [32.5, 41.5]: # kutish xonasi: poli moviy koshin
			var r := Rect2(-8.4 if sx < 0 else 4.4, z - 2.6, 4, 5.2)
			pol("koshin", r)
			shift(r, 4.8, "ganch")
			yuz(Vector3(r.position.x, 0, r.position.y), Vector3(1, 0, 0), 4.0, 4.8, "koshin")
			yuz(Vector3(r.end.x, 0, r.end.y), Vector3(-1, 0, 0), 4.0, 4.8, "koshin")
			if sx < 0: yuz(Vector3(r.position.x, 0, r.end.y), Vector3(0, 0, -1), 5.2, 4.8, "ganch", [[2.6, 1.3, 3.4, 1.2, 0.3, "islim"]], 1.2, 0.5, "yogoch")
			else: yuz(Vector3(r.end.x, 0, r.position.y), Vector3(0, 0, 1), 5.2, 4.8, "ganch", [[2.6, 1.3, 3.4, 1.2, 0.3, "islim"]], 1.2, 0.5, "yogoch")
			quti("yogoch", Vector3(8.0 * sx, 0, z), Vector3(0.7, 0.45, 3.6))
			quti("oddiy", Vector3(8.0 * sx, 0.45, z), Vector3(0.66, 0.1, 3.5), 0.0, Color(0.45, 0.06, 0.05))
			fonus(Vector3(6.2 * sx, 3.5, z), 0.9, 1.3)
			devor(Vector2(8.6 * sx, z - 2.6), Vector2(8.6 * sx, z + 2.6), 0.6, 8.0)
			for q: float in [-2.8, 2.8]: devor(Vector2(4.2 * sx, z + q), Vector2(8.6 * sx, z + q), 0.4, 8.0)
		devor(Vector2(4.2 * sx, 28), Vector2(4.2 * sx, 46), 0.4, 8.0, [[4.5, 1.9], [13.5, 1.9]])
	for z: float in [30.0, 37.0, 44.0]: fonus(Vector3(0, 5.4, z), 1.3, 2.9)
	devor(Vector2(-14, 46.5), Vector2(14, 46.5), 1.0, 18.0, [[14.0, 2.4]])
	# peshtoq
	_och = 1.0
	_nur = 0.0
	yuz(Vector3(-9, 0, 51.5), Vector3(1, 0, 0), 18.0, 19.0, "koshin", [[9.0, 5.2, 14.0, 0.0, 4.5, ""]], 2.2, 2.0, "islim")
	yuz(Vector3(-5.4, 0, 47), Vector3(1, 0, 0), 10.8, 14.5, "koshin", [[5.4, 2.4, 5.2, 0.0, 1.0, ""]], 2.2, 0.0, "zar")
	tamga(Vector3(0, 8.2, 47.06), 1.1)
	quti("marmar", Vector3(0, 19.0, 49.5), Vector3(18.6, 0.5, 5.0))
	pol("marmar", Rect2(-14, 46, 28, 8), 0.0, Color(0.74, 0.72, 0.68), false)
	for sx: float in [-1.0, 1.0]:
		tos.qosh(Vector2(7.1 * sx, 49.2), 1.9, 2.4, 0.0, 19.0)
		aylanma("gisht", Vector3(11.4 * sx, 0, 49), [[3.0, 0], [2.95, 1.0], [2.6, 21.0]], 28)
		aylanma("koshin", Vector3(11.4 * sx, 0, 49), [[3.06, 0], [3.03, 2.2]], 28)
		aylanma("islim", Vector3(11.4 * sx, 21.0, 49), [[2.6, 0], [2.95, 0.7], [2.95, 1.9], [2.7, 2.1]], 28)
		aylanma("koshin", Vector3(11.4 * sx, 23.1, 49), [[2.55, 0], [2.75, 0.9], [2.2, 2.4], [1.0, 3.7], [0.05, 4.5]], 28)
		tos.qosh(Vector2(11.4 * sx, 49), 3.0, 0.0, 0.0, 25.0)
		yuz(Vector3(14, 0, 48) if sx > 0 else Vector3(-34, 0, 48), Vector3(1, 0, 0), 20.0, 9.0, "gisht", [[3.3, 1.3, 6.0, 0.8, 0.5, "koshin"], [10.0, 1.3, 6.0, 0.8, 0.5, "islim"], [16.7, 1.3, 6.0, 0.8, 0.5, "koshin"]], 1.2, 1.0, "koshin")
		devor(Vector2(14 * sx, 47.5), Vector2(34 * sx, 47.5), 1.0, 10.0)
	

# ---------- Xonalar jihozi ----------
func _stol(c: Vector2, o: Vector3, bur := 0.0) -> void:
	quti("yogoch", Vector3(c.x, o.y - 0.09, c.y), Vector3(o.x, 0.09, o.z), bur)
	for x: float in [-1.0, 1.0]: for z: float in [-1.0, 1.0]:
		var q := Vector2(x * (o.x / 2 - 0.12), z * (o.z / 2 - 0.12)).rotated(-bur)
		quti("yogoch", Vector3(c.x + q.x, 0, c.y + q.y), Vector3(0.12, o.y - 0.09, 0.12), bur)
	tos.qosh(c, o.x / 2, o.z / 2, bur, o.y)

func _korpacha(c: Vector2, w: float, l: float, r: Color) -> void: # ko'rpacha va yostiqlar
	quti("oddiy", Vector3(c.x, 0, c.y), Vector3(w, 0.16, l), 0.0, r)
	quti("oddiy", Vector3(c.x, 0.16, c.y), Vector3(w * 0.94, 0.03, l * 0.96), 0.0, r.lightened(0.18))
	var uz := l > w
	for k in maxi(1, int(maxf(w, l) / 1.2)):
		var s := (k + 0.5) / maxi(1, int(maxf(w, l) / 1.2)) - 0.5
		aylanma("oddiy", Vector3(c.x + (0.0 if uz else s * w), 0.19, c.y + (s * l if uz else 0.0)), [[0.05, 0], [0.24, 0.06], [0.26, 0.14], [0.2, 0.22], [0.02, 0.26]], 10, Color(0.62, 0.42, 0.13))

func _kosa(p: Vector3, r: float, ich_r: Color) -> void:
	aylanma("oddiy", p, [[r * 0.45, 0], [r * 0.5, 0.02], [r, r * 0.55], [r * 0.93, r * 0.56]], 12, Color(0.75, 0.82, 0.86))
	aylanma("oddiy", p + Vector3(0, r * 0.45, 0), [[r * 0.92, 0], [r * 0.55, r * 0.35], [0.01, r * 0.5]], 10, ich_r)

func _jihoz() -> void:
	_och = 0.42
	_nur = 0.16
	var g := RandomNumberGenerator.new()
	g.seed = 11
	# --- taxt zali ---
	_x = "zal"
	gilam(Vector2(0, -29.5), 8.0, 13.0, 0.02)
	gilam(Vector2(-7.7, -33), 3.6, 9.0, 0.02)
	gilam(Vector2(7.7, -33), 3.6, 9.0, 0.02)
	for x: float in [-1.0, 1.0]: for z: float in [-25.0, -33.8, -39.5]: ustun(Vector2(5.4 * x, z), 11.0, 0.42)
	for i in 4:
		quti("marmar", Vector3(0, i * 0.22, -43.2 - i * 0.35), Vector3(8.4 - i * 1.0, 0.22, 5.4 - i * 0.7))
	gilam(Vector2(0, -42.0), 2.6, 3.0, 0.9)
	tos.qosh(Vector2(0, -44.9), 1.3, 0.9, 0.0, 4.0)
	yuz(Vector3(-3.4, 0, -45.7), Vector3(1, 0, 0), 6.8, 9.2, "islim", [[3.4, 2.3, 7.6, 0.88, 0.25, "koshin"]], 0.0, 0.8, "zar")
	tamga(Vector3(0, 5.3, -45.88), 0.62)
	quti("zar", Vector3(0, 0.88, -44.9), Vector3(2.3, 0.45, 1.2)) # taxt
	quti("oddiy", Vector3(0, 1.33, -44.85), Vector3(2.0, 0.14, 1.05), 0.0, Color(0.42, 0.03, 0.05))
	quti("yogoch", Vector3(0, 1.33, -45.5), Vector3(2.3, 1.9, 0.12))
	quti("zar", Vector3(0, 3.2, -45.5), Vector3(2.45, 0.12, 0.16))
	for x: float in [-1.0, 1.0]:
		quti("zar", Vector3(1.1 * x, 1.33, -44.95), Vector3(0.14, 0.5, 1.1))
		aylanma("zar", Vector3(1.16 * x, 0.88, -45.45), [[0.1, 0], [0.08, 2.4], [0.14, 2.5], [0.17, 2.68], [0.02, 2.95]], 12)
		aylanma("oddiy", Vector3(0.6 * x, 1.47, -45.1), [[0.05, 0], [0.26, 0.08], [0.28, 0.2], [0.05, 0.36]], 12, Color(0.05, 0.12, 0.35))
		aylanma("zar", Vector3(3.6 * x, 0.0, -41.6), [[0.3, 0], [0.1, 0.12], [0.06, 1.3], [0.24, 1.45]], 12)
		aylanma("nur", Vector3(3.6 * x, 1.45, -41.6), [[0.18, 0], [0.14, 0.15], [0.02, 0.42]], 8)
	_stol(Vector2(0, -29.5), Vector3(5.4, 0.92, 2.5)) # xarita stoli
	for i in 14:
		var a := g.randf() * TAU
		aylanma("zar", Vector3(cos(a) * g.randf() * 1.7, 0.94, -29.5 + sin(a) * g.randf() * 0.8), [[0.05, 0], [0.03, 0.06], [0.04, 0.1], [0.005, 0.15]], 8)
	for z: float in [-27.5, -36.5]: # qandillar
		for q: Array in [[1.5, 6.6], [0.95, 7.1], [0.45, 7.6]]:
			aylanma("zar", Vector3(0, q[1], z), [[q[0] - 0.05, 0], [q[0] + 0.05, 0.03], [q[0] + 0.05, 0.08], [q[0] - 0.05, 0.1]], 28)
			for i in int(q[0] * 9.0):
				var a: float = i * TAU / int(q[0] * 9.0)
				aylanma("nur", Vector3(cos(a) * q[0], q[1] + 0.1, sin(a) * q[0] + z), [[0.05, 0], [0.045, 0.13], [0.005, 0.24]], 6)
		aylanma("zar", Vector3(0, 6.6, z), [[0.05, 0], [0.04, 4.1]], 8)
	# --- devonxona: vazirlar ---
	_x = "devon"
	gilam(Vector2(-26.3, -12.5), 6.6, 10.0, 0.02)
	for z: float in [-17.0, -12.5, -8.0]:
		_korpacha(Vector2(-31.2, z), 1.3, 2.6, Color(0.38, 0.05, 0.05))
		_stol(Vector2(-29.5, z), Vector3(0.75, 0.42, 1.5))
		for k in 4: quti("oddiy", Vector3(-29.5 + g.randf_range(-0.2, 0.2), 0.42, z - 0.5 + k * 0.33), Vector3(0.28, 0.02 + 0.03 * (k % 3), 0.2), g.randf(), Color(0.82, 0.75, 0.58))
	_javon(Vector2(-26.3, -19.75), 5.0, 0.0, g)
	for z: float in [-15.5, -9.5]: fonus(Vector3(-26.3, 4.0, z), 1.4, 1.7)
	# --- xazina ---
	_x = "xazina"
	gilam(Vector2(-26.3, 3.5), 5.4, 8.0, 0.02)
	for i in 9: # sandiqlar va oltin uyumlari
		var c := Vector2(-31.0 if i < 5 else -29.0 + (i - 5) * 2.2, -2.6 + i * 2.9 if i < 5 else 10.2)
		var bu := PI / 2 if i < 5 else 0.0
		quti("yogoch", Vector3(c.x, 0, c.y), Vector3(1.3, 0.62, 0.8), bu)
		for k: float in [-0.45, 0.0, 0.45]: quti("zar", Vector3(c.x, 0, c.y) + (Vector3(0, 0, k) if i < 5 else Vector3(k, 0, 0)), Vector3(0.07, 0.64, 0.83), bu, Color(0.6, 0.55, 0.5))
		aylanma("zar", Vector3(c.x, 0.6, c.y), [[0.38, 0], [0.3, 0.12], [0.15, 0.24], [0.01, 0.3]], 12)
		tos.qosh(c, 0.7, 0.45, bu, 0.8)
	for i in 5:
		var c := Vector2(-29.3 + g.randf_range(-0.5, 0.5), -1.5 + i * 2.4)
		var b := g.randf_range(0.4, 0.85)
		aylanma("zar", Vector3(c.x, 0, c.y), [[b, 0], [b * 0.8, b * 0.22], [b * 0.4, b * 0.52], [0.01, b * 0.66]], 14)
		for k in 16: aylanma("zar", Vector3(c.x + g.randfn() * b * 0.7, 0.0, c.y + g.randfn() * b * 0.7), [[0.045, 0], [0.045, 0.012], [0.01, 0.014]], 8)
	for i in 4: _kuza(Vector3(-24.6 + i * 0.9, 0, -3.2), 0.5 + 0.12 * (i % 3), Color(0.12, 0.28, 0.5) if i % 2 else Color(0.8, 0.8, 0.76))
	_stol(Vector2(-23.2, 7.6), Vector3(1.6, 0.8, 0.8))
	quti("oddiy", Vector3(-23.2, 0.8, 7.6), Vector3(0.5, 0.05, 0.36), 0.2, Color(0.8, 0.72, 0.55))
	aylanma("zar", Vector3(-22.7, 0.8, 7.7), [[0.1, 0], [0.02, 0.03], [0.02, 0.4], [0.05, 0.42]], 8)
	for z: float in [0.5, 6.5]: fonus(Vector3(-26.3, 4.0, z), 1.4, 1.7)
	# --- qurolxona ---
	_x = "qurol"
	for z: float in [14.2, 17.0, 22.0, 24.8]: # qurol tokchalari
		quti("yogoch", Vector3(-31.6, 0, z), Vector3(0.35, 0.3, 2.4))
		quti("yogoch", Vector3(-31.75, 1.5, z), Vector3(0.12, 0.12, 2.4))
		for k in 6: # nayzalar
			var q := z - 1.0 + k * 0.4
			aylanma("yogoch", Vector3(-31.55, 0.3, q), [[0.022, 0], [0.018, 2.3]], 6)
			aylanma("oddiy", Vector3(-31.55, 2.6, q), [[0.018, 0], [0.05, 0.08], [0.002, 0.36]], 5, Color(0.62, 0.64, 0.68))
		tos.qosh(Vector2(-31.6, z), 0.3, 1.2, 0.0, 2.0)
	for i in 7: # devordagi qalqonlar
		var x := -31.0 + i * 1.55
		_disk(Vector3(x, 2.4, 26.62), 0.42, [Color(0.35, 0.06, 0.05), Color(0.05, 0.12, 0.34), Color(0.10, 0.24, 0.14)][i % 3])
		quti("oddiy", Vector3(x + 0.75, 1.75, 26.9), Vector3(0.05, 1.1, 0.02), 0.0, Color(0.66, 0.68, 0.72)) # qilich
		quti("zar", Vector3(x + 0.75, 2.85, 26.9), Vector3(0.24, 0.05, 0.05))
	for z: float in [15.5, 19.5, 23.5]: # sovutlar
		aylanma("yogoch", Vector3(-28.4, 0, z), [[0.3, 0], [0.05, 0.08], [0.04, 0.95]], 10)
		aylanma("oddiy", Vector3(-28.4, 0.85, z), [[0.3, 0], [0.24, 0.25], [0.29, 0.55], [0.22, 0.68], [0.07, 0.74]], 14, Color(0.42, 0.44, 0.47))
		aylanma("oddiy", Vector3(-28.4, 1.66, z), [[0.15, 0], [0.155, 0.1], [0.1, 0.2], [0.02, 0.3], [0.01, 0.42]], 12, Color(0.5, 0.52, 0.56))
		tos.qosh(Vector2(-28.4, z), 0.32, 0.0, 0.0, 1.8)
	_stol(Vector2(-23.4, 14.4), Vector3(2.4, 0.8, 0.9))
	for k in 4: quti("oddiy", Vector3(-24.2 + k * 0.5, 0.8, 14.4), Vector3(0.06, 0.02, 0.75), 0.25 * k, Color(0.66, 0.68, 0.72))
	aylanma("oddiy", Vector3(-23.2, 0, 24.6), [[0.42, 0], [0.4, 0.5], [0.55, 0.62], [0.5, 0.66]], 14, Color(0.2, 0.17, 0.15)) # o'choq
	aylanma("nur", Vector3(-23.2, 0.6, 24.6), [[0.44, 0], [0.3, 0.05], [0.01, 0.1]], 12)
	quti("oddiy", Vector3(-24.6, 0, 24.2), Vector3(0.5, 0.55, 0.5), 0.0, Color(0.28, 0.17, 0.1))
	quti("oddiy", Vector3(-24.6, 0.55, 24.2), Vector3(0.6, 0.22, 0.26), 0.3, Color(0.25, 0.26, 0.28))
	tos.qosh(Vector2(-23.8, 24.4), 1.1, 0.6, 0.0, 0.9)
	for z: float in [16.5, 22.5]: fonus(Vector3(-26.3, 4.0, z), 1.4, 1.7)
	# --- sarkardalar xonasi ---
	_x = "lashkar"
	gilam(Vector2(26.3, -12.5), 6.6, 10.0, 0.02)
	_stol(Vector2(26.6, -12.5), Vector3(2.0, 0.85, 4.2)) # jang rejasi: qum va tamg'alar
	quti("oddiy", Vector3(26.6, 0.85, -12.5), Vector3(1.8, 0.05, 4.0), 0.0, Color(0.55, 0.44, 0.27))
	for i in 5: aylanma("oddiy", Vector3(26.6 + g.randf_range(-0.7, 0.7), 0.89, -12.5 + g.randf_range(-1.7, 1.7)), [[0.3, 0], [0.16, 0.1], [0.01, 0.17]], 9, Color(0.42, 0.40, 0.24))
	for i in 22: quti("oddiy", Vector3(26.2 + (i % 2) * 0.8 + g.randf_range(-0.1, 0.1), 0.9, -14.2 + i * 0.155), Vector3(0.07, 0.09, 0.07), 0.0, Color(0.1, 0.2, 0.6) if i % 2 else Color(0.6, 0.1, 0.08))
	for z: float in [-17.6, -7.4]: _korpacha(Vector2(31.2, z), 1.3, 3.6, Color(0.05, 0.12, 0.3))
	for i in 5: _disk(Vector3(22.2 + i * 2.0, 2.6, -19.62), 0.42, Color(0.05, 0.12, 0.34) if i % 2 else Color(0.35, 0.06, 0.05), 1.0)
	for z: float in [-15.5, -9.5]: fonus(Vector3(26.3, 4.0, z), 1.4, 1.7)
	# --- elchilar xonasi ---
	_x = "elchi"
	gilam(Vector2(26.3, 3.5), 6.6, 10.0, 0.02)
	for z: float in [-1.6, 3.5, 8.6]:
		_korpacha(Vector2(31.2, z), 1.3, 3.4, Color(0.06, 0.24, 0.22))
		_stol(Vector2(29.6, z), Vector3(0.8, 0.4, 1.3))
		_kosa(Vector3(29.6, 0.4, z - 0.3), 0.17, Color(0.62, 0.35, 0.05))
		_kuza(Vector3(29.6, 0.4, z + 0.3), 0.26, Color(0.1, 0.4, 0.45))
	for i in 3: _kuza(Vector3(22.0 + i * 1.0, 0, 10.2), 0.8 + 0.15 * i, Color(0.8, 0.82, 0.85) if i != 1 else Color(0.08, 0.2, 0.5)) # chinni sovg'alar
	for z: float in [0.5, 6.5]: fonus(Vector3(26.3, 4.0, z), 1.4, 1.7)
	# --- kutubxona ---
	_x = "kitob"
	gilam(Vector2(26.0, 19.5), 5.6, 9.0, 0.02)
	for z: float in [14.4, 19.5, 24.6]: _javon(Vector2(31.75, z), 3.6, -PI / 2, g)
	_javon(Vector2(26.0, 12.25), 5.0, 0.0, g)
	_stol(Vector2(26.0, 19.5), Vector3(1.4, 0.8, 3.0))
	for k in 5: quti("oddiy", Vector3(26.0 + g.randf_range(-0.4, 0.4), 0.8, 18.4 + k * 0.5), Vector3(0.34, 0.05, 0.26), g.randf() * 3.0, [Color(0.4, 0.12, 0.08), Color(0.82, 0.76, 0.6), Color(0.1, 0.2, 0.3)][k % 3])
	aylanma("zar", Vector3(24.0, 0, 24.8), [[0.35, 0], [0.06, 0.12], [0.05, 1.0]], 12) # yulduzlar globusi
	aylanma("oddiy", Vector3(24.0, 1.0, 24.8), [[0.02, 0], [0.3, 0.12], [0.42, 0.42], [0.3, 0.72], [0.02, 0.84]], 18, Color(0.06, 0.12, 0.32))
	aylanma("zar", Vector3(24.0, 1.39, 24.8), [[0.44, 0], [0.47, 0.03], [0.44, 0.06]], 18)
	tos.qosh(Vector2(24.0, 24.8), 0.45, 0.0, 0.0, 1.9)
	for z: float in [16.5, 22.5]: fonus(Vector3(26.3, 4.0, z), 1.4, 1.7)
	# --- xobgoh ---
	_x = "xobgoh"
	gilam(Vector2(-18.5, -31), 8.0, 8.0, 0.02)
	quti("yogoch", Vector3(-24.2, 0, -31), Vector3(2.8, 0.5, 3.6))
	quti("oddiy", Vector3(-24.1, 0.5, -31), Vector3(2.6, 0.24, 3.4), 0.0, Color(0.72, 0.66, 0.55))
	quti("oddiy", Vector3(-23.6, 0.74, -31), Vector3(1.7, 0.07, 3.45), 0.0, Color(0.05, 0.11, 0.33))
	quti("zar", Vector3(-22.85, 0.76, -31), Vector3(0.12, 0.06, 3.46))
	for z: float in [-31.8, -30.2]: quti("oddiy", Vector3(-25.0, 0.74, z), Vector3(0.6, 0.18, 1.2), 0.0, Color(0.62, 0.42, 0.13))
	for x: float in [-25.45, -22.75]: for z: float in [-32.7, -29.3]: aylanma("yogoch", Vector3(x, 0, z), [[0.09, 0], [0.06, 1.2], [0.09, 1.5], [0.05, 2.9]], 10)
	quti("oddiy", Vector3(-24.1, 2.9, -31), Vector3(3.0, 0.1, 3.7), 0.0, Color(0.30, 0.03, 0.05))
	for f: Array in [[-32.8, 0.0], [-29.2, 0.0]]: quti("oddiy", Vector3(-24.1, 2.45, f[0]), Vector3(3.0, 0.45, 0.04), 0.0, Color(0.36, 0.04, 0.06))
	tos.qosh(Vector2(-24.1, -31), 1.45, 1.85, 0.0, 2.9)
	_stol(Vector2(-18.5, -35.8), Vector3(2.0, 0.78, 0.8)) # shatranj va kitob
	for i in 64: quti("oddiy", Vector3(-19.0 + (i % 8) * 0.075, 0.78, -36.05 + int(i / 8.0) * 0.075), Vector3(0.074, 0.02, 0.074), 0.0, Color(0.8, 0.7, 0.5) if (i + int(i / 8.0)) % 2 else Color(0.14, 0.07, 0.04))
	for i in 16: aylanma("oddiy", Vector3(-19.0 + (i % 8) * 0.075, 0.8, -36.05 + (0.0 if i < 8 else 0.525)), [[0.025, 0], [0.012, 0.03], [0.02, 0.07], [0.002, 0.1]], 6, Color(0.85, 0.8, 0.66) if i < 8 else Color(0.2, 0.05, 0.04))
	for x: float in [-22.0, -15.5]: fonus(Vector3(x, 4.0, -31), 1.4, 1.7)
	# --- ziyofatxona ---
	_x = "ziyofat"
	gilam(Vector2(17.0, -29.6), 7.4, 11.0, 0.02)
	gilam(Vector2(26.5, -29.6), 7.4, 11.0, 0.02)
	quti("yogoch", Vector3(22, 0, -29.4), Vector3(13.0, 0.36, 1.7)) # uzun dasturxon
	quti("oddiy", Vector3(22, 0.36, -29.4), Vector3(12.8, 0.03, 1.5), 0.0, Color(0.78, 0.72, 0.6))
	tos.qosh(Vector2(22, -29.4), 6.5, 0.85, 0.0, 0.5)
	for i in 26:
		var p := Vector3(16.0 + (i % 13) * 1.0, 0.39, -29.75 + int(i / 13.0) * 0.7)
		if i % 4 == 3: _kuza(p, 0.3, Color(0.1, 0.35, 0.45))
		else: _kosa(p, g.randf_range(0.15, 0.24), [Color(0.62, 0.32, 0.06), Color(0.5, 0.07, 0.05), Color(0.35, 0.42, 0.1)][i % 3])
	for z: float in [-31.4, -27.4]: _korpacha(Vector2(22, z), 12.4, 1.1, Color(0.38, 0.05, 0.05))
	for x: float in [16.0, 22.0, 28.0]: fonus(Vector3(x, 4.3, -30), 1.6, 1.9)
	quti("yogoch", Vector3(29.6, 0, -34.6), Vector3(3.6, 0.35, 3.0)) # sozandalar supasi
	gilam(Vector2(29.6, -34.6), 3.3, 2.7, 0.37)

func _disk(c: Vector3, r: float, rang: Color, yo := -1.0) -> void: # devordagi qalqon; yo: yuzi qaysi z tomonga
	var pr := [[r, 0.0], [r * 0.96, 0.05], [r * 0.6, 0.12], [r * 0.2, 0.15], [r * 0.18, 0.2], [0.01, 0.24]]
	for j in pr.size() - 1:
		for i in 16:
			var a := TAU * i / 16.0
			var b := TAU * (i + 1) / 16.0
			var P := func(q: Array, x: float) -> Vector3: return c + Vector3(cos(x) * q[0] * yo, sin(x) * q[0], q[1] * yo)
			tort("oddiy" if j in [1, 2] else "zar", P.call(pr[j], a), P.call(pr[j], b), P.call(pr[j + 1], b), P.call(pr[j + 1], a), rang if j in [1, 2] else Color(0.8, 0.8, 0.8))

func _kuza(p: Vector3, h: float, rang: Color) -> void:
	aylanma("oddiy", p, [[h * 0.2, 0], [h * 0.34, h * 0.25], [h * 0.36, h * 0.42], [h * 0.24, h * 0.62], [h * 0.1, h * 0.74], [h * 0.1, h * 0.88], [h * 0.17, h], [h * 0.12, h]], 14, rang)
	if h > 0.45: tos.qosh(Vector2(p.x, p.z), h * 0.36, 0.0, 0.0, h)

func _javon(c: Vector2, w: float, bur: float, g: RandomNumberGenerator) -> void: # kitob javoni
	var t := Vector3(cos(bur), 0, -sin(bur))
	var n := Vector3(sin(bur), 0, cos(bur))
	var o := Vector3(c.x, 0, c.y)
	for k in 5: quti("yogoch", o + Vector3(0, 0.1 + k * 0.55, 0) + n * 0.1, Vector3(w, 0.05, 0.4), bur)
	for s: float in [-0.5, 0.0, 0.5]: quti("yogoch", o + t * w * s + n * 0.1, Vector3(0.08, 2.5, 0.42), bur)
	for k in 4:
		var s := -w / 2 + 0.1
		while s < w / 2 - 0.12:
			var e := g.randf_range(0.05, 0.1)
			if g.randf() < 0.9 and absf(s) > 0.1: quti("oddiy", o + t * (s + e / 2) + n * 0.12 + Vector3(0, 0.15 + k * 0.55, 0), Vector3(e * 0.92, g.randf_range(0.3, 0.44), 0.26), bur, [Color(0.36, 0.09, 0.06), Color(0.08, 0.16, 0.3), Color(0.3, 0.2, 0.09), Color(0.1, 0.22, 0.16), Color(0.6, 0.5, 0.34)].pick_random())
			s += e
	tos.qosh(c + Vector2(n.x, n.z) * 0.1, w / 2, 0.3, bur, 2.6)

# ---------- Bog' ----------
func _bog() -> void:
	_x = "bog"
	_och = 1.0
	_nur = 0.0
	var r: Rect2 = OCHIQ.bog[1]
	for x: Array in [[Rect2(27.5, -73, 3, 36), ""], [Rect2(12, -56.5, 34, 3), ""]]: pol("gisht", x[0], 0.012, Color(0.9, 0.86, 0.8), false)
	for f: Array in [[Vector3(12, 0, -73), Vector3(1, 0, 0), 34.0], [Vector3(46, 0, -73), Vector3(0, 0, 1), 36.0]]:
		yuz(f[0], f[1], f[2], 4.2, "gisht", range(int(f[2] / 5.0)).map(func(i): return [(i + 0.5) * f[2] / int(f[2] / 5.0), 1.5, 3.2, 0.5, 0.35, "ganch"]), 0.0, 0.5, "koshin")
	yuz(Vector3(12, 0, -37.5), Vector3(0, 0, -1), 35.5, 11.0, "gisht", [[4.0, 1.6, 7.0, 2.0, 0.4, "koshin"]], 1.4, 1.0, "koshin")
	yuz(Vector3(46, 0, -37.5), Vector3(-1, 0, 0), 34.0, 8.0, "gisht", [[8.0, 1.5, 5.0, 1.4, 0.4, "islim"], [16.0, 1.5, 5.0, 1.4, 0.4, "koshin"], [24.0, 1.25, 3.3, 0.0, 0.25, ""], [30.5, 1.5, 5.0, 1.4, 0.4, "koshin"]], 1.4, 0.9, "koshin")
	devor(Vector2(12, -73.25), Vector2(46, -73.25), 0.5, 5.0)
	devor(Vector2(46.25, -73), Vector2(46.25, -37), 0.5, 5.0)
	devor(Vector2(11.75, -73), Vector2(11.75, -37), 0.5, 11.0)
	devor(Vector2(32, -37.25), Vector2(46, -37.25), 0.5, 8.0)
	for h: Rect2 in [Rect2(16, -52, 8, 5), Rect2(34, -65, 8, 5)]: # hovuzchalar
		var c := h.get_center()
		for q: Array in [[0.0, h.size.y / 2, h.size.x + 0.5, 0.35], [0.0, -h.size.y / 2, h.size.x + 0.5, 0.35], [h.size.x / 2, 0.0, 0.35, h.size.y], [-h.size.x / 2, 0.0, 0.35, h.size.y]]: quti("marmar", Vector3(c.x + q[0], 0, c.y + q[1]), Vector3(q[2], 0.3, q[3]))
		tos.qosh(c, h.size.x / 2 + 0.2, h.size.y / 2 + 0.2, 0.0, 0.4)
		_suv(h, 0.17)
	quti("yogoch", Vector3(38, 0, -48), Vector3(4.6, 0.45, 4.6)) # shiypon
	gilam(Vector2(38, -48), 4.2, 4.2, 0.47)
	for x: float in [-1.0, 1.0]: for z: float in [-1.0, 1.0]: aylanma("yogoch", Vector3(38 + 2.1 * x, 0.45, -48 + 2.1 * z), [[0.13, 0], [0.09, 0.3], [0.07, 2.2], [0.2, 2.6]], 10)
	quti("yogoch", Vector3(38, 3.05, -48), Vector3(5.4, 0.16, 5.4))
	aylanma("koshin", Vector3(38, 3.2, -48), [[2.7, 0], [2.4, 0.5], [1.3, 1.2], [0.05, 1.7]], 8)
	_korpacha(Vector2(38, -49.7), 3.6, 0.8, Color(0.38, 0.05, 0.05))
	tos.qosh(Vector2(38, -48), 2.35, 2.35, 0.0, 0.6)
	pol("marmar", Rect2(12, -43.6, 9.4, 6.1), 0.013, Color(0.72, 0.62, 0.50), false)
	for q: Array in [[14.5, -39.7, 0.62], [12.9, -40.6, 0.45]]: # saroy oshxonasi: o'choq ustida qozon
		aylanma("oddiy", Vector3(q[0], 0, q[1]), [[q[2] * 1.15, 0], [q[2] * 1.1, 0.5], [q[2] * 0.8, 0.52]], 18, Color(0.42, 0.30, 0.21))
		quti("oddiy", Vector3(q[0], 0.04, q[1] - q[2] * 1.1), Vector3(q[2] * 0.7, 0.34, 0.12), 0.0, Color(0.03, 0.02, 0.018)) # o'choq og'zi
		for k in 5: aylanma("nur", Vector3(q[0] + (k - 2) * q[2] * 0.12, 0.05, q[1] - q[2] * 1.17), [[0.035, 0], [0.045, 0.05], [0.004, 0.13 + 0.05 * (k % 3)]], 5) # olov tillari
		aylanma("oddiy", Vector3(q[0], 0.42, q[1]), [[q[2] * 0.5, 0], [q[2] * 0.95, 0.18], [q[2], 0.42], [q[2] * 1.07, 0.44], [q[2] * 0.96, 0.45], [q[2] * 0.94, 0.36]], 22, Color(0.07, 0.065, 0.06))
		aylanma("oddiy", Vector3(q[0], 0.76, q[1]), [[q[2] * 0.95, 0], [0.01, 0.03]], 18, Color(0.46, 0.26, 0.10))
		tos.qosh(Vector2(q[0], q[1]), q[2] * 1.1, 0.0, 0.0, 0.9)
	_stol(Vector2(17.4, -38.8), Vector3(2.6, 0.8, 0.8))
	for i in 5: _kosa(Vector3(16.4 + i * 0.46, 0.8, -38.8 + 0.14 * (i % 2)), 0.15, [Color(0.62, 0.35, 0.05), Color(0.35, 0.42, 0.1), Color(0.5, 0.07, 0.05)][i % 3])
	for i in 3: _kuza(Vector3(19.2 + i * 0.7, 0, -38.3), 0.62 + 0.1 * (i % 2), Color(0.45, 0.24, 0.13))
	for i in 9: quti("yogoch", Vector3(12.6 + (i % 3) * 0.16, 0.12 * int(i / 3.0), -42.4), Vector3(0.12, 0.11, 1.1), 0.05 * (i % 4 - 1.5)) # o'tin
	tos.qosh(Vector2(12.8, -42.4), 0.3, 0.6, 0.0, 0.4)
	# mevali daraxtlar qator-qator
	var g := RandomNumberGenerator.new()
	g.seed = 4
	var dm: Material = mat.get("daraxt", Yer.daraxt_mat())
	mat["daraxt"] = dm
	var ts: Array = [[] as Array[Transform3D], [] as Array[Transform3D]]
	for i in 5: for j in 6:
		var p := Vector2(14.8 + i * 6.8 + g.randf_range(-0.6, 0.6), -70 + j * 5.9 + g.randf_range(-0.6, 0.6))
		if absf(p.x - 29) < 2.4 or absf(p.y + 55) < 2.4 or p.distance_to(Vector2(38, -48)) < 4.4 or p.y > -44.0 or Rect2(14.6, -53.4, 10.8, 7.8).has_point(p) or Rect2(32.6, -66.4, 10.8, 7.8).has_point(p): continue
		var b := g.randf_range(4.4, 6.0)
		ts[(i + j) % 2].append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(b, b, b)), Vector3(p.x, -0.05, p.y)))
		tos.qosh(p, 0.3, 0.0, 0.0, 9.0)
	for k in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Yer.mesh_ol([preload("res://model/daraxt0.glb"), preload("res://model/daraxt1.glb")][k])
		mm.instance_count = ts[k].size()
		for i in ts[k].size(): mm.set_instance_transform(i, ts[k][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = dm
		ich.bog.add_child(mi)
	var em := _maysa_mat()
	_yer_qoy(r, em, -0.01, ich.bog)
	_maysa(r, 5200, func(p): return absf(p.x - 29) < 1.7 or absf(p.y + 55) < 1.7 or p.x < 21.6 and p.y > -43.8 or tos.itar(p, 0.15) != p, g)
	var tm: StandardMaterial3D = em.duplicate() # peshtoq oldi: shag'al maydon va uzoq dala
	tm.albedo_texture = Siqiq.rasm("yer_shagal.jpg")
	tm.normal_texture = Siqiq.rasm("yer_shagal_n.jpg")
	tm.albedo_color = Color(0.66, 0.6, 0.52)
	_yer_qoy(Rect2(-300, 48, 600, 300), tm, -0.02, ich.yolak)

func _maysa_mat() -> StandardMaterial3D:
	var em := StandardMaterial3D.new()
	em.albedo_texture = Siqiq.rasm("yer_maysa.jpg")
	em.normal_enabled = true
	em.normal_texture = Siqiq.rasm("yer_maysa_n.jpg")
	em.uv1_triplanar = true
	em.uv1_world_triplanar = true
	em.uv1_scale = Vector3.ONE * 0.35
	em.albedo_color = Color(0.4, 0.52, 0.27)
	em.roughness = 0.95
	return em

func _sochma(mesh: Mesh, tl: Array[Transform3D], rl: Array = []) -> void: # mayda o'simliklar: bittada chiziladi
	var tp := MultiMesh.new()
	tp.transform_format = MultiMesh.TRANSFORM_3D
	tp.use_colors = rl.size() > 0
	tp.mesh = mesh
	tp.instance_count = tl.size()
	for i in tl.size():
		tp.set_instance_transform(i, tl[i])
		if rl: tp.set_instance_color(i, rl[i])
	if not mat.has("osimlik"):
		var tpm := StandardMaterial3D.new()
		tpm.vertex_color_use_as_albedo = true
		tpm.vertex_color_is_srgb = true
		tpm.cull_mode = BaseMaterial3D.CULL_DISABLED
		tpm.roughness = 0.9
		mat["osimlik"] = tpm
	var tpi := MultiMeshInstance3D.new()
	tpi.multimesh = tp
	tpi.material_override = mat.osimlik
	tpi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ich[_x].add_child(tpi)

func _maysa(r: Rect2, soni: int, yoq: Callable, g: RandomNumberGenerator, y := 0.0) -> void: # maysa tuplari: yer tekis surat bo'lib ko'rinmasin
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var c := Vector3(g.randf_range(-0.2, 0.2), 0, g.randf_range(-0.2, 0.2))
		var yn := Vector3.RIGHT.rotated(Vector3.UP, g.randf() * TAU) * 0.012
		var uch := c + Vector3(g.randf_range(-0.07, 0.07), g.randf_range(0.10, 0.22), g.randf_range(-0.07, 0.07))
		for v: Array in [[c - yn, 1.0], [c + yn, 1.0], [uch, 2.0]]:
			st.set_normal(Vector3.UP)
			st.set_color(Color(0.20, 0.27, 0.07) * v[1])
			st.add_vertex(v[0])
	var tl: Array[Transform3D] = []
	for i in soni:
		var p := Vector2(g.randf_range(r.position.x + 0.4, r.end.x - 0.4), g.randf_range(r.position.y + 0.4, r.end.y - 0.4))
		if yoq.call(p): continue
		tl.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * g.randf_range(0.7, 1.35)), Vector3(p.x, y, p.y)))
	_sochma(st.commit(), tl)

func _gulzor(l: Array) -> void: # hovlidagi gulzorlar: marmar hoshiya, maysa, atirgul tuplari va teraklar
	var g := RandomNumberGenerator.new()
	g.seed = 7
	var em := _maysa_mat()
	var st := SurfaceTool.new() # atirgul tupi: barglar va beshta gul
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in 26:
		var c := Vector3(g.randf_range(-0.2, 0.2), g.randf_range(0.04, 0.42), g.randf_range(-0.2, 0.2))
		var u := Vector3.RIGHT.rotated(Vector3.UP, g.randf() * TAU) * 0.07
		var w := Vector3(-u.z, g.randf_range(0.02, 0.06), u.x) * 0.8
		st.set_color(Color(0.16, 0.29, 0.09) * g.randf_range(0.8, 1.7))
		for v: Vector3 in [c - u, c + w, c + u, c - u, c + u, c - w]: st.add_vertex(v)
	var barg := st.commit()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in 9:
		var c := Vector3(g.randf_range(-0.2, 0.2), g.randf_range(0.3, 0.52), g.randf_range(-0.2, 0.2))
		for k in 5:
			var a := Vector3(0.085, 0.035, 0).rotated(Vector3.UP, k * TAU / 5.0)
			st.set_color(Color.WHITE * (0.75 + 0.06 * k))
			for v: Vector3 in [c, c + a.rotated(Vector3.UP, -0.6), c + a.rotated(Vector3.UP, 0.6)]: st.add_vertex(v)
	var gul := st.commit()
	var tl: Array[Transform3D] = []
	var rl := []
	var tr: Array[Transform3D] = []
	for q: Array in l:
		var r: Rect2 = q[0]
		var c := r.get_center()
		for h: Array in [[0.0, r.size.y / 2, r.size.x + 0.3, 0.3], [0.0, -r.size.y / 2, r.size.x + 0.3, 0.3], [r.size.x / 2, 0.0, 0.3, r.size.y], [-r.size.x / 2, 0.0, 0.3, r.size.y]]: quti("marmar", Vector3(c.x + h[0], 0, c.y + h[1]), Vector3(h[2], 0.32, h[3]), 0.0, Color(0.8, 0.79, 0.76))
		tos.qosh(c, r.size.x / 2 + 0.15, r.size.y / 2 + 0.15, 0.0, 0.4)
		_yer_qoy(r, em, 0.2, ich[_x])
		_maysa(r, int(r.get_area() * 9.0), func(_p): return false, g, 0.2)
		var yol := r.size.x > r.size.y
		var uz := r.size.x if yol else r.size.y
		var rang := Color(q[1])
		for i in int(uz / 0.42):
			for tom: float in [-1.0, 1.0]: # ikki chetida gul qatori
				var o := (i + 0.7) * 0.42 - uz / 2
				var e := tom * ((r.size.y if yol else r.size.x) / 2 - 0.45)
				tl.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * g.randf_range(0.8, 1.2)), Vector3(c.x + (o if yol else e), 0.2, c.y + (e if yol else o))))
				rl.append(rang.lerp(Color.WHITE, g.randf() * 0.25))
		for i in 2: # shortcut: gulzorda 2 terak, kuchli telefonlar ko'paysa 3 ta qo'yiladi
			var o := (i - 0.5) * uz * 0.5
			var b := g.randf_range(6.2, 7.4)
			tr.append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(2.6, b, 2.6)), Vector3(c.x + (o if yol else 0.0), 0.15, c.y + (0.0 if yol else o))))
	_sochma(barg, tl)
	_sochma(gul, tl, rl)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Yer.mesh_ol(preload("res://model/daraxt1.glb"))
	mm.instance_count = tr.size()
	for i in tr.size(): mm.set_instance_transform(i, tr[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mat["daraxt"] = mat.get("daraxt", Yer.daraxt_mat())
	mi.material_override = mat.daraxt
	ich[_x].add_child(mi)

func _yer_qoy(r: Rect2, m: Material, y: float, ota: Node3D) -> MeshInstance3D:
	var p := PlaneMesh.new()
	p.size = r.size
	var mi := MeshInstance3D.new()
	mi.mesh = p
	mi.material_override = m
	mi.position = Vector3(r.get_center().x, y, r.get_center().y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ota.add_child(mi)
	return mi

func _suv(r: Rect2, y: float) -> void:
	if not mat.has("suv"):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shader/suv.gdshader")
		m.set_shader_parameter("sh", Yer.SHOVQIN)
		mat["suv"] = m
	_yer_qoy(r, mat.suv, y, ich[_x])

# ---------- Yig'ish ----------
func _yigish() -> void:
	for k: String in _b:
		var n := k.split("|")
		var q: Dictionary = _b[k]
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = q.v
		a[Mesh.ARRAY_NORMAL] = q.n
		a[Mesh.ARRAY_TANGENT] = q.t
		a[Mesh.ARRAY_COLOR] = q.c
		a[Mesh.ARRAY_TEX_UV] = q.u
		a[Mesh.ARRAY_TEX_UV2] = q.u2
		a[Mesh.ARRAY_CUSTOM0] = q.k
		a[Mesh.ARRAY_INDEX] = q.i
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = _material(n[1])
		mi.layers = 2 if XONA.has(n[0]) or n[0] == "uy" else 1 # quyosh xonalarga tegmaydi (kod/saroy.gd), soyasi esa odamlarni to'sadi
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if n[1] in ["nur", "oyna", "gilam"] or n[0] == "yolak" and n[1] == "oddiy": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ich[n[0]].add_child(mi)
	_b.clear()

func qur(ota: Object) -> void: # ota.qadam bilan bosqichma-bosqich
	for n: String in XONA.keys() + ["hovli", "yolak", "bog"]:
		ich[n] = Node3D.new()
		ich[n].name = n
		add_child(ich[n])
	for n: String in XONA:
		_xona(n)
		var zl := n == "zal"
		_tavaqa(n, XONA[n][3], XONA[n][4], 1.25 if not zl else 1.9, 3.1 if not zl else 4.9)
	for n: String in XONA: for e: Array in _eshiklar(n): # ostona toshi: xona bilan hovli orasida tirqish qolmasin
		_x = n
		pol("marmar", Rect2(e[0] - Vector2(1.6 if e[1].x == 0.0 else 1.1, 1.6 if e[1].x != 0.0 else 1.1), Vector2(3.2 if e[1].x == 0.0 else 2.2, 3.2 if e[1].x != 0.0 else 2.2)), 0.006, Color(0.8, 0.78, 0.75), false)
	_tavaqa("bog", BOG_ESHIK, Vector2(0, -1), 1.25, 3.1)
	await ota.qadam(0.35, "Xonalar")
	_hovli()
	await ota.qadam(0.5, "Hovli va peshtoq")
	_jihoz()
	_x = "hovli"
	_suv(HOVUZ, 0.2)
	await ota.qadam(0.62, "Jihozlar")
	_bog()
	oyna_mat.albedo_color = Color(0.9, 0.85, 0.72)
	oyna_mat.emission_enabled = true
	oyna_mat.emission = Color(1.0, 0.93, 0.78)
	for n: String in XONA: # xona chiroqlari faqat o'sha xona ko'ringanda yonadi
		var r: Rect2 = XONA[n][1]
		var c := r.get_center()
		var uz := r.size.y >= r.size.x
		for s: float in [-0.22, 0.22]:
			var l := nur(Vector3(c.x + (0.0 if uz else s * r.size.x), XONA[n][2] * 0.62, c.y + (s * r.size.y if uz else 0.0)), 9.0 if n != "zal" else 15.0, 2.0 if n != "zal" else 3.4)
			ich[n].add_child(l)
			chiroqlar.append(l)
	var kx := PlaneMesh.new() # taxt zalidagi dunyo xaritasi
	kx.size = Vector2(4.6, 2.05)
	var xm := StandardMaterial3D.new()
	xm.albedo_texture = Siqiq.rasm("dunyo_x.jpg")
	xm.albedo_color = Color(0.8, 0.72, 0.58)
	xm.roughness = 0.95
	var xi := MeshInstance3D.new()
	xi.mesh = kx
	xi.material_override = xm
	xi.position = Vector3(0, 0.935, -29.5)
	ich.zal.add_child(xi)
	_yigish()

func qayerda(p: Vector2) -> String:
	for n: String in XONA: if XONA[n][1].grow(0.3).has_point(p): return n
	for n: String in OCHIQ: if OCHIQ[n][1].has_point(p): return n
	return "hovli"

func nomi(n: String) -> String: return XONA[n][0] if XONA.has(n) else OCHIQ[n][0]
func shifti(n: String) -> float: return XONA[n][2] if XONA.has(n) else INF

func yangila(p: Vector2, k: Vector2, kun: float, dt: float, gapda := false) -> bool: # eshiklar; p Temur, k kamera; gapda: suhbat paytida eshik yopiq turadi. Eshik qimirlay boshlasa true
	var yurdi := false
	var kor := {qayerda(p): true, qayerda(k): true}
	for n: String in eshik:
		var e: Array = eshik[n]
		var ist := 1.0 if e[3].distance_to(p) < (1.5 if gapda else 4.2) or e[3].distance_to(k) < (0.7 if gapda else 1.6) else 0.0
		if absf(ist - e[2]) > 0.98 and dt < 0.5: yurdi = true
		e[2] = move_toward(e[2], ist, dt * 1.7)
		for i in 2: e[i].rotation.y = e[i].get_meta("y") + smoothstep(0.0, 1.0, e[2]) * 1.62 * e[i].get_meta("s")
		if e[2] > 0.0:
			for x: String in XONA: if x == n or _eshiklar(x).any(func(q): return q[0].is_equal_approx(e[3])): kor[x] = true
			if n in ["xobgoh", "ziyofat"]: kor["zal"] = true
			if n == "bog": kor["bog"] = true
			if n == "zal" or XONA.has(n): kor["hovli"] = kor.get("hovli", false) or not n in ["xobgoh", "ziyofat"]
	if kor.has("maydon") or kor.has("hovli"): kor["yolak"] = true
	if kor.has("yolak"): kor["hovli"] = true
	for n: String in ich: ich[n].visible = kor.has(n)
	for l in chiroqlar: l.light_energy = l.get_meta("k") * lerpf(1.15, 0.8, kun)
	for l in hovli_ch: l.visible = kun < 0.45 and kor.has("hovli")
	for l in hovli_ch: l.light_energy = l.get_meta("k") * (1.0 - kun)
	oyna_mat.emission_energy_multiplier = lerpf(0.04, 1.5, kun)
	oyna_mat.albedo_color = Color(0.05, 0.07, 0.13).lerp(Color(1.0, 0.95, 0.86), kun) # tunda oyna qorong'i, chiroqdan oqarib ketmaydi
	return yurdi
