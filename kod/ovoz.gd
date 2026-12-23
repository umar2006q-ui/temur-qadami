extends Node
const H = preload("res://kod/holat.gd")
const F := {
	"tuyoq": preload("res://ovoz/tuyoq.wav"), "qilich": preload("res://ovoz/qilich.wav"), "siltash": preload("res://ovoz/siltash.wav"),
	"kamon": preload("res://ovoz/kamon.wav"), "zarba": preload("res://ovoz/zarba.wav"), "karnay": preload("res://ovoz/karnay.wav"),
	"momaqaldiroq": preload("res://ovoz/momaqaldiroq.wav"),
	"yomgir": preload("res://ovoz/yomgir.wav"), "olomon": preload("res://ovoz/olomon.wav"), "nogora": preload("res://ovoz/nogora.wav"), "kuy": preload("res://ovoz/kuy.wav"),
}
static var bu: Node
var hovuz: Array[AudioStreamPlayer] = []
var davomiy := {}
var _i := 0

func _ready() -> void:
	bu = self
	for i in 14:
		hovuz.append(AudioStreamPlayer.new())
		add_child(hovuz[i])
	for n in ["yomgir", "olomon", "nogora", "kuy"]:
		var p := AudioStreamPlayer.new()
		var w: AudioStreamWAV = F[n]
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = w.data.size() / 2 # 16 bit mono
		p.stream = w
		add_child(p)
		davomiy[n] = p

static func chal(n: String, kuch := 1.0, baland := 1.0) -> void:
	var k: float = kuch * H.s.ovoz
	if k < 0.02: return
	var p: AudioStreamPlayer = bu.hovuz[bu._i]
	bu._i = (bu._i + 1) % bu.hovuz.size()
	p.stream = F[n]
	p.volume_db = linear_to_db(k)
	p.pitch_scale = baland * randf_range(0.92, 1.08)
	p.play()

static func fon(n: String, kuch: float) -> void:
	var p: AudioStreamPlayer = bu.davomiy[n]
	var k: float = kuch * (H.s.musiqa if n in ["nogora", "kuy"] else H.s.ovoz)
	if k < 0.01: p.stop()
	else:
		p.volume_db = linear_to_db(k)
		if not p.playing: p.play()

static func fonlar(d: Dictionary) -> void:
	for n in bu.davomiy: fon(n, d.get(n, 0.0))
