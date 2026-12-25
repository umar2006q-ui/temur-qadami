extends Node
# Ochilishning birinchi qadami: to'liq o'yin (yangilanish.pck) ustiga keyingi yangilanishlarni (q34.pck, q35.pck ...) navbat bilan ulaydi.
# Bu yerda HECH NARSA preload qilinmasin: ulashdan oldin yuklangan fayl yangilanmay qoladi. Shu sabab bu fayl va asosiy.tscn faqat to'liq pck bilan yangilanadi
const ROYXAT := "user://qismlar.json" # [{"v": versiya, "hajm": bayt}]
const BELGI := "user://qism.belgi" # ichida: qismlar bilan ketma-ket necha marta ochilmagani; menyu chiqqach o'chadi (kod/asosiy.gd)

func _ready() -> void:
	ula()
	get_tree().change_scene_to_file.call_deferred("res://kirish.tscn")

static func fayl(v: int) -> String: return "user://q%d.pck" % v

static func royxat() -> Array:
	var a = JSON.parse_string(FileAccess.get_file_as_string(ROYXAT)) if FileAccess.file_exists(ROYXAT) else []
	return a if a is Array else []

static func saqla(a: Array) -> void:
	var f := FileAccess.open(ROYXAT, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(a))

static func qosh(v: int, hajm: int) -> void: # yuklab bo'lingan qism
	saqla(royxat().filter(func(q): return int(q.v) != v) + [{"v": v, "hajm": hajm}])

static func _qisqart(a: Array, n: int) -> void: # n-dan keyingilari olib tashlanadi, oldingilari qoladi
	for q in a.slice(n): DirAccess.remove_absolute(fayl(int(q.v)))
	a.resize(n)
	saqla(a)

static func ula() -> int: # qaytaradi: ulangan oxirgi versiya
	var v := int(JSON.parse_string(FileAccess.get_file_as_string("res://versiya.json")).versiya)
	var a: Array = []
	for q in royxat(): # to'liq o'yin yangilangan bo'lsa, uning ichida bor eski qismlar kerak emas
		if int(q.v) > v: a.append(q)
		else: DirAccess.remove_absolute(fayl(int(q.v)))
	var xato := int(FileAccess.get_file_as_string(BELGI)) if FileAccess.file_exists(BELGI) else 0
	if xato >= 2 and a.size(): # ikki marta ochilmadi: oxirgi yangilanish aybdor. Bir marta bo'lsa, odam ilovani o'zi yopgan bo'lishi mumkin
		_qisqart(a, a.size() - 1)
		xato = 0
	if a.is_empty():
		DirAccess.remove_absolute(BELGI)
		return v
	var f := FileAccess.open(BELGI, FileAccess.WRITE)
	f.store_string(str(xato + 1))
	f.close()
	DirAccess.remove_absolute("user://sinov.belgi") # to'liq o'yin sog'lom: qism buzuq bo'lsa, yuklovchi.gd uni o'chirmasin
	for i in a.size():
		var n := int(a[i].v)
		var o := FileAccess.open(fayl(n), FileAccess.READ)
		if n != v + 1 or not o or o.get_length() != int(a[i].hajm) or not ProjectSettings.load_resource_pack(fayl(n)):
			_qisqart(a, i)
			break
		v = n
	return v
