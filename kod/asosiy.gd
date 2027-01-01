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
	"sahna": preload("res://kod/sahna.gd"),
	"mashq": preload("res://kod/mashq.gd"),
}
const NOM := {"saroy": "Saroyga kiryapmiz", "qarorgoh": "Qarorgohga qaytyapmiz", "xarita": "Xarita ochilmoqda", "dunyo": "Yo'lga chiqyapmiz", "jang": "Jangga tayyorlanyapmiz", "mashq": "Maydon tayyorlanyapti", "sahna": "Tarix sahifasi ochilmoqda"}
const Siqiq = preload("res://kod/siqiq.gd")
static var eng_past := PAST # 35 dan past kadrda 0.5 gacha: 1440p ekranda 720p
const TINIQ := [0.65, 0.75, 1.0, 1.0] # grafika darajasining 3D aniqligi (1080p ga nisbatan)
const PAST := 0.6 # 3D tasvir odatda bundan xira bo'lmaydi
const BELGI := "user://yuklash.belgi" # yuklash boshlanib tugamasa fayl qoladi: keyingi safar yengil sozlama bilan ochiladi
var joriy: Node
var ostki: Node # xarita ochiq paytda ostidagi ekran (dunyo yoki saroy), uy ichida esa dunyo shu yerda kutadi: yopilganda hech narsa qayta yuklanmaydi
var dunyo_k: Node # saroy, jang yoki menyu paytida dunyo daraxtdan olinib, shu yerda turadi: qaytish yuklanishsiz
var _tin := 1.0 # xarita ochilgunga qadar 3D aniqligi
var yuk: CanvasLayer # "Yuklanmoqda" ekrani (kod/kirish.gd beradi). Sinovlarda yo'q: hammasi bir zumda ochiladi
var band := false
var yiqildi := "" # o'tgan safar shu ekran ochilayotganda ilova yopilgan
var _vaqt := 0.0
var _kadr := 0
var _past := 0 # aniqlik eng past bo'lsa ham ulgurmagan soniyalar
var _shift := {} # ekran nomi -> kadr maqsadi: 120 ga ulgurmagan ekranda 60
var _ekran := ""
var _tushdi := false # shu sahnada daraja pasaydi: yangisi keyingi sahnada sinaladi, bir yo'la ikki pog'ona tushmaydi
var _yengil := 0 # hamma sozlama to'liq bo'lib, maqsadga ulgurayotgan soniyalar
var _sabr := 60
var _soda := false # keshdagi materiallar qaysi nusxada
var _kut := 0 # aniqlik pasaygach shuncha soniya qayta oshirilmaydi: miltillamaydi
var fps_y: Label # Sozlamalarda yoqiladi

func _ready() -> void:
	H.yukla()
	load("res://kod/ui.gd").k = H.s.yozuv
	load("res://kod/ui.gd").ajrat = H.s.ranglar
	H.asosiy = self
	if yuk and not FileAccess.file_exists(H.FAYL): # ilk ochilish: telefonga qarab. Eski saqlovda o'yinchi tanlagani qoladi
		avto_sozla()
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
	for f in ["user://sinov.belgi", "user://qism.belgi"]: DirAccess.remove_absolute(f)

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

func avto_sozla() -> void: # telefonning xotirasi, grafika chipi va protsessoriga qarab
	H.s.avto = true
	H.s.grafika = telefon()
	H.s.korish = [0, 1, 1, 2][H.s.grafika]
	var mhz := 0
	for i in OS.get_processor_count(): mhz = maxi(mhz, int(FileAccess.get_file_as_string("/sys/devices/system/cpu/cpu%d/cpufreq/cpuinfo_max_freq" % i)) / 1000)
	H.s.hisob = protsessor(OS.get_processor_count(), mhz)

static func protsessor(yadro: int, mhz: int) -> int: # hisob masofasi: 0 yaqin, 1 o'rta, 2 uzoq. Chastotani tizim bermasa (0) yadro soniga qaraladi
	return 0 if yadro < 6 or mhz > 0 and mhz < 2100 else 2 if yadro >= 8 and mhz >= 3000 else 1

