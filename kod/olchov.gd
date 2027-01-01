extends Node
# Sozlamalar -> "Sinov": bir daqiqa Samarqand darvozasi oldida turib, kadrga nima og'irligini o'lchaydi.
# Sinov alohida yangi dunyoda o'tadi (har telefonda bir xil joy): saqlov yozilmaydi, sozlamalar o'zgarmaydi, oxirida hammasi joyiga qaytadi.
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const Olam = preload("res://kod/olam.gd")
const TUR := ["Hozirgi holat", "Yarim tiniqlik", "Soyasiz", "O'tsiz", "Odamlarsiz", "Shahar uylarisiz", "3D chizilmasa"]
var kut := 1.0 # har sinov boshida o'zgarish o'rnashsin
var uzun := 3.5
var isit := 4.0 # yuklangandan keyin: hududlar va shaderlar tayyor bo'lsin

var A: Node
var asl: Dictionary # o'yinchining holati: sinovda tegilmaydi
var qaytish := {}
var qayerga := "qarorgoh"
var j: Node # sinov dunyosi
var v: Viewport
var ui: Control
var izoh: Label
var tiniq := 1.0
var eski := {}
var natija := []
var xom := [] # hamma o'lchov: juft o'rinda hozirgi holat, toq o'rinda sinov. Telefon qizib sekinlashsa ham, har sinov o'z yonidagi holat bilan solishtiriladi
var bosqich := -2 # -2 yuklanmoqda, -1 isinmoqda, 0.. xom o'lchovlar
var _t := 0.0
var _o := {}
var _soni := 0
var _vaqt0 := 0

func boshla(a: Node) -> void:
	A = a
	asl = H.s
	var p = A.joriy.get("param") if A.joriy else null
	qaytish = p if p is Dictionary else {}
	qayerga = A._ekran if A._ekran in ["dunyo", "saroy"] else "qarorgoh"
	H.sinov = true
	var s: Dictionary = H.YANGI.duplicate(true)
	for k in ["ovoz", "musiqa", "grafika", "korish", "hisob", "titra", "sezgir"]: s[k] = asl[k]
	s.merge({"organdi": true, "dunyo_organdi": true, "boshlangan": true, "otliq": 14, "kamonchi": 6, "kun": 95, "soat": 10.0}, true)
	Olam.yer_yukla()
	var g := Olam.darvoza("samarqand") + PI
	var q := Olam.joy("samarqand") + Vector2(sin(g), cos(g)) * 230.0
	s.joyim = [q.x, q.y]
	H.s = s
	v = A.get_viewport()
	eski = {"lod": Jangchilar.lod, "tiniq": v.scaling_3d_scale, "fps": Engine.max_fps, "vsync": DisplayServer.window_get_vsync_mode()}
	A.set_process(false) # o'zi moslashuvi sinov paytida o'chiq: hamma sinov bir xil sharoitda
	Jangchilar.lod = 1.0
	A.add_child(self)
	ui = Ui.ildiz(self)
	ui.get_parent().layer = 100
	ui.mouse_filter = Control.MOUSE_FILTER_STOP # sinov paytida bosilgan joy o'yinga o'tmaydi
	izoh = Ui.yozuv("Sinov tayyorlanmoqda...", 26)
	izoh.position = Vector2(24, 128) # o'yinning sana qatori va kompas ostida
	ui.add_child(izoh)
	A.och("dunyo")
	j = null
	while true:
		await get_tree().process_frame
		if not A.band and A.joriy and A.joriy.get("tayyor") == true: break
	j = A.joriy
	j.tyon = g
	j.kyon = g
	var gr: int = H.s.grafika
	var tk := minf(1.0, (1440.0 if gr == 3 else 1080.0) / maxf(720.0, minf(v.size.x, v.size.y))) # kod/asosiy.gd _moslash bilan bir xil
	tiniq = A.TINIQ[gr] * tk * (0.85 if A.issiq >= 3 else 1.0)
	v.scaling_3d_scale = tiniq
	RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), true)
	get_tree().process_frame.connect(_kadr_boshi)
	RenderingServer.frame_pre_draw.connect(_chizish_boshi)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	bosqich = -1
	_t = 0.0

