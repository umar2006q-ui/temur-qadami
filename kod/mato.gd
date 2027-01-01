extends RefCounted
# Temurning plashi: osilgan mato fizikasi (nuqtalar, iplar, og'irlik, shamol, gavda, oyoq va otga tegish). Shakli shader/odam.gdshader ga 7 x 8 nuqta bo'lib boradi.
# Yelka va oyoqlarning joyi shader bilan bir xil hisoblanadi (suyak teksturasidan), shuning uchun plash gavdadan ajralmaydi
const H = preload("res://kod/holat.gd")
const NX := 7 # yelka bo'ylab
const NY := 8 # pastga
const QADAM := 1.0 / 60.0
var h := QADAM # shu kadrdagi qadam: kadr vaqti teng bo'linadi, aks holda 25-50 kadrda mato oldinga silkinardi
var h0 := QADAM
const TEZKOR := 7.0 # m/s: bundan tez shamolda ham plash bayroqdek qotib turmaydi
var p := PackedVector3Array() # dunyo koordinatasida
var o := PackedVector3Array() # oldingi qadamdagi joyi
var asl := PackedVector3Array() # tinch shakli (model sanog'ida)
var en := PackedFloat32Array() # qo'shni iplar uzunligi
var boy := PackedFloat32Array()
var eski := Transform3D()
var otda := false
var vaqt := 0.0
var sek := 0.0
var kor := 0.0 # 1: shakl shu yerdan, 0: modelning o'z harakatidan (yiqilganda)
var yetakda := false
var et: Array[Vector3] = [] # to'n etagining orqa sirti: chap 4 nuqta, keyin o'ng
const ETAK := [[0, 0.90, 0.190], [0, 0.56, 0.225], [1, 0.48, 0.235], [1, 0.15, 0.272]]
var qalin := 0.0 # jangovar zirh to'ndan qalinroq: plash uning ustidan tushadi
var ichki_y := PackedVector3Array()
const VAZN := [[0.6, 0.4, 0.0], [0.0, 1.0, 0.0], [0.0, 0.94, 0.06], [0.0, 0.33, 0.67]] # modelda plash qatorlarining 1, 17, 18-suyakka vazni; pastrog'i faqat 18
# suyaklar
static var _sj := {} # model nomi -> [eni, RGBAH baytlari]
var S: PackedFloat32Array
var eni := 0
var asos: PackedVector3Array
var klip: Array
var K := [0, 0, 0.0, 0.0, 0.0, -1, 0.0, 0.0, 0.0, false] # a, b, m, fa, fb, h, hf, hw, past, ustki: shader/odam.gdshader vertex() bilan bir xil
var tq := Quaternion() # gavda
var tt := Vector3.ZERO
var oq := Quaternion() # ot tanasi
var ot := Vector3.ZERO
var kap: Array = [] # qo'l va oyoq kapsulalari: [boshi, yo'nalishi, uzunligi kvadratda, radius]. Plash ularning ustidan sirg'aladi
var oy: Array[Vector3] = [] # chap son, tizza, to'piq, keyin o'ng

static func tinch(s: float, v: float) -> Vector3: # shader/odam.gdshader plash0() bilan bir xil
	var zc := 0.09 + 0.168 * pow(v, 0.62)
	return Vector3(s * (0.25 + 0.075 * smoothstep(0.0, 0.3, v) + 0.045 * smoothstep(0.5, 1.0, v)), 1.42 - 1.27 * v, zc - (zc - 0.015 - 0.125 * v) * pow(absf(s), 2.2))

