extends SceneTree
# Uzoqdan ko'rinadigan modellar (2- va 3-daraja, Temurda 1- ham): "ol" .res dan nuqtalarni chiqaradi, "qoy" asbob/odam/uzoq.py natijasini qaytaradi.
# godot --headless --script asbob/odam/uzoq.gd -- ol|qoy <papka>
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for f in DirAccess.get_files_at("res://model/odam"):
		if not f.ends_with(".res"): continue
		var m: ArrayMesh = load("res://model/odam/" + f)
		var L: Array = [m] + m.get_meta("lod")
		var y := a[1] + "/" + f.get_basename()
		if a[0] == "ol":
			for u in 4:
				var q: Array = L[u].surface_get_arrays(0)
				var b: PackedByteArray = q[Mesh.ARRAY_VERTEX].to_byte_array()
				for k: PackedByteArray in [q[Mesh.ARRAY_NORMAL].to_byte_array(), q[Mesh.ARRAY_TANGENT].to_byte_array(), q[Mesh.ARRAY_TEX_UV].to_byte_array(), q[Mesh.ARRAY_CUSTOM0], q[Mesh.ARRAY_CUSTOM1], q[Mesh.ARRAY_INDEX].to_byte_array()]: b.append_array(k)
				var fa := FileAccess.open("%s_%d.ol" % [y, u], FileAccess.WRITE)
				fa.store_32(q[Mesh.ARRAY_VERTEX].size())
				fa.store_buffer(b)
			continue
		var h := f
		for u in range(1, 4):
			if not FileAccess.file_exists("%s_%d.qoy" % [y, u]): continue
			var b := FileAccess.get_file_as_bytes("%s_%d.qoy" % [y, u]) # manba darajasi, nuqtalar (manbadagi raqami), uchburchaklar
			var n := b.decode_s32(4)
			var q: Array = L[b.decode_s32(0)].surface_get_arrays(0)
			var v := b.slice(8, 8 + n * 4).to_int32_array()
			var c := []
			c.resize(Mesh.ARRAY_MAX)
			var p := PackedVector3Array()
			var nr := PackedVector3Array()
			var uv := PackedVector2Array()
			var tg := PackedFloat32Array()
			var c0 := PackedByteArray()
			var c1 := PackedByteArray()
			for i in v:
				p.append(q[Mesh.ARRAY_VERTEX][i])
				nr.append(q[Mesh.ARRAY_NORMAL][i])
				uv.append(q[Mesh.ARRAY_TEX_UV][i])
				tg.append_array(q[Mesh.ARRAY_TANGENT].slice(i * 4, i * 4 + 4))
				c0.append_array(q[Mesh.ARRAY_CUSTOM0].slice(i * 4, i * 4 + 4))
				c1.append_array(q[Mesh.ARRAY_CUSTOM1].slice(i * 4, i * 4 + 4))
			c[Mesh.ARRAY_VERTEX] = p
			c[Mesh.ARRAY_NORMAL] = nr
			c[Mesh.ARRAY_TANGENT] = tg
			c[Mesh.ARRAY_TEX_UV] = uv
			c[Mesh.ARRAY_CUSTOM0] = c0
			c[Mesh.ARRAY_CUSTOM1] = c1
			c[Mesh.ARRAY_INDEX] = b.slice(8 + n * 4).to_int32_array()
			var r := ArrayMesh.new()
			r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, c, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
			h += "  %d: %d->%d" % [u, L[u].surface_get_array_index_len(0) / 3, c[Mesh.ARRAY_INDEX].size() / 3]
			L[u] = r
		m.set_meta("lod", [L[1], L[2], L[3]])
		print(h, " ", error_string(ResourceSaver.save(m, "res://model/odam/" + f, ResourceSaver.FLAG_COMPRESS)))
	quit()
