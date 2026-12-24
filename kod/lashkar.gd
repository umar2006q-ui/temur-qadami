extends Node3D
# Katta jang: maydon atrofida turgan va qanotlarda urishayotgan minglab otliq. Har to'rtburchakda 10 kishi (shader/lashkar.gdshader).
# Natijani maydondagi jang hal qiladi: saflar o'sha tomonning kuchiga qarab siyraklashadi, yengilgan tomon qochadi.
const Siqiq = preload("res://kod/siqiq.gd")
const TOP := 14.0 * 0.85
const QATOR := 7.6
const H = preload("res://kod/holat.gd")
var j: Node3D
var blok: Array[Dictionary] = []
var navbat := 0

func _ready() -> void:
	for tm in 2:
		var jami: int = j.dushman_jami if tm else H.jami()
		var n := int((jami - jami / j.bir) / 10.0) # nechta to'p
		var y := 1.0 if tm == 0 else -1.0 # biz +z tomonda
		if j.qm and tm == 1: continue # himoyachilar shahar ichida
		var joylar := [[-172.0, 62.0], [172.0, 62.0], [-172.0, 112.0], [172.0, 112.0], [-62.0, 138.0], [62.0, 138.0], [-172.0, 162.0], [172.0, 162.0], [-62.0, 190.0], [62.0, 190.0], [-250.0, 80.0], [250.0, 80.0]]
		if j.qm: joylar = [[-62.0, 132.0], [62.0, 132.0], [-172.0, 100.0], [172.0, 100.0], [-62.0, 182.0], [62.0, 182.0], [-172.0, 150.0], [172.0, 150.0]]
		var sig := 8 * 6 # bir safda 8 to'p, 6 qator: 480 kishi
		var kerak := mini(joylar.size(), ceili(n / float(sig)))
		for i in kerak: _blok(tm, Vector2(joylar[i][0], joylar[i][1] * y), mini(sig, ceili(n / float(kerak))), absf(joylar[i][0]) > 110.0 and not j.qm)

func _blok(tm: int, p: Vector2, n: int, qanot: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(14, 7)
	mm.mesh = q
	mm.instance_count = n
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/lashkar.gdshader")
	m.set_shader_parameter("rasm", Siqiq.rasm("lashkar.png"))
	m.set_shader_parameter("jamoa", float(tm))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-70, -30, -50), Vector3(140, 70, 100))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var g = j.Guruh.new()
	g.rang = tm
	j._bayroq(g)
	var b := {"tm": tm, "p": p, "uy": p, "yon": 0.0 if tm == 0 else PI, "n": n, "mi": mi, "mat": m, "qanot": qanot, "hol": "kut", "bayroq": g.bayroq, "xos": randf(), "tez": 0.0}
	for i in n: mm.set_instance_custom_data(i, Color(randf(), 0, 0, 0))
	blok.append(b)
	_yerga(b)

func _yerga(b: Dictionary) -> void: # har to'pni o'z joyidagi yer balandligiga qo'yadi
	b.mi.position = Vector3(b.p.x, 0, b.p.y)
	b.mi.rotation.y = b.yon
	var c := cos(b.yon)
	var s := sin(b.yon)
	var mm: MultiMesh = b.mi.multimesh
	for i in b.n:
		var x: float = ((i % 8) - 3.5) * TOP + sin(i * 9.1 + b.xos * 20.0) * 1.6
		var z: float = (int(i / 8.0) - 2.5) * QATOR + cos(i * 5.3) * 1.4
		if b.hol == "urush": # saflar aralashib ketadi
			x += sin(j.vaqt * 0.7 + i * 2.3) * 5.0
			z += cos(j.vaqt * 0.9 + i * 1.7) * 6.0
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(x, j.yer.bal(b.p.x + x * c + z * s, b.p.y - x * s + z * c), z)))
	b.bayroq.position = Vector3(b.p.x, j.yer.bal(b.p.x, b.p.y), b.p.y)

func yur(dt: float) -> void:
	var k := [j.kuch(0), j.kuch(1)]
	var olga: bool = j.vaqt > 25.0 or j.guruh.any(func(g): return g.tomon == 0 and g.hol in ["hujum", "yol", "ergash"])
	for b: Dictionary in blok:
		var y := 1.0 if b.tm == 0 else -1.0
		var tugadi: bool = j.bosqich == "tamom" or k[b.tm] < 0.22
		if tugadi and b.hol != "qoch" and k[b.tm] <= k[1 - b.tm]: b.hol = "qoch"
		var m: Vector2 = b.p
		match b.hol:
			"kut":
				if b.qanot and j.bosqich == "jang" and j.vaqt > 3.0 + b.xos * 3.0 + absf(b.uy.y) * 0.04 and (olga or b.tm == 1): b.hol = "yur"
			"yur":
				m = Vector2(b.uy.x, y * (15.0 + (absf(b.uy.y) - 62.0) * 0.55)) # orqadagilar oldingilar ortiga keladi
				if b.p.distance_to(m) < 1.0: b.hol = "urush" if absf(b.uy.y) < 90.0 else "kut2"
			"urush":
				m = Vector2(b.uy.x + sin(j.vaqt * 0.13 + b.xos * 9.0) * 7.0, y * 12.0 + (k[1] - k[0]) * 45.0) # kuchlisi siqib boradi
				if randf() < dt * 0.35 and not j.tepa: j._tutun(b.p + Vector2(randf_range(-40, 40), -y * 10.0), 4.0)
			"qoch":
				m = b.p + Vector2(signf(b.uy.x) * 0.35, y) * 40.0
				if absf(b.p.y) > 270.0: b.mi.hide()
		var tz: float = {"yur": 9.0, "urush": 3.0, "qoch": 12.0}.get(b.hol, 0.0)
		var d: Vector2 = m - b.p
		b.p += d.limit_length(tz * dt)
		if b.hol == "qoch": b.yon = lerp_angle(b.yon, atan2(-d.x, -d.y), minf(1.0, dt * 2.0))
		b.mat.set_shader_parameter("tez", 1.0 if b.hol in ["yur", "urush", "qoch"] and dt > 0.0 else 0.0)
		b.mi.multimesh.visible_instance_count = ceili(b.n * lerpf(0.25, 1.0, k[b.tm]))
		b.mi.position = Vector3(b.p.x, b.mi.position.y, b.p.y)
		b.bayroq.visible = b.mi.visible
	navbat = (navbat + 1) % maxi(1, blok.size())
	if blok.size() and blok[navbat].hol in ["yur", "urush", "qoch"]: _yerga(blok[navbat])