func _init(m: ArrayMesh) -> void:
	if _sj.is_empty(): _sj = FileAccess.open_compressed("res://malumot/suyak.bin", FileAccess.READ, FileAccess.COMPRESSION_ZSTD).get_var()
	var q: Array = _sj[m.resource_path.get_file().get_basename()] # teksturadan o'qib bo'lmaydi: asbob/suyak.gd
	var im := Image.create_from_data(q[0], q[1].size() / 8 / q[0], false, Image.FORMAT_RGBAH, q[1])
	im.convert(Image.FORMAT_RGBAF)
	S = im.get_data().to_float32_array()
	eni = im.get_width()
	asos = PackedVector3Array(m.get_meta("asos"))
	klip = m.get_meta("klip")
	for i in NY: for j in NX: asl.append(tinch(j / (NX - 1.0) * 2.0 - 1.0, i / (NY - 1.0)))
	for i in asl.size():
		en.append(asl[i].distance_to(asl[i + 1]) if i % NX < NX - 1 else 0.0)
		boy.append(asl[i].distance_to(asl[i - NX]) if i >= NX else 0.0)

func _ol(b: int, c: int, f: float, w: float, q: Vector4, t: Vector3) -> Array:
	var u := c * 33 + clampf(f, 0.0, 1.0) * 32.0
	var i := mini(int(u), c * 33 + 31)
	var k := u - i
	var x := (b * 2 * eni + i) * 4
	var y := x + eni * 4
	var a := Vector4(S[x], S[x + 1], S[x + 2], S[x + 3]).lerp(Vector4(S[x + 4], S[x + 5], S[x + 6], S[x + 7]), k)
	return [q + a * (-w if a.dot(q) < 0.0 else w), t + Vector3(S[y], S[y + 1], S[y + 2]).lerp(Vector3(S[y + 4], S[y + 5], S[y + 6]), k) * w]

func suyak(b: int) -> Array: # [burilish, joy]
	var ust := (b >= 1 and b <= 8) or (b >= 15 and b <= 18)
	var g: float = K[7] if ust else K[8]
	var r := [Vector4(0, 0, 0, 1e-4), Vector3.ZERO]
	if g < 0.99:
		r = _ol(b, K[0], K[3], (1.0 - K[2]) * (1.0 - g), r[0], r[1])
		r = _ol(b, K[1], K[4], K[2] * (1.0 - g), r[0], r[1])
	if g > 0.01:
		r = _ol(b, K[5], K[6], g, r[0], r[1])
		if ust and K[9] and K[8] < K[7]: # gavda harakati yurgan tosga ulanadi
			var t0: Vector3 = _ol(0, K[1], K[4], K[2], Vector4.ZERO, _ol(0, K[0], K[3], 1.0 - K[2], Vector4.ZERO, Vector3.ZERO)[1])[1]
			r[1] += (t0 - _ol(0, K[5], K[6], 1.0, Vector4.ZERO, Vector3.ZERO)[1]) * (g - K[8])
	var q: Vector4 = r[0].normalized()
	return [Quaternion(q.x, q.y, q.z, q.w), r[1]]

func holat(otda_: bool, y: float, faza: float, tin: float, zarba: float, amal: Array) -> void: # shader vertex() boshidagi tanlov
	otda = otda_
	var a := "ottik"
	var b := "otyur"
	var fa := faza
	var m := 0.0
	if otda:
		if y < 0.38:
			fa = tin
			m = smoothstep(0.0, 0.05, y) * minf(0.71 + 1.86 * y, 1.0)
		elif y < 0.8:
			a = "otyur"; b = "otyort"
			m = smoothstep(0.38, 0.47, y)
		elif y < 1.3:
			a = "otyort"; b = "otchop"
			m = smoothstep(1.0, 1.1, y)
		else:
			a = "otchop"; b = "otyel"
			m = smoothstep(1.3, 1.9, y)
	elif y < 0.4:
		a = "tik"; b = "yur"
		fa = tin
		m = smoothstep(0.0, 0.16, y) * minf(0.8 + 0.9 * y, 1.0)
	else:
		a = "yur"; b = "yugur"
		m = smoothstep(0.45, 0.70, y)
	var h := ""
	var hf := 0.0
	var hw := 0.0
	var ustki := false
	if amal[0]:
		h = amal[0]
		hf = amal[1]
		hw = minf(amal[2], 1.0)
		ustki = h in ["zarba1", "zarba2", "qalqon", "otzarba", "gap", "qin"]
	if zarba > 0.0:
		hf = fmod(zarba, 1.0)
		h = ["otzarba", "otzarba2", "otzarba3"][int(zarba)] if otda else ["zarba1", "zarba2", "zarba1"][int(zarba)]
		hw = smoothstep(0.0, 0.12, hf) * smoothstep(1.0, 0.85, hf)
		ustki = true
	K = [klip.find(a), klip.find(b), m, fa, faza, klip.find(h), hf, hw if h else 0.0, (hw * (0.0 if otda else 1.0 - smoothstep(0.02, 0.12, y)) if ustki else hw) if h else 0.0, ustki]

