extends SceneTree
# g/<nom>.bin (asbob/odam/bitta.py) -> model/odam/<nom>.res. godot --headless --script asbob/odam/yig.gd -- <g papka>
func _init() -> void:
	var g: String = OS.get_cmdline_user_args()[0]
	for f in DirAccess.get_files_at(g):
		if not f.ends_with(".json"): continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(g + "/" + f))
		var b := FileAccess.get_file_as_bytes(g + "/" + d.nom + ".bin")
		var o := 0
		var l: Array[ArrayMesh] = []
		for q: Array in d.lod:
			var n := int(q[0])
			var a := []
			a.resize(Mesh.ARRAY_MAX)
			var p := b.slice(o, o + n * 12).to_float32_array()
			var nr := b.slice(o + n * 12, o + n * 24).to_float32_array()
			var u := b.slice(o + n * 40, o + n * 48).to_float32_array()
			var v3 := PackedVector3Array()
			var n3 := PackedVector3Array()
			var u2 := PackedVector2Array()
			for i in n:
				v3.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]))
				n3.append(Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2]))
				u2.append(Vector2(u[i * 2], u[i * 2 + 1]))
			a[Mesh.ARRAY_VERTEX] = v3
			a[Mesh.ARRAY_NORMAL] = n3
			a[Mesh.ARRAY_TANGENT] = b.slice(o + n * 24, o + n * 40).to_float32_array()
			a[Mesh.ARRAY_TEX_UV] = u2
			a[Mesh.ARRAY_CUSTOM0] = b.slice(o + n * 48, o + n * 52)
			a[Mesh.ARRAY_CUSTOM1] = b.slice(o + n * 52, o + n * 56)
			o += n * 56
			a[Mesh.ARRAY_INDEX] = b.slice(o, o + int(q[1]) * 4).to_int32_array()
			o += int(q[1]) * 4
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
			l.append(m)
		var h := int(d.suyak) * 2
		var im := Image.create_from_data(int(d.eni), h, false, Image.FORMAT_RGBAH, b.slice(o))
		var z := PackedVector3Array()
		for i in 32: z.append(Vector3(d.asos[i * 3], d.asos[i * 3 + 1], d.asos[i * 3 + 2]) if i * 3 < d.asos.size() else Vector3.ZERO)
		var r := l[0]
		r.set_meta("lod", [l[1], l[2], l[3]])
		r.set_meta("suyak", ImageTexture.create_from_image(im))
		r.set_meta("asos", z)
		r.set_meta("klip", d.klip)
		r.set_meta("boy", d.boy)
		if d.has("mim"): # mimika: 28 kanal x nuqta siljishi, keyin normal o'zgarishi (rig.py yoz)
			var x := FileAccess.get_file_as_bytes(g + "/" + d.nom + "_m.bin")
			r.set_meta("kozy", d.kozy)
			r.set_meta("mn", Vector2i(d.mim[0], d.mim[1]))
			r.set_meta("mk", PackedVector2Array(range(d.mk.size()).map(func(i: int) -> Vector2: return Vector2(d.mk[i], d.mnk[i]))))
			r.set_meta("mim", rasm(x))
		print(d.nom, " ", error_string(ResourceSaver.save(r, "res://model/odam/%s.res" % d.nom, ResourceSaver.FLAG_COMPRESS)))
	quit()

static func rasm(x: PackedByteArray) -> ImageTexture:
	x.resize(ceili(x.size() / 4096.0) * 4096)
	return ImageTexture.create_from_image(Image.create_from_data(1024, x.size() / 4096, false, Image.FORMAT_RGBA8, x))
