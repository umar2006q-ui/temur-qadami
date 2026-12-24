extends Node3D
# Ochiq dunyoda uzun qo'shin ustuni: to'rtburchaklarda 10 tadan otliq (shader/lashkar.gdshader). Yaqindagilar to'liq model bo'lib chiziladi (kod/dunyo.gd).
const Siqiq = preload("res://kod/siqiq.gd")
const Olam = preload("res://kod/olam.gd")
const KOP := 150
var mm: Array[MultiMesh] = []
var mat: Array[ShaderMaterial] = []
var n := [0, 0]
var iz: Array[Vector2] = [] # Temur yurgan yo'l: ustun aynan shu izdan keladi

func _ready() -> void:
	for t in 2:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_custom_data = true
		var q := QuadMesh.new()
		q.size = Vector2(14, 7)
		m.mesh = q
		m.instance_count = KOP
		m.visible_instance_count = 0
		var s := ShaderMaterial.new()
		s.shader = preload("res://shader/lashkar.gdshader")
		s.set_shader_parameter("rasm", Siqiq.rasm("lashkar.png"))
		s.set_shader_parameter("jamoa", float(t))
		s.set_shader_parameter("yaqin", 15.0)
		for i in KOP: m.set_instance_custom_data(i, Color(fmod(i * 0.377, 1.0), 0, 0, 0))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = m
		mi.material_override = s
		mi.custom_aabb = AABB(Vector3(-15000, -100, -12000), Vector3(38000, 500, 21000))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mm.append(m)
		mat.append(s)

func boshla() -> void: n = [0, 0]

func top(t: int, p: Vector2, yon: float) -> void:
	if n[t] >= KOP: return
	mm[t].set_instance_transform(n[t], Transform3D(Basis(Vector3.UP, yon), Vector3(p.x, Olam.bal(p.x, p.y), p.y)))
	n[t] += 1

func ozimniki(tp: Vector2, yon: float, kishi: int, tez: float) -> void: # Temur ortidagi asosiy qo'shin
	if iz.is_empty() or iz[-1].distance_to(tp) > 300.0: # sahna boshida yoki ko'chganda: to'g'ri orqada
		iz.clear()
		for i in range(70, -1, -1): iz.append(tp + Vector2(sin(yon), cos(yon)) * i * 6.0)
	if iz[-1].distance_to(tp) > 6.0:
		iz.append(tp)
		if iz.size() > 72: iz.pop_front()
	var k := mini(KOP, ceili((kishi - 24) / 10.0))
	for i in k:
		var o := iz.size() - 1 - (42.0 - iz[-1].distance_to(tp) + int(i / 3.0) * 7.6) / 6.0 # iz bo'ylab orqaga
		if o < 1.0: break
		var a := iz[int(o)]
		var b := iz[mini(int(o) + 1, iz.size() - 1)]
		var f := (iz[mini(int(o) + 2, iz.size() - 1)] - iz[maxi(int(o) - 1, 0)]).normalized()
		if f == Vector2.ZERO: f = Vector2(-sin(yon), -cos(yon))
		top(0, a.lerp(b, o - int(o)) + f.orthogonal() * ((i % 3) - 1) * 13.0, atan2(-f.x, -f.y))
	mat[0].set_shader_parameter("tez", 1.0 if tez > 1.0 else 0.0)

func tugat() -> void:
	for t in 2: mm[t].visible_instance_count = n[t]
