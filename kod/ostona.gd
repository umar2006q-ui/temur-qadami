extends MeshInstance3D
# Ochiladigan eshik: bor eshik surati ustiga qo'yiladi. Markazi polda, yuzi +z ga qaraydi
const O = preload("res://kod/ovoz.gd")
const Siqiq = preload("res://kod/siqiq.gd")
const T := 0.75 # ochilish vaqti

func _init(en: float, b: float, kun: float, tashqi := false, ochiq := false) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(en, b)
	q.center_offset = Vector3(0, b / 2.0, 0)
	mesh = q
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = preload("res://shader/ostona.gdshader")
	m.set_shader_parameter("yogoch", Siqiq.rasm("s_yogoch.jpg"))
	m.set_shader_parameter("olch", Vector2(en, b))
	m.set_shader_parameter("kun", kun)
	m.set_shader_parameter("tashqi", tashqi)
	m.set_shader_parameter("och", 1.0 if ochiq else 0.0)
	material_override = m

func bur(ochiq: bool) -> Tween:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	if ochiq: O.joyda("eshik", global_position + Vector3.UP, 0.7)
	else: t.tween_interval(0.25)
	t.tween_property(material_override, "shader_parameter/och", 1.0 if ochiq else 0.0, T)
	if not ochiq: t.tween_callback(func(): O.joyda("eshyop", global_position + Vector3.UP, 0.7))
	return t
