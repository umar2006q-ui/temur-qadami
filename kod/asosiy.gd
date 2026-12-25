extends Node
# Ekranlarni almashtiradi va kadr tezligini ushlab turadi: 120 Hz ekranda 120, ulgurmasa 60
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const EKRAN := {"saroy": preload("res://kod/saroy.gd"),
	"qarorgoh": preload("res://kod/qarorgoh.gd"),
	"xarita": preload("res://kod/xarita.gd"),
	"dunyo": preload("res://kod/dunyo.gd"),
	"jang": preload("res://kod/jang.gd"),
}
const NOM := {"saroy": "Saroyga kiryapmiz", "qarorgoh": "Qarorgohga qaytyapmiz", "xarita": "Xarita ochilmoqda", "dunyo": "Yo'lga chiqyapmiz", "jang": "Jangga tayyorlanyapmiz"}
const PAST := 0.6 # 3D tasvir hech qachon bundan xira bo'lmaydi
const BELGI := "user://yuklash.belgi" # yuklash boshlanib tugamasa fayl qoladi: keyingi safar yengil sozlama bilan ochiladi
var joriy: Node
var ostki: Node # xarita ochiq paytda dunyo shu yerda kutib turadi: yopilganda hech narsa qayta yuklanmaydi
var yuk: CanvasLayer # "Yuklanmoqda" ekrani (kod/kirish.gd beradi). Sinovlarda yo'q: hammasi bir zumda ochiladi
var band := false
var yiqildi := "" # o'tgan safar shu ekran ochilayotganda ilova yopilgan
var _vaqt := 0.0
var _kadr := 0
var _past := 0 # aniqlik eng past bo'lsa ham ulgurmagan soniyalar
var _shift := {} # ekran nomi -> kadr maqsadi: 120 ga ulgurmagan ekranda 60
var _ekran := ""
var _yengil := 0 # hamma sozlama to'liq bo'lib, maqsadga ulgurayotgan soniyalar
var _sabr := 60
var _kut := 0 # aniqlik pasaygach shuncha soniya qayta oshirilmaydi: miltillamaydi
var fps_y: Label # Sozlamalarda yoqiladi

func _ready() -> void:
	H.yukla()
	H.asosiy = self
	add_child(O.new())
	var q := CanvasLayer.new()
	q.layer = 90
	add_child(q)
	fps_y = Label.new()
	fps_y.position = Vector2(16, 690)
	q.add_child(fps_y)
	if yuk and FileAccess.file_exists(BELGI):
		yiqildi = FileAccess.get_file_as_string(BELGI)
		DirAccess.remove_absolute(BELGI)
		H.s.grafika = 0
	och("qarorgoh", {"menyu": true})
	_ekran_tez()
	for i in 40: await get_tree().process_frame # menyu 40 kadr chizildi: yangilanish sog'lom (sekin telefonda ham tez o'chadi)
	DirAccess.remove_absolute("user://sinov.belgi")

func _ekran_tez() -> void: # Android ilovaga ko'pincha 60 Hz beradi: ekranning eng yuqori tezligini so'raymiz
	if not Engine.has_singleton("AndroidRuntime"): return
	var ar := Engine.get_singleton("AndroidRuntime")
	var a = ar.getActivity()
	if not a: return
	a.runOnUiThread(ar.createRunnableFromGodotCallable(func():
		var oy = a.getWindow()
		var hz := 0.0
		for x in oy.getWindowManager().getDefaultDisplay().getSupportedRefreshRates(): if x < 125.0: hz = maxf(hz, x)
		if hz < 61.0: return
		var l = oy.getAttributes()
		l.preferredRefreshRate = hz
		oy.setAttributes(l)))

func maqsad(hz := DisplayServer.screen_get_refresh_rate()) -> int: # shu ekranda nechta kadr kerak
	hz = 60.0 if hz < 1.0 else minf(hz, 120.0)
	return roundi(minf(hz, _shift.get(_ekran, hz)))

