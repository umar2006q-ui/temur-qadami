extends Node
# Ekranlarni almashtiradi va kadr tezligini ushlab turadi: 120 Hz ekranda 120, ulgurmasa 60
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Jangchilar = preload("res://kod/jangchilar.gd")
const EKRAN := {
	"qarorgoh": preload("res://kod/qarorgoh.gd"),
	"xarita": preload("res://kod/xarita.gd"),
	"dunyo": preload("res://kod/dunyo.gd"),
	"jang": preload("res://kod/jang.gd"),
}
var joriy: Node
var _vaqt := 0.0
var _kadr := 0
var _past := 0 # aniqlik eng past bo'lsa ham ulgurmagan soniyalar
var _yarim := false # telefon 120 ni ko'tarmadi: 60 da ravon yursin

func _ready() -> void:
	H.yukla()
	H.asosiy = self
	add_child(O.new())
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
	if hz < 1.0 or (_yarim and hz > 61.0): return 60
	return roundi(minf(hz, 120.0))

func och(nom: String, param := {}) -> void:
	if joriy: joriy.queue_free()
	joriy = EKRAN[nom].new()
	joriy.set("param", param)
	add_child(joriy)
	_vaqt = -2.0
	_kadr = 0
	_past = 0
	_yarim = false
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

func _moslash(fps: float, m: int) -> void:
	var v := get_viewport()
	var yuqori: float = [0.6, 0.85, 1.0][H.s.grafika]
	Engine.max_fps = m
	var eng_past := yuqori * 0.7 if m > 70 else 0.45
	if fps < m * 0.92:
		_past = _past + 1 if v.scaling_3d_scale <= eng_past + 0.01 and fps < m * 0.8 else 0
		if _past >= 3: _yarim = true # 120 chiqmayapti: notekis 80 dan tekis 60 yaxshi
		v.scaling_3d_scale = maxf(eng_past, v.scaling_3d_scale - 0.08)
	elif fps > m * 0.975:
		_past = 0
		v.scaling_3d_scale = v.scaling_3d_scale + 0.02
	v.scaling_3d_scale = minf(v.scaling_3d_scale, yuqori)
	Jangchilar.lod = remap(v.scaling_3d_scale, eng_past, yuqori, 0.7, 1.0)
	Jangchilar.Yer.zich = Jangchilar.lod

func _notification(n: int) -> void:
	if n == NOTIFICATION_WM_GO_BACK_REQUEST and joriy and joriy.has_method("orqaga"): joriy.orqaga()
	elif n == NOTIFICATION_APPLICATION_PAUSED: H.saqla()
