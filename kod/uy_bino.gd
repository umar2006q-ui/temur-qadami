extends "res://kod/saroy_bino.gd"
# Oddiy odamlar uyining ichi: dehqon uyi, hunarmand uyi va ustaxonasi, boy xonadon, o'tov. Jihozi egasining kasbiga qarab
const ASOSIY := Rect2(-4.5, -3.5, 9.0, 7.0) # kirish xonasi; eshik janubda
const YON := Rect2(4.9, -3.5, 5.6, 7.0) # ustaxona yoki ichki xona
var tur := 0 # 0 dehqon, 1 hunarmand, 2 boy, 3 o'tov
var kasb := "dehqon"
var urug := 0
var oila := "" # yuqorida yoziladigan nom
var bola_bor := false
var chiroq: Array[OmniLight3D] = []
var ostona: MeshInstance3D
var kun := 1.0
var _g := RandomNumberGenerator.new()

func qayerda(_p: Vector2) -> String: return "uy"
func nomi(_n: String) -> String: return oila
func shifti(_n: String) -> float: return [3.1, 3.3, 4.2, 3.4][tur]
func eshigi() -> Vector2: return Vector2(0, 3.3)
func xonalar() -> Array: return [ASOSIY] if tur in [0, 3] else [ASOSIY, YON]

func qur(_ota: Object) -> void:
	_g.seed = urug
	ich["uy"] = Node3D.new()
	ich["hovli"] = ich.uy
	add_child(ich.uy)
	_x = "uy"
	_och = 0.42
	_nur = 0.16
	_material("ganch").set_shader_parameter("asos", [Color(0.66, 0.50, 0.35), Color(0.80, 0.68, 0.52), Color(0.98, 0.95, 0.90), Color(0.8, 0.75, 0.66)][tur])
	oyna_mat.emission_enabled = true
	oyna_mat.emission = Color(1.0, 0.93, 0.78)
	if tur == 3: _otov()
	else:
		var h := shifti("")
		_devorlar(ASOSIY, h, [[Vector2(0, 3.5), Vector2(0, 1)]] + ([[Vector2(4.7, 0.6), Vector2(1, 0)]] if tur else []))
		if tur:
			pol("marmar" if tur == 2 else "oddiy", Rect2(4.4, -0.2, 0.6, 1.6), 0.0, Color(0.95, 0.92, 0.87) if tur == 2 else Color(0.20, 0.135, 0.085))
			if tur == 1: gilam(Vector2(6.6, 2.3), 2.6, 1.7, 0.02)
			_devorlar(YON, h, [[Vector2(4.7, 0.6), Vector2(-1, 0)]])
		_eshik(Vector2(0, 3.72))
	_uy_jihozi()
	for x: Rect2 in xonalar():
		var c := x.get_center()
		if tur != 3: fonus(Vector3(c.x, shifti("") - 0.85, c.y), 0.8, 0.85)
		var l := nur(Vector3(c.x, shifti("") * 0.72, c.y), 8.0, 1.9)
		ich.uy.add_child(l)
		chiroq.append(l)
	_yigish()