func _suyaklar(boyin: float) -> void:
	var r := suyak(1)
	tq = r[0]
	tt = r[1]
	if otda:
		if boyin != 0.0: # burilishda chavandoz ham qaraydi (shaderdagi bilan bir xil)
			var b := Basis(Vector3.UP, boyin * 0.18)
			tq = b.get_rotation_quaternion() * tq
			tt = b * (tt - Vector3(0, 0, 0.18)) + Vector3(0, 0, 0.18)
		r = suyak(28)
		oq = r[0]
		ot = r[1]
	else:
		oy.clear()
		for b: int in [9, 10, 11, 12, 13, 14]: oy.append(suyak(b)[1])
		et.clear()
		for k: int in [23, 25]: # to'n etagining orqasi: o'z suyaklari bilan (son, tizza, etak uchi)
			for q: Array in ETAK:
				r = suyak(k + q[0])
				et.append(r[0] * (Vector3(0.09 * (k - 24), q[1], q[2]) - asos[k + q[0]]) + r[1])
	kap.clear()
	var u: Array = [[suyak(3)[1], suyak(4)[1], 0.075], [suyak(4)[1], suyak(5)[1], 0.07], [suyak(6)[1], suyak(7)[1], 0.075], [suyak(7)[1], suyak(8)[1], 0.07]]
	if not otda: for k: int in [0, 3]: u.append_array([[oy[k], oy[k + 1], 0.16], [oy[k + 1], oy[k + 2], 0.16], [oy[k + 2], oy[k + 2] + (oy[k + 2] - oy[k + 1]) * 0.25, 0.14]])
	for x: Array in u: kap.append([x[0], x[1] - x[0], maxf(1e-4, x[0].distance_squared_to(x[1])), x[2]])

static func _oraliq(a: Transform3D, b: Transform3D, k: float) -> Transform3D: # interpolate_with qiyalikdagi qiyshaygan matritsani buzadi: plash uzilib ketardi
	return Transform3D(Basis(a.basis.x.lerp(b.basis.x, k), a.basis.y.lerp(b.basis.y, k), a.basis.z.lerp(b.basis.z, k)), a.origin.lerp(b.origin, k))