func sabab() -> String: # Android ilova nega yopilganini aytadi (Android 11 dan boshlab)
	if not Engine.has_singleton("AndroidRuntime"): return ""
	var a = Engine.get_singleton("AndroidRuntime").getActivity()
	var x = a.getSystemService("activity") if a else null
	if not x or not x.has_java_method("getHistoricalProcessExitReasons"): return ""
	var l = x.getHistoricalProcessExitReasons(a.getPackageName(), 0, 1)
	if not l or int(l.size()) == 0: return ""
	var r = l.get(0)
	return "%s (%d), xotira %d MB" % [{2: "tizim to'xtatdi", 3: "xotira yetmadi", 4: "dastur xatosi", 5: "grafika yoki dvijok xatosi", 6: "javob bermay qoldi", 9: "resurs ko'p ishlatildi", 10: "ilova qo'lda yopilgan", 11: "ilova qo'lda yopilgan"}.get(int(r.getReason()), "boshqa sabab"), int(r.getReason()), int(r.getRss()) / 1024]

func qadam(f: float, m: String) -> void: # og'ir ish bo'laklari orasida bir kadr chiziladi: ekran qotmaydi
	if not yuk: return
	yuk.qoy(f, m)
	await get_tree().process_frame

func ipda(ish: Callable) -> void: # hisob-kitobni boshqa ipda bajaradi
	if not yuk: return ish.call()
	var t := WorkerThreadPool.add_task(ish)
	while not WorkerThreadPool.is_task_completed(t): await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(t)

func _qoplam(ochiq: bool) -> void: # dunyo ustiga xarita qo'yiladi yoki olinadi
	ostki.process_mode = Node.PROCESS_MODE_DISABLED if ochiq else Node.PROCESS_MODE_INHERIT
	ostki.visible = not ochiq
	ostki.ui.get_parent().visible = not ochiq
	get_viewport().disable_3d = ochiq
	_vaqt = -1.0

func och(nom: String, param := {}) -> void:
	if band: return
	if nom == "xarita" and joriy is Node3D and joriy.get_script() == EKRAN.dunyo and joriy.tayyor:
		ostki = joriy
		_qoplam(true)
		joriy = EKRAN.xarita.new()
		joriy.param = param
		add_child(joriy)
		return
	if nom == "uy":
		_uyga(param)
		return
	if ostki:
		joriy.queue_free()
		joriy = ostki
		if ostki.is_inside_tree(): _qoplam(false)
		else: # uydan chiqildi
			add_child(ostki)
			_vaqt = -1.0
		ostki = null
		if nom == "dunyo" and joriy.qaytdi(): return
	if yuk:
		_och_sekin(nom, param)
		return
	if joriy: joriy.queue_free()
	_yangi(nom, param)

func _uyga(param: Dictionary) -> void: # uy ichi: dunyo daraxtdan olinadi, lekin yo'qolmaydi. Chiqilganda darrov qaytadi
	band = true
	if yuk:
		yuk.ochil("Uyga kiryapmiz")
		for i in 2: await get_tree().process_frame
	ostki = joriy
	remove_child(ostki)
	joriy = load("res://kod/uy.gd").new()
	joriy.param = param
	add_child(joriy)
	if yuk: # shaderlar birinchi marta parda ortida yig'iladi
		yuk.qoy(1.0, "")
		for i in 3: await get_tree().process_frame
		await yuk.yop()
	band = false
	_vaqt = -2.0

func _och_sekin(nom: String, param: Dictionary) -> void:
	band = true
	if not yuk.visible: yuk.ochil(NOM[nom])
	for i in 2: await get_tree().process_frame
	if joriy: # avval eskisi xotiradan chiqadi, keyin yangisi yuklanadi
		joriy.queue_free()
		joriy = null
		await get_tree().process_frame
	FileAccess.open(BELGI, FileAccess.WRITE).store_string(nom)
	get_viewport().disable_3d = true # yarim tayyor sahna chizilmaydi
	_yangi(nom, param)
	var j := joriy
	j.process_mode = Node.PROCESS_MODE_DISABLED
	while j.get("tayyor") == false: await get_tree().process_frame
	# shaderlar birinchi chizilganda yig'iladi: hammasi bitta kadrga tushmasin, bo'lib-bo'lib ko'rsatiladi
	var g := j.find_children("*", "GeometryInstance3D", true, false)
	var q := g.map(func(x): return x.layers)
	for x in g: x.layers = 0
	get_viewport().disable_3d = false
	j.process_mode = Node.PROCESS_MODE_INHERIT
	var bir := maxi(1, ceili(g.size() / 24.0))
	for i in g.size():
		if is_instance_valid(g[i]): g[i].layers = q[i]
		if i % bir == bir - 1: await qadam(0.8 + 0.2 * i / g.size(), "Manzara")
	yuk.qoy(1.0, "")
	for i in 3: await get_tree().process_frame
	await yuk.yop()
	band = false
	_vaqt = -2.0
	for i in 60: await get_tree().process_frame
	DirAccess.remove_absolute(BELGI)

