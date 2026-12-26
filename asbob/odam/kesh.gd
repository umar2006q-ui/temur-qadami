extends SceneTree
# Modellarning uchburchak va nuqta tartibini videokarta keshiga moslaydi: ko'rinishi bir xil, har nuqta kamroq marta hisoblanadi.
# yig.gd dan keyin: godot --headless --script asbob/odam/kesh.gd (qayta ishga tushirsa zarari yo'q)
func _init() -> void:
	for f in DirAccess.get_files_at("res://model/odam"):
		if not f.ends_with(".res"): continue
		if OS.get_cmdline_user_args() and not f.get_basename() in OS.get_cmdline_user_args(): continue
		var yol := "res://model/odam/" + f
		var m: ArrayMesh = load(yol)
		var h := f
		for l: ArrayMesh in [m] + m.get_meta("lod"):
			var eski := l.surface_get_arrays(0)
			var mn: Vector2i = m.get_meta("mn", Vector2i.ZERO) if l == m else Vector2i.ZERO
			var t := tartibla(l, mn)
			if mn.x: m.set_meta("mim", mimika(m.get_meta("mim"), mn, t))
			var yangi := l.surface_get_arrays(0)
			assert(uch(eski) == uch(yangi), "model o'zgarib ketdi: " + f)
			h += "  %.2f->%.2f" % [marta(eski[Mesh.ARRAY_INDEX]), marta(yangi[Mesh.ARRAY_INDEX])]
		print(h, " ", error_string(ResourceSaver.save(m, yol, ResourceSaver.FLAG_COMPRESS)))
	quit()

static func tartibla(m: ArrayMesh, mn: Vector2i) -> PackedInt32Array: # mn: mimikali nuqtalar oldinda qoladi, shader ularni raqamidan biladi
	var a := m.surface_get_arrays(0)
	var n: int = a[Mesh.ARRAY_VERTEX].size()
	var st := SurfaceTool.new()
	var faqat := []
	faqat.resize(Mesh.ARRAY_MAX)
	faqat[Mesh.ARRAY_VERTEX] = a[Mesh.ARRAY_VERTEX]
	faqat[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
	st.create_from_arrays(faqat)
	st.optimize_indices_for_cache()
	var ix: PackedInt32Array = st.commit_to_arrays()[Mesh.ARRAY_INDEX]
	var yangi := PackedInt32Array() # eski nuqta -> yangi o'rni: ishlatilish tartibida
	yangi.resize(n)
	yangi.fill(-1)
	var eski := PackedInt32Array()
	for i in ix.size():
		if yangi[ix[i]] < 0:
			yangi[ix[i]] = eski.size()
			eski.append(ix[i])
		ix[i] = yangi[ix[i]]
	for i in n: if yangi[i] < 0: eski.append(i)
	if mn.x:
		var e := Array(eski)
		eski = PackedInt32Array(e.filter(func(i: int) -> bool: return i < mn.y) + e.filter(func(i: int) -> bool: return i >= mn.y and i < mn.x) + e.filter(func(i: int) -> bool: return i >= mn.x))
		var y2 := PackedInt32Array()
		y2.resize(n)
		for i in n: y2[eski[i]] = i
		for i in ix.size(): ix[i] = y2[e[ix[i]]]
	var s: Array = m.get("_surfaces")
	var q: Dictionary = s[0]
	assert(s.size() == 1 and q.vertex_count == n and not q.has("lods") and not q.has("blend_shapes"))
	var v: PackedByteArray = q.vertex_data
	var np := RenderingServer.mesh_surface_get_format_vertex_stride(q.format, n)
	var nn := RenderingServer.mesh_surface_get_format_normal_tangent_stride(q.format, n)
	assert(v.size() == n * (np + nn))
	q.vertex_data = _kochir(v.slice(0, n * np), np, eski) + _kochir(v.slice(n * np), nn, eski)
	q.attribute_data = _kochir(q.attribute_data, RenderingServer.mesh_surface_get_format_attribute_stride(q.format, n), eski)
	var b := PackedByteArray()
	var en: int = q.index_data.size() / ix.size()
	b.resize(q.index_data.size())
	for i in ix.size():
		if en == 2: b.encode_u16(i * 2, ix[i])
		else: b.encode_u32(i * 4, ix[i])
	q.index_data = b
	m.set("_surfaces", s)
	return eski

static func mimika(t: ImageTexture, mn: Vector2i, eski: PackedInt32Array) -> ImageTexture: # nuqtalar bilan birga ularning siljishlari ham ko'chadi
	var im := t.get_image()
	var a := im.get_data().to_int32_array()
	var b := a.duplicate()
	for k in 28:
		for i in mn.x: b[k * mn.x + i] = a[k * mn.x + eski[i]]
		for i in mn.y: b[28 * mn.x + k * mn.y + i] = a[28 * mn.x + k * mn.y + eski[i]]
	return ImageTexture.create_from_image(Image.create_from_data(im.get_width(), im.get_height(), false, im.get_format(), b.to_byte_array()))

static func _kochir(b: PackedByteArray, en: int, eski: PackedInt32Array) -> PackedByteArray:
	assert(b.size() == en * eski.size())
	var r := PackedByteArray()
	for i in eski: r.append_array(b.slice(i * en, i * en + en))
	return r

static func uch(a: Array) -> Array: # uchburchaklar mazmuni bilan, tartibsiz: oldingi va keyingi model tengligini tekshirish uchun
	var kod := []
	for i in a[Mesh.ARRAY_VERTEX].size():
		kod.append(hash([a[Mesh.ARRAY_VERTEX][i], a[Mesh.ARRAY_NORMAL][i], a[Mesh.ARRAY_TANGENT].slice(i * 4, i * 4 + 4), a[Mesh.ARRAY_TEX_UV][i], a[Mesh.ARRAY_CUSTOM0].slice(i * 4, i * 4 + 4), a[Mesh.ARRAY_CUSTOM1].slice(i * 4, i * 4 + 4)]))
	var r := []
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in range(0, ix.size(), 3): r.append([kod[ix[i]], kod[ix[i + 1]], kod[ix[i + 2]]])
	r.sort()
	return r

static func marta(ix: PackedInt32Array) -> float: # bitta uchburchakka necha nuqta hisoblanadi (16 talik kesh)
	var kirgan := {}
	var n := 0
	for i in ix:
		if n - kirgan.get(i, -99) > 16:
			kirgan[i] = n
			n += 1
	return n / (ix.size() / 3.0)
