extends Node
const H = preload("res://kod/holat.gd")
const F := {
	"t0": preload("res://ovoz/t0.wav"), "t1": preload("res://ovoz/t1.wav"), "t2": preload("res://ovoz/t2.wav"), "t3": preload("res://ovoz/t3.wav"), "t4": preload("res://ovoz/t4.wav"),
	"o0": preload("res://ovoz/o0.wav"), "o1": preload("res://ovoz/o1.wav"), "o2": preload("res://ovoz/o2.wav"), "o3": preload("res://ovoz/o3.wav"), "pishqiriq": preload("res://ovoz/pishqiriq.wav"),
	"qilich": preload("res://ovoz/qilich.wav"), "siltash": preload("res://ovoz/siltash.wav"),
	"kamon": preload("res://ovoz/kamon.wav"), "zarba": preload("res://ovoz/zarba.wav"), "karnay": preload("res://ovoz/karnay.wav"),
	"momaqaldiroq": preload("res://ovoz/momaqaldiroq.wav"),
	"qt0": preload("res://ovoz/qt0.wav"), "qt1": preload("res://ovoz/qt1.wav"), "qt2": preload("res://ovoz/qt2.wav"), "qg0": preload("res://ovoz/qg0.wav"), "qg1": preload("res://ovoz/qg1.wav"), "qg2": preload("res://ovoz/qg2.wav"),
	"eshik": preload("res://ovoz/eshik.wav"), "tanga": preload("res://ovoz/tanga.wav"), "muhr": preload("res://ovoz/muhr.wav"), "bosish": preload("res://ovoz/bosish.wav"), "olqish": preload("res://ovoz/olqish.wav"),
	"favvora": preload("res://ovoz/favvora.wav"), "zal": preload("res://ovoz/zal.wav"),
	"yomgir": preload("res://ovoz/yomgir.wav"), "olomon": preload("res://ovoz/olomon.wav"),
	"kuy1": preload("res://ovoz/kuy1.ogg"), "kuy2": preload("res://ovoz/kuy2.ogg"), "kuy_tun": preload("res://ovoz/kuy_tun.ogg"), "jang": preload("res://ovoz/jang.ogg"),
	"kunduz": preload("res://ovoz/kunduz.ogg"), "tun": preload("res://ovoz/tun.ogg"), "gulxan": preload("res://ovoz/gulxan.ogg"),
}
const DAVOMIY := ["yomgir", "olomon", "kuy1", "kuy2", "kuy_tun", "jang", "kunduz", "tun", "gulxan", "favvora", "zal"]
const MUSIQA := ["kuy1", "kuy2", "kuy_tun", "jang"]
const ZARB := [[0.0, 0.25, 0.5, 0.75], [0.0, 0.5], [0.0, 0.25, 0.375, 0.938]] # tuyoq yerga tegadigan fazalar: qadam, yo'rtish, chopish (shader/jangchi.gdshader)
static var bu: Node
var hovuz: Array[AudioStreamPlayer] = []
var davomiy := {}
var maqsad := {} # davomiy ovozning istalgan kuchi
var hozir := {}
var kuy := 0.0 # sayohat kuyi kuchi: qaysi kuy va qachon jim turishni o'zi hal qiladi
var dam := 0.0 # kuylar orasidagi jimlik, soniya
var kuy_i := -1 # -1: hozir jimlik, 0 va 1 kunduzgi kuylar, 2 tungi
var kuy_t := 0.0
var gapir: AudioStreamPlayer
var navbat: Array = []
var _i := 0

func _ready() -> void:
	bu = self
	process_mode = PROCESS_MODE_ALWAYS # suhbat oynasida o'yin to'xtaydi, ovoz emas
	for i in 20:
		hovuz.append(AudioStreamPlayer.new())
		add_child(hovuz[i])
	for n: String in DAVOMIY:
		var p := AudioStreamPlayer.new()
		if F[n] is AudioStreamWAV:
			F[n].loop_mode = AudioStreamWAV.LOOP_FORWARD
			F[n].loop_end = F[n].data.size() / 2 # 16 bit mono
		else: F[n].loop = true
		p.stream = F[n]
		add_child(p)
		davomiy[n] = p
		maqsad[n] = 0.0
		hozir[n] = 0.0
	gapir = AudioStreamPlayer.new()
	add_child(gapir)