func _devorlar(r: Rect2, h: float, es: Array) -> void:
	pol("marmar" if tur == 2 else "oddiy", r, 0.0, Color(0.95, 0.92, 0.87) if tur == 2 else Color(0.20, 0.135, 0.085))
	shift(r, h, "shift" if tur == 2 else "yogoch")
	for k in 6: # to'sinlar
		var q := r.position.x + r.size.x * (k + 0.5) / 6.0
		quti("yogoch", Vector3(q, h - 0.22, r.get_center().y), Vector3(0.2, 0.22, r.size.y))
	var p := r.position
	var e := r.end
	for f: Array in [[Vector2(p.x, p.y), Vector2(1, 0), r.size.x], [Vector2(e.x, p.y), Vector2(0, 1), r.size.y], [Vector2(e.x, e.y), Vector2(-1, 0), r.size.x], [Vector2(p.x, e.y), Vector2(0, -1), r.size.y]]:
		var o: Vector2 = f[0]
		var t: Vector2 = f[1]
		var w: float = f[2]
		var tash := Vector2(t.y, -t.x)
		var op := []
		var ochiq := []
		for q: Array in es:
			if q[1].dot(tash) < 0.9: continue
			var s: float = (q[0] - o).dot(t)
			op.append([s, 0.62, 2.2, 0.0, 0.4, ""])
			ochiq.append([s, 0.55])
		var ka := int(w / 2.3)
		for i in ka:
			var s := (i + 0.5) * w / ka
			if op.any(func(a): return a[4] == 0.4 and absf(a[0] - s) < 1.5) or r == ASOSIY and tur and tash.x > 0.9: continue
			var deraza := i % 2 == 1
			op.append([s, 0.42, 2.15 if tur < 2 else 2.9, 1.15, 0.3, "ganch" if tur < 2 else "islim"])
			if deraza: _deraza(Vector3(o.x, 0, o.y) + Vector3(t.x, 0, t.y) * s, Vector3(t.x, 0, t.y), 0.34, 1.25, 2.0 if tur < 2 else 2.6)
			else: # tokchada idish turadi
				for k in 2: _kuza(Vector3(o.x, 1.16, o.y) + Vector3(t.x, 0, t.y) * (s - 0.18 + k * 0.36) + Vector3(tash.x, 0, tash.y) * 0.14, _g.randf_range(0.2, 0.34), [Color(0.45, 0.2, 0.1), Color(0.08, 0.32, 0.42), Color(0.75, 0.72, 0.64)][_g.randi() % 3])
		op.sort_custom(func(a, b): return a[0] < b[0])
		yuz(Vector3(o.x, 0, o.y), Vector3(t.x, 0, t.y), w, h, "ganch", op, 0.0, 0.0, "yogoch" if tur == 2 else "")
		devor(o + tash * 0.2, o + tash * 0.2 + t * w, 0.4, h + 2.0, ochiq)

func _eshik(c: Vector2) -> void: # tashqi eshik: yoniga borilsa, chiqish tugmasi chiqadi
	ostona = preload("res://kod/ostona.gd").new(1.24, 2.2, kun, true, true)
	add_child(ostona)
	ostona.position = Vector3(c.x, 0, c.y - 0.06)
	ostona.rotation.y = PI
	tos.qosh(c, 0.7, 0.15, 0.0, 3.0)

