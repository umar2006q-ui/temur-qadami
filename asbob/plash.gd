extends SceneTree
# godot --headless --script asbob/plash.gd : gavdaning plashni teshib chiqqan nuqtalari, har holatda (kod/mato.gd)
func _initialize() -> void: _yur.call_deferred()
func _yur() -> void:
	var H = load("res://kod/holat.gd")
	H.s = H.YANGI.duplicate(true)
	var J = load("res://kod/jangchilar.gd")
	var m: ArrayMesh = J.model("temur")
	var ma = J.Mato.new(m)
	var mat := ShaderMaterial.new()
	var V := []
	var g := RandomNumberGenerator.new()
	g.seed = 1
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var v: PackedVector3Array = a[0]
		var c0 = a[Mesh.ARRAY_CUSTOM0]
		var c1 = a[Mesh.ARRAY_CUSTOM1]
		for i in v.size():
			if v[i].z < -0.02 or v[i].y > 1.40: continue
			var ib := []; var w := []
			for k in 4:
				ib.append(int(c0[i * 4 + k]) & (127 if k == 0 else 255) if typeof(c0) == TYPE_PACKED_BYTE_ARRAY else 0)
				w.append(float(c1[i * 4 + k]) / (255.0 if typeof(c1) == TYPE_PACKED_BYTE_ARRAY else 1.0))
			if 17 in ib or 18 in ib or ib[0] in [15, 16]: continue
			if g.randf() < 0.05: V.append([v[i], ib, w])
	for n in DirAccess.get_files_at("res://model/odam"): # malumot/suyak.bin modellar bilan bir xilmi
		if not n.ends_with(".res") or n == "zirh.res": continue
		var mo = load("res://model/odam/" + n)
		var im: Image = mo.get_meta("suyak").get_image().duplicate()
		im.convert(Image.FORMAT_RGBAF)
		if J.Mato.new(mo).S != im.get_data().to_float32_array(): print("XATO: malumot/suyak.bin eski, asbob/suyak.gd ni ishga tushiring: ", n)
	var A: PackedVector3Array = ma.asos
	for x: Array in [["tik", false, 0.0, ""], ["yur", false, 1.5, ""], ["yugur", false, 4.6, ""], ["ottik", true, 0.0, ""], ["otyort", true, 5.0, ""], ["otchop", true, 12.0, ""], ["otyel", true, 20.0, ""], ["otchop", true, 12.0, "", 27], ["otyel", true, 20.0, "", 27], ["yugur", false, 4.6, "", 27], ["gap", false, 0.0, "gap"], ["zarba", false, 0.0, "z"], ["min", false, 0.0, "min"], ["chok", false, 0.0, "chok"], ["otir", false, 0.0, "otir"]]:
		ma.p = PackedVector3Array()
		var faza := 0.0
		var p := Vector3.ZERO
		var son := {}
		var kir := {}
		var eng := {}
		var tez: float = x[2]
		var joyi := {}
		for n in 260:
			var dt := 1.0 / (27.0 if x.size() > 4 else 60.0)
			p.z -= tez * dt
			faza += dt * (J.qadam(tez) if x[1] else J.odam(tez))
			var am := ["", 0.0, 0.0]
			if x[3] and x[3] != "z": am = [x[3], fmod(n / 130.0, 1.0), 1.0]
			ma.yur(dt, Transform3D(Basis(), p), x[1], tez / (7.5 if x[1] else 4.4), faza, fmod(n / 60.0, 1.0) + 0.001 if x[3] == "z" else 0.0, 0.0, am, 0.0, mat, Vector3(1.6, 0, 1.2))
			if n < 100 or n % 8: continue
			var q: PackedVector3Array = mat.get_shader_parameter("plash")
			var ss := {}
			for v in V:
				var r := Vector3.ZERO
				var ws := 0.0
				for k in 4:
					if v[2][k] < 0.01: continue
					var b: int = v[1][k]
					if not ss.has(b): ss[b] = ma.suyak(b)
					r += (ss[b][0] * (v[0] - A[b]) + ss[b][1]) * v[2][k]
					ws += v[2][k]
				r /= ws
				var qism := "qo'l" if v[1][0] in [3, 4, 5, 6, 7, 8] else ("oyoq" if v[1][0] >= 9 else "gavda")
				for i in 7:
					var topildi := false
					for j in 6:
						var a := q[i * 7 + j]; var b := q[i * 7 + j + 1]; var c := q[i * 7 + 7 + j]; var d := q[i * 7 + 8 + j]
						for u in [[a, b, c], [b, d, c]]:
							var bx := Geometry2D.point_is_inside_triangle(Vector2(r.x, r.y), Vector2(u[0].x, u[0].y), Vector2(u[1].x, u[1].y), Vector2(u[2].x, u[2].y))
							if bx:
								var nn: Vector3 = (u[1] - u[0]).cross(u[2] - u[0])
								if absf(nn.z) < 1e-6: continue
								var z: float = u[0].z - (nn.x * (r.x - u[0].x) + nn.y * (r.y - u[0].y)) / nn.z
								var ch: float = (r.z - z) * absf(nn.normalized().z)
								son[qism] = son.get(qism, 0) + 1
								if ch > 0.004:
									kir[qism] = kir.get(qism, 0) + 1
									if ch > eng.get(qism, 0.0): eng[qism] = ch; joyi[qism] = v[0]
								topildi = true
								break
						if topildi: break
					if topildi: break
		var t := "%-7s" % x[0]
		for k in ["gavda", "oyoq", "qo'l"]: t += "  %s %.1f%% (eng %.1f sm, %s)" % [k, 100.0 * kir.get(k, 0) / maxf(1, son.get(k, 0)), eng.get(k, 0.0) * 100, joyi.get(k, "")]
		print(t)
		for k in eng: if (100.0 * kir[k] / son[k] > 12.0 if x[0] == "min" else eng[k] > 0.06): print("XATO: plash ", x[0], " da ", k, " ichiga kirdi")
	var j = J.new() # zirh va to'n bir fazada nafas oladi
	root.add_child(j)
	j.qosh("temurp", 0, 4, 0.0)
	j.zirh = true
	j.boshla()
	j.chiz("temurp0", 0, 0, 0.0, 0, 0.0, 1.0, 0, 0, 0.72, 0.13, 0.0, 0.0, 0.0)
	j.tugat()
	var tin = j.mat.temur.get_shader_parameter("tin_")
	if tin == null or j.mat.zirh.get_shader_parameter("tin_") != tin: print("XATO: zirh to'ndan boshqa fazada")
	j.free()
	quit()