func yur(dt: float, t: Transform3D, otda_: bool, y: float, faza: float, zarba: float, olim: float, amal: Array, boyin: float, mat: ShaderMaterial, shamol: Vector3) -> void:
	sek += dt
	var tin := fposmod(sek * 0.165, 1.0)
	var yetak: bool = amal[0] in ["min", "chok", "otir"] and amal[2] > 0.0 # shu paytda plashni modelning o'z harakati olib boradi, orqaga o'tayotgan oyoqqa yo'l berib yonga yig'iladi
	var qayta := p.is_empty() or otda_ != otda or yetakda and not yetak or t.origin.distance_squared_to(eski.origin) > 9.0 # minish, tushish yoki ko'chish: qaytadan osiladi
	holat(otda_, y, fposmod(faza, 1.0), tin, zarba, amal)
	_suyaklar(boyin)
	var bosh := PackedVector3Array() # yelkaga tikilgan qator
	for i in NX: bosh.append(tq * (asl[i] + Vector3(0, 0.01, 0.03 + qalin) - asos[1]) + tt)
	if qayta:
		p.clear()
		for i in asl.size():
			var q := tq * (asl[i] - asos[1]) + tt
			if otda: q = _yoyiq(i, bosh)
			p.append(t * q)
		o = p.duplicate()
		eski = t
		kor = 0.0
		h = QADAM
		for i in 24: _qadam(t, t, bosh, Vector3.ZERO)
	vaqt = minf(vaqt + dt, 0.075)
	var qd := QADAM * (2.0 if H.s.grafika < 2 and not qayta else 1.0) # O'rtada sekundiga 30 qadam: plash hisobi kadrning eng og'ir qismi edi
	var n := 0 if vaqt < qd * 0.7 else clampi(roundi(vaqt / qd), 1, 3)
	if n:
		h = vaqt / n
		vaqt = 0.0
	if yetak:
		if not yetakda or qayta: ichki_y = PackedVector3Array(eski.affine_inverse() * p)
		_yetakla(1.0 - exp(-14.0 * dt), t)
	else: for i in n: _qadam(_oraliq(eski, t, float(i) / n), _oraliq(eski, t, (i + 1.0) / n), bosh, shamol)
	yetakda = yetak
	if n or yetak: eski = t
	var ichki: PackedVector3Array = eski.affine_inverse() * p
	for i in NX: ichki[i] = bosh[i]
	kor = move_toward(kor, 0.0 if olim > 0.0 else 1.0, dt * 4.0)
	mat.set_shader_parameter("plash", ichki)
	mat.set_shader_parameter("mato_bor", smoothstep(0.0, 1.0, kor))
	mat.set_shader_parameter("tin_", tin)

func _yetakla(k: float, t: Transform3D) -> void:
	var s := [suyak(1), suyak(17), suyak(18)]
	var son := [suyak(9)[1], suyak(12)[1]]
	var kaft := [suyak(11)[1], suyak(14)[1]]
	var q := 0 if kaft[0].z > kaft[1].z else 1 # qaysi oyoq orqaga ko'tarildi
	var yig := smoothstep(0.1, 0.45, kaft[q].z - son[q].z)
	var tomon := signf(son[q].x - son[1 - q].x)
	for i in range(NX, asl.size()):
		var v := (i / NX) / (NY - 1.0)
		var w: Array = VAZN[i / NX] if i / NX < 4 else [0.0, 0.0, 1.0]
		var d := Vector3.ZERO
		for j in 3: if w[j] > 0.0: d += (s[j][0] * (asl[i] - asos[[1, 17, 18][j]]) + s[j][1]) * w[j]
		var x := d.x * tomon # shu oyoq tomoni musbat
		var chet := minf(0.38, lerpf(son[q].x, kaft[q].x, 0.6) * tomon - 0.20)
		d.x = lerpf(d.x, (-0.38 + (x + 0.38) * (chet + 0.38) / 0.76) * tomon, yig * smoothstep(0.25, 0.7, v)) # yelkada mato keng turadi
		d = ichki_y[i].lerp(d, k)
		ichki_y[i] = d
		d.z = maxf(d.z, _orqa(d) + 0.01)
		p[i] = t * d
	o = p.duplicate()

func _tegma(d: Vector3) -> Vector3: # qo'l va oyoq kapsulalaridan tashqariga; matoning oldiga o'tib qolmasin deb orqaga ko'proq
	for x: Array in kap:
		if absf(d.y - x[0].y - x[1].y * 0.5) > absf(x[1].y) * 0.5 + x[3]: continue
		var c: Vector3 = d - x[0]
		c -= x[1] * clampf(c.dot(x[1]) / x[2], 0.0, 1.0)
		var u := c.length_squared()
		if u < x[3] * x[3]:
			c.z += 0.04
			d += c.normalized() * (x[3] - sqrt(u))
	return d