func _otov() -> void: # yog'och kerega, namat, tepada chang'aroq
	pol("oddiy", Rect2(-4.4, -4.4, 8.8, 8.8), 0.0, Color(0.30, 0.22, 0.13))
	var n := 20
	var R := 3.9
	var nq := func(a: float, r: float, y: float) -> Vector3: return Vector3(sin(a) * r, y, cos(a) * r)
	for i in n:
		var a := TAU * (i - 0.5) / n
		var b := TAU * (i + 0.5) / n
		tort("oddiy", nq.call(b, R, 0.0), nq.call(a, R, 0.0), nq.call(a, R, 1.7), nq.call(b, R, 1.7), Color(0.50, 0.43, 0.33) if i % 2 else Color(0.46, 0.39, 0.30))
		tort("oddiy", nq.call(b, R, 1.7), nq.call(a, R, 1.7), nq.call(a, 0.6, 3.4), nq.call(b, 0.6, 3.4), Color(0.55, 0.49, 0.39))
		tort("oddiy", nq.call(b, R - 0.03, 1.5), nq.call(a, R - 0.03, 1.5), nq.call(a, R - 0.03, 1.72), nq.call(b, R - 0.03, 1.72), Color(0.45, 0.06, 0.05)) # qizil bog'ich
		var p: Vector3 = nq.call(a, R - 0.08, 1.7) # uvuq: devordan chang'aroqqa
		var q: Vector3 = nq.call(a, 0.62, 3.36)
		var yn := (q - p).cross(Vector3.UP).normalized() * 0.025
		tort("oddiy", p + yn, p - yn, q - yn, q + yn, Color(0.40, 0.10, 0.06))
		if i == 0: continue # eshik tomoni
		for s: float in [-1.0, 1.0]: # kerega panjarasi
			var u: Vector3 = nq.call(a if s < 0 else b, R - 0.06, 0.0)
			var v: Vector3 = nq.call(b if s < 0 else a, R - 0.06, 1.5)
			var k := Vector3.UP.cross(v - u).normalized().cross(v - u).normalized() * 0.022
			tort("oddiy", u + k, u - k, v - k, v + k, Color(0.36, 0.20, 0.10))
			tort("oddiy", v + k, v - k, u - k, u + k, Color(0.36, 0.20, 0.10))
		tos.qosh(Vector2(sin(a), cos(a)) * (R + 0.35), 0.75, 0.25, a, 4.0)
	mat.get_or_add("oyna", oyna_mat)
	tort("oyna", Vector3(-0.6, 3.38, -0.6), Vector3(0.6, 3.38, -0.6), Vector3(0.6, 3.38, 0.6), Vector3(-0.6, 3.38, 0.6)) # tuynuk
	_eshik(Vector2(0, 3.86))

func _ochoq(c: Vector2) -> void:
	aylanma("oddiy", Vector3(c.x, 0, c.y), [[0.46, 0], [0.44, 0.34], [0.36, 0.38], [0.34, 0.2]], 14, Color(0.27, 0.17, 0.11))
	aylanma("nur", Vector3(c.x, 0.14, c.y), [[0.33, 0], [0.2, 0.05], [0.01, 0.12]], 10)
	aylanma("oddiy", Vector3(c.x, 0.38, c.y), [[0.12, 0], [0.36, 0.1], [0.42, 0.26], [0.45, 0.28], [0.4, 0.27]], 16, Color(0.05, 0.045, 0.04)) # qozon
	tos.qosh(c, 0.5, 0.0, 0.0, 0.7)

func _sandiq(c: Vector2, bur: float, taxlam := 4) -> void: # sandiq ustida taxlangan ko'rpalar
	quti("yogoch", Vector3(c.x, 0, c.y), Vector3(1.5, 0.6, 0.75), bur)
	for k: float in [-0.5, 0.5]: quti("zar", Vector3(c.x, 0, c.y) + Vector3(cos(bur), 0, -sin(bur)) * k, Vector3(0.06, 0.62, 0.78), bur, Color(0.6, 0.55, 0.5))
	for i in taxlam: quti("oddiy", Vector3(c.x, 0.61 + i * 0.13, c.y), Vector3(1.36 - 0.03 * (i % 2), 0.12, 0.66), bur, [Color(0.42, 0.06, 0.05), Color(0.08, 0.16, 0.36), Color(0.60, 0.40, 0.10), Color(0.10, 0.27, 0.16)][(i + urug) % 4])
	tos.qosh(c, 0.75, 0.38, bur, 1.2)

func _beshik(c: Vector2) -> void:
	quti("yogoch", Vector3(c.x, 0.22, c.y), Vector3(0.95, 0.07, 0.42))
	quti("oddiy", Vector3(c.x, 0.29, c.y), Vector3(0.86, 0.14, 0.36), 0.0, Color(0.72, 0.62, 0.45))
	for x: float in [-0.46, 0.46]:
		quti("yogoch", Vector3(c.x + x, 0, c.y), Vector3(0.05, 0.62, 0.44))
		quti("yogoch", Vector3(c.x + x, 0, c.y), Vector3(0.06, 0.06, 0.66))
	quti("yogoch", Vector3(c.x, 0.62, c.y), Vector3(0.98, 0.05, 0.05))
	quti("oddiy", Vector3(c.x + 0.16, 0.34, c.y), Vector3(0.55, 0.32, 0.46), 0.0, Color(0.45, 0.07, 0.08)) # yopinchiq
	tos.qosh(c, 0.5, 0.3, 0.0, 0.8)

