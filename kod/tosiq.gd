extends RefCounted
# To'siqlar: devor, uy, chodir, daraxt tanasi, tosh. 8 m li kataklarda tez qidiriladi
const K := 8.0
const CHET := 1.5 # to'siq shuncha kengroq kataklarga yoziladi: r bundan katta bo'lmasin
var kat := {} # Vector2i -> [[markaz, yarim en, yarim bo'y (0: doira), cos, sin, tepasi]]

func qosh(c: Vector2, w: float, d: float, a: float, tepasi: float) -> void:
	var t := [c, w, d, cos(a), sin(a), tepasi]
	var r := (w if d <= 0.0 else Vector2(w, d).length()) + CHET
	var o := Vector2i(((c - Vector2(r, r)) / K).floor())
	var x := Vector2i(((c + Vector2(r, r)) / K).floor())
	for i in range(o.x, x.x + 1):
		for j in range(o.y, x.y + 1): kat.get_or_add(Vector2i(i, j), []).append(t)

func ol(c: Vector2) -> void: # markazi c dagi to'siq olinadi
	for l: Array in kat.values():
		for i in range(l.size() - 1, -1, -1): if l[i][0].is_equal_approx(c): l.remove_at(i)

func itar(p: Vector2, r: float, y := -INF) -> Vector2: # y: sakragan otning tuyog'i, undan past to'siq xalaqit bermaydi; p ni to'siqlardan r masofaga chiqaradi
	var l = kat.get(Vector2i((p / K).floor()))
	if l == null: return p
	for t: Array in l:
		if y > t[5]: continue
		var f: Vector2 = p - t[0]
		var w: float = t[1]
		var d: float = t[2]
		if d <= 0.0:
			var uz := f.length()
			if uz < w + r: p = t[0] + (f / uz if uz > 0.01 else Vector2.RIGHT) * (w + r)
			continue
		var c: float = t[3]
		var s: float = t[4]
		var q := Vector2(c * f.x - s * f.y, s * f.x + c * f.y)
		if absf(q.x) >= w + r or absf(q.y) >= d + r: continue
		var n := q.clamp(Vector2(-w, -d), Vector2(w, d))
		var uz := q.distance_to(n)
		if uz > 0.001:
			if uz >= r: continue
			q = n + (q - n) / uz * r
		elif w - absf(q.x) < d - absf(q.y): q.x = (w + r) * (1.0 if q.x > 0.0 else -1.0)
		else: q.y = (d + r) * (1.0 if q.y > 0.0 else -1.0)
		p = t[0] + Vector2(c * q.x + s * q.y, c * q.y - s * q.x)
	return p

func tana(p: Vector2, yon: float, old: float, orqa: float, r: float, y := -INF) -> Vector2: # uzun jism (ot): boshi ham, orqasi ham kirmaydi
	var f := Vector2(-sin(yon), -cos(yon))
	for s: float in [old, -orqa]:
		var q := p + f * s
		p += itar(q, r, y) - q
	return p

func nur(a: Vector3, b: Vector3, r: float, ustunsiz := false) -> float: # a dan b ga yo'lning qancha qismi ochiq, 0..1
	var n := maxi(1, ceili(a.distance_to(b) / 0.3))
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		var p := Vector2(q.x, q.z)
		var l = kat.get(Vector2i((p / K).floor()))
		if l == null: continue
		for t: Array in l:
			if q.y > t[5] + r or (ustunsiz and t[2] <= 0.0): continue
			var f: Vector2 = p - t[0]
			if f.length() < t[1] + r if t[2] <= 0.0 else (absf(t[3] * f.x - t[4] * f.y) < t[1] + r and absf(t[4] * f.x + t[3] * f.y) < t[2] + r): return float(i - 1) / n
	return 1.0

static func ajrat(p: Vector2, q: Vector2, yon: float, uz: float, en: float) -> Vector2: # p ni q dagi cho'zinchoq jismdan chiqaradi
	var f := p - q
	if f.length_squared() >= uz * uz: return p
	var o := Vector2(-sin(yon), -cos(yon))
	var n := Vector2(f.dot(o) / uz, f.dot(o.orthogonal()) / en).length()
	if n >= 1.0: return p
	return q + f / n if n > 0.05 else q + o.orthogonal() * en
