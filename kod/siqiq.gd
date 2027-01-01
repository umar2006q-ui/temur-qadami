extends RefCounted
# Katta teksturalar paketda siqilgan holda turadi (siqiq/*.z, asbob/siq.py): GitHub 100 MiB dan katta faylni olmaydi. Kompyuterda oddiy fayl o'qiladi
static var bor := {}
static var EDITOR := OS.has_feature("editor") # telefonda teksturani qaytarib o'qib bo'lmaydi: siqilmagan 8 bitli nusxa chiqadi
static var yarim := false # Tejamkor grafika: tekstura yarim o'lchamda, xotirasi 4 barobar kam (kod/asosiy.gd _yangi)
const TOLIQ := ["dunyo_n.png", "dunyo_m.png", "dunyo_r.jpg"] # rasm emas, dunyo ma'lumoti: kichraymaydi

static var soda := false # Tejamkor va O'rta: shaderlarning yengil nusxasi (#ifdef YENGIL), kod/asosiy.gd _sifat() qo'yadi
static var _sh := {} # to'liq shader -> yengili
static func shader(s: Shader) -> Shader:
	if not soda: return s
	if not _sh.has(s):
		var y := Shader.new()
		y.code = s.code.replace("#include \"", "#include \"res://shader/").replace("shader_type spatial;", "shader_type spatial;\n#define YENGIL")
		_sh[s] = y
	return _sh[s]

static func almashtir(n: Node) -> void: # sozlama o'yin ichida o'zgardi: shu daraxtdagi materiallar boshqa nusxaga o'tadi, hech narsa qayta yuklanmaydi
	var l: Array = []
	if n is GeometryInstance3D:
		l.append(n.material_override)
		if n is MeshInstance3D: for i in n.get_surface_override_material_count(): l.append(n.get_surface_override_material(i))
	for m in l: if m is ShaderMaterial and m.shader:
		var t: Shader = _sh.find_key(m.shader) if _sh.find_key(m.shader) else m.shader
		if soda and "YENGIL" in t.code: m.shader = shader(t)
		elif m.shader != t: m.shader = t
	for c in n.get_children(): almashtir(c)

static func rasm(nom: String, yarmi := false) -> Texture: # yarmi: shu grafikada yarim o'lchamdagisi yetadi
	if yarmi and not yarim and (EDITOR or FileAccess.file_exists("res://siqiq/%s.z" % nom)):
		var k := nom + "/2"
		if not bor.has(k):
			var i: Image = _och(nom)[0]
			bor[k] = ImageTexture.create_from_image(_kichik(i))
		return bor[k]
	if not bor.has(nom):
		if FileAccess.file_exists("res://siqiq/%s.z" % nom):
			var l := _och(nom)
			bor[nom] = ImageTexture.create_from_image(l[0]) if l.size() == 1 else _massiv(l)
		else:
			bor[nom] = load("res://rasm/" + nom)
			if EDITOR and yarim and bor[nom] is Texture2D and not bor[nom].get_image().is_compressed(): bor[nom] = ImageTexture.create_from_image(_kichik(bor[nom].get_image()))
	return bor[nom]

static func qavat(nomlar: Array) -> Texture2DArray: # bir o'lchamdagi rasmlar bitta teksturada: shader kamroq tekstura band qiladi
	var k := "+".join(nomlar)
	if not bor.has(k):
		var l: Array[Image] = []
		for n: String in nomlar: l.append_array(_och(n))
		bor[k] = _massiv(l)
	return bor[k]

static func tozala() -> void: # hozirgi sahnada ishlatilmayotgan teksturalar xotiradan chiqadi
	for k: String in bor.keys(): if not "+" in k and bor[k].get_reference_count() <= 2: bor.erase(k) # 2: lug'at va shu ifodaning o'zi. Qavatlar (dunyo xaritasi) qoladi: qayta ochish yarim soniya

static func _kichik(i: Image) -> Image:
	if i.has_mipmaps(): return Image.create_from_data(i.get_width() / 2, i.get_height() / 2, true, i.get_format(), i.get_data().slice(i.get_mipmap_offset(1))) # tayyor ikkinchi mip: qayta siqilmaydi
	i.shrink_x2()
	return i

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
	if yarim and not nom in TOLIQ: l.assign(l.map(_kichik))
	return l