const SONI := (7 - 1) * 2 + 1
var _k0 := 0
func _kadr_boshi() -> void: _k0 = Time.get_ticks_usec()
func _chizish_boshi() -> void: if _vaqt0 > 0: _o.skript += (Time.get_ticks_usec() - _k0) / 1000.0 # TIME_PROCESS chizishni ham qo'shib yuboradi, shuning uchun o'zimiz o'lchaymiz

func _process(dt: float) -> void:
	if bosqich < -1 or not is_instance_valid(j): return
	j.kqol = 1e9 # kamera o'z joyida turadi
	Engine.max_fps = 0
	_t += dt
	if bosqich == -1:
		izoh.text = "Sinov tayyorlanmoqda... Telefonga tegmang."
		if _t >= isit: _keyingi()
		return
	if bosqich >= SONI: return
	var qoldi := int((SONI - bosqich) * (kut + uzun) - _t)
	izoh.text = "Sinov %d/%d: %s   %d s qoldi. Telefonga tegmang." % [bosqich + 1, SONI, TUR[_tur(bosqich)], maxi(qoldi, 0)]
	if _t < kut: return
	var hozir := Time.get_ticks_usec()
	if _vaqt0 > 0:
		_o.d.append((hozir - _vaqt0) / 1000.0)
		_o.chiz += RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())
		_o.gpu += RenderingServer.viewport_get_measured_render_time_gpu(v.get_viewport_rid())
		_o.uch += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		_o.buy += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	_vaqt0 = hozir
	if _t >= kut + uzun: _keyingi()

func _tur(b: int) -> int: return (b + 1) / 2 if b % 2 else 0

func _keyingi() -> void:
	if bosqich >= 0:
		_qoy(_tur(bosqich), false)
		var d: PackedFloat64Array = _o.d
		var n := maxi(d.size(), 1)
		var jami := 0.0
		for x in d: jami += x
		d.sort()
		xom.append({"nom": TUR[_tur(bosqich)], "fps": n * 1000.0 / maxf(jami, 1.0), "ms": jami / n, "sekin": d[int(d.size() * 0.95)] if d.size() else 0.0,
			"skript": _o.skript / n, "chiz": _o.chiz / n, "gpu": _o.gpu / n, "uch": _o.uch / n, "buy": _o.buy / n})
	bosqich += 1
	_t = 0.0
	_vaqt0 = 0
	_o = {"d": PackedFloat64Array(), "skript": 0.0, "chiz": 0.0, "gpu": 0.0, "uch": 0.0, "buy": 0.0}
	if bosqich < SONI: _qoy(_tur(bosqich), true)
	else:
		get_tree().process_frame.disconnect(_kadr_boshi)
		RenderingServer.frame_pre_draw.disconnect(_chizish_boshi)
		natija = yig(xom)
		_jadval()

static func yig(l: Array) -> Array: # xom o'lchovlardan jadval: hozirgi holat o'rtachasi, sinovlar yonidagi ikki holatga nisbatan
	var h: Dictionary = l[0].duplicate()
	for k: String in h: if h[k] is float:
		h[k] = 0.0
		for i in range(0, l.size(), 2): h[k] += l[i][k] / ((l.size() + 1) / 2)
	h.fps = 1000.0 / maxf(h.ms, 0.01)
	var r := [h]
	for i in range(1, l.size(), 2):
		var x: Dictionary = l[i].duplicate()
		var q: float = h.ms * 2.0 / maxf(0.01, l[i - 1].ms + l[i + 1].ms)
		for k in ["ms", "sekin", "skript", "chiz", "gpu"]: x[k] *= q
		x.fps = 1000.0 / maxf(x.ms, 0.01)
		r.append(x)
	return r

