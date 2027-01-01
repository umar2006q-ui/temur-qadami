extends Node3D
# Uzoq qamal kunidagi ish: Temur o'zi qatnashadigan qisqa jang. och: qal'aga ketayotgan karvonni to'sish, suv: suv boshini egallash, otish: manjaniqlarni qo'riqlash
const Jangchilar = preload("res://kod/jangchilar.gd")
const Yer = preload("res://kod/yer.gd")
const Dunyo = preload("res://kod/dunyo.gd")
const O = preload("res://kod/ovoz.gd")
const NOM := {"och": "Karvonni to'sish", "suv": "Suv boshini egallash", "otish": "Manjaniqlarni qo'riqlash"}
const IZOH := {"och": "Tunda qal'aga don olib ketyapti. Karvon darvozaga yetmasdan soqchilarini yengib, uni qo'lga oling.",
	"suv": "Qal'aning suvi shu boshdan boradi. Soqchilarni haydab, suv boshini 10 soniya ushlab turing.",
	"otish": "Himoyachilar darvozadan chiqib, manjaniqlarni yoqmoqchi. Hech bo'lmasa bittasini saqlab qoling."}
const TUYA := 6
var j: Node3D # jang.gd
var ish := ""
var joyi := Vector2.ZERO
var ulush := 0.0 # egallash: 0 dan 1 gacha
var faza := 0.0
var jon := [100.0, 100.0, 100.0] # manjaniqlar
var mn: Array[Node3D] = []
var oxir := Vector2(14, -94) # karvon intilayotgan darvoza

func qur() -> void: # qo'shinlar qo'yilgandan keyin chaqiriladi
	var ular: Array = j.guruh.filter(func(g): return g.tomon == 1)
	match ish:
		"och":
			joyi = Vector2(-86, 26)
			j.jch.qosh("tuya", 0, TUYA, j.yer.namlik)
			for i in ular.size(): _kochir(ular[i], joyi + Vector2(14.0 + 13.0 * (i % 3), -10.0 + 20.0 * (i % 2)))
		"suv":
			joyi = Vector2(0, -16)
			var h := MeshInstance3D.new()
			h.mesh = Yer.mesh_ol(load("res://model/hauz.glb"))
			h.material_override = Dunyo._shahar_mat()
			h.position = Vector3(joyi.x, j.yer.bal(joyi.x, joyi.y), joyi.y)
			add_child(h)
			j.yer.tos.qosh(joyi, 5.0, 0.0, 0.0, 1.2)
			for i in ular.size(): _kochir(ular[i], joyi + Vector2.from_angle(TAU * i / ular.size() + 0.6) * 15.0)
		"otish":
			for i in 3:
				var p := Vector2((i - 1) * 17.0, 36.0)
				var n := Node3D.new()
				n.position = Vector3(p.x, j.yer.bal(p.x, p.y) + 0.1, p.y)
				for x: Array in [["manjaniq", Vector3.ZERO], ["yelka", Vector3(0, 5.2, 0)]]:
					var m := MeshInstance3D.new()
					m.mesh = Yer.mesh_ol(load("res://model/qamal_%s.glb" % x[0]))
					m.material_override = Dunyo._shahar_mat()
					m.position = x[1]
					if x[0] == "yelka": m.rotation.x = 0.78
					n.add_child(m)
				add_child(n)
				mn.append(n)
				j.yer.tos.qosh(p, 2.8, 0.0, 0.0, n.position.y + 5.0)
			joyi = Vector2(0, 36)

func _kochir(g, p: Vector2) -> void:
	var f: Vector2 = p - g.langar
	g.langar = p
	g.mar = p
	for a in g.a: a.p += f

func boshlandi() -> void:
	if ish == "otish": for g in j.guruh: if g.tomon == 1: j._yubor(g, joyi + Vector2(g.mar.x * 0.4, -4.0))

func _sana(p: Vector2, r: float) -> Array: # [biz, ular]
	var n := [0, 0]
	for a in j.hamma: if a.olim < 0.0 and a.g.hol != "qoch" and a.p.distance_squared_to(p) < r * r: n[a.g.tomon] += 1
	if j.tolim < 0.0 and j.tp.distance_to(p) < r: n[0] += 2 # Temurning o'zi ham hisob
	return n

func yur(dt: float) -> void:
	match ish:
		"och":
			var n := _sana(joyi, 15.0)
			var toxta: bool = n[0] > n[1]
			if not toxta:
				joyi = joyi.move_toward(oxir, 1.55 * dt)
				faza = fmod(faza + dt * Jangchilar.tort("tuya", 1.55, 3.0), 64.0)
			ulush = clampf(ulush + dt * (0.14 if toxta else -0.05), 0.0, 1.0)
		"suv":
			var n := _sana(joyi, 17.0)
			ulush = clampf(ulush + dt * (0.1 if n[0] > n[1] else -0.06 if n[1] > n[0] else 0.0), 0.0, 1.0)
		"otish":
			for i in 3:
				if jon[i] <= 0.0: continue
				var p := Vector2(mn[i].position.x, mn[i].position.z)
				var n := _sana(p, 7.5)
				if n[1] > n[0]:
					jon[i] -= minf(6.0, n[1]) * 2.2 * dt
					if randf() < dt * 5.0: j.tut.qosh(mn[i].position + Vector3(randf_range(-2, 2), randf_range(1, 4), 0), Vector3(0, 1.6, 0), 2.6, 0.6, 3.2, Color(0.28, 0.27, 0.26, 0.55))
					if jon[i] <= 0.0:
						mn[i].scale = Vector3(1, 0.35, 1)
						j._tutun(p, 2.5)
						O.chal("tosh", 0.9, 0.8)
						Yer.alanga(j, mn[i].position, 1.9)
						j.hud.xabar("Manjaniq yondi!", false)
			if j.kadr % 120 == 0: # jangdan chetda qolgan guruhlar manjaniqqa intiladi
				var t := jon.find(jon.max())
				for g in j.guruh: if g.tomon == 1 and g.tirik and g.hol == "kut" and g.tur != "kamonchi": j._yubor(g, Vector2(mn[t].position.x, mn[t].position.z))

func chiz(kp: Vector2) -> void:
	if ish != "och": return
	var f := (oxir - joyi).normalized()
	for i in TUYA:
		var p := joyi - f * 4.4 * i + f.orthogonal() * sin(i * 2.3) * 0.6
		j.jch.chiz("tuya0", Jangchilar.daraja(p.distance_to(kp)), p.x, j.yer.bal(p.x, p.y), p.y, atan2(-f.x, -f.y), 1.0, 0.0, 0.0, 0.8 + i * 0.07, faza + i * 0.37, 1.0 if ulush <= 0.0 else 0.0, 0.0, -1.0)

func holat() -> int: # 1 uddalandi, -1 boy berildi, 0 davom etyapti
	if ish == "otish":
		if jon.max() <= 0.0: return -1
		return 1 if j.kuch(1) <= 0.0 else 0
	if ulush >= 1.0 or j.kuch(1) <= 0.0: return 1
	if ish == "och" and joyi.distance_to(oxir) < 5.0: return -1
	return 0

func matn() -> String:
	match ish:
		"och": return "Karvon darvozaga yetishiga %d m" % int(joyi.distance_to(oxir))
		"suv": return "Suv boshini ushlab turing"
	return "Butun manjaniqlar: %d" % jon.filter(func(x): return x > 0.0).size()
func ulushi() -> float: return ulush if ish != "otish" else (jon[0] + jon[1] + jon[2]) / 300.0
