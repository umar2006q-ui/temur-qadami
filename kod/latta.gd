extends RefCounted
# Yiqilgan odamning gavdasi: 16 nuqta va bo'g'imlar orasidagi tayoqchalar (Verlet). Zarba tomonga uchadi, qiyalikka yotadi, oyoq-qo'li erkin tushadi.
# Suyaklar joyi kichik teksturaga yoziladi, shader/odam.gdshader undan o'qiydi (INSTANCE_CUSTOM.w = 2 + o'rin). Yotib qolgani boshqa hisoblanmaydi.
const Mato = preload("res://kod/mato.gd")
const ORIN := 24
const QADAM := 1.0 / 60.0
# nuqtalar: 0 bel, 1 bo'yin, 2 tepa, 3-5 chap qo'l, 6-8 o'ng qo'l, 9-11 chap oyoq, 12-14 o'ng oyoq (raqami suyak bilan bir xil), 15 plash etagi
const TAYOQ := [[0, 1], [0, 3], [0, 6], [1, 3], [1, 6], [3, 6], [0, 9], [0, 12], [9, 12], [1, 2], [3, 4], [4, 5], [6, 7], [7, 8], [9, 10], [10, 11], [12, 13], [13, 14], [1, 15]]
# bundan yaqin kelmaydi: [a, b, tinch masofaning ulushi yoki manfiy bo'lsa metr]. Bel, bo'yin, tirsak va tizza qayrilib ketmaydi
const ORA := [[1, 9, 0.88], [1, 12, 0.88], [3, 12, 0.80], [6, 9, 0.80], [2, 0, 0.90], [2, 3, 0.75], [2, 6, 0.75], [3, 5, 0.45], [6, 8, 0.45], [9, 11, 0.55], [12, 14, 0.55], [10, 13, -0.17], [11, 14, -0.15], [5, 0, -0.24], [8, 0, -0.24], [4, 0, -0.26], [7, 0, -0.26], [10, 1, -0.62], [13, 1, -0.62]]
const R := [0.14, 0.12, 0.10, 0.11, 0.06, 0.05, 0.11, 0.06, 0.05, 0.13, 0.08, 0.07, 0.13, 0.08, 0.07, 0.03] # yerdan balandligi: gavda qalinligi
const OG := [0.4, 0.5, 0.8, 0.5, 1.2, 1.6, 0.5, 1.2, 1.6, 0.4, 0.9, 1.3, 0.4, 0.9, 1.3, 2.5] # yengilligi
class Jism:
	var egasi: Object
	var m: Mato
	var t: Vector3 # chizilish nuqtasi; nuqtalar shunga nisbatan, olchamga bo'lingan
	var yon := 0.0
	var b := 1.0
	var p := PackedVector3Array()
	var o := PackedVector3Array()
	var uz := PackedFloat32Array()
	var ora := PackedFloat32Array()
	var tinch := 0 # ketma-ket qimirlamagan qadamlar
	var sek := 0.0
var jism: Array[Jism] = []
var odam := {} # model -> Mato: o'lgan ondagi turishi shundan olinadi
var pol: Callable # (x, y, z) -> shu joydagi yer balandligi
var tosiq: Callable # (eski, yangi: Vector2, balandlik) -> Vector2
var faol := 4 # bir vaqtda hisoblanadigani (grafika sozlamasidan)
var rasm := Image.create_empty(ORIN, 56, false, Image.FORMAT_RGBAF)
var tex: ImageTexture
var vaqt := 0.0

func _init() -> void:
	tex = ImageTexture.create_from_image(rasm)
	jism.resize(ORIN)

func yurgan() -> int:
	return jism.reduce(func(n: int, j: Jism) -> int: return n + int(j != null and j.tinch < 15), 0)

func bosh(kp: Vector3) -> int: # bo'sh o'rin; bo'lmasa, eng uzoqda yotgani bo'shatiladi
	var eng := -1
	var u := 400.0 # 20 m dan yaqindagi o'zgarmaydi: ko'rinib qolardi
	for i in ORIN:
		if jism[i] == null: return i
		var d := jism[i].t.distance_squared_to(kp)
		if d > u and jism[i].tinch >= 15:
			u = d
			eng = i
	return eng

