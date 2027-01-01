extends MultiMeshInstance3D
# Dalada don cho'qiydigan qarg'alar: ot yaqinlashsa gurillab uchadi, aylanib uzoqroqqa qo'nadi. Osmonda bitta burgut aylanadi
const Olam = preload("res://kod/olam.gd")
const Yer = preload("res://kod/yer.gd")
const N := 26
var p := PackedVector3Array()
var v := PackedVector3Array()
var f := PackedFloat32Array() # qanot fazasi
var uch := 0.0 # 0 yerda, aks holda uchish vaqti
var joy := Vector2.INF
var sek := 0.0

func _init() -> void:
	var sh := Shader.new()
	sh.code = "shader_type spatial; render_mode cull_disabled, specular_disabled;
void vertex() {
	float o = INSTANCE_CUSTOM.y, s = sign(VERTEX.x), x = UV.x; // ochiqligi
	if (x > 0.0) {
		float a = sin(INSTANCE_CUSTOM.x) * mix(0.0, 0.95, INSTANCE_CUSTOM.z) + 0.12, uchi = max(0.0, x - 0.2) * sin(INSTANCE_CUSTOM.x - 0.9) * 0.6 * INSTANCE_CUSTOM.z;
		vec3 och = vec3(s * x * cos(a), 0.02 + x * sin(a) + uchi, VERTEX.z);
		VERTEX = mix(vec3(s * (0.03 + x * 0.07), 0.035 - x * 0.05, VERTEX.z + x * 0.42), och, o); // yerda qanot yig'iq
	} else VERTEX.y -= (1.0 - o) * smoothstep(-0.08, -0.24, VERTEX.z) * (-0.05 + 0.15 * step(0.75, sin(INSTANCE_CUSTOM.x))); // cho'qiydi
}
void fragment() { ALBEDO = COLOR.rgb * 1.1; ROUGHNESS = 0.55; if (!FRONT_FACING) NORMAL = -NORMAL; }"
	var m := ShaderMaterial.new()
	m.shader = sh
	material_override = m
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = Yer.mesh_ol(preload("res://model/qush.glb")) # asbob/temur_bl/ot_bl.py: uv.x qanot uchiga yaqinlik, rang patlar soyasi (yarim)
	multimesh.instance_count = N + 1
	custom_aabb = Yer.CHEKSIZ
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	for i in N + 1:
		p.append(Vector3.ZERO)
		v.append(Vector3.ZERO)
		f.append(randf() * TAU)
		multimesh.set_instance_color(i, Color(0.035, 0.035, 0.045).lerp(Color(0.16, 0.15, 0.15), randf()) if i < N else Color(0.12, 0.08, 0.05))

func _qon(tp: Vector2, tv: Vector2) -> void: # yo'l oldidagi ochiq joyga
	var y := (tv.angle() if tv.length() > 1.0 else randf() * TAU) + randf_range(-0.7, 0.7)
	var c := tp + Vector2.from_angle(y) * randf_range(55.0, 85.0)
	var t := Olam.tur(c.x, c.y)
	if t.x > 0.05 or t.z > 0.5: return
	joy = c
	uch = 0.0
	for i in N:
		var q := c + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * 6.5
		p[i] = Vector3(q.x, Olam.bal(q.x, q.y) + 0.12, q.y)
		v[i] = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()

func yur(dt: float, tp: Vector2, tv: Vector2, tun: float) -> void:
	sek += dt
	visible = tun < 0.5
	if not visible: return
	if joy == Vector2.INF or joy.distance_to(tp) > 130.0 or uch > 14.0: _qon(tp, tv)
	if joy == Vector2.INF: return
	if uch == 0.0 and joy.distance_to(tp) < 9.0 + tv.length() * 0.9: uch = 0.001
	if uch > 0.0: uch += dt
	var nari := Vector3(joy.x - tp.x, 0, joy.y - tp.y).normalized()
	for i in N:
		var t := uch - (i % 9) * 0.07 # hammasi birdan emas
		var och := smoothstep(0.0, 0.25, t)
		if t > 0.0:
			var ist := (nari * 7.5 + Vector3(sin(i * 2.4) * 2.5, 0, cos(i * 1.7) * 2.5)).rotated(Vector3.UP, sin(t * 0.45 + i * 0.05) * 1.3)
			ist.y = 4.2 * exp(-t * 0.22) + sin(t * 1.7 + i) * 0.5
			v[i] = v[i].move_toward(ist, 9.0 * dt)
			p[i] += v[i] * dt
			f[i] += dt * (30.0 if t < 1.5 else 17.0 + 3.0 * sin(i))
		else: f[i] += dt * (1.6 + (i % 5) * 0.3)
		var d := v[i].normalized()
		multimesh.set_instance_transform(i, Transform3D(Basis.looking_at(d if absf(d.y) < 0.95 else Vector3.FORWARD) , p[i]))
		multimesh.set_instance_custom_data(i, Color(f[i], och, och, 0))
	var a := sek * 0.16 # burgut: qanot qoqmay suzadi
	var bp := Vector3(tp.x + cos(a) * 60.0, 0, tp.y + sin(a) * 60.0)
	bp.y = Olam.bal(tp.x, tp.y) + 46.0 + sin(a * 0.7) * 8.0
	var qoq := smoothstep(0.85, 1.0, sin(sek * 0.5))
	multimesh.set_instance_transform(N, Transform3D(Basis(Vector3.UP, -a + PI) * Basis(Vector3.BACK, -0.3) * Basis.from_scale(Vector3.ONE * 3.6), bp))
	multimesh.set_instance_custom_data(N, Color(sek * 9.0 * qoq, 1.0, qoq * 0.6, 0))
