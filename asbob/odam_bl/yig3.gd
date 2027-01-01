extends SceneTree
# yig3.gd -- <chiq3> <loyiha model/odam papkasi> nom...: Blender chiqargan odamlarni .res ga yig'adi (suyak, harakat, asos, boy eski .res dan)
func olch(d: String, nom: String) -> Array[ArrayMesh]:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(d + "/%s.json" % nom))
	var b := FileAccess.get_file_as_bytes(d + "/%s.bin" % nom)
	var l: Array[ArrayMesh] = []
	var o := 0
	for q: Array in j.lod:
		var n := int(q[0])
		var v := func(k: int) -> PackedVector3Array:
			var p := b.slice(o + k, o + k + n * 12).to_float32_array()
			var r := PackedVector3Array()
			for i in n: r.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]))
			return r
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v.call(0)
		a[Mesh.ARRAY_NORMAL] = v.call(n * 12)
		a[Mesh.ARRAY_TANGENT] = b.slice(o + n * 24, o + n * 40).to_float32_array()
		var u := b.slice(o + n * 40, o + n * 48).to_float32_array()
		var uv := PackedVector2Array()
		for i in n: uv.append(Vector2(u[i * 2], u[i * 2 + 1]))
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_CUSTOM0] = b.slice(o + n * 48, o + n * 52)
		a[Mesh.ARRAY_CUSTOM1] = b.slice(o + n * 52, o + n * 56)
		o += n * 56
		a[Mesh.ARRAY_INDEX] = b.slice(o, o + int(q[1]) * 4).to_int32_array()
		o += int(q[1]) * 4
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		l.append(m)
	return l

func _init() -> void:
	var q := OS.get_cmdline_user_args()
	for nom in q.slice(1):
		var eski: ArrayMesh = ResourceLoader.load("res://model/odam/%s.res" % nom, "", ResourceLoader.CACHE_MODE_IGNORE)
		var l := olch(q[0], nom)
		var r := l[0]
		for k in ["suyak", "asos", "klip", "boy"]: r.set_meta(k, eski.get_meta(k))
		r.set_meta("lod", [l[1], l[2], l[3]])
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(q[0] + "/%s.json" % nom))
		var x := FileAccess.get_file_as_bytes(q[0] + "/%s_m.bin" % nom)
		x.resize(ceili(x.size() / 4096.0) * 4096)
		r.set_meta("kozy", j.kozy)
		r.set_meta("mn", Vector2i(j.mim[0], j.mim[1]))
		r.set_meta("mk", PackedVector2Array(range(j.mk.size()).map(func(i: int) -> Vector2: return Vector2(j.mk[i], j.mnk[i]))))
		r.set_meta("mim", ImageTexture.create_from_image(Image.create_from_data(1024, x.size() / 4096, false, Image.FORMAT_RGBA8, x)))
		print(nom, " ", error_string(ResourceSaver.save(r, "res://model/odam/%s.res" % nom, ResourceSaver.FLAG_COMPRESS)), " ", r.get_aabb(), " ", j.lod, " mim ", j.mim)
	quit()
