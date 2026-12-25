extends Node
# Ilova ichidan yangilanish: GitHub'dagi qismlar.json bilan solishtiradi, yetishmagan qismlarni (faqat o'zgargan fayllar) yuklab, SHA-256 bilan tekshiradi.
# Ularni keyingi ochilishda kod/qismlar.gd ulaydi. versiya.json va oyin.pck 0.31 gacha bo'lgan ilovalar uchun turadi: ular avval to'liq o'yinni yuklaydi
const Ui = preload("res://kod/ui.gd")
const Qismlar = preload("res://kod/qismlar.gd")
static var manba := "https://raw.githubusercontent.com/umar2006q-ui/temur-qadami/main/yangilanish/"
static func apk_url() -> String: return "https://github.com/umar2006q-ui/temur-qadami/raw/main/yangilanish/temur-qadami%s.apk" % ("-32bit" if Engine.get_architecture_name() == "arm32" else "")
const VAQTINCHA := "user://yangilanish.yuklanmoqda"

static func joriy() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://versiya.json"))

static func och(ui: Control) -> void:
	var o := Ui.oyna(ui, "Yangilanish")
	var l := Ui.matn("Tekshirilyapti...", 600, 24)
	o[1].add_child(l)
	var b := Ui.tugma("Yuklab olish", func(): pass, 600)
	b.hide()
	o[1].add_child(b)
	o[1].add_child(Ui.tugma("Yopish", func(): o[0].queue_free(), 600))
	var y: Node = new()
	o[0].add_child(y)
	var m: Dictionary = await y._malumot()
	if not is_instance_valid(l): return
	if m.is_empty(): l.text = "Internet yo'q yoki server javob bermadi. O'yin internetsiz ham ishlayveradi."
	elif int(m.versiya) <= int(joriy().versiya): l.text = "Sizda eng yangi versiya: %s" % joriy().nomi
	else:
		l.text = "Yangi versiya: %s\n%s\n\nHajmi: %.1f MB" % [m.nomi, m.yangilik, maxf(0.1, _hajm(kerak(m)) / 1e6)]
		b.show()
		if int(m.apk) > int(joriy().apk): # dvijok o'zgargan: butun APK kerak
			b.text = "Yangi APK ni yuklash"
			b.pressed.connect(func(): OS.shell_open(apk_url()))
		else: b.pressed.connect(func(): y._yukla(m, l, b), CONNECT_ONE_SHOT)

# Menyuda: yangilik bo'lsa, bildirib qo'yadi. Internet bo'lmasa, jim turadi.
static func jim_tekshir(ui: Control) -> void:
	var y: Node = new()
	ui.add_child(y)
	var m: Dictionary = await y._malumot()
	if m.is_empty() or int(m.versiya) <= int(joriy().versiya) or not is_instance_valid(ui): return
	var b := Ui.tugma("Yangi versiya chiqdi: %s" % m.nomi, func(): och(ui), 380)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ui.add_child(b)

static func yaroqli(m) -> bool:
	if not (m is Dictionary and m.has_all(["versiya", "nomi", "apk", "yangilik", "qismlar"]) and m.qismlar is Array): return false
	for q in m.qismlar: if not (q is Dictionary and q.has_all(["v", "hajm", "sha256"]) and str(q.sha256).length() == 64): return false
	var k := kerak(m)
	return int(m.versiya) <= int(joriy().versiya) or int(m.apk) > int(joriy().apk) or (k.size() == int(m.versiya) - int(joriy().versiya) and int(k[-1].v) == int(m.versiya)) # orada qism tushib qolmagan

static func kerak(m: Dictionary) -> Array: # telefonda yo'q qismlar, eskisidan yangisiga
	var k: Array = m.qismlar.filter(func(q): return int(q.v) > int(joriy().versiya))
	k.sort_custom(func(a, b): return int(a.v) < int(b.v))
	return k

static func _hajm(k: Array) -> int: return k.reduce(func(j, q): return j + int(q.hajm), 0)

func _malumot() -> Dictionary:
	var h := HTTPRequest.new()
	h.timeout = 12.0
	add_child(h)
	if h.request(manba + "qismlar.json") != OK: return {}
	var r: Array = await h.request_completed
	h.queue_free()
	if r[0] != HTTPRequest.RESULT_SUCCESS or r[1] != 200: return {}
	var m = JSON.parse_string(r[3].get_string_from_utf8())
	return m if yaroqli(m) else {}

func _yukla(m: Dictionary, l: Label, b: Button) -> void:
	b.disabled = true
	var k := kerak(m)
	var tayyor := 0
	for q: Dictionary in k:
		if FileAccess.file_exists(Qismlar.fayl(int(q.v))) and FileAccess.get_sha256(Qismlar.fayl(int(q.v))) == q.sha256: # oldingi urinishda yuklangan
			Qismlar.qosh(int(q.v), int(q.hajm))
			tayyor += int(q.hajm)
			continue
		var h := HTTPRequest.new()
		h.download_file = VAQTINCHA
		h.use_threads = true
		add_child(h)
		var t := Timer.new()
		add_child(t)
		t.timeout.connect(func(): l.text = "Yuklanyapti: %d%%" % int(100.0 * (tayyor + h.get_downloaded_bytes()) / maxf(1.0, _hajm(k))))
		t.start(0.3)
		var r: Array = [h.request(manba + "q%d.pck" % int(q.v)), 0]
		if r[0] == OK: r = await h.request_completed
		t.queue_free()
		h.queue_free()
		if r[0] != HTTPRequest.RESULT_SUCCESS or r[1] != 200 or FileAccess.get_sha256(VAQTINCHA) != q.sha256:
			DirAccess.remove_absolute(VAQTINCHA)
			l.text = "Yuklab bo'lmadi, o'yiningiz joyida. Birozdan keyin qayta urinib ko'ring."
			b.disabled = false
			b.pressed.connect(func(): _yukla(m, l, b), CONNECT_ONE_SHOT)
			return
		DirAccess.remove_absolute(Qismlar.fayl(int(q.v)))
		DirAccess.rename_absolute(VAQTINCHA, Qismlar.fayl(int(q.v)))
		Qismlar.qosh(int(q.v), int(q.hajm))
		tayyor += int(q.hajm)
	l.text = "Tayyor! O'yinni yopib, qayta oching. Saqlangan o'yiningiz joyida qoladi."
	b.text = "O'yinni yopish"
	b.disabled = false
	b.pressed.connect(func(): get_tree().quit())
