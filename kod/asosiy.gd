extends Node
# Ekranlarni almashtiradi va 60 FPS ni ushlab turadi
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const EKRAN := {
	"qarorgoh": preload("res://kod/qarorgoh.gd"),
	"xarita": preload("res://kod/xarita.gd"),
	"dunyo": preload("res://kod/dunyo.gd"),
	"jang": preload("res://kod/jang.gd"),
}
var joriy: Node
var _vaqt := 0.0
var _kadr := 0

func _ready() -> void:
	H.yukla()
	H.asosiy = self
	add_child(O.new())
	och("qarorgoh", {"menyu": true})
	for i in 10: await get_tree().process_frame # menyu 10 kadr chizildi: yangilanish sog'lom (sekin telefonda ham tez o'chadi)
	DirAccess.remove_absolute("user://sinov.belgi")

func och(nom: String, param := {}) -> void:
	if joriy: joriy.queue_free()
	joriy = EKRAN[nom].new()
	joriy.set("param", param)
	add_child(joriy)
	_vaqt = -2.0
	_kadr = 0

func _process(dt: float) -> void:
	# Telefon ulgurmasa, 3D aniqligini pasaytiradi (yozuvlar aniq qoladi)
	_vaqt += dt
	if _vaqt < 0.0: return
	_kadr += 1
	if _vaqt < 1.0: return
	var fps := _kadr / _vaqt
	_vaqt = 0.0
	_kadr = 0
	var v := get_viewport()
	var yuqori: float = [0.6, 0.85, 1.0][H.s.grafika]
	if fps < 55.0: v.scaling_3d_scale = maxf(0.45, v.scaling_3d_scale - 0.08)
	elif fps > 58.5: v.scaling_3d_scale = v.scaling_3d_scale + 0.02
	v.scaling_3d_scale = minf(v.scaling_3d_scale, yuqori)

func _notification(n: int) -> void:
	if n == NOTIFICATION_WM_GO_BACK_REQUEST and joriy and joriy.has_method("orqaga"): joriy.orqaga()
	elif n == NOTIFICATION_APPLICATION_PAUSED: H.saqla()
