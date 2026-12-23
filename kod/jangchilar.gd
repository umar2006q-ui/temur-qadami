extends Node3D
# Ko'p jangchini MultiMesh bilan chizadi: yaqindagilar batafsil, uzoqdagilar soddaroq modelda
const M := {
	"otliq": [preload("res://model/otliq.glb"), preload("res://model/otliq_uzoq.glb")],
	"kamonchi": [preload("res://model/kamonchi.glb"), preload("res://model/kamonchi_uzoq.glb")],
	"temur": [preload("res://model/temur.glb"), null],
}
const RANG := {0: Color(0.07, 0.16, 0.42), 1: Color(0.46, 0.07, 0.05), 2: Color(0.08, 0.3, 0.16)}
const YAQIN := 38.0
var qat := {} # kalit -> [MultiMesh, bufer, soni]

func qosh(tur: String, rang: int, sigim: int, namlik: float) -> void:
	for u in 2:
		if not M[tur][u]: continue
		var sah: Node = M[tur][u].instantiate()
		var mesh: Mesh = sah.find_children("*", "MeshInstance3D", true, false)[0].mesh
		sah.free()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = sigim
		mm.visible_instance_count = 0
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shader/jangchi.gdshader")
		mat.set_shader_parameter("jamoa", RANG[rang])
		mat.set_shader_parameter("namlik", namlik)
		mat.set_shader_parameter("kamonchi", 1.0 if tur == "kamonchi" else 0.0)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mat
		mi.custom_aabb = AABB(Vector3(-160, -20, -160), Vector3(320, 80, 320))
		if u == 1: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		var b := PackedFloat32Array()
		b.resize(sigim * 20)
		qat["%s%d%d" % [tur, rang, u]] = [mm, b, 0]

func boshla() -> void:
	for q: Array in qat.values(): q[2] = 0

func chiz(kalit: String, uzoq: bool, x: float, y: float, z: float, yon: float, olcham: float, qx: float, qz: float,
		rang: float, faza: float, tez: float, zarba: float, olim: float) -> void:
	var q: Array = qat[kalit + ("1" if uzoq else "0")]
	var o: int = q[2] * 20
	var b: PackedFloat32Array = q[1]
	if o >= b.size(): return
	q[2] += 1
	var c := cos(yon) * olcham
	var s := sin(yon) * olcham
	b[o] = c
	b[o + 2] = s
	b[o + 3] = x
	b[o + 4] = c * qx - s * qz # yer qiyaligi
	b[o + 5] = olcham
	b[o + 6] = s * qx + c * qz
	b[o + 7] = y
	b[o + 8] = -s
	b[o + 10] = c
	b[o + 11] = z
	b[o + 12] = rang
	b[o + 13] = rang
	b[o + 14] = rang
	b[o + 15] = 1.0
	b[o + 16] = faza
	b[o + 17] = tez
	b[o + 18] = zarba
	b[o + 19] = olim

func tugat() -> void:
	for q: Array in qat.values():
		q[0].buffer = q[1]
		q[0].visible_instance_count = q[2]