func _uy_jihozi() -> void:
	var c := Vector2(-1.2, -0.6)
	gilam(c, 4.4, 3.4, 0.02)
	quti("yogoch", Vector3(c.x, 0, c.y), Vector3(1.5, 0.3, 0.95)) # xontaxta
	quti("oddiy", Vector3(c.x, 0.3, c.y), Vector3(1.42, 0.015, 0.88), 0.0, Color(0.72, 0.66, 0.54))
	for i in 4: _kosa(Vector3(c.x - 0.5 + i * 0.33, 0.315, c.y + (0.18 if i % 2 else -0.15)), 0.12, [Color(0.62, 0.42, 0.12), Color(0.5, 0.12, 0.05), Color(0.72, 0.68, 0.55)][(i + urug) % 3])
	tos.qosh(c, 0.75, 0.48, 0.0, 0.4)
	_korpacha(c + Vector2(0, -1.3), 3.4, 0.75, Color(0.38, 0.05, 0.05))
	_korpacha(c + Vector2(-1.75, 0.1), 0.75, 1.9, Color(0.05, 0.12, 0.3))
	if tur == 3:
		_ochoq(Vector2(1.5, 0.9))
		_sandiq(Vector2(1.9, -2.3), -0.7, 5)
		for i in 3: _kuza(Vector3(2.6 + 0.3 * (i % 2), 0, -0.9 + i * 0.5), 0.5 + 0.1 * i, Color(0.32, 0.18, 0.09)) # mesh va ko'zalar
		if bola_bor: _beshik(Vector2(-2.2, 1.6))
		return
	_sandiq(Vector2(-3.7, -2.9), 0.0, 3 + tur * 2)
	if tur < 2: _ochoq(Vector2(3.8, 2.9) if tur == 0 else Vector2(-3.8, 3.0))
	if bola_bor: _beshik(Vector2(2.4, -2.6))
	match kasb:
		"dehqon":
			for i in 5: # qoplar va ketmon
				aylanma("oddiy", Vector3(3.9 - 0.5 * (i % 2), 0, -2.6 + i * 0.62), [[0.24, 0], [0.33, 0.2], [0.31, 0.5], [0.14, 0.66], [0.2, 0.74]], 12, Color(0.52, 0.42, 0.27))
			tos.qosh(Vector2(3.7, -1.4), 0.6, 1.7, 0.0, 0.8)
			for x: float in [-4.1, -3.8]:
				quti("yogoch", Vector3(x, 0, 0.9), Vector3(0.04, 1.5, 0.04))
				quti("oddiy", Vector3(x, 1.4, 0.98), Vector3(0.16, 0.05, 0.24), 0.0, Color(0.2, 0.2, 0.21))
		"kulol":
			aylanma("yogoch", Vector3(7.6, 0, -0.8), [[0.5, 0], [0.5, 0.08], [0.06, 0.1], [0.06, 0.6], [0.3, 0.62], [0.3, 0.68]], 18) # charx
			_kuza(Vector3(7.6, 0.68, -0.8), 0.34, Color(0.42, 0.24, 0.14))
			tos.qosh(Vector2(7.6, -0.8), 0.5, 0.0, 0.0, 1.0)
			for q in 3:
				quti("yogoch", Vector3(10.1, 0.5 + q * 0.6, 0.0), Vector3(0.5, 0.05, 5.6))
				for i in 12: _kuza(Vector3(10.1, 0.55 + q * 0.6, -2.6 + i * 0.47), _g.randf_range(0.26, 0.44), [Color(0.46, 0.24, 0.13), Color(0.08, 0.38, 0.44), Color(0.55, 0.42, 0.28)][_g.randi() % 3])
			tos.qosh(Vector2(10.1, 0.0), 0.3, 2.8, 0.0, 2.2)
		"to'quvchi":
			for x: float in [6.6, 8.8]: # dastgoh
				for z: float in [-1.8, 0.4]: quti("yogoch", Vector3(x, 0, z), Vector3(0.12, 1.5, 0.12))
				quti("yogoch", Vector3(x, 0.75, -0.7), Vector3(0.1, 0.1, 2.2))
			for z: float in [-1.8, 0.4]: quti("yogoch", Vector3(7.7, 1.42, z), Vector3(2.3, 0.12, 0.12))
			for i in 9: quti("oddiy", Vector3(6.85 + i * 0.21, 0.86, -0.7), Vector3(0.2, 0.02, 2.1), 0.0, [Color(0.55, 0.06, 0.08), Color(0.75, 0.55, 0.12), Color(0.06, 0.25, 0.42)][i % 3])
			tos.qosh(Vector2(7.7, -0.7), 1.2, 1.25, 0.0, 1.5)
			for i in 6: # bo'yalgan mato o'ramlari
				quti("oddiy", Vector3(10.0, 0.0 + int(i / 3.0) * 0.3, 1.0 + (i % 3) * 0.75), Vector3(0.8, 0.28, 0.7), 0.0, [Color(0.5, 0.07, 0.07), Color(0.07, 0.28, 0.3), Color(0.68, 0.46, 0.12)][(i + urug) % 3])
			tos.qosh(Vector2(10.0, 1.75), 0.45, 1.2, 0.0, 0.7)
		"temirchi":
			_ochoq(Vector2(9.6, -2.6))
			quti("yogoch", Vector3(7.7, 0, -1.2), Vector3(0.5, 0.55, 0.5))
			quti("oddiy", Vector3(7.7, 0.55, -1.2), Vector3(0.7, 0.22, 0.26), 0.2, Color(0.25, 0.26, 0.28))
			tos.qosh(Vector2(7.7, -1.2), 0.4, 0.0, 0.0, 0.9)
			for i in 6: # tayyor taqa, qilich va omochlar
				quti("oddiy", Vector3(10.42, 1.2, -1.6 + i * 0.7), Vector3(0.03, 0.9 if i % 2 else 0.5, 0.06), 0.0, Color(0.55, 0.57, 0.6))
				quti("yogoch", Vector3(10.42, 1.0 if i % 2 else 1.68, -1.6 + i * 0.7), Vector3(0.05, 0.2, 0.08))
		_: # savdogar, olim: ichki xona kitob va mollar bilan
			gilam(Vector2(7.7, 0), 3.6, 5.0, 0.02)
			_javon(Vector2(7.7, -3.3), 4.0, 0.0, _g)
			_stol(Vector2(8.6, -0.8), Vector3(1.4, 0.45, 0.8))
			quti("oddiy", Vector3(8.6, 0.45, -0.8), Vector3(0.36, 0.05, 0.28), 0.3, Color(0.82, 0.75, 0.58))
			for i in 3: _sandiq(Vector2(9.9, 0.6 + i * 1.1), PI / 2, 0 if kasb == "olim" else 1 + i)
			for x: float in [2.3, 3.4]: _kuza(Vector3(x, 0, 2.9), 0.8, Color(0.10, 0.28, 0.48))

func yangila(_p: Vector2, _k: Vector2, kun: float, _dt: float, _gapda := false) -> bool:
	for l in chiroq: l.light_energy = l.get_meta("k") * lerpf(1.15, 0.85, kun)
	oyna_mat.emission_energy_multiplier = lerpf(0.04, 1.5, kun)
	oyna_mat.albedo_color = Color(0.05, 0.07, 0.13).lerp(Color(1.0, 0.95, 0.86), kun)
	return false