func _qoy(i: int, yoq: bool) -> void: # i-sinovning o'zgarishini qo'yadi yoki qaytaradi
	match i:
		1: v.scaling_3d_scale = tiniq * (0.5 if yoq else 1.0)
		2: j.yer.quyosh.shadow_enabled = not yoq
		3: for c in j.yer.get_children(): if c is MultiMeshInstance3D and c.material_override in j.yer.ot_mat: c.layers = 0 if yoq else 1
		4: j.jch.visible = not yoq
		5: j.mah.visible = not yoq
		6: v.disable_3d = yoq

func _jadval() -> void:
	izoh.text = ""
	var o := Ui.oyna(ui, "Sinov natijasi")
	var b: VBoxContainer = o[1]
	var gr: int = H.s.grafika
	var e := DisplayServer.screen_get_size()
	var hz := DisplayServer.screen_get_refresh_rate()
	b.add_child(Ui.matn("Videokarta: %s.  Ekran %dx%d, %s.  3D tasvir %dx%d (%d%%).  Grafika: %s.  Qizish: %d/4.  Xotira: %.1f GB." % [
		RenderingServer.get_video_adapter_name(), e.x, e.y, "%d Hz" % roundi(hz) if hz >= 1.0 else "chastotasi noma'lum", roundi(v.size.x * tiniq), roundi(v.size.y * tiniq), roundi(tiniq * 100.0),
		["Tejamkor", "O'rta", "Yuqori", "Ultra"][gr], A.issiq, OS.get_memory_info().physical / 1073741824.0], 1150, 18))
	var t := GridContainer.new()
	t.columns = 9
	t.add_theme_constant_override("h_separation", 22)
	for s in ["Sinov", "FPS", "Kadr, ms", "Sekin 5%", "Skript, ms", "Chizish, ms", "Videokarta, ms", "Uchburchak", "Buyruq"]: t.add_child(Ui.yozuv(s, 18, Ui.OLTIN))
	for r: Dictionary in natija:
		for s in [r.nom, "%d" % roundi(r.fps), "%.1f" % r.ms, "%.1f" % r.sekin, "%.1f" % r.skript, "%.1f" % r.chiz, "%.1f" % r.gpu if r.gpu > 0.0 else "-", "%d ming" % roundi(r.uch / 1000.0), "%d" % roundi(r.buy)]: t.add_child(Ui.yozuv(s, 19))
	b.add_child(t)
	b.add_child(Ui.matn(xulosa(natija), 1150, 20))
	b.add_child(Ui.matn("Shu oynani rasmga olib yuboring: keyingi tezlashtirish aniq shu telefonga qarab qilinadi.", 1150, 18))
	b.add_child(Ui.tugma("Yopish", _yop, 1150))
	for r: Dictionary in natija: print("SINOV ", r)

static func xulosa(n: Array) -> String: # odam tushunadigan bitta xulosa
	if n.size() < 7: return ""
	var h: float = n[0].ms
	if n[6].ms >= h * 0.75: return "Asosiy yuk protsessorda: 3D umuman chizilmaganda ham kadr %.1f ms dan %.1f ms ga tushdi, xolos. Skriptlarni tezlashtirish kerak." % [h, n[6].ms]
	var eng := 1
	for i in range(2, 6): if n[i].ms < n[eng].ms: eng = i
	return "Asosiy yuk videokartada: 3D chizilmaganda kadr %.1f ms dan %.1f ms ga tushdi. Eng katta yengillik \"%s\" sinovida: %.1f ms (%d FPS)." % [h, n[6].ms, n[eng].nom, n[eng].ms, roundi(n[eng].fps)]

func _yop() -> void:
	RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), false)
	DisplayServer.window_set_vsync_mode(eski.vsync)
	v.scaling_3d_scale = eski.tiniq
	v.disable_3d = false
	Jangchilar.lod = eski.lod
	Engine.max_fps = eski.fps
	set_process(false)
	A.remove_child(j) # sinov dunyosi o'yinchi holatiga hech narsa yozib ulgurmasin
	j.queue_free()
	A.joriy = null
	H.s = asl
	A.set_process(true)
	A.och(qayerga, qaytish)
	while A.band: await get_tree().process_frame
	H.sinov = false
	queue_free()
