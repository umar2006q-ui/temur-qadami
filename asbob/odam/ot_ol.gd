extends SceneTree
# ot.res <-> sonlar. godot --headless --script asbob/odam/ot_ol.gd -- ol <res> <papka>  |  yoz <asl res> <papka> <chiqish res>  (orasida asbob/odam/ot_yangi.py)
const KEY := {0: "p", 1: "n", 2: "t", 4: "u", 6: "c0", 7: "c1", 12: "i"}
func _initialize() -> void:
	var q := OS.get_cmdline_user_args()
	var m: ArrayMesh = load(q[1])
	var l: Array = [m] + m.get_meta("lod")
	if q[0] == "ol":
		for k in l.size():
			var a: Array = l[k].surface_get_arrays(0)
			print(k, " format ", l[k].surface_get_format(0), " ", range(13).map(func(i): return a[i].size() if a[i] != null else 0))
			for i: int in KEY: if a[i] != null: _yoz("%s/%d_%s.bin" % [q[2], k, KEY[i]], a[i] if a[i] is PackedByteArray else a[i].to_byte_array())
		quit()
		return
	var y := []
	for k in l.size():
		var a: Array = l[k].surface_get_arrays(0)
		for i: int in KEY:
			if a[i] == null: continue
			var b := FileAccess.get_file_as_bytes("%s/%d_%s.bin" % [q[2], k, KEY[i]])
			var f := b.to_float32_array()
			match i:
				0, 1:
					var v := PackedVector3Array()
					for e in range(0, f.size(), 3): v.append(Vector3(f[e], f[e + 1], f[e + 2]))
					a[i] = v
				4:
					var v := PackedVector2Array()
					for e in range(0, f.size(), 2): v.append(Vector2(f[e], f[e + 1]))
					a[i] = v
				2: a[i] = f
				12: a[i] = b.to_int32_array()
				_: a[i] = b
		var n := ArrayMesh.new()
		n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, l[k].surface_get_format(0) & ~((1 << 13) - 1))
		y.append(n)
	for e in m.get_meta_list(): if e != "lod": y[0].set_meta(e, m.get_meta(e))
	y[0].set_meta("lod", y.slice(1))
	print("yozildi ", ResourceSaver.save(y[0], q[3], ResourceSaver.FLAG_COMPRESS))
	quit()
func _yoz(f: String, b: PackedByteArray) -> void: FileAccess.open(f, FileAccess.WRITE).store_buffer(b)
