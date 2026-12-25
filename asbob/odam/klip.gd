extends SceneTree
# Tayyor modellarning faqat harakatlarini yangilaydi: KLIP=<papka> python3 bitta.py <nom> (temur-modeli/quvur ichida), keyin godot --headless --script asbob/odam/klip.gd -- <papka>
func _init() -> void:
	var g: String = OS.get_cmdline_user_args()[0]
	for f in DirAccess.get_files_at(g):
		if not f.ends_with(".json"): continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(g + "/" + f))
		var yol := "res://model/odam/%s.res" % d.nom
		var r: ArrayMesh = load(yol)
		var eski: Image = r.get_meta("suyak").get_image()
		var im := Image.create_from_data(int(d.eni), eski.get_height(), false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes("%s/%s.klip" % [g, d.nom]))
		var farq := {} # eski kliplar qancha o'zgardi (eng katta farq): kutilmagan o'zgarish shu yerda ko'rinadi
		var ek: Array = r.get_meta("klip")
		for i in ek.size():
			var j: int = d.klip.find(ek[i])
			assert(j >= 0, "klip yo'qoldi: " + ek[i])
			var m := 0.0
			for x in 33: for y in im.get_height():
				var c := im.get_pixel(j * 33 + x, y) - eski.get_pixel(i * 33 + x, y)
				m = maxf(m, maxf(maxf(absf(c.r), absf(c.g)), maxf(absf(c.b), absf(c.a))))
			if m > 0.002: farq[ek[i]] = snappedf(m, 0.001)
		var asos: PackedVector3Array = r.get_meta("asos")
		for i in d.asos.size() / 3:
			var p := Vector3(d.asos[i * 3], d.asos[i * 3 + 1], d.asos[i * 3 + 2])
			if not p.is_equal_approx(asos[i]): farq["suyak%d" % i] = (p - asos[i]).snappedf(0.001)
			asos[i] = p
		r.set_meta("asos", asos)
		r.set_meta("suyak", ImageTexture.create_from_image(im))
		r.set_meta("klip", d.klip)
		print(d.nom, " ", error_string(ResourceSaver.save(r, yol, ResourceSaver.FLAG_COMPRESS)), " o'zgargan: ", farq, " yangi: ", d.klip.filter(func(k): return not k in ek))
	quit()
