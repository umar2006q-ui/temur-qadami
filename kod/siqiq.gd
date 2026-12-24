extends RefCounted
# Katta teksturalar paketda siqilgan holda turadi (siqiq/*.z, asbob/siq.py): GitHub 100 MiB dan katta faylni olmaydi. Kompyuterda oddiy fayl o'qiladi
static var bor := {}

static func rasm(nom: String) -> Texture:
	if not bor.has(nom): bor[nom] = _och("res://siqiq/%s.z" % nom) if FileAccess.file_exists("res://siqiq/%s.z" % nom) else load("res://rasm/" + nom)
	return bor[nom]

static func _och(yol: String) -> Texture: # sarlavha: eni, bo'yi, format, qatlam, hajm
	var b := FileAccess.get_file_as_bytes(yol)
	var x := b.slice(20).decompress(b.decode_u32(16), FileAccess.COMPRESSION_DEFLATE)
	var n := b.decode_u32(12)
	var h := x.size() / n
	var l: Array[Image] = []
	for i in n: l.append(Image.create_from_data(b.decode_u32(0), b.decode_u32(4), true, b.decode_u32(8), x.slice(i * h, (i + 1) * h)))
	if n == 1: return ImageTexture.create_from_image(l[0])
	var t := Texture2DArray.new()
	t.create_from_images(l)
	return t
