extends SceneTree
# godot --headless --script asbob/suyak.gd : model/odam/*.res dagi suyak jadvallari -> malumot/suyak.bin (kod/mato.gd o'qiydi).
# Telefonda (GLES) ImageTexture.get_image() 8 bitli 0..1 rang qaytaradi, manfiy sonlar yo'qoladi: jadval alohida fayldan olinadi. Modellar o'zgarsa qayta ishga tushiring, asbob/plash.gd mosligini tekshiradi
func _initialize() -> void:
	var d := {}
	for n in DirAccess.get_files_at("res://model/odam"):
		if not n.ends_with(".res") or n == "zirh.res": continue
		var i: Image = load("res://model/odam/" + n).get_meta("suyak").get_image()
		assert(i.get_format() == Image.FORMAT_RGBAH)
		d[n.get_basename()] = [i.get_width(), i.get_data()]
	var f := FileAccess.open_compressed("res://malumot/suyak.bin", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	f.store_var(d)
	f.close()
	print("suyak ga ", d.size(), " ta, ", FileAccess.get_file_as_bytes("res://malumot/suyak.bin").size())
	quit()