var issiq := 0 # Android: 0 salqin ... 3 kuchli qizigan, 4 xavfli
var _issiq_t := 0
func _harorat() -> void: # telefon qizib ketsa tizim o'zi protsessorni qattiq bo'g'adi: undan oldin yukni o'zimiz kamaytiramiz (Android 10 dan boshlab)
	_issiq_t = (_issiq_t + 1) % 5
	if _issiq_t != 1 or not Engine.has_singleton("AndroidRuntime"): return
	var a = Engine.get_singleton("AndroidRuntime").getActivity()
	var x = a.getSystemService("power") if a else null
	if x and x.has_java_method("getCurrentThermalStatus"): issiq = int(x.getCurrentThermalStatus())

static func telefon() -> int: return daraja(OS.get_memory_info().physical / 1048576.0, RenderingServer.get_video_adapter_name())

static func daraja(mb: float, gpu: String) -> int: # 0 Tejamkor, 1 O'rta, 2 Yuqori, 3 Ultra. shortcut: nomiga qarab taxmin, xatosini _moslash haqiqiy kadr tezligidan tuzatadi
	var r := RegEx.create_from_string("(Adreno|Mali-G|Mali-T|Mali-4|Immortalis|Xclipse|PowerVR|IMG)\\D*(\\d*)").search(gpu)
	var t := r.get_string(1) if r else ""
	var n := int(r.get_string(2)) if r else 0
	var u := 1
	match t:
		"Adreno": u = 3 if n >= 740 and n % 100 >= 30 else 2 if n >= 630 and n % 100 >= 25 else 1 if n >= 620 and n % 100 >= 10 or n >= 530 and n < 600 else 0
		"Mali-G": u = 2 if n in [76, 77, 78] or n >= 610 else 1 if n in [57, 68, 71, 72] else 0
		"Mali-T", "Mali-4": u = 0
		"PowerVR": u = 0 if gpu.contains("Rogue") else 1
		"Immortalis": u = 3 if n >= 720 else 2
		"Xclipse": u = 3 if n >= 940 else 2
	if mb <= 0.0: return mini(u, 2) # xotira noma'lum
	return 0 if mb < 3400.0 else mini(u, 1) if mb < 5400.0 else mini(u, 2) if mb < 7000.0 else u # 4 va 6 GB li telefon tizimga shundan sal kam ko'rsatadi

func maqsad(hz := DisplayServer.screen_get_refresh_rate()) -> int: # shu ekranda nechta kadr kerak
	hz = 60.0 if hz < 1.0 else minf(hz, 120.0)
	if H.s.tejash or issiq >= 4: hz = minf(hz, 30.0)
	elif issiq == 3: hz = minf(hz, 60.0)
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

func _qoplam(ochiq: bool) -> void: # shu ekran ustiga xarita oynasi qo'yiladi yoki olinadi: ostidagi manzara qotib, xira ko'rinib turadi
	ostki.process_mode = Node.PROCESS_MODE_DISABLED if ochiq else Node.PROCESS_MODE_INHERIT
	ostki.ui.get_parent().visible = not ochiq
	var v := get_viewport()
	if ochiq:
		_tin = v.scaling_3d_scale
		v.scaling_3d_scale = minf(_tin, 0.5) # videokarta bo'shaydi: oldinda xarita turibdi
	else: v.scaling_3d_scale = _tin
	_vaqt = -1.0

func _dunyomi(n: Node) -> bool: return is_instance_valid(n) and n.get_script() == EKRAN.dunyo

func yop_xarita() -> void: # xarita yopildi: ostidagi ekran davom etadi
	och("dunyo" if not ostki or _dunyomi(ostki) else "ostki")

