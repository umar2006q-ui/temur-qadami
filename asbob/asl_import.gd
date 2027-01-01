extends SceneTree
# .godot yo'qolib, hammasi qayta import qilingan bo'lsa: chiqarishdan oldin o'zgarmagan modellarni avvalgi paketlardagi asl nusxasiga qaytaradi, aks holda ular ham qismga tushadi.
# godot --headless --script asbob/asl_import.gd -- <manbasi o'zgargan fayllar...>. siqiq/ ham shu yerdan olinadi (yetishmaganini siq.py siqadi)
func _initialize() -> void:
	var ozgargan := Array(OS.get_cmdline_user_args()).map(func(x): return x.get_file()) # yo'li bilan ham, faqat nomi bilan ham berish mumkin
	var L := ["yangilanish/oyin.pck"]
	for q: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://yangilanish/qismlar.json")).qismlar: L.append("yangilanish/q%d.pck" % q.v)
	DirAccess.make_dir_absolute("res://siqiq")
	var son := 0
	for x: String in L:
		var f := FileAccess.open("res://" + x, FileAccess.READ)
		if f.get_32() != 0x43504447: printerr("XATO: paket emas ", x); return quit(1)
		var v := f.get_32()
		for i in 3: f.get_32()
		f.get_32()
		var bosh := f.get_64()
		f.seek(f.get_64() if v >= 3 else 96)
		var R := []
		for i in f.get_32():
			var p := f.get_buffer(f.get_32()).get_string_from_utf8().trim_prefix("res://")
			var o := f.get_64()
			var h := f.get_64()
			f.get_buffer(16)
			f.get_32()
			R.append([p, o, h])
		for r: Array in R:
			if not (r[0].begins_with(".godot/imported/") or r[0].begins_with("siqiq/")) or ozgargan.has(r[0].get_file().get_slice("-", 0).trim_suffix(".z")): continue
			if r[0].begins_with(".godot") and not FileAccess.file_exists("res://" + r[0]): continue
			f.seek(bosh + r[1])
			var w := FileAccess.open("res://" + r[0], FileAccess.WRITE)
			w.store_buffer(f.get_buffer(r[2]))
			w.close()
			son += 1
	print("asl nusxa: ", son)
	quit()
