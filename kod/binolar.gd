extends Node3D
# Qamaldagi yirik binolar: bozor, qurolxona va ark alohida-alohida olinadi. Shahar faqat hammasi olinganda taslim bo'ladi
const Dunyo = preload("res://kod/dunyo.gd")
const O = preload("res://kod/ovoz.gd")
const R := 13.0 # egallash doirasi
const VAQT := 6.0
# [modeli, nomi, o'rni, burilishi, doira markazi, to'sig'i, olinganda nima bo'ladi]
const TUR := [["toqi", "Bozor", Vector2(-39, -84), PI / 2, Vector2(-25, -84), Vector2(7.2, 4.8), "Bozor bizniki: qo'shin oziq oldi, ruhi ko'tarildi."],
	["qurolxona", "Qurolxona", Vector2(39, -84), -PI / 2, Vector2(25, -84), Vector2(8.0, 5.4), "Qurolxona bizniki: dushmanning o'qi tugayapti."],
	["ark", "Ark", Vector2(0, -95), 0.0, Vector2(0, -81), Vector2(11.5, 6.6), "Ark olindi, hokim taslim! Dushman ruhi tushib ketdi."]]
var j: Node3D # jang.gd
var b: Array = [] # {t: TUR dagi qatori, u: 0..1, ol: olindimi, bayroq, mat}
var kech := 0.0 # dushman tugaganidan beri

static func nechta(d: int) -> Array: return [0, 1, 2] if d >= 60 else [1, 2] if d >= 30 else [] # kichik qal'ada bitta jang yetadi

func qur(d: int, mat: ShaderMaterial) -> void:
	for i: int in nechta(d):
		var t: Array = TUR[i]
		for uz in 2:
			var m := MeshInstance3D.new()
			m.mesh = Dunyo.Yer.mesh_ol(load("res://model/obida_%s%s.glb" % [t[0], "_uzoq" if uz else ""]))
			m.material_override = mat
			m.position = Vector3(t[2].x, j.yer.bal(t[2].x, t[2].y), t[2].y)
			m.rotation.y = t[3]
			if uz: m.visibility_range_begin = 120.0
			else: m.visibility_range_end = 120.0
			add_child(m)
		j.yer.tos.qosh(t[2], t[5].x, t[5].y, t[3], 9.0)
		var mt := StandardMaterial3D.new()
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		mt.albedo_color = Color(0.55, 0.12, 0.1)
		var by := Node3D.new()
		var c: Vector2 = t[4]
		by.position = Vector3(c.x, j.yer.bal(c.x, c.y), c.y)
		for k in 2:
			var q := MeshInstance3D.new()
			if k:
				var pl := PlaneMesh.new()
				pl.orientation = PlaneMesh.FACE_Z
				pl.size = Vector2(2.6, 1.5)
				q.mesh = pl
				q.position = Vector3(1.35, 7.0, 0)
				q.material_override = mt
			else:
				var cl := CylinderMesh.new()
				cl.top_radius = 0.06
				cl.bottom_radius = 0.1
				cl.height = 8.0
				cl.radial_segments = 6
				q.mesh = cl
				q.position.y = 4.0
			by.add_child(q)
		add_child(by)
		b.append({"t": t, "u": 0.0, "ol": false, "bayroq": by, "mat": mt})

func soqchilar(n: int) -> Array: # himoyachilarning bir qismi binolar oldida turadi; qaytadi: guruhlar
	var l := []
	for x: Dictionary in b:
		var g = j._guruh(1, "otliq", n, "%s soqchilari" % x.t[1], x.t[4].x, x.t[4].y, -1, true, "nayzachi")
		g.qara = Vector2(0, 1)
		g.amr = "kut"
		g.bino = true
		l.append(g)
	return l

func sana(c: Vector2) -> Array: # [biz, ular]
	var n := [0, 0]
	for a in j.hamma: if a.olim < 0.0 and a.tom == -1 and a.g.hol != "qoch" and a.p.distance_squared_to(c) < R * R: n[a.g.tomon] += 1
	if j.tolim < 0.0 and j.tp.distance_to(c) < R: n[0] += 2
	return n

func tugadi() -> bool: return b.all(func(x): return x.ol) or kech > 75.0 # shortcut: yo'li to'silib qolgan bino jangni 75 soniyadan ortiq cho'zmaydi

func yur(dt: float) -> void:
	var bosh: bool = j.kuch(1) <= 0.0 # dushman qolmagan
	if bosh: kech += dt
	for x: Dictionary in b:
		if x.ol: continue
		var n := sana(x.t[4])
		var eski: float = x.u
		x.u = clampf(x.u + dt / VAQT * ((2.0 if bosh else 1.0) if n[0] > n[1] else -0.7 if n[1] > n[0] else 0.0), 0.0, 1.0)
		x.bayroq.get_child(1).position.y = 7.0 - 5.0 * sin(x.u * PI) # eski bayroq tushadi, yangisi ko'tariladi
		x.mat.albedo_color = Color(0.1, 0.35, 0.6) if x.u > 0.5 else Color(0.55, 0.12, 0.1)
		if eski < 0.15 and x.u >= 0.15 and not bosh: _yordam(x)
		if x.u >= 1.0: _olindi(x)
	if j.kadr % 90 == 0 and j.qm.yol_bor():
		for g in j.guruh: if g.tomon == 0 and g.tirik > 0 and not g.husayn and g.hol in ["kut", "hujum"] and not g.amr in ["kut", "ergash", "chekin"] and (bosh or not g.nish or not j._yetadimi(g, g.nish)):
			var y := yaqini(g.mar)
			if not y.is_empty() and g.mar.distance_to(y.t[4]) > 5.0: j._yubor(g, y.t[4])

func yaqini(p: Vector2) -> Dictionary:
	var r := {}
	for x: Dictionary in b: if not x.ol and (r.is_empty() or p.distance_to(x.t[4]) < p.distance_to(r.t[4])): r = x
	return r

func _yordam(x: Dictionary) -> void: # bino qo'ldan ketyapti: eng yaqin bo'sh guruh yugurib keladi
	var y
	for g in j.guruh: if g.tomon == 1 and g.tirik > 0 and not g.ust and g.hol in ["kut", "yol"] and g.mar.distance_to(x.t[4]) > R and (not y or g.mar.distance_to(x.t[4]) < y.mar.distance_to(x.t[4])): y = g
	if y:
		j._yubor(y, x.t[4])
		j.hud.xabar("%s %sni qaytarib olishga kelyapti!" % [y.nom, x.t[1]], false)

func _olindi(x: Dictionary) -> void:
	x.ol = true
	O.chal("karnay", 0.9, 1.15)
	j.hud.xabar(x.t[6], true)
	for g in j.guruh:
		if g.hol == "qoch": continue
		match x.t[0]:
			"toqi": if g.tomon == 0: g.ruh = minf(100.0, g.ruh + 15.0)
			"qurolxona": if g.tomon == 1: g.ruh -= 20.0 if g.tur == "kamonchi" else 8.0
			"ark": if g.tomon == 1: g.ruh -= 25.0

func matn() -> String:
	var l := PackedStringArray()
	for x: Dictionary in b: l.append("%s: %s" % [x.t[1], "olindi" if x.ol else "%d%%" % int(x.u * 100.0) if x.u > 0.0 else "dushmanda"])
	return "   ".join(l)
func ulushi() -> float: return b.reduce(func(a, x): return a + (1.0 if x.ol else x.u), 0.0) / maxi(1, b.size())