# amal: [harakat, fazasi, kuchi] o'lgan ondagi holati; v: gavdaning tezligi, it: zarba (yuqori gavdaga)
func boshla(egasi: Object, nom: String, t: Vector3, yon: float, b: float, otda: bool, tez: float, faza: float, amal: Array, v: Vector3, it: Vector3, kp: Vector3) -> int:
	if not odam.has(nom) or yurgan() >= faol: return -1
	var i := bosh(kp)
	if i < 0: return -1
	var j := Jism.new()
	j.egasi = egasi
	j.m = odam[nom]
	j.t = t
	j.yon = yon
	j.b = b
	j.m.holat(otda, tez, fposmod(faza, 1.0), 0.3, 0.0, amal if j.m.klip.has(amal[0]) else ["", 0.0, 0.0])
	var a := j.m.asos
	var asl := _asl(a)
	var bz := Basis(Vector3.UP, yon)
	for k in 16: j.p.append(bz * (j.m.suyak(k)[1] if k >= 3 and k < 15 else _joy(j.m.suyak([0, 2, 2][k] if k < 3 else 1), a[[0, 2, 2][k] if k < 3 else 1], asl[k])))
	var bel: Array = j.m.suyak(1)
	j.p[0] = bz * bel[1]
	for x: Array in TAYOQ: j.uz.append(asl[x[0]].distance_to(asl[x[1]]))
	for x: Array in ORA: j.ora.append(-x[2] if x[2] < 0.0 else asl[x[0]].distance_to(asl[x[1]]) * x[2])
	var bur := Vector3(0, randf_range(-1.6, 1.6), 0) # urilganda gavda aylanadi
	for k in 16:
		var w: float = [0.5, 1.2, 1.5, 1.1, 0.8, 0.8, 1.1, 0.8, 0.8, 0.1, -0.15, -0.3, 0.1, -0.15, -0.3, 0.2][k] # yuqorisi zarba tomonga, oyog'i joyida
		j.o.append(j.p[k] - (v + it * w + bur.cross(j.p[k] - j.p[0])) / b * QADAM)
	jism[i] = j
	_yoz(i)
	tex.update(rasm)
	return i

static func _asl(a: PackedVector3Array) -> PackedVector3Array:
	var r := a.slice(0, 15)
	r[0] = a[1]
	r[1] = a[2]
	r[2] = a[2] + Vector3(0, 0.24, -0.02)
	r.append(Vector3(0, a[9].y * 0.42, 0.24))
	return r

static func _joy(s: Array, a: Vector3, v: Vector3) -> Vector3: return s[0] * (v - a) + s[1]

func bor(i: int, egasi: Object) -> bool: return i >= 0 and jism[i] != null and jism[i].egasi == egasi

func yur(dt: float) -> void:
	vaqt = minf(vaqt + dt, QADAM * 3.0)
	var n := int(vaqt / QADAM)
	vaqt -= n * QADAM
	if n == 0: return
	var oz := false
	for i in ORIN:
		var j := jism[i]
		if j == null or j.tinch >= 15: continue
		for k in n: _qadam(j)
		_yoz(i)
		oz = true
	if oz: tex.update(rasm)

func _qadam(j: Jism) -> void:
	j.sek += QADAM
	var p := j.p
	var sus := 0.992 - 0.10 * smoothstep(1.8, 4.5, j.sek) # oxirida so'nadi: yotgan gavda titramaydi
	var p0 := p.duplicate() # massiv nusxa emas, havola: p o'zgarsa, j.p ham o'zgaradi
	var c := p.duplicate()
	for k in 16:
		p[k] += (p[k] - j.o[k]) * sus
		p[k].y -= 9.8 * QADAM * QADAM
	var yer := PackedFloat32Array() # shu qadamda har nuqta ostidagi yer: bir marta so'raladi
	for k in 16:
		var w := j.t + p[k] * j.b
		yer.append((pol.call(w.x, w.y, w.z) - j.t.y) / j.b + R[k])
	for tk in 4:
		for s in TAYOQ.size():
			var a: int = TAYOQ[s][0]
			var b: int = TAYOQ[s][1]
			var d := p[b] - p[a]
			var u := maxf(d.length(), 1e-4)
			if s == 18 and u < j.uz[s]: continue # plash yig'ilishi mumkin
			d *= (u - j.uz[s]) / (u * (OG[a] + OG[b]))
			p[a] += d * OG[a]
			p[b] -= d * OG[b]
		for s in ORA.size():
			var a: int = ORA[s][0]
			var b: int = ORA[s][1]
			var d := p[b] - p[a]
			var u := d.length_squared()
			if u >= j.ora[s] * j.ora[s]: continue
			u = maxf(sqrt(u), 1e-4)
			d *= (u - j.ora[s]) / (u * (OG[a] + OG[b]))
			p[a] += d * OG[a]
			p[b] -= d * OG[b]
		if tk == 1: continue
		var old: Vector3 = (p[12] - p[9]).cross(p[0] - (p[9] + p[12]) * 0.5).normalized() * float(j.m.get_meta("old")) # tos qaragan tomon
		for s: int in [9, 12]: # tizza orqaga bukilmaydi
			var e := (p[s + 1] - (p[s] + p[s + 2]) * 0.5).dot(old)
			if e < 0.0:
				p[s + 1] -= old * e * 0.5
				p[s + 2] += old * e * 0.25
		for k in 16:
			var y := yer[k]
			if p[k].y < y:
				p[k].y = y
				c[k] = Vector3(lerpf(c[k].x, p[k].x, 0.34), y, lerpf(c[k].z, p[k].z, 0.34)) # yerda ishqalanib to'xtaydi
	if tosiq.is_valid():
		var w := j.t + p[0] * j.b
		var w0 := j.t + p0[0] * j.b
		var q: Vector2 = tosiq.call(Vector2(w0.x, w0.z), Vector2(w.x, w.z), w.y)
		var d := Vector3(q.x - w.x, 0, q.y - w.z) / j.b
		if d.length_squared() > 1e-8:
			d = d.limit_length(0.12)
			for k in 16:
				p[k] += d
				c[k] = c[k].lerp(p[k], 0.5)
	var eng := 0.0
	for k in 15: eng = maxf(eng, p[k].distance_squared_to(p0[k]))
	j.tinch = 15 if j.sek > 7.0 else (j.tinch + 1 if eng < 4e-6 else 0)
	j.o = c