func och(nom: String, param := {}) -> void:
	if band: return
	get_tree().paused = false
	get_tree().call_group("oyna", "queue_free")
	if nom == "xarita" and not ostki and joriy is Node3D and joriy.get("tayyor") == true:
		ostki = joriy
		_qoplam(true)
		joriy = EKRAN.xarita.new()
		joriy.param = param
		add_child(joriy)
		return
	if (nom == "uy" or nom == "sahna") and _dunyomi(joriy) and joriy.tayyor:
		_uyga(param, nom)
		return
	if ostki:
		joriy.queue_free()
		joriy = ostki
		if ostki.is_inside_tree(): _qoplam(false)
		else: # uydan chiqildi
			add_child(ostki)
			_vaqt = -1.0
		ostki = null
		if nom == "ostki" or nom == "dunyo" and _dunyomi(joriy) and joriy.qaytdi(): return
	if _dunyomi(dunyo_k) and nom == "dunyo" and dunyo_k.mosmi(): # kutib turgan dunyoga qaytildi
		joriy.queue_free()
		joriy = dunyo_k
		dunyo_k = null
		_ekran = nom
		_sifat()
		add_child(joriy)
		joriy.yangila()
		_vaqt = -2.0
		Engine.max_fps = maqsad()
		return
	if is_instance_valid(dunyo_k) and (nom == "dunyo" or not dunyo_k.mosmi()):
		dunyo_k.free()
		dunyo_k = null
	if nom != "dunyo" and not is_instance_valid(dunyo_k) and _dunyomi(joriy) and joriy.tayyor and joriy.mosmi() and keng():
		dunyo_k = joriy
		remove_child(joriy)
		joriy = null
	if yuk:
		_och_sekin(nom, param)
		return
	if joriy: joriy.queue_free()
	_yangi(nom, param)

static func keng() -> bool: return OS.get_memory_info().physical / 1048576.0 >= 7000.0 # 8 GB va undan ko'p: dunyo bilan yana bir ekran xotiraga sig'adi

func _uyga(param: Dictionary, nom := "uy") -> void: # uy ichi: dunyo daraxtdan olinadi, lekin yo'qolmaydi. Chiqilganda darrov qaytadi
	ostki = joriy
	remove_child(ostki)
	joriy = load("res://kod/%s.gd" % nom).new()
	joriy.param = param
	add_child(joriy)
	_vaqt = -2.0

func _och_sekin(nom: String, param: Dictionary) -> void:
	band = true
	yuk.process_mode = Node.PROCESS_MODE_ALWAYS # yangi sahna darrov oyna ochib pauza qo'ysa (qamal natijasi) ham yuklanish tugaydi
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
	if nom == "dunyo" and H.s.grafika < 2: Siqiq.tozala() # eng ko'p xotira dunyoda ketadi: jang va saroyniki chiqadi. Dunyoniki jangda qoladi, qaytish tez
	yuk.qoy(1.0, "")
	for i in 3: await get_tree().process_frame
	await yuk.yop()
	band = false
	_vaqt = -2.0
	for i in 60: await get_tree().process_frame
	DirAccess.remove_absolute(BELGI)

