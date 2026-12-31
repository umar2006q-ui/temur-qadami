extends SceneTree
# temur.res -> <papka>/t.bin, t.json (zirh.py uchun)
func _init() -> void:
	var d: String = OS.get_cmdline_user_args()[0]
	var m: ArrayMesh = load("res://model/odam/temur.res")
	var a := m.surface_get_arrays(0)
	var f := FileAccess.open(d + "/t.bin", FileAccess.WRITE)
	f.store_buffer(a[0].to_byte_array())
	f.store_buffer(a[Mesh.ARRAY_CUSTOM0])
	f.store_buffer(a[Mesh.ARRAY_CUSTOM1])
	FileAccess.open(d + "/t.json", FileAccess.WRITE).store_string(JSON.stringify({"n": a[0].size(), "asos": Array(m.get_meta("asos")).map(func(v): return [v.x, v.y, v.z])}))
	quit()
