extends RefCounted
# Katta teksturalar paketda siqilgan holda turadi (siqiq/*.z, asbob/siq.py): GitHub 100 MiB dan katta faylni olmaydi. Kompyuterda oddiy fayl o'qiladi
static var bor := {}

static func rasm(nom: String) -> Texture:
	if not bor.has(nom):
		if FileAccess.file_exists("res://siqiq/%s.z" % nom):
			var l := _och(nom)
			bor[nom] = ImageTexture.create_from_image(l[0]) if l.size() == 1 else _massiv(l)
		else: bor[nom] = load("res://rasm/" + nom)
	return bor[nom]

static func qavat(nomlar: Array) -> Texture2DArray: # bir o'lchamdagi rasmlar bitta teksturada: shader kamroq tekstura band qiladi
	var k := "+".join(nomlar)
	if not bor.has(k):
		var l: Array[Image] = []
		for n: String in nomlar: l.append_array(_och(n))
		bor[k] = _massiv(l)
	return bor[k]

static func json(nom: String) -> Variant: # malumot/*.json
	var yol := "res://siqiq/%s.z" % nom
	if not FileAccess.file_exists(yol): return JSON.parse_string(FileAccess.get_file_as_string("res://malumot/" + nom)) # kompyuterda
	var b := FileAccess.get_file_as_bytes(yol)
	return JSON.parse_string(b.slice(4).decompress(b.decode_u32(0), FileAccess.COMPRESSION_BROTLI).get_string_from_utf8())

static func _massiv(l: Array[Image]) -> Texture2DArray:
	var t := Texture2DArray.new()
	t.create_from_images(l)
	return t

static func _och(nom: String) -> Array[Image]: # sarlavha: eni, bo'yi, format, qatlam, hajm
	var l: Array[Image] = []
	var yol := "res://siqiq/%s.z" % nom
	if not FileAccess.file_exists(yol): # kompyuterda
		var t = load("res://rasm/" + nom)
		if t is Texture2D: l.append(t.get_image())
		else: for i in t.get_layers(): l.append(t.get_layer_data(i))
		return l
	var b := FileAccess.get_file_as_bytes(yol)
	var x := b.slice(20).decompress(b.decode_u32(16), FileAccess.COMPRESSION_BROTLI)
	var n := b.decode_u32(12)
	var h := x.size() / n
	for i in n: l.append(Image.create_from_data(b.decode_u32(0), b.decode_u32(4), true, b.decode_u32(8), x.slice(i * h, (i + 1) * h)))
	return l