func _sifat() -> void: # silliqlash, qiya filtr va soya xaritasi
	var g: int = H.s.grafika
	var t := g == 3 and not Jangchilar.Yer.yengil # Ultraning ortiqchasi: ko'zga deyarli ko'rinmaydi, telefon videokartasiga eng og'iri
	var v := get_viewport()
	Siqiq.soda = g < 2
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X if t else Viewport.MSAA_2X][g]
	v.anisotropic_filtering_level = Viewport.ANISOTROPY_16X if t else ProjectSettings.get_setting("rendering/textures/default_filters/anisotropic_filtering_level")
	RenderingServer.directional_shadow_atlas_set_size([1024, 1536, 2048, 4096 if t else 2048][g], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if t else ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality"))

func sozlandi() -> void: # grafika o'yin ichida o'zgardi: darrov ko'rinadi. O't soni va tekstura o'lchami keyingi yuklanishda
	_sifat()
	_past = 0
	_tushdi = false
	Jangchilar.lod = 1.0
	for n: Node in [joriy, ostki, dunyo_k].filter(func(x): return is_instance_valid(x)):
		Siqiq.almashtir(n)
		for y in [n.get("yer")]: if y and y.muhit: y.sifat()
	_moslash(60.0, 60)

func _yangi(nom: String, param: Dictionary) -> void:
	var g: int = H.s.grafika
	_sifat()
	if g < 2 or Siqiq.yarim or Siqiq.soda != _soda:
		EKRAN.dunyo._sm.clear() # keshdagi material eski teksturani ushlab turmasin
		Jangchilar.Yer._bm = null
	_soda = Siqiq.soda
	if Siqiq.yarim != (g == 0):
		Siqiq.yarim = g == 0
		Siqiq.bor.clear()
	joriy = EKRAN[nom].new()
	joriy.set("param", param)
	add_child(joriy)
	_vaqt = -2.0
	_kadr = 0
	_past = 0
	_tushdi = false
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
	_harorat()
	if ostki and ostki.is_inside_tree(): return # xarita oynasi: ostidagi manzara qotib turibdi
	_moslash(fps, maqsad())

func _moslash(fps: float, m: int, hz := DisplayServer.screen_get_refresh_rate()) -> void: # avval uzoqdagilar, keyin aniqlik yengillashadi. Maqsad 60 dan pastga tushmaydi, yengil joyda hammasi qaytib ko'tariladi
	var v := get_viewport()
	var g: int = H.s.grafika
	var tk := minf(1.0, (1440.0 if g == 3 else 1080.0) / maxf(720.0, minf(v.size.x, v.size.y))) # 1440p ekranda 3D faqat Ultrada to'liq, boshqasida 1080p
	var yuqori: float = TINIQ[g] * tk * (0.85 if issiq >= 3 else 1.0)
	var past := yuqori - 0.1 if m > 61 else minf(yuqori, eng_past * tk) # 120 uchun tasvir xiralashtirilmaydi: 60 ga tushiladi
	Engine.max_fps = m
	if fps_y: fps_y.text = "%d / %d FPS   tiniqlik %d%%   uzoqdagilar %d%%%s" % [roundi(fps), m, roundi(v.scaling_3d_scale * 100.0), roundi(Jangchilar.lod * 100.0), "   telefon qizidi" if issiq >= 3 else ""] if H.s.fps else ""
	_kut = maxi(0, _kut - 1)
	if fps < m * 0.92:
		_kut = 20
		_yengil = 0
		if Jangchilar.lod > 0.61: Jangchilar.lod = maxf(0.6, Jangchilar.lod - 0.15)
		elif g == 3 and not Jangchilar.Yer.yengil: # tasvir xiralashishidan oldin; dastur yopilguncha shunday qoladi, aks holda sakrab turadi
			Jangchilar.Yer.yengil = true
			var e := v.find_world_3d().environment
			if e: e.ssao_enabled = false
			_sifat()
		elif v.scaling_3d_scale > past + 0.01: v.scaling_3d_scale = maxf(past, v.scaling_3d_scale - 0.08)
		else:
			_past += 1
			if _past >= 3 and fps < (50.0 if g < 2 else 35.0) and m > 31 and eng_past > 0.5: # silliq yurish yana 10% tiniqlikdan muhimroq
				eng_past = 0.5
				_past = 0
			elif _past >= 2 and m > 61:
				_shift[_ekran] = 60.0
				_past = 0
				_kut = 0
				v.scaling_3d_scale = yuqori
				Engine.max_fps = maqsad(hz)
			elif _tushdi: pass
			elif _past >= 8 and g and H.s.avto: # shu sahnada hammasi eng yengil, baribir ulgurmayapti: keyingi sahna bir daraja past ochiladi
				H.s.grafika = g - 1
				H.s.hisob = maxi(0, H.s.hisob - 1)
				_tushdi = true
				_past = 0
			elif _past >= 8 and not g and m > 31 and fps < 50.0: # faqat Tejamkorda: sakrab turgan 40 dan tekis 30 yaxshi
				_shift[_ekran] = 30.0
				_past = 0
				_kut = 0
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
	EKRAN.dunyo.yaqin_masofa(get_tree())

func _exit_tree() -> void:
	for n in [ostki, dunyo_k]: if is_instance_valid(n) and not n.is_inside_tree(): n.free()

func _notification(n: int) -> void:
	if n == NOTIFICATION_WM_GO_BACK_REQUEST and not band and joriy and joriy.has_method("orqaga"): joriy.orqaga()
	elif n == NOTIFICATION_APPLICATION_PAUSED: H.saqla()