static func _ram(u: Vector3, v: Vector3) -> Basis:
	var x := u.normalized()
	var z := u.cross(v).normalized()
	return Basis(x, z.cross(x), z)

static func _eng(a: Vector3, b: Vector3) -> Quaternion: # a dan b ga eng qisqa burilish
	a = a.normalized()
	b = b.normalized()
	return Quaternion(a, b) if a.dot(b) > -0.999 else Quaternion(a.cross(Vector3(0.3, 0.5, 0.8)).normalized(), PI)

func _yoz(i: int) -> void:
	var j := jism[i]
	var a := j.m.asos
	var s := _asl(a)
	var qy := Quaternion(Vector3.UP, -j.yon)
	var p := PackedVector3Array()
	for x in j.p: p.append(qy * x)
	var q: Array[Quaternion] = []
	q.resize(28)
	var t := a.duplicate()
	var bur := func(u: Vector3, v: Vector3, u0: Vector3, v0: Vector3) -> Quaternion: return (_ram(u, v) * _ram(u0, v0).transposed()).get_rotation_quaternion()
	q[0] = bur.call(p[0] - (p[9] + p[12]) * 0.5, p[12] - p[9], s[0] - (s[9] + s[12]) * 0.5, s[12] - s[9])
	t[0] = p[0] + q[0] * (a[0] - a[1])
	q[1] = bur.call(p[1] - p[0], p[6] - p[3], s[1] - s[0], s[6] - s[3])
	t[1] = p[0]
	q[2] = bur.call(p[2] - p[1], p[6] - p[3], s[2] - s[1], s[6] - s[3])
	t[2] = p[1]
	for k: int in [3, 6, 9, 12]:
		var ota := q[1] if k < 9 else q[0]
		q[k] = _eng(ota * (s[k + 1] - s[k]), p[k + 1] - p[k]) * ota
		q[k + 1] = _eng(q[k] * (s[k + 2] - s[k + 1]), p[k + 2] - p[k + 1]) * q[k]
		q[k + 2] = q[k + 1]
		for z in 3: t[k + z] = p[k + z]
		if k >= 9: # oyoq uchi yerga kirmaydi: yonga yotadi
			var uch := q[k + 2] * Vector3(0, -0.03, -0.20)
			var w := j.t + Basis(Vector3.UP, j.yon) * (p[k + 2] + uch) * j.b
			var y: float = (pol.call(w.x, w.y, w.z) - j.t.y) / j.b + 0.03 - p[k + 2].y
			if uch.y < y: q[k + 2] = _eng(uch, Vector3(uch.x, 0, uch.z).normalized() * 0.2 + Vector3(0, y, 0)) * q[k + 2]
	for k in 2: # qo'ldagi narsa (ko'rinmaydi) va etak bo'laklari o'z oyog'i bilan
		q[15 + k] = q[8 - k * 3]
		t[15 + k] = p[8 - k * 3]
		for e: int in [19, 23]:
			var z := e + k * 2
			q[z] = q[9 + k * 3].slerp(q[0], 0.25)
			t[z] = q[0] * (a[z] - a[9 + k * 3]) + p[9 + k * 3]
			q[z + 1] = q[10 + k * 3].slerp(q[z], 0.3)
			t[z + 1] = t[z] + q[z] * (a[z + 1] - a[z])
	t[17] = _joy([q[1], t[1]], a[1], a[17]) # plash: yelkadan o'z etagiga
	q[17] = _eng(q[1] * (s[15] - a[17]), p[15] - t[17]) * q[1]
	t[18] = t[17] + q[17] * (a[18] - a[17])
	q[18] = q[17]
	q[27] = q[0]
	t[27] = t[0]
	for k in 28:
		rasm.set_pixel(i, k * 2, Color(q[k].x, q[k].y, q[k].z, q[k].w))
		rasm.set_pixel(i, k * 2 + 1, Color(t[k].x, t[k].y, t[k].z))

func qosh(nom: String, m: ArrayMesh) -> void:
	if odam.has(nom): return
	var x := Mato.new(m)
	var s := _asl(x.asos)
	x.set_meta("old", signf((s[12] - s[9]).cross(s[0] - (s[9] + s[12]) * 0.5).dot(Vector3(0, 0, -1)))) # old tomoni -z
	odam[nom] = x