func _process(dt: float) -> void: # ovozlar bir-biriga silliq almashadi
	if kuy > 0.0:
		kuy_t -= dt
		if kuy_t < 0.0:
			var tunmi: bool = H.s.soat < 5.0 or H.s.soat > 20.0
			if kuy_i >= 0 and dam > 0.0:
				kuy_i = -1
				kuy_t = dam * randf_range(0.7, 1.3)
			else:
				kuy_i = 2 if tunmi else randi() % 2
				kuy_t = 44.0 if dam > 0.0 else 88.0
	for i in 3: maqsad[MUSIQA[i]] = kuy if i == kuy_i else 0.0
	if gapir.playing: pass
	elif navbat.size():
		var q: Array = navbat.pop_front()
		gapir.stream = q[0]
		gapir.volume_db = linear_to_db(q[1])
		gapir.pitch_scale = q[2]
		gapir.play()
	for n: String in davomiy:
		var k: float = maqsad[n] * (H.s.musiqa * (0.4 if gapir.playing else 1.0) if n in MUSIQA else H.s.ovoz)
		hozir[n] = move_toward(hozir[n], k, dt * 0.45)
		var p: AudioStreamPlayer = davomiy[n]
		if hozir[n] < 0.01: p.stop()
		else:
			p.volume_db = linear_to_db(hozir[n])
			if not p.playing: p.play()

static func chal(n: String, kuch := 1.0, baland := 1.0) -> void:
	var k: float = kuch * H.s.ovoz
	if k < 0.02: return
	var p: AudioStreamPlayer = bu.hovuz[bu._i]
	bu._i = (bu._i + 1) % bu.hovuz.size()
	p.stream = F[n]
	p.volume_db = linear_to_db(k)
	p.pitch_scale = baland * randf_range(0.92, 1.08)
	p.play()

static func tuyoq(f0: float, f1: float, v: float, otloq: bool, kuch: float) -> void: # f0..f1 orasida yerga tekkan har tuyoq alohida eshitiladi
	if v < 0.4 or kuch < 0.02: return
	for z: float in ZARB[0 if v < 3.9 else (1 if v < 8.2 else 2)]:
		if fposmod(z - f0, 1.0) < fposmod(f1 - f0, 1.0):
			chal(("o%d" % (randi() % 4)) if otloq else ("t%d" % (randi() % 5)), kuch * clampf(0.35 + v * 0.045, 0.0, 1.0) * randf_range(0.75, 1.0), randf_range(0.94, 1.08))

static func fon(n: String, kuch: float) -> void: bu.maqsad[n] = kuch

static func fonlar(d: Dictionary) -> void: # "kuy": sayohat kuyi, "dam": kuylar orasidagi jimlik
	for n: String in DAVOMIY: bu.maqsad[n] = d.get(n, 0.0)
	bu.dam = d.get("dam", 0.0)
	if bu.kuy <= 0.0 or (bu.dam <= 0.0 and bu.kuy_i < 0): bu.kuy_t = 0.0
	bu.kuy = d.get("kuy", 0.0)
	if bu.kuy <= 0.0: bu.kuy_i = -1

# Kim: savdogar, chopon, soqchi, temur. Ovoz fayli matnning o'zidan topiladi (asbob/gap.py); yo'q bo'lsa jim
static func gap(kim: String, matnlar: Array, kuch := 1.0, baland := 1.0) -> void:
	var k: float = minf(1.0, kuch * 1.25) * H.s.ovoz
	if k < 0.03: return
	bu.navbat.clear()
	bu.gapir.stop()
	for m: String in matnlar:
		var f := "res://ovoz/g/%s.mp3" % (kim + m).md5_text().left(12)
		if ResourceLoader.exists(f): bu.navbat.append([load(f), k, baland])