func _yoyiq(i: int, bosh: PackedVector3Array) -> Vector3: # otda: yelkadan sag'riga yoyilgan
	return Vector3((tq * (asl[i] - asos[1]) + tt).x, bosh[i % NX].y, bosh[i % NX].z) + Vector3(0, -0.70, 1.06) * (i / NX) / (NY - 1.0)

func _tana(q: Vector3) -> float: # gavdaning orqa sirti
	var z := -0.3
	var a := tq * (Vector3(0, 1.0, 0.0) - asos[1]) + tt
	var b := tq * (Vector3(0, 1.45, 0.015) - asos[1]) + tt
	var x := (q.x - lerpf(a.x, b.x, clampf((q.y - a.y) / (b.y - a.y), 0.0, 1.0))) / 0.29
	if q.y > a.y - 0.25 and absf(x) < 1.0: z = lerpf(a.z, b.z, clampf((q.y - a.y) / (b.y - a.y), -0.3, 1.0)) + (0.145 + qalin) * sqrt(1.0 - x * x)
	return z

func _orqa(q: Vector3) -> float: # gavda va oyoqlarning orqa sirti: plash shundan oldinga o'tmaydi
	var z := _tana(q)
	if otda or q.y > oy[0].y: return z
	for k in 2:
		for i in 3: # etakning shu balandlikdagi orqa nuqtasi; ko'tarilgan oyoqda etak uchi sondan baland bo'ladi
			var a := et[k * 4 + i]
			var b := et[k * 4 + i + 1]
			var us := maxf(0.0, q.y - maxf(a.y, b.y)) / 0.25 # mato qatorlari siyrak: tepadagi qator ham oldindan ko'tariladi
			if us >= 1.0 or (q.y < minf(a.y, b.y) - 0.03 and i < 2): continue
			var e := a.lerp(b, clampf((a.y - q.y) / (a.y - b.y), 0.0, 1.0)) if absf(a.y - b.y) > 0.02 else (a if a.z > b.z else b)
			var x := (q.x - e.x) / 0.36
			if absf(x) < 1.0: z = maxf(z, lerpf(oy[0].z, e.z + 0.02 + qalin, sqrt(1.0 - x * x) * (1.0 - us * us)))
	return z

