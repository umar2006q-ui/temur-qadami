extends RefCounted
# Temurning plashi: osilgan mato fizikasi (nuqtalar, iplar, shamol, badanga va otga tegish). Shakli shaderga nuqtalar bo'lib boradi
const NX := 7 # yelka bo'ylab
const NY := 8 # pastga
const QADAM := 1.0 / 60.0
const TANA := [[Vector3(0, 1.9165, 0.19), Vector3(0.30, 0.55, 0.25)], [Vector3(0, 1.12, 0.55), Vector3(0.36, 0.45, 0.95)]] # otda: chavandoz va otning sag'risi (ellipsoid: markaz, yarim o'lcham)
const TANA_P := [[Vector3(0, 1.2, -0.03), Vector3(0.30, 0.55, 0.25)], [Vector3(0, 0.45, -0.02), Vector3(0.22, 0.55, 0.20)]] # piyoda: gavda va oyoq
var p := PackedVector3Array() # dunyo koordinatasida
var o := PackedVector3Array() # oldingi qadamdagi joyi
var asl := PackedVector3Array() # tinch holati, Temurga nisbatan
var eski := Transform3D()
var piy := false
var vaqt := 0.0
var sek := 0.0
var en := PackedFloat32Array() # qo'shni iplar uzunligi
var boy := PackedFloat32Array()

func _tinch(piyoda: bool) -> void:
	piy = piyoda
	asl.clear()
	for i in NY:
		var t := i / float(NY - 1)
		for j in NX:
			var s := j / (NX - 1.0) * 2.0 - 1.0
			asl.append(Vector3(s * (0.215 + 0.285 * pow(t, 0.8)), 1.485 - 0.98 * t - 0.03 * s * s * (1.0 - t), 0.27 * pow(t, 1.2) + 0.245 - 0.055 * s * s) + (Vector3.ZERO if piyoda else Vector3(0, 0.7165, 0.22)))
	en.clear()
	boy.clear()
	for i in asl.size():
		en.append(asl[i].distance_to(asl[i + 1]) if i % NX < NX - 1 else 0.0)
		boy.append(asl[i].distance_to(asl[i - NX]) if i >= NX else 0.0)

static func orin(x: Vector3, yon: float, qx: float, qz: float) -> Transform3D: # kod/jangchilar.gd chiz() bilan bir xil joylashuv
	var c := cos(yon) * 1.03
	var s := sin(yon) * 1.03
	return Transform3D(Basis(Vector3(c, c * qx - s * qz, -s), Vector3(0, 1.03, 0), Vector3(s, s * qx + c * qz, c)), x)

static func _oraliq(a: Transform3D, b: Transform3D, k: float) -> Transform3D: # interpolate_with qiyalikdagi qiyshaygan matritsani buzadi: plash uzilib ketardi
	return Transform3D(Basis(a.basis.x.lerp(b.basis.x, k), a.basis.y.lerp(b.basis.y, k), a.basis.z.lerp(b.basis.z, k)), a.origin.lerp(b.origin, k))

func yur(dt: float, t: Transform3D, piyoda: bool, mat: ShaderMaterial, shamol := Vector3(1.6, 0.0, 1.2)) -> void:
	if asl.is_empty() or piyoda != piy or t.origin.distance_squared_to(eski.origin) > 9.0: # minish, tushish yoki ko'chish: qaytadan osiladi
		if asl.is_empty() or piyoda != piy: _tinch(piyoda)
		p = t * asl
		o = p.duplicate()
		eski = t
	vaqt = minf(vaqt + dt, QADAM * 3.0)
	var n := int(vaqt / QADAM)
	vaqt -= n * QADAM
	for i in n: _qadam(_oraliq(eski, t, (i + 1.0) / n), shamol)
	if n: eski = t
	mat.set_shader_parameter("plash", eski.affine_inverse() * p)
	mat.set_shader_parameter("mato_bor", 1.0)

func _qadam(t: Transform3D, shamol: Vector3) -> void:
	sek += QADAM
	var kuch := 0.55 + 0.45 * sin(sek * 0.9) + 0.25 * sin(sek * 2.3 + 1.0) # shabada bir tekis esmaydi
	for i in range(NX, p.size()):
		var x := p[i]
		var v := (x - o[i]) * 0.985
		var w := shamol * kuch - v / QADAM # matoga nisbatan havo oqimi
		var j := i % NX
		var nr := (p[i + 1 if j < NX - 1 else i] - p[i - 1 if j > 0 else i]).cross(p[i - NX] - p[i + NX if i + NX < p.size() else i]).normalized()
		w = w.limit_length(6.8) # tez chopganda ham plash bayroqdek tekis turib qolmaydi
		var g := w.length()
		w += nr * sin(sek * (5.0 + g * 1.1) - (i / NX) * 1.15 + j * 0.8) * g * 0.34 # uyurmalar: to'lqin pastga yuguradi
		var a := nr * clampf(nr.dot(w) * g * 0.085, -60.0, 60.0) + w * 0.35
		a.y -= 9.8
		o[i] = x
		p[i] = x + v + a * QADAM * QADAM
	var q := t.affine_inverse() * p
	for i in NX: q[i] = asl[i]
	for k in 3:
		for i in range(NX, q.size()): # bo'y iplari: yuqoridagisi og'irroq tortadi
			var d := q[i] - q[i - NX]
			var u := d.length()
			d *= (u - boy[i]) / maxf(u, 0.001)
			if i < NX * 2: q[i] -= d
			else:
				q[i] -= d * 0.6
				q[i - NX] += d * 0.4
			if i % NX: # en iplari: g'ijimlansa bo'ladi, cho'zilmaydi
				d = q[i] - q[i - 1]
				u = d.length()
				var f := u - en[i - 1]
				d *= (f if f > 0.0 else minf(0.0, f + en[i - 1] * 0.25)) * 0.5 / maxf(u, 0.001)
				q[i] -= d
				q[i - 1] += d
		for e: Array in (TANA_P if piy else TANA): # badan va ot ichiga kirmaydi
			for i in range(NX, q.size()):
				var d: Vector3 = (q[i] - e[0]) / e[1]
				var u := d.length_squared()
				if u < 1.0: q[i] = e[0] + d / maxf(sqrt(u), 0.05) * e[1]
	for i in q.size():
		if i < NX: q[i] = asl[i]
		else: # yelkadan orqada osiladi, oldinga o'tib ketmaydi, tushayotganda bosh ustiga chiqmaydi
			var s := (i % NX) / (NX - 1.0) * 2.0 - 1.0
			q[i] = Vector3(q[i].x, clampf(q[i].y, 0.04, asl[0].y - 0.04 * (i / NX)), maxf(q[i].z, asl[NX / 2].z - 0.055 * s * s))
	p = t * q
