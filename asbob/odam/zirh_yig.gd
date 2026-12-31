extends SceneTree
# <papka>/z.bin -> model/odam/zirh.res: suyak va harakatlari temur.res niki
func _init() -> void:
	var d: String = OS.get_cmdline_user_args()[0]
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(d + "/z.json"))
	var b := FileAccess.get_file_as_bytes(d + "/z.bin")
	var n := int(j.n)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var v3 := func(o: int) -> PackedVector3Array:
		var p := b.slice(o, o + n * 12).to_float32_array()
		var r := PackedVector3Array()
		for i in n: r.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]))
		return r
	a[Mesh.ARRAY_VERTEX] = v3.call(0)
	a[Mesh.ARRAY_NORMAL] = v3.call(n * 12)
	a[Mesh.ARRAY_TANGENT] = b.slice(n * 24, n * 40).to_float32_array()
	var u := b.slice(n * 40, n * 48).to_float32_array()
	var uv := PackedVector2Array()
	for i in n: uv.append(Vector2(u[i * 2], u[i * 2 + 1]))
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_CUSTOM0] = b.slice(n * 48, n * 52)
	a[Mesh.ARRAY_CUSTOM1] = b.slice(n * 52, n * 56)
	a[Mesh.ARRAY_INDEX] = b.slice(n * 56, n * 56 + int(j.i) * 4).to_int32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	print("zirh.res ", ResourceSaver.save(m, "res://model/odam/zirh.res", ResourceSaver.FLAG_COMPRESS), " ", m.get_aabb())
	quit()