func _qadam(t0: Transform3D, t: Transform3D, bosh: PackedVector3Array, shamol: Vector3) -> void:
	var kuch := 0.55 + 0.45 * sin(sek * 0.9) + 0.25 * sin(sek * 2.3 + 1.0) # shabada bir tekis esmaydi
	var qayt := 24.0 * (1.0 - smoothstep(1.0, 6.0, t.origin.distance_to(t0.origin) / h)) if otda else 0.0 # ot sekinlasa, yana sag'riga yoyiladi
	var ish := h / h0 * pow(0.985, h / QADAM)
	h0 = h
	for i in range(NX, p.size()):
		var x := p[i]
		var v := (x - o[i]) * ish
		var w := (shamol * kuch - v / h).limit_length(TEZKOR) # matoga nisbatan havo oqimi
		var j := i % NX
		var nr := (p[i + 1 if j < NX - 1 else i] - p[i - 1 if j > 0 else i]).cross(p[i - NX] - p[i + NX if i + NX < p.size() else i]).normalized()
		var g := w.length()
		w += nr * sin(sek * (5.0 + g * 1.1) - (i / NX) * 1.15 + j * 0.8) * g * 0.34 # uyurmalar: to'lqin pastga yuguradi
		var a := nr * clampf(nr.dot(w) * g * 0.085, -60.0, 60.0) + w * 0.35
		a.y -= 9.8
		if qayt > 0.0: a += (t * _yoyiq(i, bosh) - x) * qayt
		o[i] = x
		p[i] = x + v + a * h * h
	var q: PackedVector3Array = t.affine_inverse() * p
	for i in NX: q[i] = bosh[i]
	var oi := oq.inverse()
	var teg := PackedByteArray()
	teg.resize(q.size())
	for k in 3:
		for i in range(NX, q.size()): # bo'y iplari: yuqoridagisi og'irroq tortadi
			var d := q[i] - q[i - NX]
			var u := d.length()
			if k == 2 and u > boy[i] * 1.1: q[i] -= d * (u - boy[i] * 1.1) / u # kadr uzilib qolsa ham cho'zilib ketmaydi
			d *= (minf(u, boy[i] * 1.1) if k == 2 else u) / maxf(u, 0.001) - boy[i] / maxf(u, 0.001)
			if i < NX * 2: q[i] -= d
			else:
				q[i] -= d * 0.6
				q[i - NX] += d * 0.4
			if i >= NX * 2: # og'ir mato tik bukilmaydi: g'ijimlangani qayta yoyiladi
				d = q[i] - q[i - NX * 2]
				u = d.length()
				var e := (boy[i] + boy[i - NX]) * 0.86
				if u < e:
					d *= (e - u) * 0.3 / maxf(u, 0.001)
					q[i] += d
					q[i - NX * 2] -= d if i >= NX * 3 else Vector3.ZERO
			if i % NX: # en iplari: g'ijimlansa bo'ladi, cho'zilmaydi
				d = q[i] - q[i - 1]
				u = d.length()
				var f := u - en[i - 1]
				d *= (f if f > 0.0 else minf(0.0, f + en[i - 1] * 0.25)) * 0.5 / maxf(u, 0.001)
				q[i] -= d
				q[i - 1] += d
		if k == 1: continue
		for i in range(NX, q.size()): # gavda, oyoq va otning ichiga kirmaydi
			var d := q[i]
			if otda: # o'lchamlar ot.res va temur.res dan: bel, sag'ri, egar orqasi va ustidagi to'n etagi
				var l := oi * (d - ot) + asos[28]
				var ch := clampf((l.z - 0.62) / 0.50 if l.z > 0.62 else (-0.2 - l.z) / 0.5, 0.0, 1.0)
				if ch < 0.97:
					var c := sqrt(1.0 - ch * ch)
					var e := Vector2(0.36, 0.575 + 0.05 * exp(-pow((l.z - 0.45) / 0.10, 2.0))) * c
					var u := Vector2(l.x, l.y - 1.02) / e
					var r := u.length()
					var a := 0.28 + 0.27 * minf(1.0, absf(l.x) * 4.0)
					var yuz := lerpf(1.33, 1.07, smoothstep(a, a + 0.14, l.z)) # to'n etagi ot ustini qoplagan joyda plash uning ustida yotadi
					if r < yuz:
						teg[i] = 1
						u = (u / r if r > 0.05 else Vector2(0, 1)) * yuz * e
						d = oq * (Vector3(u.x, u.y + 1.02, l.z) - asos[28]) + ot
			d.z = maxf(d.z, maxf(_orqa(d), bosh[i % NX].z - 0.03) if otda else _orqa(d)) # tormozlanganda yelkadan oldinga o'tib, yonga ilashmaydi
			if k == 2: # faqat oxirgi yurishda: arzonroq
				var e := _tegma(d)
				o[i] += t.basis * (e - d) # turtki matoga tezlik bermaydi: uchirib yubormaydi
				d = e
			if d.y < 0.05: d.y = 0.05
			q[i] = d
	for i in range(NX, q.size()): # tushayotganda bosh ustiga chiqmaydi
		var y := bosh[3].y - 0.04 * (i / NX)
		if q[i].y > y: q[i] = Vector3(q[i].x, y, q[i].z)
	for i in NX: q[i] = bosh[i]
	p = t * q
	for i in q.size():
		if teg[i]: # ishqalanish: turganda sag'ridan sirg'alib tushmaydi, tez tortilsa sirpanadi
			var s := t0 * q[i] - o[i]
			o[i] += s * (0.8 if s.length() < 0.004 else 0.2)