func _yangi(nom: String, param: Dictionary) -> void:
	get_viewport().msaa_3d = Viewport.MSAA_2X if H.s.grafika > 0 else Viewport.MSAA_DISABLED
	joriy = EKRAN[nom].new()
	joriy.set("param", param)
	add_child(joriy)
	_vaqt = -2.0
	_kadr = 0
	_past = 0
	_kut = 0
	_ekran = nom
	Engine.max_fps = maqsad()

func _process(dt: float) -> void:
	# Telefon ulgurmasa, 3D aniqligini pasaytiradi (yozuvlar aniq qoladi)
	_vaqt += dt
	if _vaqt < 0.0: return
	_kadr += 1
	if _vaqt < 1.0: return
	var fps := _kadr / _vaqt
	_vaqt = 0.0
	_kadr = 0
	_moslash(fps, maqsad())

func _moslash(fps: float, m: int, hz := DisplayServer.screen_get_refresh_rate()) -> void: # avval uzoqdagilar, keyin aniqlik yengillashadi. Maqsad 60 dan pastga tushmaydi, yengil joyda hammasi qaytib ko'tariladi
	var v := get_viewport()
	var g: int = H.s.grafika
	var tk := minf(1.0, 1080.0 / maxf(720.0, minf(v.size.x, v.size.y))) # 1440p ekranda ham 3D 1080p dan oshmaydi
	var yuqori: float = [0.75, 0.9, 1.0][g] * tk
	var past := yuqori - 0.1 if m > 61 else PAST * tk # 120 uchun tasvir xiralashtirilmaydi: 60 ga tushiladi
	Engine.max_fps = m
	if fps_y: fps_y.text = "%d / %d FPS   tiniqlik %d%%   uzoqdagilar %d%%" % [roundi(fps), m, roundi(v.scaling_3d_scale * 100.0), roundi(Jangchilar.lod * 100.0)] if H.s.fps else ""
	_kut = maxi(0, _kut - 1)
	if fps < m * 0.92:
		_kut = 20
		_yengil = 0
		if Jangchilar.lod > 0.61: Jangchilar.lod = maxf(0.6, Jangchilar.lod - 0.15)
		elif v.scaling_3d_scale > past + 0.01: v.scaling_3d_scale = maxf(past, v.scaling_3d_scale - 0.08)
		else:
			_past += 1
			if _past >= 2 and m > 61:
				_shift[_ekran] = 60.0
				_past = 0
				_kut = 0
				v.scaling_3d_scale = yuqori
				Engine.max_fps = maqsad(hz)
	elif fps > m * 0.975:
		_past = 0
		if _kut == 0:
			if v.scaling_3d_scale < yuqori: v.scaling_3d_scale += 0.02
			elif Jangchilar.lod < 1.0: Jangchilar.lod = minf(1.0, Jangchilar.lod + 0.05)
			else: _yengil += 1
		if _yengil >= _sabr and _shift.erase(_ekran): # uzoq vaqt bemalol: yuqori tezlik yana sinab ko'riladi
			_yengil = 0
			_sabr *= 2 # har safar kamroq: sakrab turmaydi
	v.scaling_3d_scale = clampf(v.scaling_3d_scale, past, yuqori)
	Jangchilar.Yer.zich = Jangchilar.lod

func _exit_tree() -> void:
	if is_instance_valid(ostki) and not ostki.is_inside_tree(): ostki.free()

func _notification(n: int) -> void:
	if n == NOTIFICATION_WM_GO_BACK_REQUEST and not band and joriy and joriy.has_method("orqaga"): joriy.orqaga()
	elif n == NOTIFICATION_APPLICATION_PAUSED: H.saqla()
