extends SceneTree
# Xarita qulfi: joylar, chegaralar, yo'llar, relyef va qishloqlar 0.35 dagidan bir metr ham siljimaganini tekshiradi.
# godot --headless --script asbob/xarita_qulf.gd          : solishtiradi, farq bo'lsa 1 bilan chiqadi (asbob/chiqar.sh ham chaqiradi)
# godot --headless --script asbob/xarita_qulf.gd -- yoz F : hozirgi holatni F ga yozadi. asbob/xarita_qulf.json ni faqat egasi aytsa yangilang
const FAYL := ["malumot/joylar.json", "malumot/bal.bin", "malumot/tur.bin", "malumot/orm.bin", "malumot/mahalla.json", "rasm/viloyat.png", "rasm/dunyo_n.png", "rasm/dunyo_m.png", "rasm/dunyo_r.jpg", "rasm/dunyo_x.jpg", "rasm/dala.png"]

func _initialize() -> void:
	var r := _ol()
	var t := OS.get_cmdline_user_args()
	if t.size() == 2 and t[0] == "yoz":
		FileAccess.open(t[1], FileAccess.WRITE).store_string(JSON.stringify(r, " ", true, true))
		return quit()
	var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://asbob/xarita_qulf.json"))
	r = JSON.parse_string(JSON.stringify(r, "", true, true))
	var x := 0
	for b: String in a:
		for k: String in a[b]: if not r[b].has(k) or r[b][k] != a[b][k]:
			x += 1
			if x < 20: print("XATO: xarita o'zgargan: ", b, " ", k, " ", a[b][k], " -> ", r[b].get(k, "yo'q"))
		for k: String in r[b]: if not a[b].has(k):
			x += 1
			print("XATO: xaritada ortiqcha: ", b, " ", k)
	print("Xarita qulfi ga %d joy, %d davlat, %d yo'l, %d qishloq, %d uy, farq %d" % [r.joy.size(), r.davlat.size(), r.yol.size(), r.qishloq.size(), r.son.uy, x])
	quit(int(x > 0))

func _ol() -> Dictionary:
	var D = load("res://kod/dunyo.gd")
	var O = D.Olam
	O.yer_yukla()
	var r := {"fayl": {}, "joy": {}, "davlat": O.J.davlat, "yol": {}, "yer": {}, "qishloq": {}, "uylar": {}, "son": {}}
	for f: String in FAYL: r.fayl[f] = FileAccess.get_sha256("res://" + f)
	r.son.olcham = [O.K, O.W, O.B, O.OX, O.OZ, str(O.CHEKKA)]
	for k: String in O.J.joy:
		var j: Dictionary = O.J.joy[k]
		var p: Vector2 = O.joy(k)
		r.joy[k] = [j.nom, j.joy, j.davlat, j.tur, p.x, p.y, snappedf(O.bal(p.x, p.y), 0.001), snappedf(O.darvoza(k), 0.0001), str(O.eshik(k).snappedf(0.01)), O.graf.get(k, []).map(func(q): return [q[0], snappedf(q[1], 0.01)])]
	for i in O.J.yol.size(): r.yol["%d %s-%s" % [i, O.J.yol[i][0], O.J.yol[i][1]]] = [O.J.yol[i].size() - 2, JSON.stringify(O.J.yol[i]).sha256_text().left(16)]
	for z in range(int(O.CHEKKA.position.y), int(O.CHEKKA.end.y), 200): # balandlik, suv, yo'l va o'rmon: har 200 m, qatorma-qator
		var s := PackedFloat32Array()
		for x in range(int(O.CHEKKA.position.x), int(O.CHEKKA.end.x), 200): s.append_array([O.bal(x, z), O.tur(x, z).x, O.tur(x, z).y, O.tur(x, z).z, O.orm(x, z)])
		r.yer[str(z)] = s.to_byte_array().hex_encode().sha256_text().left(16)
	var d = D.new()
	d.mah = D.Mahalla.new()
	d._qishloqlar()
	for k: String in d.qishloqlar: r.qishloq[k] = [str(d.qishloqlar[k][0].snappedf(0.01)), snappedf(d.qishloqlar[k][1], 0.0001), d.qishloqlar[k][2]]
	r.son.uy = 0
	for k: String in d.mah.joylar:
		d.mah._yasa(d.mah.joylar[k])
		var u: Array = d.mah.joylar[k].uy
		r.son.uy += u.size()
		r.uylar[k] = [u.size(), str(u.map(func(q): return [q[4], q[1].snappedf(0.01), snappedf(q[2], 0.0001), snappedf(q[3], 0.01)])).sha256_text().left(16)]
	d.mah.free()
	d.free()
	return r
